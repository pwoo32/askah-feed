-- Flips.lua
-- Records what really happens to your deals, so "did that flip make money?"
-- has an answer:
--   * AH purchases: what you bought, how many, what you paid, and which deal
--     list it was on when you bought it (sure profit, cheap, gap).
--   * Vendor sales: what a vendor really paid you for each item. Sure-profit
--     deals use this instead of trusting the item data's vendor price, which
--     can be wrong for Forever's own items.
-- /askah flips [days]   what your bought items made or lost so far
local _, ns = ...
local F = {}
ns.Flips = F

local MAX_BUYS, MAX_VEND = 500, 500
local RAW_GII = (C_Item and C_Item.GetItemInfo) or GetItemInfo -- the game's own item data

local function try(f, ...)
  if type(f) ~= "function" then return nil end
  local ok, a, b, c, d, e, f2, g, h, i, j, k = pcall(f, ...)
  if ok then return a, b, c, d, e, f2, g, h, i, j, k end
end
local function Money(c) return ns.Data.Money(math.floor((c or 0) + 0.5)) end
local function Now() return time() end

function F.Buys()
  local c = ns.Data.Char()
  c.buys = c.buys or {}
  return c.buys
end
function F.VendorSales()
  local c = ns.Data.Char()
  c.vendorSold = c.vendorSold or {}
  return c.vendorSold
end
local function Paid()
  AskAHDB.vendorPaid = AskAHDB.vendorPaid or {}
  return AskAHDB.vendorPaid
end

-- What a vendor really pays for one, if you have sold one to a vendor:
-- each (copper, 0 = vendors won't buy it), or nil when never seen.
function F.VendorPaid(itemID)
  local p = AskAHDB and AskAHDB.vendorPaid and AskAHDB.vendorPaid[itemID]
  if p then return p.each, p end
end

-- The game's own vendor price (the client's item data, not Blizzard's web API).
-- The tooltip's "Sell Price" line first (what the screen shows), then
-- GetItemInfo. nil while the game hasn't loaded the item: it is asked to,
-- and the deals window redraws when it arrives.
local tipCache = {}
local function TooltipSell(itemID)
  if tipCache[itemID] ~= nil then return tipCache[itemID] or nil end
  local TI = C_TooltipInfo
  if not (TI and TI.GetItemByID) then return nil end
  local data = try(TI.GetItemByID, itemID)
  if type(data) ~= "table" or type(data.lines) ~= "table" then return nil end
  local SELL = Enum and Enum.TooltipDataLineType and Enum.TooltipDataLineType.SellPrice
  local found = false
  for _, line in ipairs(data.lines) do
    if (SELL and line.type == SELL) or (SELL_PRICE and line.leftText and line.leftText:find(SELL_PRICE, 1, true)) then
      found = true
      if type(line.price) == "number" then tipCache[itemID] = line.price; return line.price end
    end
  end
  -- a loaded tooltip without a sell line: vendors pay nothing
  if not found and data.lines[1] and data.lines[1].leftText and data.lines[1].leftText ~= "" and #data.lines > 1 then
    tipCache[itemID] = 0; return 0
  end
end
-- Every vendor price the game has shown is kept in SavedVariables
-- (AskAHDB.vendorPrices, 0 = vendors pay nothing), so after a /reload or
-- relog the deals still know Maker's Spark sells for 50s, not the 2g50 in
-- Blizzard's web data, before the game has loaded the item again.
local function Saved()
  if not AskAHDB then return nil end
  -- an earlier version saved whatever the item lookup said, which could be
  -- the web data's wrong price: start that list over once
  if AskAHDB.vendorPricesV ~= 2 then AskAHDB.vendorPrices, AskAHDB.vendorPricesV = {}, 2 end
  AskAHDB.vendorPrices = AskAHDB.vendorPrices or {}
  return AskAHDB.vendorPrices
end
local function Keep(itemID, price)
  local s = Saved()
  if s then s[itemID] = price end
  return price
end
-- cheap: only what's already saved (no tooltip read), for every-item loops
function F.SavedVendor(itemID)
  local s = Saved()
  return s and s[itemID] or nil
end
function F.GameVendor(itemID)
  if not itemID then return nil end
  local tip = TooltipSell(itemID)
  if tip then return Keep(itemID, tip) end
  local name, _, _, _, _, _, _, _, _, _, sell = try(RAW_GII, itemID)
  if name and type(sell) == "number" then return Keep(itemID, sell) end
  if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, itemID) end
  local s = Saved()
  return s and s[itemID] or nil
end

local function push(list, e, max)
  table.insert(list, 1, e)
  for i = #list, max + 1, -1 do list[i] = nil end
end

