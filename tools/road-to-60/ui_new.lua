-- -------------------------------------------------------------------------
-- Window: phases and steps on the left, the selected step as a numbered checklist on the right.
local Commas = function(n) return ns.Commas and ns.Commas(n) or tostring(n) end

local COL = {
  gold = "|cffffd100", head = "|cfff2c94c", label = "|cff8ab4f8", text = "|cffe6e6e6", dim = "|cff8c8c8c",
  done = "|cff5fd068", log = "|cffffb84d", lock = "|cffff6b6b", xp = "|cff9be38f", warn = "|cffff9f43",
}
local TAGCOL = {
  ATTUNE = { 0.72, 0.52, 1.00, "Attunement" }, KEY = { 1.00, 0.60, 0.20, "Dungeon key" },
  BIS = { 0.40, 0.70, 1.00, "BiS gear" }, RAID = { 1.00, 0.36, 0.36, "Raid" }, XP = { 0.80, 0.80, 0.80, "Leveling" },
}
local ICON = {
  done = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14:14|t",
  partial = "|TInterface\\RaidFrame\\ReadyCheck-Waiting:14:14|t",
  locked = "|TInterface\\RaidFrame\\ReadyCheck-NotReady:14:14|t",
  pin = "|TInterface\\Minimap\\Tracking\\None:14:14|t",
  quest = "|TInterface\\GossipFrame\\AvailableQuestIcon:14:14|t",
  turnin = "|TInterface\\GossipFrame\\ActiveQuestIcon:14:14|t",
}
local function Hex(c) return ("|cff%02x%02x%02x"):format(c[1] * 255, c[2] * 255, c[3] * 255) end

local WIN_W, WIN_H, NAV_W = 960, 640, 280
local DET_W = WIN_W - NAV_W - 70
local win, navScroll, navChild, detScroll, detChild, xpBar, xpText, hideBtn
local selected, selPhase, selIndex
local navPool, navUsed, detPool, detUsed = {}, 0, {}, 0
local Redraw

local function NewRow(parent)
  local r = CreateFrame("Button", nil, parent)
  r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  r.bg = r:CreateTexture(nil, "BACKGROUND"); r.bg:SetAllPoints()
  r.bar = r:CreateTexture(nil, "BORDER"); r.bar:SetPoint("TOPLEFT"); r.bar:SetPoint("BOTTOMLEFT"); r.bar:SetWidth(3)
  r.fs = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  r.fs:SetJustifyH("LEFT"); r.fs:SetJustifyV("TOP"); r.fs:SetSpacing(3)
  r.hl = r:CreateTexture(nil, "HIGHLIGHT"); r.hl:SetAllPoints(); r.hl:SetColorTexture(1, 1, 1, 0.05)
  r:SetScript("OnClick", function(self, button) if self.onClick then self.onClick(button) end end)
  r:SetScript("OnEnter", function(self)
    if not self.tip then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if self.questId and self.questieTip and self.questieTip(self.questId) then
      GameTooltip:AddLine(" ")
      for i = 2, #self.tip do GameTooltip:AddLine(self.tip[i], 1, 1, 1, true) end
    else
      for i, line in ipairs(self.tip) do
        if i == 1 then GameTooltip:SetText(line, 1, 0.82, 0) else GameTooltip:AddLine(line, 1, 1, 1, true) end
      end
    end
    GameTooltip:Show()
  end)
  r:SetScript("OnLeave", function() GameTooltip:Hide() end)
  return r
end

-- One block of text. o: indent, font, bg {r,g,b,a}, bar {r,g,b}, pad, onClick, tip, questId, width
local function Put(pool, which, parent, width, y, text, o)
  o = o or {}
  local idx
  if which == "nav" then navUsed = navUsed + 1; idx = navUsed else detUsed = detUsed + 1; idx = detUsed end
  local r = pool[idx]
  if not r then r = NewRow(parent); pool[idx] = r end
  r:Show()
  local indent, pad = o.indent or 0, o.pad or 3
  r.fs:SetFontObject(o.font or "GameFontHighlight")
  r.fs:ClearAllPoints()
  r.fs:SetPoint("TOPLEFT", (o.bar and 10 or 6), -pad)
  r.fs:SetWidth(width - indent - (o.bar and 16 or 12))
  r.fs:SetText(text)
  if o.bg then r.bg:SetColorTexture(o.bg[1], o.bg[2], o.bg[3], o.bg[4] or 0.08); r.bg:Show() else r.bg:Hide() end
  if o.bar then r.bar:SetColorTexture(o.bar[1], o.bar[2], o.bar[3], 1); r.bar:Show() else r.bar:Hide() end
  local h = r.fs:GetStringHeight() + pad * 2
  r:ClearAllPoints()
  r:SetPoint("TOPLEFT", parent, "TOPLEFT", indent, -y)
  r:SetSize(width - indent, h)
  r.onClick, r.tip, r.questId, r.questieTip = o.onClick, o.tip, o.questId, o.questieTip
  r:EnableMouse(o.onClick ~= nil or o.tip ~= nil)
  return y + h + (o.gap or 2), r
