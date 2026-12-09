-- Deposits.lua
-- The deposit on each of your auctions, shown in the AH's Auctions tab: a
-- small "deposit" note on every row, and the total under the list. You get
-- the deposit back when an auction sells and lose it when it expires or you
-- cancel it, so the total is what's at risk right now.
--
-- The game doesn't tell an addon the deposit of an auction that's already up.
-- AskAH uses what you really paid when it saw you post it (your money drops
-- by the deposit; Sales.lua saves that with the sell prediction), else an
-- estimate from the vendor price and your usual deposit rate, marked "~".
--
-- Taint: AskAH never changes, hooks or calls the AH window's code. It only
-- reads the rows that are on screen and lays its own text over them, from
-- its own frame. /askah deposits on|off (or Esc > Options > AddOns > AskAH).
local _, ns = ...
local P = {}
ns.Deposits = P

local GREY, RED = "|cffe3d3a4", "|cffe58a8a"
local KEEP = 4 * 86400 -- longest auction is 48h; keep a little longer
local DURS = { 12 * 3600, 24 * 3600, 48 * 3600 }

local function pass(ok, ...) if ok then return ... end end
local function try(f, ...)
  if type(f) ~= "function" then return nil end
  return pass(pcall(f, ...))
end

local function Coins(c)
  if ns.Deals and ns.Deals.Coins then return ns.Deals.Coins(c) end
  return ns.Data.Money(c)
end

function P.Enabled() return not AskAHDB or AskAHDB.ahDeposits ~= false end

-- auctionID -> { d = deposit, k = which post it came from, t = when saved }
local function Store()
  local c = ns.Data.Char()
  c.auctionDeps = c.auctionDeps or {}
  return c.auctionDeps
end

local pruned
local function Prune(store)
  if pruned then return end
  pruned = true
  local now = time()
  for aid, d in pairs(store) do
    if now - (d.t or 0) > KEEP then store[aid] = nil end
  end
end

-- The post this auction came from: same item, AH and stack size, posted
-- 12, 24 or 48h before it runs out (closest fit wins), not already matched
-- to another of your auctions. Several identical stacks posted in the same
-- second are told apart by counting.
local function FromPosts(aid, id, q, w, exp, store)
  local preds = AskAHDB and AskAHDB.preds
  if not (preds and id) then return end
  local used = {}
  for a, d in pairs(store) do
    if d.k and a ~= aid then used[d.k] = (used[d.k] or 0) + 1 end
  end
  local seen, best, bestK, bestScore = {}, nil, nil, math.huge
  local now = time()
  for _, pr in ipairs(preds) do -- newest first
    if pr.t and now - pr.t > KEEP then break end
    if pr.id == id and pr.ah == w and pr.dep and pr.dep > 0 and (not q or not pr.q or pr.q == q) then
      local k = id .. ":" .. pr.t .. ":" .. (pr.q or 0)
      seen[k] = (seen[k] or 0) + 1
      if seen[k] > (used[k] or 0) then
        local score = 0
        if exp then
          score = math.huge
          for _, dur in ipairs(DURS) do
            local off = math.abs(exp - dur - pr.t)
            if off < score then score = off end
          end
          if pr.t > exp + 60 or score > 1800 then score = math.huge end
        end
        if score < bestScore then best, bestK, bestScore = pr, k, score end
      end
    end
  end
  return best, bestK
end

-- Estimate: vendor price x stack x your usual deposit rate at this AH.
local function Estimate(id, q, w)
  if not id then return nil end
  local v = ns.Sell and try(ns.Sell.Vendor, id) or 0
  local r = ns.Sell and try(ns.Sell.DepositRate, w, id)
  if v and v > 0 and r then return math.floor(v * (q or 1) * r + 0.5) end
  return v == 0 and 0 or nil
end

-- deposit, real (true = what you paid, false = estimate)
local memo = {}
function P.For(aid, id, q, w, exp)
  if not aid then
    local e = Estimate(id, q, w)
    return e, false
  end
  local m = memo[aid]
  if m and (m.real or GetTime() - m.at < 5) then return m.d, m.real end
  local store = Store()
  Prune(store)
  local s = store[aid]
  if s and s.d then
    memo[aid] = { d = s.d, real = true, at = GetTime() }
    return s.d, true
  end
  local d, real
  local pr, k = FromPosts(aid, id, q, w, exp, store)
  if pr then
    d, real = pr.dep, pr.depReal and true or false
    -- only save the real one; an estimate may still turn real
    if real then store[aid] = { d = d, k = k, t = time() } end
  else
    d, real = Estimate(id, q, w), false
  end
  memo[aid] = { d = d, real = real, at = GetTime() }
  return d, real
end

function P.Text(d, real)
  if not d or d <= 0 then return nil end
  return GREY .. "deposit " .. (real and "" or "~") .. "|r" .. Coins(d)
end

---------------------------------------------------------------------------
-- The Auctions tab
---------------------------------------------------------------------------
local overlay, totalText
local labels = setmetatable({}, { __mode = "k" }) -- row frame -> our font string

local function SoldStatus()
  return (Enum and Enum.AuctionStatus and Enum.AuctionStatus.Sold) or 1
end

