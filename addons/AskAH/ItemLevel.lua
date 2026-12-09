-- ItemLevel.lua
-- Shows item level (ilvl) on gear:
--   * an "Item Level N" line on item tooltips (bags, equipped, AH, quest
--     rewards, links in chat and the comparison tooltips)
--   * a number on each slot of your character sheet and the inspect window,
--     plus your average equipped item level
--   * a number on gear in Bagnon bags and bank, if Bagnon is installed
-- Each part can be turned off in Esc > Options > AddOns > AskAH.
-- Loaded before Tooltip.lua so the item level line sits above the AskAH block.
local _, ns = ...
local IL = {}
ns.ItemLevel = IL

local function try(f, ...)
  if type(f) ~= "function" then return nil end
  local ok, a, b, c, d, e, f2, g, h, i, j, k = pcall(f, ...)
  if ok then return a, b, c, d, e, f2, g, h, i, j, k end
end

local GII = function(x)
  local B = AskAHBlizzAPI
  if B and B.GetItemInfo then local r = { try(B.GetItemInfo, x) }; if r[1] then return unpack(r) end end
  return try((C_Item and C_Item.GetItemInfo) or GetItemInfo, x)
end
local GIIInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
local GDILI = (C_Item and C_Item.GetDetailedItemLevelInfo) or GetDetailedItemLevelInfo
local QualityColor = (C_Item and C_Item.GetItemQualityColor) or GetItemQualityColor

-- Not worth a number: bags, ammo, shirts and tabards.
local SKIP = {
  [""] = true, INVTYPE_NON_EQUIP = true, INVTYPE_NON_EQUIP_IGNORE = true,
  INVTYPE_BAG = true, INVTYPE_QUIVER = true, INVTYPE_AMMO = true,
  INVTYPE_BODY = true, INVTYPE_TABARD = true,
}

local function DB() return AskAHDB or {} end
function IL.SlotsOn() return DB().ilvlSlots ~= false end

-- Item level of a piece of gear, or nil for anything that isn't gear.
function IL.Get(link)
  if not link then return nil end
  local equipLoc = select(4, try(GIIInstant, link))
  if not equipLoc or SKIP[equipLoc] then return nil end
  local lvl = try(GDILI, link)
  if not lvl or lvl <= 0 then lvl = select(4, GII(link)) end
  if lvl and lvl > 0 then return lvl, equipLoc end
end

local function ColorFor(link)
  local q = select(3, GII(link))
  if q then
    local r, g, b = try(QualityColor, q)
    if r then return r, g, b end
  end
  return 1, 0.82, 0
end

-------------------------------------------------------------------------------
-- Tooltip line
-------------------------------------------------------------------------------
local LEVEL_FMT = ITEM_LEVEL or "Item Level %d"
local LEVEL_PAT = "^" .. LEVEL_FMT:gsub("%%d", "%%d+")

local function HasLevelLine(tooltip)
  local name = tooltip:GetName()
  if not name then return false end
  for i = 2, math.min(tooltip:NumLines() or 0, 6) do
    local fs = _G[name .. "TextLeft" .. i]
    local text = fs and fs:GetText()
    if text and (not issecretvalue or not issecretvalue(text)) and text:find(LEVEL_PAT) then return true end
  end
  return false
end

local TIPS = {}
for _, n in ipairs({ "GameTooltip", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2",
                     "ItemRefShoppingTooltip1", "ItemRefShoppingTooltip2" }) do
  if _G[n] then TIPS[_G[n]] = true end
end

local done = {}
for tt in pairs(TIPS) do
  tt:HookScript("OnTooltipCleared", function(self) done[self] = nil end)
end

local function LinkFrom(tooltip, data)
  local link
  if tooltip.GetItem then
    local ok, _, l = pcall(tooltip.GetItem, tooltip)
    if ok then link = l end
  end
  if not link and data and type(data.hyperlink) == "string" then link = data.hyperlink end
  if not link and data and data.id then link = select(2, GII(data.id)) end
  if issecretvalue and link and issecretvalue(link) then return nil end
  return link
end