end

local function StepState(s)
  if R.StepDone(s) then return "done" end
  for _, id in ipairs(s.q or {}) do
    if QDone(id) or QInLog(id) then return "partial" end
  end
  return "todo"
end

local function Select(s, p, i)
  selected, selPhase, selIndex = s, p, i
  if detScroll then detScroll:SetVerticalScroll(0) end
  Redraw()
end

-- ---- left pane
local navY = {}
local function DrawNav(nxt)
  for i = 1, navUsed do navPool[i]:Hide() end
  navUsed = 0
  local y, db = 4, DB()
  for pi, p in ipairs(R.PHASES) do
    local total, doneN = #p.steps, 0
    for _, s in ipairs(p.steps) do if R.StepDone(s) then doneN = doneN + 1 end end
    local col = doneN == total and COL.done or COL.head
    y = Put(navPool, "nav", navChild, NAV_W, y,
      ("%s%d. %s|r\n%slevel %s  ·  %d of %d steps done|r"):format(col, pi, p.title, COL.dim, p.lvl, doneN, total),
      { font = "GameFontNormal", bg = { 1, 0.82, 0, 0.06 }, pad = 5, gap = 3 })
    for si, s in ipairs(p.steps) do
      local st = StepState(s)
      if not (db.hideDone and st == "done" and s ~= selected) then
        local icon = st == "done" and ICON.done or st == "partial" and ICON.partial or ("|cff555555" .. "  o  " .. "|r")
        local tc = TAGCOL[s.tag] or TAGCOL.XP
        local name = st == "done" and (COL.dim .. s.title .. "|r") or (s == nxt and (COL.gold .. s.title .. "|r") or s.title)
        local isSel = s == selected
        local r
        navY[s] = y
        y, r = Put(navPool, "nav", navChild, NAV_W, y, icon .. " " .. name .. (s == nxt and ("  " .. COL.gold .. "<< next|r") or ""),
          { indent = 8, font = "GameFontHighlightSmall", bar = { tc[1], tc[2], tc[3] },
            bg = isSel and { 0.25, 0.45, 0.9, 0.35 } or nil, pad = 4, gap = 1,
            onClick = function(button)
              if button == "RightButton" then
                DB().manual[s.id] = not DB().manual[s.id] or nil
                Redraw()
              else
                Select(s, pi, si)
              end
            end,
            tip = { s.title, "Click: show this step.", "Right-click: mark it done / not done by hand." } })
      end
    end
    y = y + 8
  end
  navChild:SetHeight(y + 10)
end

-- ---- right pane
local function QuestStatus(id)
  if QDone(id) then return "done", COL.done .. "Done|r" end
  if QInLog(id) then
    local complete = C_QuestLog and C_QuestLog.IsComplete and C_QuestLog.IsComplete(id)
    if complete then return "ready", COL.done .. "Ready to turn in|r" end
    return "log", COL.log .. "In your log|r"
  end
  local qi = R.QI and R.QI[id]
  local miss = Missing(id)
  if miss then return "locked", COL.lock .. "Locked|r", miss end
  if qi and (UnitLevel("player") or 0) < (qi.req or 0) then return "level", COL.lock .. "Needs level " .. qi.req .. "|r" end
  return "open", COL.label .. "Ready to pick up|r"
end

local function Spot(n)
  if not n then return "" end
  if n[1] > 0 and (n[3] or 0) > 0 then
    return ("%s%s|r  %s(%s %.1f, %.1f)|r"):format(COL.text, n[2], COL.dim, MapName(n[3]), n[4], n[5])
  elseif n[1] > 0 then
    return COL.text .. n[2] .. "|r  " .. COL.dim .. "(inside the dungeon)|r"
  end
  return COL.dim .. (n[2] or "an item or object") .. "|r"
end

