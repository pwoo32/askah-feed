-- Shop.lua
-- The Full guide window: every guide in one place, picked from a list on the
-- left (every profession with a guide, the Guide tab's topics shown whole,
-- and AskQuest's Road to 60 and Alterac Valley, which open in AskQuest),
-- plus the AH shopping list for profession routes.
--   * One window per profession route (the one the Guide tab's card shows):
--     every step with its mats and cost, where to train, recipes to learn,
--     the cooldown it leads to, and the complete shopping list (need, have,
--     still to buy, price each, total) priced at your AH.
--   * At the AH, the shopping list buys: click an item (or Start) to search
--     for it, then each click of Buy makes one purchase. Commodities (cloth,
--     herbs, ...) buy the amount you still need from the cheapest listings in
--     one click; other items buy the cheapest listing per click. When an
--     item is done it moves on to the next one by itself.
-- Rules this follows (warcraft.wiki.gg, Dec 2026): StartCommoditiesPurchase
-- and PlaceBid need a hardware click, so a purchase only ever starts from
-- your click on Buy. The confirm step after the server quotes the price is
-- done for you only if the quote is within 5% of what the button showed;
-- otherwise Buy turns into "Confirm" for a second click. Searches are one at
-- a time and wait for the AH's throttle (AUCTION_HOUSE_THROTTLED_SYSTEM_READY).
-- AskAH never calls the AH window's own code (that taints it and blocks Buy
-- and Post); it uses the C_AuctionHouse API from its own window only.
-- Bought items arrive by mail: they count as "in the mail" until they show
-- up in your bags.
local _, ns = ...
local S = {}
ns.Shop = S

local function try(f, ...)
  if type(f) ~= "function" then return nil end
  local ok, a, b, c, d = pcall(f, ...)
  if ok then return a, b, c, d end
  return nil
end

local GII = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GIC = (C_Item and C_Item.GetItemCount) or GetItemCount
local ST = ns.Style or {}
local GOLD, MUTED, GREEN, RED, BLUE = ST.GOLD or "|cffe8c46a", ST.MUTED or "|cffeedc9c",
  ST.GREEN or "|cff8fd694", ST.RED or "|cffe58a8a", ST.BLUE or "|cff7cc4e8"
local R0 = "|r"
local MODERN = C_AuctionHouse and C_AuctionHouse.SendSearchQuery and C_AuctionHouse.MakeItemKey and true or false

local function T() return ns.ProfTips end
local function Short(c) return (T() and T().Short(c)) or tostring(c) end
local function Char() return ns.Data.Char() end
local function AHOpen() return ns.Data.IsAHOpen and ns.Data.IsAHOpen() end

local waiting = {} -- item IDs shown before the game sent their name/icon
local function ItemName(id)
  local n = try(GII, id)
  if n then return n end
  waiting[id] = true
  if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
  local b = AskAHBlizzAPI and AskAHBlizzAPI.Item and try(AskAHBlizzAPI.Item, id)
  return (b and b.name) or ("item " .. id)
end

local function ItemLook(id)
  local _, _, quality, _, _, _, _, _, _, icon = try(GII, id)
  if not icon then icon = try(C_Item and C_Item.GetItemIconByID, id) or try(GetItemIcon, id) end
  local col = quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
  return icon, col
end

-------------------------------------------------------------------------------
-- What you have: bags + bank + bought and still in the mail
-------------------------------------------------------------------------------
local function Mail()
  local c = Char()
  c.shopMail = c.shopMail or {}
  return c.shopMail
end

local function BagBank(id)
  local c = Char()
  local bags = try(GIC, id)
  if not bags then bags = (c.bags and c.bags[id] and c.bags[id].c) or 0 end
  local all = try(GIC, id, true) or bags
  local snapBank = (c.bank and c.bank[id] and c.bank[id].c) or 0
  return bags + math.max(all - bags, snapBank)
end

-- returns total you have (incl. mail), and the part still in the mail
local function Have(id)
  local n = BagBank(id)
  local m = Mail()[id]
  local inMail = 0
  if m then
    -- what came out of the mail shows up as more in your bags
    inMail = math.max(0, m.q - math.max(0, n - m.base))
    if inMail == 0 or time() - (m.t or 0) > 30 * 86400 then Mail()[id] = nil; inMail = 0 end
  end
  return n + inMail, inMail
end

local function AddMail(id, q)
  local m = Mail()[id]
  local n = BagBank(id)
  if m then
    local left = math.max(0, m.q - math.max(0, n - m.base))
    Mail()[id] = { base = n, q = left + q, t = time() }
  else
    Mail()[id] = { base = n, q = q, t = time() }
  end
end

-------------------------------------------------------------------------------
-- Routes
-------------------------------------------------------------------------------
local function HasGuide(name)
  return (ns.Guides and ns.Guides[name]) or (T().EXTRA and T().EXTRA[name])
end

-- Every profession with a guide: yours below their goal first, then planned
-- ones, then the rest (from skill 1), so any guide can be opened.
function S.Profs()
  local t = T()
  local c = Char()
  local have, out = c.professions or {}, {}
  for name, p in pairs(have) do
    local skill = p.skill or 0
    local goal = (t.OWN[name] and skill < t.OWN[name]) and t.OWN[name] or 300
    if skill < goal and HasGuide(name) then
      out[#out + 1] = { name = name, skill = math.max(skill, 1), max = p.max, goal = goal }
    end
  end
  local seen = {}
  for _, p in ipairs(out) do seen[p.name] = true; p.mine = true end
  for name in pairs(c.plan or {}) do
    if not seen[name] and not have[name] and HasGuide(name) then
      seen[name] = true
      out[#out + 1] = { name = name, skill = 1, goal = t.OWN[name] or 300, planned = true }
    end
  end
  local names = {}
  for name in pairs(ns.Guides or {}) do names[name] = true end
  for name in pairs(t.EXTRA or {}) do names[name] = true end
  for name in pairs(names) do
    if not seen[name] then
      local p = have[name]
      local skill = p and p.skill or 1
      out[#out + 1] = { name = name, skill = math.max(skill, 1), max = p and p.max, goal = 300, other = true,
                        maxed = p ~= nil and skill >= 300 }
    end
  end
  local function rank(p) return p.mine and 0 or (p.planned and 1 or 2) end
  table.sort(out, function(a, b)
    if rank(a) ~= rank(b) then return rank(a) < rank(b) end
    return a.name < b.name
  end)
  return out
end

-- Guides from the Guide tab (Gold, Prot BiS, Commerce Authority, leveling,
-- class), each shown whole: the parts the tab hides until you search too.
local function Topics()
  local ok, entries = pcall(function() return ns.Routes.Entries() end)
  local order, by = {}, {}
  if not ok or type(entries) ~= "table" then return order, by end
  for _, e in ipairs(entries) do
    if e.topic ~= "Professions" then
      if not by[e.topic] then by[e.topic] = {}; order[#order + 1] = e.topic end
      local l = by[e.topic]
      l[#l + 1] = e
    end
  end
  return order, by
end

-- AskQuest guides open in AskQuest's own windows (they tick themselves).
local AQ = {
  { key = "60", label = "Road to 60", what = "Step-by-step 56-60: Mount Hyjal, every dungeon quest, Onyxia/UBRS/Scholomance keys, Tier 0.5, raids. Ticks itself from your quest log.", class = "WARRIOR" },
  { key = "warlock", label = "Warlock 1-60", what = "Step by step from level 1 to 60 for an Alliance gnome warlock: demon quests, wands, talents in order, trainer spells, how to fight, zones and dungeons. Ticks itself. Needs AskQuest 0.10.0.", class = "WARLOCK" },
  { key = "bis", label = "Prot BiS (where to get it)", what = "Every pre-raid BiS piece step by step: boss and dungeon wing, drop chance, quest giver and coordinates, vendor and price, recipe and mats, and which pieces are BoE so you can buy them on the AH. Ticks what you own. Needs AskQuest 0.9.11.", class = "WARRIOR" },
  { key = "bis", label = "Warlock level 60 gear", what = "The best Affliction, Destruction and Demonology sets before and in raids, slot by slot: boss, crafter, vendor or reputation, how many DPS each option is behind the best, and which greens to look for on the auction house. Ticks what you own. Needs AskQuest 0.12.0.", class = "WARLOCK" },
  { key = "av", label = "Alterac Valley", what = "Fastest Stormpike rep plan: route, your job in the match, rewards, time to Exalted, and the match tracker.", class = "WARRIOR" },
}

-- Everything the picker lists: { key, label, kind, group, data }
function S.Guides()
  local list = {}
  for _, p in ipairs(S.Profs()) do
    local tag = p.mine and (" " .. p.skill) or (p.planned and " (plan)" or "")
    list[#list + 1] = { key = "prof:" .. p.name, label = p.name .. tag, kind = "prof", group = "Professions", data = p,
                        dim = p.other }
  end
  local order, by = Topics()
  for _, topic in ipairs(order) do
    list[#list + 1] = { key = "topic:" .. topic, label = topic, kind = "topic", group = "Guides", data = by[topic] }
  end
  if SlashCmdList and SlashCmdList.ASKQUEST then
    local _, class = UnitClass("player")
    for _, a in ipairs(AQ) do
      if a.class == class then
        list[#list + 1] = { key = "aq:" .. a.key, label = a.label, kind = "aq", group = "AskQuest", data = a }
      end
    end
  end
  return list
end

-- Everything the window shows for one profession.
function S.Build(pr)
  local t = T()
  local route, total, unp = t.Route(pr.name, pr.skill, pr.goal)
  local d = { pr = pr, steps = route or {}, total = total or 0, unp = unp, items = {}, ah = 0, vendor = 0, spent = 0 }
  local need = {}
  for _, seg in ipairs(d.steps) do
    for id, per in pairs(seg.mats or {}) do need[id] = (need[id] or 0) + per * seg.crafts end
  end
  local prices = ns.Data.Prices("faction")
  for id, q in pairs(need) do
    q = math.ceil(q - 0.001)
    local have, inMail = Have(id)
    local price = t.Price(id, prices)
    local vend = t.VENDOR and t.VENDOR[id]
    local it = { id = id, n = ItemName(id), need = q, have = have, mail = inMail, buy = math.max(0, q - have),
                 price = price, vendor = vend ~= nil and price == vend }
    d.items[#d.items + 1] = it
    if price then
      if it.vendor then d.vendor = d.vendor + price * it.buy else d.ah = d.ah + price * it.buy end
    end
  end
  table.sort(d.items, function(a, b)
    if a.vendor ~= b.vendor then return not a.vendor end
    if (a.buy > 0) ~= (b.buy > 0) then return a.buy > 0 end
    return (a.buy * (a.price or 0)) > (b.buy * (b.price or 0))
  end)
  return d
end

-- The guide text above the shopping list, as lines.
local function GuideLines(d)
  local t, pr = T(), d.pr
  local lines = {}
  local function add(s) lines[#lines + 1] = s end
  if pr.planned or (pr.other and not pr.max) then
    add(GOLD .. "Learn " .. pr.name .. "|r at any city trainer (Apprentice). " .. MUTED .. (pr.planned and "Planned with /askah plan." or "You don't have it.") .. R0)
  end
  local trained = {}
  local function trainBefore(to)
    for _, tr in ipairs(t.TRAIN[pr.name] or {}) do
      if not trained[tr] and tr[1] < to and tr[1] >= pr.skill and (pr.planned or not pr.max or pr.max <= tr[1]) then
        trained[tr] = true
        add(RED .. "Train at " .. tr[1] .. ":|r " .. tr[2])
      end
    end
  end
  if #d.steps == 0 then add("No route steps left for this profession.") end
  for _, seg in ipairs(d.steps) do
    trainBefore(seg.to)
    local mats = {}
    for id, per in pairs(seg.mats or {}) do mats[#mats + 1] = { n = ItemName(id), q = math.ceil(per * seg.crafts - 0.001) } end
    table.sort(mats, function(a, b) return a.q > b.q end)
    local mt = {}
    for _, m in ipairs(mats) do mt[#mt + 1] = m.q .. " " .. m.n end
    add(("%s%d-%d|r  %s x%d  %s%s|r"):format(GOLD, seg.from, seg.to, seg.rec, seg.crafts, MUTED,
      (seg.cost and seg.cost > 0) and Short(seg.cost) .. ((seg.unp or 0) > 0 and "+" or "") or ""))
    if seg.note then add("     " .. MUTED .. seg.note .. R0)
    elseif #mt > 0 then add("     " .. table.concat(mt, ", ")) end
    if t.WHERE[seg.rec] then add("     " .. MUTED .. "learn: " .. t.WHERE[seg.rec] .. R0) end
  end
  trainBefore(pr.goal + 1)
  for _, cd in ipairs(t.COOLDOWNS or {}) do
    if cd.prof == pr.name and cd.skill <= pr.goal and cd.skill >= pr.skill then
      local profit = t.CooldownProfit(cd)
      add(("%sGoal at %d:|r %s, every %dh%s"):format(GREEN, cd.skill, cd.recipe, cd.hours,
        profit and (" · " .. (profit >= 0 and GREEN .. "+" or RED) .. Short(profit) .. R0 .. " each") or ""))
      add("     " .. MUTED .. cd.where .. R0)
    end
  end
  return lines
end

-------------------------------------------------------------------------------
-- Window
-------------------------------------------------------------------------------
local win, scroll, child, side, bar, copyBox, mini
local pools, used = { head = {}, text = {}, item = {} }, {}
local sideRows = {}
local current      -- the Build() result on screen
local COLW = { 44, 52, 44, 62, 66 } -- Need, Have, Buy, Each, Total
local ICON = 18
local W, H = 780, 600
local SIDE = 150

-- buying state
local sel          -- item ID being bought
local res          -- search results for sel: { kind, rows, full }
local pending      -- purchase in flight
local wantSearch   -- item to search once the AH throttle clears
local searching    -- item ID we sent a search for

local function Tex(parent, layer, r, g, b, a)
  local tx = parent:CreateTexture(nil, layer or "BACKGROUND")
  if tx.SetColorTexture then tx:SetColorTexture(r, g, b, a) else tx:SetTexture(r, g, b, a) end
  return tx
end
local function Font(parent, template, justify)
  local fs = parent:CreateFontString(nil, "OVERLAY", template)
  fs:SetJustifyH(justify or "LEFT")
  return fs
end
local function MakeCols(f, template)
  f.cols = {}
  local right = -6
  for i = #COLW, 1, -1 do
    local fs = Font(f, template, "RIGHT")
    fs:SetWidth(COLW[i] - 4)
    fs:SetPoint("RIGHT", f, "RIGHT", right, 0)
    fs:SetWordWrap(false)
    f.cols[i] = fs
    right = right - COLW[i]
  end
  return -right
end

local function Find(id)
  for _, it in ipairs(current and current.items or {}) do if it.id == id then return it end end
end

local Refresh, UpdateBar, SearchFor, NextItem

local function ItemTooltip(self)
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  pcall(GameTooltip.SetItemByID, GameTooltip, self.id)
  local it = Find(self.id)
  if it then
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("AskAH shopping list", 0.2, 0.8, 1)
    GameTooltip:AddDoubleLine("Route needs", tostring(it.need), 0.93, 0.86, 0.64, 1, 1, 1)
    GameTooltip:AddDoubleLine("You have", it.have .. (it.mail > 0 and (" (" .. it.mail .. " in the mail)") or ""), 0.93, 0.86, 0.64, 1, 1, 1)
    GameTooltip:AddDoubleLine("Still to buy", tostring(it.buy), 0.93, 0.86, 0.64, 1, 1, 1)
    if it.vendor then GameTooltip:AddLine("Cheapest at a trade goods vendor.", 0.93, 0.86, 0.64, true) end
  end
  GameTooltip:AddLine(" ")
  GameTooltip:AddLine(AHOpen() and "Click: search the AH for it, then Buy" or "Open the AH to buy it from this list", 0.93, 0.86, 0.64)
  GameTooltip:Show()
end

local MAKERS = {
  head = function()
    local f = CreateFrame("Frame", nil, child)
    f.bg = Tex(f, "BACKGROUND", 0.2, 0.8, 1, 0.10); f.bg:SetAllPoints()
    f.barT = Tex(f, "ARTWORK", 0.2, 0.8, 1, 1)
    f.barT:SetPoint("TOPLEFT"); f.barT:SetPoint("BOTTOMLEFT"); f.barT:SetWidth(3)
    f.label = Font(f, "GameFontNormal")
    f.label:SetPoint("LEFT", 10, 0)
    local cw = MakeCols(f, "GameFontDisableSmall")
    f.label:SetPoint("RIGHT", f, "RIGHT", -cw - 4, 0)
    f.label:SetWordWrap(false)
    return f
  end,
  text = function()
    local f = CreateFrame("Frame", nil, child)
    f.text = Font(f, "GameFontHighlightSmall")
    f.text:SetPoint("TOPLEFT", 8, -2)
    f.text:SetWordWrap(true)
    f.text:SetSpacing(2)
    return f
  end,
  item = function()
    local b = CreateFrame("Button", nil, child)
    b.bg = Tex(b, "BACKGROUND", 1, 1, 1, 0.035); b.bg:SetAllPoints()
    b.sel = Tex(b, "BORDER", 0.2, 0.8, 1, 0.18); b.sel:SetAllPoints(); b.sel:Hide()
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(ICON, ICON)
    b.icon:SetPoint("LEFT", 8, 0)
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    local cw = MakeCols(b, "GameFontHighlightSmall")
    b.name = Font(b, "GameFontHighlight")
    b.name:SetPoint("LEFT", b.icon, "RIGHT", 6, 0)
    b.name:SetPoint("RIGHT", b, "RIGHT", -cw - 6, 0)
    b.name:SetWordWrap(false)
    b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    b:SetScript("OnClick", function(self) SearchFor(self.id) end)
    b:SetScript("OnEnter", ItemTooltip)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
  end,
}

local function Take(kind)
  used[kind] = (used[kind] or 0) + 1
  local f = pools[kind][used[kind]]
  if not f then f = MAKERS[kind](); pools[kind][used[kind]] = f end
  f:Show()
  return f
end

local function Place(f, y, h, w)
  f:ClearAllPoints()
  f:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -y)
  f:SetSize(w, h)
end

local function Selected()
  local list = S.Guides()
  local want = AskAHDB.shopGuide or (AskAHDB.shopProf and ("prof:" .. AskAHDB.shopProf))
  for _, g in ipairs(list) do if g.key == want then return g, list end end
  for _, g in ipairs(list) do if g.kind == "prof" and not g.dim then return g, list end end
  return list[1], list
end

-- A single selection opens AskQuest's existing live checklist.
local function OpenAQ(g)
  if SlashCmdList and SlashCmdList.ASKQUEST then
    local ok, err = pcall(SlashCmdList.ASKQUEST, g.data.key)
    if not ok then ns.Print("AskQuest couldn't open it: " .. tostring(err)) end
  end
end

local function PaintSide(list, cur)
  for _, r in ipairs(sideRows) do r:Hide() end
  local y, i, lastGroup = 0, 0, nil
  local function row()
    i = i + 1
    local b = sideRows[i]
    if not b then
      b = CreateFrame("Button", nil, side)
      b:SetHeight(18)
      b.sel = Tex(b, "BACKGROUND", 0.2, 0.8, 1, 0.20); b.sel:SetAllPoints(); b.sel:Hide()
      b.text = Font(b, "GameFontHighlightSmall")
      b.text:SetPoint("LEFT", 8, 0); b.text:SetPoint("RIGHT", -4, 0)
      b.text:SetWordWrap(false)
      b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
      b:SetScript("OnClick", function(self)
        if not self.g then return end
        AskAHDB.shopGuide = self.g.key
        if self.g.kind == "prof" then AskAHDB.shopProf = self.g.data.name end
        sel, res, pending, wantSearch = nil, nil, nil, nil
        if scroll and self.g.kind ~= "prof" then scroll:SetVerticalScroll(0) end
        Refresh()
        if self.g.kind == "aq" then OpenAQ(self.g) end
      end)
      sideRows[i] = b
    end
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", side, "TOPLEFT", 0, -y)
    b:SetPoint("RIGHT", side, "RIGHT", 0, 0)
    b:Show()
    y = y + 18
    return b
  end
  for _, g in ipairs(list) do
    if g.group ~= lastGroup then
      if lastGroup then y = y + 6 end
      local h = row()
      h.g = nil
      h:EnableMouse(false)
      h.sel:Hide()
      h.text:SetText("|cff33ccff" .. g.group .. "|r")
      lastGroup = g.group
    end
    local b = row()
    b.g = g
    b:EnableMouse(true)
    b.text:SetText("  " .. (g.dim and "|cffa0a0a0" or "|cffe4e4e4") .. g.label .. "|r")
    if cur and g.key == cur.key then b.sel:Show() else b.sel:Hide() end
  end
  side:SetHeight(math.max(y, 10))
end

-- A Guide-tab topic or an AskQuest guide summary, as text.
local function TextGuide(g, w)
  local y = 4
  local h = Take("head")
  h.label:SetText(g.label)
  for i = 1, 5 do h.cols[i]:SetText("") end
  Place(h, y, 22, w); y = y + 26
  local out = {}
  if g.kind == "topic" then
    for _, e in ipairs(g.data or {}) do
      out[#out + 1] = GOLD .. e.q .. R0
      out[#out + 1] = e.a
      out[#out + 1] = ""
    end
  elseif g.kind == "aq" then
    out[#out + 1] = g.data.what
    out[#out + 1] = ""
    out[#out + 1] = MUTED .. "The quest-aware guide is open in AskQuest. It tracks completed steps as you play." .. R0
  end
  local f = Take("text")
  f.text:SetWidth(w - 16)
  f.text:SetText(table.concat(out, "\n"))
  local th = math.ceil(f.text:GetStringHeight()) + 6
  Place(f, y, th, w)
  return y + th + 12
end

Refresh = function()
  if not win or not win:IsShown() then return end
  local g, list = Selected()
  PaintSide(list, g)
  for kind, p in pairs(pools) do for _, f in ipairs(p) do f:Hide() end; used[kind] = 0 end
  local w = math.max(300, (scroll:GetWidth() or (W - 40)))
  child:SetWidth(w)
  local y = 4
  wipe(waiting)
  if g and g.kind ~= "prof" then
    current = nil
    child:SetHeight(TextGuide(g, w))
    UpdateBar()
    return
  end
  local pr = g and g.data
  if not pr then
    current = nil
    local f = Take("text")
    f.text:SetWidth(w - 16)
    f.text:SetText("No guides loaded. Try /reload.")
    Place(f, y, f.text:GetStringHeight() + 8, w)
    child:SetHeight(y + 60)
    UpdateBar()
    return
  end
  local ok, d = pcall(S.Build, pr)
  if not ok then
    current = nil
    local f = Take("text")
    f.text:SetWidth(w - 16)
    f.text:SetText(RED .. "AskAH full guide error: " .. tostring(d) .. R0 .. "\nPlease send this line to Claude.")
    Place(f, y, f.text:GetStringHeight() + 8, w)
    child:SetHeight(y + 60)
    UpdateBar()
    return
  end
  current = d

  -- Route
  local h = Take("head")
  h.label:SetText(("%s %d to %d  ·  about %s%s to buy"):format(pr.name, pr.skill, pr.goal, Short(d.ah + d.vendor),
    d.unp and "+" or ""))
  for i = 1, 5 do h.cols[i]:SetText("") end
  Place(h, y, 22, w); y = y + 26
  local f = Take("text")
  f.text:SetWidth(w - 16)
  f.text:SetText(table.concat(GuideLines(d), "\n"))
  local th = math.ceil(f.text:GetStringHeight()) + 6
  Place(f, y, th, w); y = y + th + 8

  -- Shopping list
  h = Take("head")
  h.label:SetText("Shopping list")
  local heads = { "Need", "Have", "Buy", "Each", "Total" }
  for i = 1, 5 do h.cols[i]:SetText(heads[i]) end
  Place(h, y, 22, w); y = y + 24
  local stripe = false
  for _, it in ipairs(d.items) do
    local b = Take("item")
    b.id = it.id
    local icon, qc = ItemLook(it.id)
    b.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    b.name:SetText(it.n .. (it.vendor and (MUTED .. "  vendor" .. R0) or ""))
    if it.buy == 0 then b.name:SetTextColor(0.55, 0.55, 0.55)
    elseif qc then b.name:SetTextColor(qc.r, qc.g, qc.b) else b.name:SetTextColor(1, 1, 1) end
    b.cols[1]:SetText(tostring(it.need))
    b.cols[2]:SetText(it.have .. (it.mail > 0 and (MUTED .. "*" .. R0) or ""))
    b.cols[3]:SetText(it.buy > 0 and (GOLD .. it.buy .. R0) or (GREEN .. "done" .. R0))
    b.cols[4]:SetText(it.price and Short(it.price) or "?")
    b.cols[5]:SetText((it.price and it.buy > 0) and Short(it.price * it.buy) or "")
    b.bg:SetAlpha(stripe and 1 or 0); stripe = not stripe
    if sel == it.id then b.sel:Show() else b.sel:Hide() end
    Place(b, y, ICON + 6, w); y = y + ICON + 6
  end
  if #d.items == 0 then
    f = Take("text"); f.text:SetWidth(w - 16); f.text:SetText("Nothing to buy for the rest of this route.")
    Place(f, y, 18, w); y = y + 20
  end
  f = Take("text")
  f.text:SetWidth(w - 16)
  local anyMail = false
  for _, it in ipairs(d.items) do if it.mail > 0 then anyMail = true end end
  f.text:SetText(("AH: %s%s|r   Vendor: %s%s|r%s\n%s"):format(GOLD, Short(d.ah), GOLD, Short(d.vendor),
    anyMail and (MUTED .. "   * includes bought items still in your mailbox" .. R0) or "",
    MUTED .. "Prices: your AH (feed + scans) and vendor prices. Have = bags + bank. Bolts you already made aren't counted." .. R0))
  th = math.ceil(f.text:GetStringHeight()) + 6
  Place(f, y + 4, th, w); y = y + th + 12
  child:SetHeight(y)
  UpdateBar()
end
S.Refresh = Refresh

local refreshQueued
local function QueueRefresh()
  if refreshQueued or not win or not win:IsShown() then return end
  refreshQueued = true
  C_Timer.After(0.4, function() refreshQueued = false; Refresh() end)
end

-------------------------------------------------------------------------------
-- Buying
-------------------------------------------------------------------------------
local function Ready()
  if not (C_AuctionHouse and C_AuctionHouse.IsThrottledMessageSystemReady) then return true end
  return try(C_AuctionHouse.IsThrottledMessageSystemReady) ~= false
end

local function SetStatus(s) if bar then bar.status:SetText(s or "") end end

-- Older-style AH: put the name in its search box (no buying from here).
local function FillBox(name)
  local box = AuctionFrame and AuctionFrame:IsShown() and BrowseName
  if box and pcall(box.SetText, box, name) then ns.Print(("|cffffd200%s|r is in the AH search box: press Search."):format(name)) end
end

local function DoSearch(id)
  if not AHOpen() then return end
  if not Ready() then
    wantSearch = id
    SetStatus("The AH is busy. Searching as soon as it's ready...")
    return
  end
  wantSearch = nil
  local key = try(C_AuctionHouse.MakeItemKey, id)
  local order = (Enum and Enum.AuctionHouseSortOrder and Enum.AuctionHouseSortOrder.Price) or 0
  local ok, err = pcall(C_AuctionHouse.SendSearchQuery, key, { { sortOrder = order, reverseSort = false } }, true)
  if ok then
    searching = id
    SetStatus("Searching the AH for " .. ItemName(id) .. "...")
  else
    SetStatus(RED .. "Search failed: " .. tostring(err) .. R0)
  end
  UpdateBar()
end

SearchFor = function(id)
  if not AHOpen() then
    ns.Print("open the auction house to buy from the shopping list.")
    return
  end
  if pending then SetStatus("Wait for the purchase in progress to finish.") return end
  sel, res = id, nil
  if not MODERN then FillBox(ItemName(id)); Refresh() return end
  DoSearch(id)
  Refresh()
end

-- next item on the list that still needs buying at the AH
NextItem = function(auto)
  if not current then return end
  local list, start = {}, 0
  for _, it in ipairs(current.items) do
    if it.buy > 0 and not it.vendor then
      list[#list + 1] = it
      if it.id == sel then start = #list end
    end
  end
  if #list == 0 then
    sel, res = nil, nil
    SetStatus(GREEN .. "Everything on the list is bought." .. R0 .. (current.vendor > 0 and " Vendor items are left: buy those at a trade goods vendor." or ""))
    Refresh()
    return
  end
  SearchFor(list[start % #list + 1].id)
end

local function ReadCommodity(id)
  local rows = {}
  local n = try(C_AuctionHouse.GetNumCommoditySearchResults, id) or 0
  for i = 1, n do
    local x = try(C_AuctionHouse.GetCommoditySearchResultInfo, id, i)
    if x and x.unitPrice then
      local q = (x.quantity or 0) - (x.numOwnerItems or 0)
      if q > 0 then rows[#rows + 1] = { unit = x.unitPrice, q = q } end
    end
  end
  table.sort(rows, function(a, b) return a.unit < b.unit end)
  return { kind = "commodity", rows = rows, full = try(C_AuctionHouse.HasFullCommoditySearchResults, id) }
end

local function ReadItems(key)
  local rows = {}
  local n = try(C_AuctionHouse.GetNumItemSearchResults, key) or 0
  for i = 1, n do
    local x = try(C_AuctionHouse.GetItemSearchResultInfo, key, i)
    if x and x.auctionID and x.buyoutAmount and x.buyoutAmount > 0 and not x.containsOwnerItem then
      local q = (x.quantity and x.quantity > 0) and x.quantity or 1
      rows[#rows + 1] = { id = x.auctionID, buyout = x.buyoutAmount, q = q, unit = x.buyoutAmount / q }
    end
  end
  table.sort(rows, function(a, b) return a.unit < b.unit end)
  return { kind = "item", rows = rows, full = try(C_AuctionHouse.HasFullItemSearchResults, key), key = key }
end

-- What one click of Buy would buy now.
-- Stops at a price wall: listings over 1.5x the cheapest (and over 1.25x
-- AskAH's price) are left for a later, deliberate click.
local function Plan()
  local it = sel and Find(sel)
  if not it or not res then return nil end
  local need = it.buy
  if need <= 0 then return { done = true } end
  local first = res.rows[1]
  if not first then return { none = true } end
  local ref = it.price
  local cap = math.max(first.unit * 1.5, (ref or 0) * 1.25)
  local p = { pricey = ref and first.unit > ref * 1.5 and first.unit > ref + 100 }
  if res.kind == "commodity" then
    local qty, cost, top = 0, 0, 0
    for _, r in ipairs(res.rows) do
      if r.unit > cap and qty > 0 then p.wall = r.unit break end
      local take = math.min(r.q, need - qty)
      qty, cost, top = qty + take, cost + take * r.unit, r.unit
      if qty >= need then break end
    end
    p.kind, p.qty, p.cost, p.top, p.avg = "commodity", qty, cost, top, qty > 0 and cost / qty or 0
  else
    p.kind, p.qty, p.cost, p.avg, p.auction = "item", first.q, first.buyout, first.unit, first
  end
  return p
end

UpdateBar = function()
  if not bar then return end
  local open = AHOpen()
  bar:SetShown(open and true or false)
  if win then win.foot:SetShown(not open) end
  if not open then return end
  bar.export:SetEnabled(current ~= nil)
  local b = bar.buy
  b.mode = nil
  if not MODERN then
    b:SetText("Next item"); b.mode = "next"; b:Enable()
    if not bar.status:GetText() or bar.status:GetText() == "" then
      SetStatus("Click an item to put its name in the AH search box.")
    end
    return
  end
  if pending then
    if pending.confirm then
      b:SetText("Confirm " .. Short(pending.total)); b.mode = "confirm"; b:Enable()
    else
      b:SetText("Buying..."); b:Disable()
    end
    return
  end
  if not sel then
    b:SetText("Start"); b.mode = "next"; b:SetEnabled(current ~= nil)
    if current then SetStatus("Start (or click an item) searches the AH for it. Then each click of Buy is one purchase.") end
    return
  end
  local it = Find(sel)
  local name = it and it.n or ItemName(sel)
  if not res then
    b:SetText("Searching..."); b:Disable()
    return
  end
  local p = Plan()
  if not p or p.done then
    SetStatus(GREEN .. "You have enough " .. name .. "." .. R0)
    b:SetText("Next item"); b.mode = "next"; b:Enable()
    return
  end
  if p.none then
    SetStatus("No " .. name .. " on this AH right now.")
    b:SetText("Next item"); b.mode = "next"; b:Enable()
    return
  end
  b.mode = "buy"
  b:SetText(("Buy %d · %s"):format(p.qty, Short(p.cost)))
  b:SetEnabled(Ready())
  local msg
  if p.kind == "commodity" then
    msg = ("%s: buys %d of the %d you still need, %s each%s."):format(name, p.qty, it.buy, Short(p.avg),
      p.top > p.avg + 1 and (" (up to " .. Short(p.top) .. ")") or "")
    if p.wall then msg = msg .. MUTED .. " The rest is listed at " .. Short(p.wall) .. "+; it stops there." .. R0 end
  else
    local left = #res.rows
    msg = ("%s: cheapest listing, %d for %s (%s each). %d listings; you still need %d."):format(name, p.qty,
      Short(p.cost), Short(p.avg), left, it.buy)
  end
  if p.pricey then
    msg = msg .. "\n" .. RED .. "Over 1.5x the usual " .. Short(it.price) .. ". Shift-click Buy to buy anyway." .. R0
    b.pricey = true
  else
    b.pricey = nil
  end
  if not Ready() then msg = msg .. MUTED .. "  (AH busy, one moment)" .. R0 end
  SetStatus(msg)
end

local function Confirm()
  if not pending or pending.kind ~= "commodity" then return end
  local ok, err = pcall(C_AuctionHouse.ConfirmCommoditiesPurchase, pending.id, pending.qty)
  if not ok then
    pending.confirm = true
    SetStatus(RED .. "Confirm failed: " .. tostring(err) .. R0)
  else
    pending.confirm = nil
    pending.sent = GetTime()
    local mine = pending
    -- if the server never answers, let you click Confirm again
    C_Timer.After(6, function()
      if pending == mine and not pending.confirm then
        pending.confirm = true
        SetStatus("No answer from the AH yet. Click Confirm to try again.")
        UpdateBar()
      end
    end)
  end
  UpdateBar()
end

local function Buy()
  local b = bar.buy
  if b.mode == "next" then NextItem() return end
  if b.mode == "confirm" then Confirm() return end
  if b.mode ~= "buy" or pending then return end
  if b.pricey and not IsShiftKeyDown() then
    SetStatus(RED .. "Price is well over usual. Shift-click Buy if you want it anyway." .. R0)
    return
  end
  local p = Plan()
  if not p or not p.qty or p.qty <= 0 then return end
  if p.kind == "commodity" then
    local ok, err = pcall(C_AuctionHouse.StartCommoditiesPurchase, sel, p.qty)
    if not ok then SetStatus(RED .. "Buy failed: " .. tostring(err) .. R0) return end
    pending = { kind = "commodity", id = sel, qty = p.qty, expect = p.cost, total = p.cost }
    SetStatus("Getting the price from the AH...")
  else
    local a = p.auction
    local ok, err = pcall(C_AuctionHouse.PlaceBid, a.id, a.buyout)
    if not ok then SetStatus(RED .. "Buy failed: " .. tostring(err) .. R0) return end
    pending = { kind = "item", id = sel, qty = a.q, auction = a.id, total = a.buyout }
    local mine = pending
    C_Timer.After(6, function()
      if pending == mine then
        pending = nil
        SetStatus("No answer from the AH. Searching again.")
        DoSearch(mine.id)
      end
    end)
  end
  UpdateBar()
end

-- A purchase went through: count it as in the mail, then carry on.
local function Bought(p, total)
  AddMail(p.id, p.qty)
  ns.Print(("bought %d %s for %s (it comes by mail)."):format(p.qty, ItemName(p.id), ns.Data.Money(total or p.total or 0)))
  pending = nil
  Refresh()
  local it = Find(p.id)
  if p.kind == "item" and res and res.rows then
    for i, r in ipairs(res.rows) do if r.id == p.auction then table.remove(res.rows, i) break end end
  end
  if it and it.buy > 0 then
    if p.kind == "commodity" then res = nil; DoSearch(p.id) else UpdateBar() end
  else
    NextItem(true)
  end
end

-------------------------------------------------------------------------------
-- Export to Auctionator
-------------------------------------------------------------------------------
local function ShowCopy(text)
  if not copyBox then
    copyBox = CreateFrame("Frame", "AskAHShopCopy", UIParent, ST.Template and ST.Template() or nil)
    copyBox:SetSize(480, 120)
    copyBox:SetPoint("CENTER")
    copyBox:SetFrameStrata("DIALOG")
    copyBox:EnableMouse(true)
    if ST.Skin then ST.Skin(copyBox, "Auctionator import", 30) end
    local hint = Font(copyBox, "GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT", 14, -40)
    hint:SetPoint("RIGHT", copyBox, "RIGHT", -14, 0)
    hint:SetText("Ctrl+C to copy. In Auctionator: Shopping tab > Import, paste, OK.")
    local eb = CreateFrame("EditBox", nil, copyBox, "InputBoxTemplate")
    eb:SetSize(440, 22)
    eb:SetPoint("TOPLEFT", 20, -66)
    eb:SetAutoFocus(true)
    eb:SetScript("OnEscapePressed", function() copyBox:Hide() end)
    eb:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    copyBox.eb = eb
    tinsert(UISpecialFrames, "AskAHShopCopy")
  end
  copyBox.eb:SetText(text)
  copyBox:Show()
  copyBox.eb:SetFocus()
  copyBox.eb:HighlightText()
end

local function EnsureMini()
  if mini then return mini end
  mini = CreateFrame("Button", "AskAHShopRestoreButton", UIParent, "UIPanelButtonTemplate")
  mini:SetSize(82, 26)
  local p = AskAHDB.shopMiniPos
  if p and p[1] and p[2] and p[3] then mini:SetPoint(p[1], UIParent, p[1], p[2], p[3])
  else mini:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 24, -180) end
  mini:SetText("AskAH")
  mini:SetFrameStrata("DIALOG")
  mini:SetClampedToScreen(true)
  mini:SetMovable(true)
  mini:RegisterForDrag("LeftButton")
  mini:SetScript("OnDragStart", mini.StartMoving)
  mini:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, _, x, y = self:GetPoint(1)
    AskAHDB.shopMiniPos = { point, x, y }
  end)
  mini:SetScript("OnClick", function() S.Show() end)
  mini:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText("Reopen AskAH Full guide")
    GameTooltip:AddLine("Drag this button to move it.", 0.93, 0.86, 0.64)
    GameTooltip:Show()
  end)
  mini:SetScript("OnLeave", GameTooltip_Hide)
  mini:Hide()
  return mini
end

function S.Export()
  if not current then return end
  local names = {}
  for _, it in ipairs(current.items) do
    if it.buy > 0 and not it.vendor then names[#names + 1] = it end
  end
  if #names == 0 then ns.Print("nothing left to buy at the AH for this route.") return end
  local listName = "AskAH " .. current.pr.name
  local api = Auctionator and Auctionator.API and Auctionator.API.v1
  if api and api.CreateShoppingList then
    local terms = {}
    for _, it in ipairs(names) do
      local s = api.ConvertToSearchString and try(api.ConvertToSearchString, "AskAH",
        { searchString = it.n, isExact = true, quantity = it.buy })
      terms[#terms + 1] = s or ('"' .. it.n .. '"')
    end
    local ok = pcall(api.CreateShoppingList, "AskAH", listName, terms)
    if ok then
      ns.Print(("made the Auctionator shopping list |cffffd200%s|r (%d items). Open Auctionator's Shopping tab to use it."):format(listName, #terms))
      return
    end
  end
  local parts = { listName }
  for _, it in ipairs(names) do parts[#parts + 1] = '"' .. it.n .. '"' end
  ShowCopy(table.concat(parts, "^"))
end

-------------------------------------------------------------------------------
-- Frame
-------------------------------------------------------------------------------
local function Create()
  win = CreateFrame("Frame", "AskAHShopWindow", UIParent, ST.Template and ST.Template() or nil)
  local size = AskAHDB.shopSize2
  win:SetSize(size and size[1] or W, size and size[2] or H)
  win:SetMovable(true)
  win:SetResizable(true)
  if win.SetResizeBounds then win:SetResizeBounds(620, 360, 1200, 1200)
  elseif win.SetMinResize then win:SetMinResize(620, 360) end
  win:EnableMouse(true)
  win:RegisterForDrag("LeftButton")
  win:SetScript("OnDragStart", win.StartMoving)
  win:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); self.moved = true end)
  win:SetClampedToScreen(true)
  win:SetFrameStrata("HIGH")
  win:SetToplevel(true)
  ST.Skin(win, "AskAH |cffffffffFull guide|r", 34)
  if win.closeButton then
    -- X closes and dismisses the guide. The Min button below is the path that
    -- leaves the one-click restore button visible.
    win.closeButton:SetScript("OnClick", function()
      win:Hide()
      if mini then mini:Hide() end
    end)
  end

  local minimize = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
  minimize:SetSize(48, 22)
  minimize:SetPoint("TOPRIGHT", -118, -7)
  minimize:SetText("Min")
  minimize:SetScript("OnClick", function()
    EnsureMini()
    win:Hide()
    mini:Show()
  end)

  local scan = CreateFrame("Button", nil, win, "UIPanelButtonTemplate")
  scan:SetSize(80, 22)
  scan:SetPoint("TOPRIGHT", -34, -7)
  scan:SetText("Scan AH")
  scan:SetScript("OnClick", function() ns.Data.Scan() end)

  -- guide picker down the left side
  local sideScroll = CreateFrame("ScrollFrame", "AskAHShopSide", win, "UIPanelScrollFrameTemplate")
  sideScroll:SetPoint("TOPLEFT", 6, -40)
  sideScroll:SetPoint("BOTTOMLEFT", 6, 74)
  sideScroll:SetWidth(SIDE - 22)
  side = CreateFrame("Frame", nil, sideScroll)
  side:SetSize(SIDE - 22, 10)
  sideScroll:SetScrollChild(side)
  local sdiv = Tex(win, "BORDER", 1, 1, 1, 0.15)
  sdiv:SetPoint("TOPLEFT", SIDE + 4, -36); sdiv:SetPoint("BOTTOMLEFT", SIDE + 4, 70); sdiv:SetWidth(1)

  scroll = CreateFrame("ScrollFrame", "AskAHShopScroll", win, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", SIDE + 10, -40)
  scroll:SetPoint("BOTTOMRIGHT", -28, 74)
  child = CreateFrame("Frame", nil, scroll)
  child:SetSize(W - SIDE - 40, 1)
  scroll:SetScrollChild(child)

  -- footer when the AH is closed
  win.foot = Font(win, "GameFontDisableSmall")
  win.foot:SetPoint("BOTTOMLEFT", 14, 12)
  win.foot:SetPoint("RIGHT", win, "RIGHT", -30, 0)
  win.foot:SetWordWrap(true)
  win.foot:SetText("Open the auction house to buy from this list: click an item, then each click of Buy is one purchase.")

  -- buy bar (AH open)
  bar = CreateFrame("Frame", nil, win)
  bar:SetPoint("BOTTOMLEFT", 6, 6)
  bar:SetPoint("BOTTOMRIGHT", -6, 6)
  bar:SetHeight(64)
  local div = Tex(bar, "BORDER", 1, 1, 1, 0.15)
  div:SetPoint("TOPLEFT"); div:SetPoint("TOPRIGHT"); div:SetHeight(1)
  bar.buy = CreateFrame("Button", "AskAHShopBuyButton", bar, "UIPanelButtonTemplate")
  bar.buy:SetSize(150, 28)
  bar.buy:SetPoint("TOPRIGHT", -16, -8)
  bar.buy:SetScript("OnClick", Buy)
  bar.skip = CreateFrame("Button", nil, bar, "UIPanelButtonTemplate")
  bar.skip:SetSize(70, 22)
  bar.skip:SetPoint("TOPRIGHT", bar.buy, "BOTTOMRIGHT", 0, -2)
  bar.skip:SetText("Skip")
  bar.skip:SetScript("OnClick", function() if not pending then NextItem() end end)
  bar.export = CreateFrame("Button", nil, bar, "UIPanelButtonTemplate")
  bar.export:SetSize(78, 22)
  bar.export:SetPoint("RIGHT", bar.skip, "LEFT", -2, 0)
  bar.export:SetText("Auctionator")
  bar.export:SetScript("OnClick", S.Export)
  bar.status = Font(bar, "GameFontHighlightSmall")
  bar.status:SetPoint("TOPLEFT", 10, -8)
  bar.status:SetPoint("BOTTOMRIGHT", bar.buy, "BOTTOMLEFT", -10, -26)
  bar.status:SetJustifyV("TOP")
  bar.status:SetWordWrap(true)

  local grip = CreateFrame("Button", nil, win)
  grip:SetSize(16, 16)
  grip:SetPoint("BOTTOMRIGHT", -2, 2)
  grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
  grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
  grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
  grip:SetScript("OnMouseDown", function() win:StartSizing("BOTTOMRIGHT") end)
  grip:SetScript("OnMouseUp", function()
    win:StopMovingOrSizing()
    AskAHDB.shopSize2 = { math.floor(win:GetWidth()), math.floor(win:GetHeight()) }
    Refresh()
  end)
  tinsert(UISpecialFrames, "AskAHShopWindow")
  win:SetScript("OnHide", function() EnsureMini(); if mini then mini:Show() end end)
end

function S.Show(prof)
  if not win then Create() end
  if mini then mini:Hide() end
  if prof and prof ~= "" then
    for _, g in ipairs(S.Guides()) do
      local name = g.kind == "prof" and g.data.name or g.label
      if name:lower():find(prof:lower(), 1, true) == 1 then
        AskAHDB.shopGuide = g.key
        if g.kind == "prof" then AskAHDB.shopProf = g.data.name end
        break
      end
    end
  end
  local ah = (AuctionHouseFrame and AuctionHouseFrame:IsShown() and AuctionHouseFrame)
          or (AuctionFrame and AuctionFrame:IsShown() and AuctionFrame)
  if ah and not win.moved then
    win:ClearAllPoints()
    local deals = AskAHDealsWindow
    if deals and deals:IsShown() then win:SetPoint("TOPLEFT", deals, "TOPRIGHT", 4, 0)
    else win:SetPoint("TOPLEFT", ah, "TOPRIGHT", 8, 0) end
  elseif not win.moved then
    win:ClearAllPoints()
    win:SetPoint("CENTER")
  end
  win:Show()
  Refresh()
end
function S.Hide() if win then win:Hide() end end
function S.Toggle() if win and win:IsShown() then S.Hide() else S.Show() end end

-------------------------------------------------------------------------------
-- Events
-------------------------------------------------------------------------------
local ev = CreateFrame("Frame")
for _, e in ipairs({ "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED", "BAG_UPDATE_DELAYED", "GET_ITEM_INFO_RECEIVED",
    "COMMODITY_SEARCH_RESULTS_UPDATED", "ITEM_SEARCH_RESULTS_UPDATED", "AUCTION_HOUSE_THROTTLED_SYSTEM_READY",
    "COMMODITY_PRICE_UPDATED", "COMMODITY_PRICE_UNAVAILABLE", "COMMODITY_PURCHASE_SUCCEEDED",
    "COMMODITY_PURCHASE_FAILED", "AUCTION_HOUSE_PURCHASE_COMPLETED" }) do
  pcall(ev.RegisterEvent, ev, e)
end

ev:SetScript("OnEvent", function(_, event, a1, a2)
  if event == "AUCTION_HOUSE_SHOW" then
    if win and win:IsShown() then UpdateBar() end
  elseif event == "AUCTION_HOUSE_CLOSED" then
    sel, res, pending, wantSearch, searching = nil, nil, nil, nil, nil
    if bar then SetStatus(""); UpdateBar() end
    QueueRefresh()
  elseif event == "BAG_UPDATE_DELAYED" then
    QueueRefresh()
  elseif event == "GET_ITEM_INFO_RECEIVED" then
    if a1 and waiting[a1] then QueueRefresh() end
  elseif event == "AUCTION_HOUSE_THROTTLED_SYSTEM_READY" then
    if wantSearch then DoSearch(wantSearch) end
    if win and win:IsShown() then UpdateBar() end
  elseif event == "COMMODITY_SEARCH_RESULTS_UPDATED" then
    if sel and a1 == sel and not pending then
      res = ReadCommodity(a1)
      local it = Find(sel)
      if not res.full and it then
        local have = 0
        for _, r in ipairs(res.rows) do have = have + r.q end
        if have < it.buy then pcall(C_AuctionHouse.RequestMoreCommoditySearchResults, a1) end
      end
      UpdateBar()
    end
  elseif event == "ITEM_SEARCH_RESULTS_UPDATED" then
    if sel and type(a1) == "table" and a1.itemID == sel and not pending then
      res = ReadItems(a1)
      if not res.full and #res.rows < 50 then pcall(C_AuctionHouse.RequestMoreItemSearchResults, a1) end
      UpdateBar()
    end
  elseif event == "COMMODITY_PRICE_UPDATED" then
    -- a1 = unit price, a2 = total price the server will charge
    if pending and pending.kind == "commodity" and not pending.sent then
      pending.total = a2 or pending.total
      if a2 and a2 <= pending.expect * 1.05 + 100 then
        Confirm()
      else
        pending.confirm = true
        SetStatus(("The price moved: %s now, not %s. Click Confirm to buy at the new price, or Skip."):format(
          Short(a2 or 0), Short(pending.expect)))
        UpdateBar()
      end
    end
  elseif event == "COMMODITY_PRICE_UNAVAILABLE" then
    if pending and pending.kind == "commodity" then
      local id = pending.id
      pending = nil
      SetStatus("Those listings are gone. Searching again...")
      DoSearch(id)
    end
  elseif event == "COMMODITY_PURCHASE_SUCCEEDED" then
    if pending and pending.kind == "commodity" then Bought(pending, pending.total) end
  elseif event == "COMMODITY_PURCHASE_FAILED" then
    if pending and pending.kind == "commodity" then
      local id = pending.id
      pending = nil
      SetStatus(RED .. "The purchase failed (not enough gold, or the listings sold)." .. R0 .. " Searching again...")
      DoSearch(id)
    end
  elseif event == "AUCTION_HOUSE_PURCHASE_COMPLETED" then
    if pending and pending.kind == "item" and (a1 == nil or a1 == pending.auction) then Bought(pending, pending.total) end
  end
end)