local function Handle(tooltip, data, legacy)
  if not TIPS[tooltip] or not AskAHDB then return end
  local t = AskAHDB.tt
  if t and t.ilvl == false then return end
  local link = LinkFrom(tooltip, data)
  if not link or done[tooltip] == link then return end
  local lvl = IL.Get(link)
  if not lvl then return end
  done[tooltip] = link
  if HasLevelLine(tooltip) then return end -- the game already shows it
  tooltip:AddLine(LEVEL_FMT:format(lvl), 1, 0.82, 0)
  if legacy then tooltip:Show() end
end

local usesTooltipData = type(GameTooltip.GetPrimaryTooltipData) == "function"
  and TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall
  and Enum and Enum.TooltipDataType

if usesTooltipData then
  TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
    pcall(Handle, tooltip, data, false)
  end)
else
  for tt in pairs(TIPS) do
    pcall(tt.HookScript, tt, "OnTooltipSetItem", function(self) pcall(Handle, self, nil, true) end)
  end
end

-------------------------------------------------------------------------------
-- Number on item buttons
-------------------------------------------------------------------------------
local function Label(button)
  local fs = button.AskAHIlvl
  if not fs then
    fs = button:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    fs:SetPoint("TOPLEFT", button, "TOPLEFT", 2, -2)
    fs:SetJustifyH("LEFT")
    button.AskAHIlvl = fs
  end
  return fs
end

local function SetButton(button, link)
  if not button then return end
  local lvl = IL.SlotsOn() and link and IL.Get(link)
  if lvl then
    local fs = Label(button)
    fs:SetText(lvl)
    fs:SetTextColor(ColorFor(link))
    fs:Show()
  elseif button.AskAHIlvl then
    button.AskAHIlvl:Hide()
  end
end
IL.SetButton = SetButton

-------------------------------------------------------------------------------
-- Character sheet and inspect window
-------------------------------------------------------------------------------
local AVG_SLOTS = { 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18 }

-- Average over the 17 gear slots (empty counts as 0); a two-hander with
-- nothing in the off hand counts twice, like the game does.
local function Average(unit)
  local total, missing = 0, false
  for _, slot in ipairs(AVG_SLOTS) do
    local link = GetInventoryItemLink(unit, slot)
    local lvl, equipLoc = IL.Get(link)
    if link and not lvl and GetInventoryItemID(unit, slot) then missing = true end
    if lvl then
      total = total + lvl
      if slot == 16 and (equipLoc == "INVTYPE_2HWEAPON") and not GetInventoryItemID(unit, 17) then
        total = total + lvl
      end
    end
  end
  return total / #AVG_SLOTS, missing
end

local function AvgText(parent, anchor, key)
  local fs = parent[key]
  if not fs then
    fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    if anchor then fs:SetPoint("TOP", anchor, "BOTTOM", 0, -2)
    else fs:SetPoint("TOP", parent, "TOP", 0, -60) end
    parent[key] = fs
  end
  return fs
end

local function UpdateAvg(unit, parent, anchor, key)
  if not parent then return end
  local fs = AvgText(parent, anchor, key)
  if not IL.SlotsOn() or not unit or not UnitExists(unit) then fs:Hide(); return end
  local avg = Average(unit)
  fs:SetText(("Avg item level %.1f"):format(avg))
  fs:Show()
end

local function UpdatePlayerAvg()
  if PaperDollFrame and PaperDollFrame:IsShown() then
    UpdateAvg("player", PaperDollFrame, CharacterLevelText, "AskAHAvg")
  end
end

local function UpdateSlotButton(button, unit)
  local slot = button and button.GetID and button:GetID()
  if not slot or slot < 1 or slot > 19 then return end
  SetButton(button, unit and GetInventoryItemLink(unit, slot))
end

if type(PaperDollItemSlotButton_Update) == "function" then
  hooksecurefunc("PaperDollItemSlotButton_Update", function(button)
    pcall(UpdateSlotButton, button, "player")
    pcall(UpdatePlayerAvg)
  end)
end