local function AHNow() return ns.Data.IsNeutralOpen() and "neutral" or "faction" end

local function Rows(list)
  local sb = list and list.ScrollBox
  if not sb then return {} end
  local frames = sb.GetFrames and try(sb.GetFrames, sb)
  if type(frames) == "table" then return frames end
  local tgt = sb.ScrollTarget or (sb.GetScrollTarget and try(sb.GetScrollTarget, sb))
  if tgt and tgt.GetChildren then return { tgt:GetChildren() } end
  return {}
end

local function Label(row)
  local fs = labels[row]
  if not fs then
    fs = overlay:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetJustifyH("RIGHT")
    labels[row] = fs
  end
  local cell = type(row.cells) == "table" and row.cells[1]
  fs:ClearAllPoints()
  if cell and cell.GetRight then
    fs:SetPoint("RIGHT", cell, "RIGHT", -6, 0)
  else
    fs:SetPoint("RIGHT", row, "CENTER", 0, 0)
  end
  return fs
end

local function HideAll()
  for _, fs in pairs(labels) do fs:Hide() end
  if totalText then totalText:Hide() end
end

local lastTotal = 0
local function UpdateTotal(af, w)
  local AH = C_AuctionHouse
  if not (AH and AH.GetNumOwnedAuctions) then return end
  if GetTime() - lastTotal < 1 and totalText:IsShown() then return end
  lastTotal = GetTime()
  local SOLD = SoldStatus()
  local now = time()
  local sum, n, est = 0, 0, false
  for i = 1, (try(AH.GetNumOwnedAuctions) or 0) do
    local o = try(AH.GetOwnedAuctionInfo, i)
    if o and o.status ~= SOLD then
      local id = o.itemKey and o.itemKey.itemID
      local d, real = P.For(o.auctionID, id, o.quantity, w, o.timeLeftSeconds and (now + o.timeLeftSeconds))
      if d and d > 0 then
        sum, n = sum + d, n + 1
        if not real then est = true end
      end
    end
  end
  if n == 0 then totalText:Hide(); return end
  totalText:SetText(("Deposits on %d auction%s: %s%s|r %s(lost if they don't sell)|r"):format(
    n, n == 1 and "" or "s", RED, (est and "~" or "") .. Coins(sum), GREY))
  totalText:ClearAllPoints()
  local btn = af.CancelAuctionButton
  if btn and btn:IsShown() then
    totalText:SetPoint("RIGHT", btn, "LEFT", -12, 0)
  else
    totalText:SetPoint("BOTTOMRIGHT", af, "BOTTOMRIGHT", -12, 8)
  end
  totalText:Show()
end

local acc = 0
local function Update()
  local af = AuctionHouseFrame and AuctionHouseFrame.AuctionsFrame
  local list = af and af.AllAuctionsList
  if not (P.Enabled() and list and af:IsVisible() and list:IsVisible()) then HideAll(); return end
  local w = AHNow()
  local now = time()
  local SOLD = SoldStatus()
  local shown = {}
  for _, row in ipairs(Rows(list)) do
    local o = row.rowData
    if row.IsVisible and row:IsVisible() and type(o) == "table" and o.auctionID then
      local text
      if o.status ~= SOLD then
        local id = o.itemKey and o.itemKey.itemID
        text = P.Text(P.For(o.auctionID, id, o.quantity, w, o.timeLeftSeconds and (now + o.timeLeftSeconds)))
      end
      if text then
        local fs = Label(row)
        fs:SetText(text)
        fs:Show()
        shown[row] = true
      end
    end
  end
  for row, fs in pairs(labels) do if not shown[row] then fs:Hide() end end
  UpdateTotal(af, w)
end

local function Attach()
  local af = AuctionHouseFrame and AuctionHouseFrame.AuctionsFrame
  if not af then return end
  if not overlay then
    -- our own frame on top of the Auctions tab; it takes no clicks
    overlay = CreateFrame("Frame", nil, af)
    overlay:SetAllPoints(af)
    overlay:EnableMouse(false)
    overlay:SetFrameLevel(af:GetFrameLevel() + 30)
    totalText = overlay:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    totalText:Hide()
    overlay:SetScript("OnUpdate", function(_, el)
      acc = acc + el
      if acc >= 0.25 then acc = 0; pcall(Update) end
    end)
    overlay:SetScript("OnHide", function() pcall(HideAll) end)
  end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("AUCTION_HOUSE_SHOW")
ev:RegisterEvent("PLAYER_MONEY")
ev:SetScript("OnEvent", function(_, event)
  if event == "AUCTION_HOUSE_SHOW" then
    pcall(Attach)
  else
    -- a deposit just paid turns an estimate into the real amount
    for aid, m in pairs(memo) do if not m.real then memo[aid] = nil end end
  end
end)

function P.Command(arg)
  arg = (arg or ""):lower()
  if arg == "on" or arg == "off" then
    AskAHDB.ahDeposits = (arg == "on")
    ns.Print("deposits in the AH Auctions tab: " .. arg .. ".")
    return
  end
  ns.Print("deposits in the AH Auctions tab are " .. (P.Enabled() and "on" or "off") .. ". /askah deposits on|off")
end