local function QuestCard(y, n, id, s)
  local qi = R.QI and R.QI[id] or {}
  local name = QName(id, s)
  local key, label, miss = QuestStatus(id)
  local q = ns.quests and ns.quests[id]
  local xp = q and q[ns.F.XP] or 0
  local lvl = UnitLevel("player") or 0
  local L = {}
  L[#L + 1] = ("%s%d.|r  %s%s|r     %s"):format(COL.gold, n, key == "done" and COL.dim or COL.gold, name, label)
  L[#L + 1] = ("%sQuest level %d  ·  you can take it at %s%d|r%s%s|r"):format(COL.dim, qi.lvl or 0,
    lvl < (qi.req or 0) and COL.lock or "", qi.req or 0, COL.dim, xp > 0 and ("  ·  " .. COL.xp .. Commas(xp) .. " XP|r") or "")
  if key ~= "done" then
    local g = Giver(id)
    if key == "log" or key == "ready" then
      L[#L + 1] = ICON.done .. " " .. COL.dim .. "Picked up already|r"
    else
      L[#L + 1] = ICON.quest .. " " .. COL.label .. "Pick up from:|r " .. Spot(g)
    end
    if miss then L[#L + 1] = "      " .. COL.lock .. "First finish: " .. table.concat(miss, ", ") .. "|r" end
    if qi.what and qi.what ~= "" and key ~= "ready" then
      L[#L + 1] = "      " .. COL.label .. "Do:|r " .. COL.text .. qi.what .. "|r"
    end
    local e = qi.enders and qi.enders[1]
    if e then
      local same = g and e[1] > 0 and g[1] == e[1]
      L[#L + 1] = ICON.turnin .. " " .. COL.label .. "Turn in to:|r " .. Spot(e) .. (same and (COL.dim .. "  (same NPC)|r") or "")
    end
    if qi.why and qi.why ~= "" then L[#L + 1] = "      " .. COL.label .. "Why:|r " .. COL.dim .. qi.why .. "|r" end
    local rep = DB().reports and DB().reports[id]
    if rep and key ~= "log" and key ~= "ready" then
      L[#L + 1] = "      " .. COL.lock .. rep.npc .. " did not offer this when you talked to them at level " .. rep.level .. ".|r"
    end
  end
  local barc = key == "done" and { 0.37, 0.82, 0.41 } or (key == "log" or key == "ready") and { 1, 0.72, 0.3 }
    or (key == "locked" or key == "level") and { 1, 0.42, 0.42 } or { 0.54, 0.71, 0.97 }
  local tip = { name }
  if qi.what and qi.what ~= "" then tip[#tip + 1] = "What you do: " .. qi.what end
  if qi.why and qi.why ~= "" then tip[#tip + 1] = "Why: " .. qi.why end
  tip[#tip + 1] = "Click: open in Questie.   Shift-click: pin the giver.   Right-click: pin the turn-in."
  local r
  y, r = Put(detPool, "det", detChild, DET_W, y, table.concat(L, "\n"), {
    font = "GameFontHighlightSmall", bar = barc, bg = { 1, 1, 1, key == "done" and 0.02 or 0.045 }, pad = 7, gap = 6,
    onClick = function(button)
      if button == "RightButton" then ns.PointTo(id, "ender")
      elseif IsShiftKeyDown() then PinGiver(id)
      else R.OpenInQuestie(id, name) end
    end,
    tip = tip, questId = id, questieTip = QuestieTooltip })
  return y
end

local function DrawDetail(nxt)
  for i = 1, detUsed do detPool[i]:Hide() end
  detUsed = 0
  local s, pi, si = selected, selPhase, selIndex
  if not s then return end
  local p = R.PHASES[pi]
  local tc = TAGCOL[s.tag] or TAGCOL.XP
  local y = 4
  y = Put(detPool, "det", detChild, DET_W, y, ("%sPhase %d · %s  ·  step %d of %d|r"):format(COL.dim, pi, p.title, si, #p.steps),
    { font = "GameFontDisableSmall", gap = 0 })
  local st = StepState(s)
  y = Put(detPool, "det", detChild, DET_W, y, (st == "done" and (ICON.done .. " ") or "") .. COL.gold .. s.title .. "|r",
    { font = "GameFontNormalLarge", gap = 2 })
  local badge = Hex(tc) .. tc[4] .. "|r"
  local n, xp = StepLeft(s)
  local meta = badge .. (n > 0 and ("   " .. COL.dim .. n .. " quest" .. (n > 1 and "s" or "") .. " left|r") or "")
    .. (xp > 0 and ("   " .. COL.xp .. Commas(xp) .. " XP|r") or "") .. (s == nxt and ("   " .. COL.gold .. "<< your next step|r") or "")
  y = Put(detPool, "det", detChild, DET_W, y, meta, { font = "GameFontHighlightSmall", gap = 8 })

  local where
  if s.at then where = ("%s, %s %.1f, %.1f"):format(s.at[4], MapName(s.at[1]), s.at[2], s.at[3]) elseif s.where then where = s.where end
  if where then
    y = Put(detPool, "det", detChild, DET_W, y, ICON.pin .. " " .. COL.label .. "Go to:|r " .. COL.text .. where .. "|r" ..
      (s.at and ("   " .. COL.dim .. "(click to pin on your map)|r") or ""),
      { font = "GameFontHighlight", bg = { 0.54, 0.71, 0.97, 0.08 }, pad = 6, gap = 6,
        onClick = s.at and function() PinStep(s) end or nil, tip = s.at and { where, "Click: pin it on your map." } or nil })
  end
  if s.why then
    y = Put(detPool, "det", detChild, DET_W, y, COL.label .. "Why this step|r\n" .. COL.text .. s.why .. "|r",
      { font = "GameFontHighlight", bar = { tc[1], tc[2], tc[3] }, bg = { tc[1], tc[2], tc[3], 0.07 }, pad = 7, gap = 6 })
  end
  y = Put(detPool, "det", detChild, DET_W, y, COL.label .. "How|r\n" .. COL.text .. s.text .. "|r",
    { font = "GameFontHighlight", pad = 4, gap = 6 })
  if s.also and st ~= "done" then
    y = Put(detPool, "det", detChild, DET_W, y, COL.dim .. s.also .. "|r", { font = "GameFontHighlightSmall", gap = 6 })
  end
  if s.warn then
    y = Put(detPool, "det", detChild, DET_W, y, COL.warn .. "Not confirmed:|r " .. COL.text .. s.warn .. "|r",
      { font = "GameFontHighlightSmall", bar = { 1, 0.62, 0.26 }, bg = { 1, 0.62, 0.26, 0.07 }, pad = 6, gap = 8 })
  end
  if s.q and #s.q > 0 then
    y = Put(detPool, "det", detChild, DET_W, y + 4, COL.head .. "Checklist|r   " .. COL.dim .. "in this order; click a quest to open it in Questie|r",
      { font = "GameFontNormal", gap = 6 })
    local n2, doneList = 0, {}
    for _, id in ipairs(s.q) do
      if QDone(id) then doneList[#doneList + 1] = id else n2 = n2 + 1; y = QuestCard(y, n2, id, s) end
    end
    if #doneList > 0 then
      local names = {}
      for _, id in ipairs(doneList) do names[#names + 1] = QName(id, s) end
      y = Put(detPool, "det", detChild, DET_W, y + 2, ICON.done .. " " .. COL.dim .. "Already done: " .. table.concat(names, ", ") .. "|r",
        { font = "GameFontHighlightSmall", gap = 6 })
    end
  end
  detChild:SetHeight(y + 20)
end

local function DrawHeader()
  local need, lvl = XPTo60()
  local total = 0
  for l = lvl, 59 do total = total + (XP_TO_NEXT[l] or 0) end
  if xpBar then
    xpBar:SetMinMaxValues(0, math.max(total, 1))
    xpBar:SetValue(math.max(total - need, 0))
  end
  if xpText then
    xpText:SetText(lvl >= 60 and (COL.done .. "Level 60|r") or
      ("Level %d   ·   %s XP to 60   ·   the route's quests still give %s XP"):format(lvl, Commas(need), Commas(RouteXPLeft())))
  end
end

Redraw = function()
  if not win or not win:IsShown() then return end
  local nxt, np, npi, nsi = R.NextStep()
  if not selected then
    if nxt then selected, selPhase, selIndex = nxt, npi, nsi else selected, selPhase, selIndex = R.PHASES[1].steps[1], 1, 1 end
  end
  DrawHeader()
  DrawNav(nxt)
  DrawDetail(nxt)
end
R.Redraw = Redraw

local function Button(parent, text, w, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(w, 22); b:SetText(text); b:SetScript("OnClick", onClick)
  return b
end

local function GoNext()
  local s, p, pi, si = R.NextStep()
  if not s then return end
  Select(s, pi, si)
  if navScroll and navY[s] then
    navScroll:SetVerticalScroll(math.min(math.max(0, navY[s] - 80), navScroll:GetVerticalScrollRange()))
  end
end

local function Step(delta)
  if not selected then return end
  local pi, si = selPhase, selIndex + delta
  while R.PHASES[pi] do
    if R.PHASES[pi].steps[si] then return Select(R.PHASES[pi].steps[si], pi, si) end
    if delta > 0 then pi, si = pi + 1, 1 else pi = pi - 1; si = R.PHASES[pi] and #R.PHASES[pi].steps or 0 end
  end
end

local function Create()
  win = CreateFrame("Frame", "AskQuestRouteWindow", UIParent, ns.WindowTemplate())
  win:SetSize(WIN_W, WIN_H)
  win:SetPoint("CENTER")
  win:SetFrameStrata("DIALOG")
  win:SetMovable(true); win:EnableMouse(true); win:RegisterForDrag("LeftButton")
  win:SetScript("OnDragStart", win.StartMoving); win:SetScript("OnDragStop", win.StopMovingOrSizing)
  ns.Skin(win, "Road to 60")
  tinsert(UISpecialFrames, "AskQuestRouteWindow")

  -- top: XP bar and buttons
  xpBar = CreateFrame("StatusBar", nil, win)
  xpBar:SetPoint("TOPLEFT", 16, -38); xpBar:SetSize(WIN_W - 300, 18)
  xpBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
  xpBar:SetStatusBarColor(0.58, 0.0, 0.55)
  local xbg = xpBar:CreateTexture(nil, "BACKGROUND"); xbg:SetAllPoints(); xbg:SetColorTexture(0, 0, 0, 0.5)
  xpText = xpBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  xpText:SetPoint("CENTER")

  hideBtn = Button(win, DB().hideDone and "Show done" or "Hide done", 100, function(self)
    DB().hideDone = not DB().hideDone
    self:SetText(DB().hideDone and "Show done" or "Hide done")
    Redraw()
  end)
  hideBtn:SetPoint("TOPRIGHT", -16, -36)
  local nextB = Button(win, "Go to next step", 140, GoNext)
  nextB:SetPoint("RIGHT", hideBtn, "LEFT", -6, 0)

  -- left: phases and steps
  local navBg = win:CreateTexture(nil, "BACKGROUND", nil, 1)
  navBg:SetPoint("TOPLEFT", 12, -64); navBg:SetSize(NAV_W + 22, WIN_H - 64 - 40)
  navBg:SetColorTexture(0, 0, 0, 0.25)
  navScroll = CreateFrame("ScrollFrame", nil, win, "UIPanelScrollFrameTemplate")
  navScroll:SetPoint("TOPLEFT", 14, -66); navScroll:SetSize(NAV_W, WIN_H - 64 - 44)
  navChild = CreateFrame("Frame", nil, navScroll); navChild:SetSize(NAV_W, 10)
  navScroll:SetScrollChild(navChild)

  -- right: the selected step
  detScroll = CreateFrame("ScrollFrame", nil, win, "UIPanelScrollFrameTemplate")
  detScroll:SetPoint("TOPLEFT", NAV_W + 46, -66); detScroll:SetSize(DET_W, WIN_H - 64 - 44)
  detChild = CreateFrame("Frame", nil, detScroll); detChild:SetSize(DET_W, 10)
  detScroll:SetScrollChild(detChild)

  -- bottom: step navigation
  local prevB = Button(win, "< Previous", 100, function() Step(-1) end)
  prevB:SetPoint("BOTTOMLEFT", NAV_W + 46, 10)
  local nextS = Button(win, "Next >", 100, function() Step(1) end)
  nextS:SetPoint("LEFT", prevB, "RIGHT", 6, 0)
  local mark = Button(win, "Mark step done", 130, function()
    if selected then DB().manual[selected.id] = not DB().manual[selected.id] or nil; Redraw() end
  end)
  mark:SetPoint("LEFT", nextS, "RIGHT", 6, 0)
  local foot = win:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  foot:SetPoint("BOTTOMLEFT", 16, 14)
  foot:SetText("Steps tick themselves as you play.")

  win:SetScript("OnShow", function() Redraw() end)
end

function R.Toggle()
  if not win then Create() win:Show() Redraw() GoNext() return end
  win:SetShown(not win:IsShown())
end