-- Which deal list the item is on right now (at the AH that's open).
local function DealOf(itemID)
  local d = AskAHDB.deals and ns.Data.CurrentKey and AskAHDB.deals[ns.Data.CurrentKey()]
  if not d then return nil end
  for _, l in ipairs({ "vendor", "snipe", "gap" }) do
    for _, r in ipairs(d[l] or {}) do
      if r.id == itemID then return l, r.sell end
    end
  end
end

local function RecordBuy(itemID, qty, total, aid)
  if not itemID or not qty or qty < 1 or not total then return end
  local buys = F.Buys()
  if aid then for i = 1, math.min(#buys, 20) do if buys[i].aid == aid then return end end end
  local deal, sell = DealOf(itemID)
  local name = try(RAW_GII, itemID)
  push(buys, { t = Now(), id = itemID, n = name, q = qty, cost = total, aid = aid,
    ah = ns.Data.IsNeutralOpen() and "neutral" or "faction", deal = deal, dealSell = sell }, MAX_BUYS)
end

-------------------------------------------------------------------------------
-- AH purchases (modern C_AuctionHouse, which Forever uses). Hooks only run
-- after Blizzard's own call, so they can't taint or block anything.
-------------------------------------------------------------------------------
local commodity -- { id, q, unit, total, money }
local bids = {} -- auctionID -> { id, q, cost }
local lastKey   -- the item you last opened in the AH's buy list

local function FindAuction(aid)
  local AH = C_AuctionHouse
  if not (AH and lastKey and AH.GetNumItemSearchResults) then return nil end
  local n = try(AH.GetNumItemSearchResults, lastKey) or 0
  for i = 1, n do
    local r = try(AH.GetItemSearchResultInfo, lastKey, i)
    if r and r.auctionID == aid then return r end
  end
end

local function HookAH()
  local AH = C_AuctionHouse
  if not AH or F.ahHooked then return end
  F.ahHooked = true
  if AH.StartCommoditiesPurchase then
    hooksecurefunc(AH, "StartCommoditiesPurchase", function(itemID, qty)
      commodity = { id = itemID, q = qty }
    end)
  end
  if AH.ConfirmCommoditiesPurchase then
    hooksecurefunc(AH, "ConfirmCommoditiesPurchase", function(itemID, qty)
      commodity = commodity and commodity.id == itemID and commodity or { id = itemID }
      commodity.q, commodity.money = qty, GetMoney()
    end)
  end
  if AH.PlaceBid then
    hooksecurefunc(AH, "PlaceBid", function(aid, amount)
      local r = FindAuction(aid)
      -- a bid under the buyout isn't a purchase (yet): only buyouts count
      if r and r.buyoutAmount and amount and amount >= r.buyoutAmount then
        bids[aid] = { id = r.itemKey and r.itemKey.itemID, q = r.quantity or 1, cost = amount }
      end
    end)
  end
end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "COMMODITY_PRICE_UPDATED", "COMMODITY_PURCHASE_SUCCEEDED",
  "ITEM_SEARCH_RESULTS_UPDATED", "AUCTION_HOUSE_PURCHASE_COMPLETED", "MERCHANT_SHOW", "MERCHANT_CLOSED",
  "PLAYER_MONEY", "UI_ERROR_MESSAGE" }) do pcall(ev.RegisterEvent, ev, e) end

-------------------------------------------------------------------------------
-- Vendor sales: you click an item at a merchant (UseContainerItem), the
-- money goes up. Matched first in, first out.
-------------------------------------------------------------------------------
local atMerchant, sells, money = false, {}, nil