local SLOT_NAMES = { "Head", "Neck", "Shoulder", "Shirt", "Chest", "Waist", "Legs", "Feet", "Wrist",
  "Hands", "Finger0", "Finger1", "Trinket0", "Trinket1", "Back", "MainHand", "SecondaryHand", "Ranged", "Tabard" }

local function RefreshPlayer()
  for _, s in ipairs(SLOT_NAMES) do
    local b = _G["Character" .. s .. "Slot"]
    if b then pcall(UpdateSlotButton, b, "player") end
  end
  pcall(UpdatePlayerAvg)
end

local function InspectUnit() return InspectFrame and InspectFrame.unit end

local function RefreshInspect()
  if not InspectFrame or not InspectFrame:IsShown() then return end
  local unit = InspectUnit()
  for _, s in ipairs(SLOT_NAMES) do
    local b = _G["Inspect" .. s .. "Slot"]
    if b then pcall(UpdateSlotButton, b, unit) end
  end
  if InspectPaperDollFrame then
    pcall(UpdateAvg, unit, InspectPaperDollFrame, InspectLevelText, "AskAHAvg")
  end
end

local inspectHooked = false
local function HookInspect()
  if inspectHooked or type(InspectPaperDollItemSlotButton_Update) ~= "function" then return end
  inspectHooked = true
  hooksecurefunc("InspectPaperDollItemSlotButton_Update", function(button)
    pcall(UpdateSlotButton, button, InspectUnit())
    if InspectPaperDollFrame then
      pcall(UpdateAvg, InspectUnit(), InspectPaperDollFrame, InspectLevelText, "AskAHAvg")
    end
  end)
end

-------------------------------------------------------------------------------
-- Bagnon (bags, bank, other characters): hook its item buttons' border
-- update, which runs whenever a slot's item changes.
-------------------------------------------------------------------------------
local bagnonHooked = false
local function HookBagnon()
  if bagnonHooked then return end
  for _, name in ipairs({ "Bagnon", "BagBrother" }) do
    local A = _G[name]
    local Item = type(A) == "table" and A.Item
    if type(Item) == "table" and type(Item.UpdateBorder) == "function" then
      bagnonHooked = true
      hooksecurefunc(Item, "UpdateBorder", function(button)
        local info = button.info
        pcall(SetButton, button, info and info.hyperlink)
      end)
      return
    end
  end
end

local function RefreshBagnon()
  for _, name in ipairs({ "Bagnon", "BagBrother" }) do
    local A = _G[name]
    if type(A) == "table" and A.Frames and A.Frames.Update then pcall(A.Frames.Update, A.Frames) return end
    if type(A) == "table" and type(A.SendSignal) == "function" then pcall(A.SendSignal, A, "UPDATE_ALL") return end
  end
end

-- Called by the options page after a switch changes.
function IL.Refresh()
  RefreshPlayer()
  RefreshInspect()
  RefreshBagnon()
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
ev:RegisterEvent("GET_ITEM_INFO_RECEIVED")
ev:RegisterEvent("INSPECT_READY")
local pending = false
ev:SetScript("OnEvent", function(_, event, arg1)
  if event == "PLAYER_LOGIN" then
    HookBagnon(); HookInspect()
    if PaperDollFrame then PaperDollFrame:HookScript("OnShow", RefreshPlayer) end
  elseif event == "ADDON_LOADED" then
    if arg1 == "Blizzard_InspectUI" then
      HookInspect()
      if InspectFrame then InspectFrame:HookScript("OnShow", function() C_Timer.After(0.2, RefreshInspect) end) end
    elseif arg1 == "Bagnon" or arg1 == "BagBrother" then
      HookBagnon()
    end
  elseif event == "PLAYER_EQUIPMENT_CHANGED" then
    RefreshPlayer()
  elseif event == "INSPECT_READY" then
    C_Timer.After(0.1, RefreshInspect)
  elseif event == "GET_ITEM_INFO_RECEIVED" then
    -- item data arrived after we drew; redraw once shortly after
    if pending then return end
    pending = true
    C_Timer.After(0.5, function() pending = false; RefreshPlayer(); RefreshInspect() end)
  end
end)
