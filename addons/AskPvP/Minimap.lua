-- Minimap.lua (AskPvP)
-- A minimap button. Hover: this battleground's plan. Left-click: the guide for the battleground
-- you're in (or the last one you opened). Right-click: the honor window. Drag it around the minimap.
local _, ns = ...
local btn

local function Opt()
  AskPvPDB = AskPvPDB or {}
  AskPvPDB.minimap = AskPvPDB.minimap or { angle = 200 }
  return AskPvPDB.minimap
end

local function Place()
  local a = math.rad(Opt().angle or 200)
  local r = math.min(math.max((Minimap:GetWidth() or 140) / 2 + 10, 80), 105)
  btn:ClearAllPoints()
  btn:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
end

local function CurrentKey()
  local k = ns.Timers and ns.Timers.state and ns.Timers.state.key
  if k and ns.Guide and ns.Guide.BG[k] then return k end
end

local function Create()
  btn = CreateFrame("Button", "AskPvPMinimapButton", Minimap)
  btn:SetSize(31, 31)
  btn:SetFrameStrata("MEDIUM")
  btn:SetFrameLevel(8)
  btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  btn:RegisterForDrag("LeftButton")
  btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
  local bg = btn:CreateTexture(nil, "BACKGROUND")
  bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
  bg:SetSize(20, 20); bg:SetPoint("TOPLEFT", 7, -5)
  local icon = btn:CreateTexture(nil, "ARTWORK")
  icon:SetTexture("Interface\\Icons\\INV_BannerPVP_02")
  icon:SetSize(18, 18); icon:SetPoint("TOPLEFT", 7, -6)
  icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  local border = btn:CreateTexture(nil, "OVERLAY")
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  border:SetSize(53, 53); border:SetPoint("TOPLEFT")

  btn:SetScript("OnClick", function(_, which)
    GameTooltip:Hide()
    if not ns.Honor then return end
    if which == "RightButton" then
      ns.Honor.Slash("")
    else
      ns.Honor.Slash("guide " .. (CurrentKey() or ""))
    end
  end)
  btn:SetScript("OnDragStart", function(self)
    self:LockHighlight()
    self:SetScript("OnUpdate", function()
      local mx, my = Minimap:GetCenter()
      local scale = Minimap:GetEffectiveScale()
      local cx, cy = GetCursorPosition()
      Opt().angle = math.deg(math.atan2(cy / scale - my, cx / scale - mx)) % 360
      Place()
    end)
  end)
  btn:SetScript("OnDragStop", function(self)
    self:UnlockHighlight()
    self:SetScript("OnUpdate", nil)
  end)
  btn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("AskPvP", 0.9, 0.55, 0.55)
    local k = CurrentKey()
    local plan = k and ns.Guide.Plan(k)
    if plan then
      GameTooltip:AddLine(ns.Guide.BG[k].name .. " plan", 1, 0.82, 0)
      for i, l in ipairs(plan) do GameTooltip:AddLine(i .. ". " .. l, 1, 1, 1, true) end
      local hint = ns.Timers.Hint and ns.Timers.Hint()
      if hint then GameTooltip:AddLine(" "); GameTooltip:AddLine(hint, 1, 1, 1, true) end
      GameTooltip:AddLine(" ")
    end
    GameTooltip:AddLine("Left-click: battleground guide", 0.8, 0.8, 0.8)
    GameTooltip:AddLine("Right-click: honor and set plan", 0.8, 0.8, 0.8)
    GameTooltip:AddLine("Drag: move around the minimap", 0.8, 0.8, 0.8)
    GameTooltip:Show()
  end)
  btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
  Place()
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function()
  if Opt().hide then return end
  Create()
end)

-- /pvp minimap on|off
function ns.MinimapSlash(v)
  if v == "off" then Opt().hide = true; if btn then btn:Hide() end
  else Opt().hide = nil; if not btn then Create() end; btn:Show() end
  ns.Print("minimap button " .. (Opt().hide and "hidden" or "shown") .. ".")
end