local function OnUse(bag, slot)
  if not atMerchant or not AskAHDB then return end
  local id, count, noValue
  if C_Container and C_Container.GetContainerItemInfo then
    local info = try(C_Container.GetContainerItemInfo, bag, slot)
    if info then id, count, noValue = info.itemID, info.stackCount, info.hasNoValue end
  elseif GetContainerItemInfo then
    local _, c, _, _, _, _, _, _, nv, iid = try(GetContainerItemInfo, bag, slot)
    id, count, noValue = iid, c, nv
  end
  if not id or not count or count < 1 then return end
  if noValue then
    Paid()[id] = { each = 0, t = Now(), why = "no value" }
    return
  end
  sells[#sells + 1] = { id = id, q = count, at = GetTime() }
end

local function HookMerchant()
  if F.merchHooked then return end
  F.merchHooked = true
  if C_Container and C_Container.UseContainerItem then hooksecurefunc(C_Container, "UseContainerItem", OnUse) end
  if UseContainerItem then hooksecurefunc("UseContainerItem", OnUse) end
end

ev:SetScript("OnEvent", function(_, event, a1, a2)
  if not AskAHDB then return end
  if event == "ADDON_LOADED" or event == "PLAYER_LOGIN" then
    pcall(HookAH); pcall(HookMerchant)
    if C_AuctionHouse then ev:UnregisterEvent("ADDON_LOADED") end
  elseif event == "ITEM_SEARCH_RESULTS_UPDATED" then
    lastKey = a1
  elseif event == "COMMODITY_PRICE_UPDATED" then
    if commodity then commodity.unit, commodity.total = a1, a2 end
  elseif event == "COMMODITY_PURCHASE_SUCCEEDED" then
    local c = commodity
    commodity = nil
    if c and c.q then
      local total = c.total
      if c.money and GetMoney() < c.money then total = c.money - GetMoney() end -- what really left your bags
      pcall(RecordBuy, c.id, c.q, total)
    end
  elseif event == "AUCTION_HOUSE_PURCHASE_COMPLETED" then
    local b = bids[a1]
    bids[a1] = nil
    if b then pcall(RecordBuy, b.id, b.q, b.cost, a1) end
  elseif event == "MERCHANT_SHOW" then
    atMerchant, sells, money = true, {}, GetMoney()
  elseif event == "MERCHANT_CLOSED" then
    atMerchant, sells = false, {}
  elseif event == "UI_ERROR_MESSAGE" then
    -- "The merchant doesn't want that item."
    if atMerchant and ERR_VENDOR_DOESNT_BUY and (a2 == ERR_VENDOR_DOESNT_BUY or a1 == ERR_VENDOR_DOESNT_BUY) then
      local s = table.remove(sells, 1)
      if s then Paid()[s.id] = { each = 0, t = Now(), why = "vendor won't buy" } end
    end
  elseif event == "PLAYER_MONEY" then
    local m = GetMoney()
    local before = money
    money = m
    if not atMerchant or not before then return end
    -- drop clicks nothing came back for
    while sells[1] and GetTime() - sells[1].at > 5 do table.remove(sells, 1) end
    local gain = m - before
    local s = sells[1]
    if gain > 0 and s then
      table.remove(sells, 1)
      local each = math.floor(gain / s.q + 0.5)
      Paid()[s.id] = { each = each, t = Now() }
      push(F.VendorSales(), { t = Now(), id = s.id, q = s.q, got = gain, n = try(RAW_GII, s.id) }, MAX_VEND)
    end
  end
end)

-------------------------------------------------------------------------------
-- /askah flips [days]: for each item you bought, what came back so far.
-------------------------------------------------------------------------------
local CUT = { faction = 0.95, neutral = 0.85 }
function F.Report(days)
  days = days or 14
  local since = Now() - days * 86400
  local items, order = {}, {}
  for _, b in ipairs(F.Buys()) do
    if (b.t or 0) >= since and b.id then
      local it = items[b.id]
      if not it then
        it = { id = b.id, n = b.n, q = 0, cost = 0, first = b.t, deals = {}, sold = 0, got = 0, vq = 0, vgot = 0, unsold = 0 }
        items[b.id] = it; order[#order + 1] = it
      end
      it.q, it.cost = it.q + b.q, it.cost + b.cost
      it.first = math.min(it.first, b.t)
      if b.deal then it.deals[b.deal] = true end
    end
  end
  if #order == 0 then
    ns.Print(("no AH purchases recorded in the last %d days. AskAH records them from version 0.20 on, when you buy at the AH."):format(days))
    return
  end
  for _, s in ipairs((ns.Sales and ns.Sales.List and ns.Sales.List()) or {}) do
    local it = s.id and items[s.id]
    if it and (s.t or 0) >= it.first then
      if s.kind then it.unsold = it.unsold + (s.q or 1)
      else
        it.sold = it.sold + (s.q or 1)
        it.got = it.got + (s.got or math.floor((s.bid or 0) * (CUT[s.ah] or 0.95)))
      end
    end
  end
  for _, v in ipairs(F.VendorSales()) do
    local it = items[v.id]
    if it and (v.t or 0) >= it.first then it.vq, it.vgot = it.vq + v.q, it.vgot + v.got end
  end
  local LABEL = { vendor = "sure profit", snipe = "cheap", gap = "gap" }
  local total = 0
  for _, it in ipairs(order) do
    local out = math.min(it.q, it.sold + it.vq)
    it.net = (it.got + it.vgot) - it.cost * out / it.q
    total = total + it.net
  end
  table.sort(order, function(a, b) return a.net < b.net end)
  ns.Print(("your AH buys, last %d days (worst first). Net counts only the ones sold so far:"):format(days))
  for i = 1, math.min(#order, 20) do
    local it = order[i]
    local tags = {}
    for k in pairs(it.deals) do tags[#tags + 1] = LABEL[k] or k end
    local left = math.max(0, it.q - it.sold - it.vq)
    print(("  %s%s: bought %d for %s (%s each). AH sold %d for %s, vendor %d for %s%s%s. Net %s%s|r"):format(
      it.n or ("item " .. it.id), #tags > 0 and (" [" .. table.concat(tags, ", ") .. "]") or "",
      it.q, Money(it.cost), Money(it.cost / it.q), it.sold, Money(it.got), it.vq, Money(it.vgot),
      left > 0 and (", " .. left .. " not sold yet") or "", it.unsold > 0 and (", " .. it.unsold .. " came back unsold") or "",
      it.net < 0 and "|cffe58a8a-" or "|cff8fd694+", Money(math.abs(it.net))))
  end
  print(("  Total so far: %s%s|r"):format(total < 0 and "|cffe58a8a-" or "|cff8fd694+", Money(math.abs(total))))
end
