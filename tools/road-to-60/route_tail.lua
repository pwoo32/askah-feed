
local TAG = {
  ATTUNE = { "|cffc080ff", "Attunement" },
  KEY = { "|cffff9933", "Key" },
  BIS = { "|cff66b3ff", "BiS" },
  RAID = { "|cffff5555", "Raid" },
  XP = { "|cffffffff", nil },
}

-- -------------------------------------------------------------------------
-- State
local function DB()
  AskQuestDB = AskQuestDB or {}
  AskQuestDB.route = AskQuestDB.route or { manual = {} }
  AskQuestDB.route.manual = AskQuestDB.route.manual or {}
  return AskQuestDB.route
end

local function QDone(id) return ns.IsDone and ns.IsDone(id) or false end
local function QInLog(id) return ns.InLog and ns.InLog(id) or false end

local function QName(id, step)
  local qi = R.QI and R.QI[id]
  if qi then return qi.name end
  local q = ns.quests and ns.quests[id]
  if q then return q[ns.F.NAME] end
  return (step.names and step.names[id]) or ("quest " .. id)
end

local function QXP(id)
  local q = ns.quests and ns.quests[id]
  return q and q[ns.F.XP] or 0
end

local function MapName(map)
  if MAPS[map] then return MAPS[map] end
  if C_Map and C_Map.GetMapInfo then
    local info = C_Map.GetMapInfo(map)
    if info and info.name then return info.name end
  end
  return "?"
end

-- Prerequisites from Forever's quest DB: returns nil when unlocked, else the names still needed.
local function Missing(id)
  local qi = R.QI and R.QI[id]
  if not qi then return nil end
  local need = {}
  if qi.pany and #qi.pany > 0 then
    local any = false
    for _, p in ipairs(qi.pany) do if QDone(p) then any = true break end end
    if not any then need[#need + 1] = qi.pnames[qi.pany[1]] or ("quest " .. qi.pany[1]) end
  end
  for _, p in ipairs(qi.pall or {}) do
    if not QDone(p) then need[#need + 1] = qi.pnames[p] or ("quest " .. p) end
  end
  if #need > 0 then return need end
end
R.Missing = Missing

local function Giver(id)
  local qi = R.QI and R.QI[id]
  if not qi or not qi.givers then return nil end
  for _, g in ipairs(qi.givers) do
    if g[1] > 0 then return g end
  end
  return qi.givers[1]
end

local function PinGiver(id)
  local g = Giver(id)
  if g and g[1] > 0 and (g[3] or 0) > 0 and ns.GoToPoint then
    return ns.GoToPoint(g[3], g[4], g[5], g[2])
  end
  if ns.PointTo then return ns.PointTo(id) end
end

function R.StepDone(step)
  if DB().manual[step.id] then return true end
  if not step.q or #step.q == 0 then return false end
  for _, id in ipairs(step.q) do
    if not QDone(id) then return false end
  end
  return true
end

local function StepLeft(step)
  local n, xp = 0, 0
  for _, id in ipairs(step.q or {}) do
    if not QDone(id) then n = n + 1; xp = xp + QXP(id) end
  end
  return n, xp
end

-- XP still on offer: every not-done quest counted once
local function RouteXPLeft()
  local seen, xp = {}, 0
  for _, p in ipairs(R.PHASES) do
    for _, s in ipairs(p.steps) do
      for _, id in ipairs(s.q or {}) do
        if not seen[id] then
          seen[id] = true
          if not QDone(id) then xp = xp + QXP(id) end
        end
      end
    end
  end
  return xp
end

local function XPTo60()
  local lvl = UnitLevel("player") or 1
  if lvl >= 60 then return 0, lvl end
  local need = (UnitXPMax("player") or 0) - (UnitXP("player") or 0)
  for l = lvl + 1, 59 do need = need + (XP_TO_NEXT[l] or 0) end
  return need, lvl
end

function R.NextStep()
  for pi, p in ipairs(R.PHASES) do
    for si, s in ipairs(p.steps) do
      if not R.StepDone(s) then return s, p, pi, si end
    end
  end
end

-- Pin a step: its own spot, else the giver of its first open quest.
local function PinStep(step)
  if step.at and ns.GoToPoint then
    return ns.GoToPoint(step.at[1], step.at[2], step.at[3], step.at[4])
  end
  for _, id in ipairs(step.q or {}) do
    local g = Giver(id)
    if not QDone(id) and g and (g[3] or 0) > 0 then return PinGiver(id) end
    local q = ns.quests and ns.quests[id]
    if q and not QDone(id) and (q[ns.F.GMAP] or 0) > 0 then
      return ns.PointTo(id)
    end
  end
  ns.Print(("%s: no map spot to pin (inside a dungeon or from a drop)."):format(step.title))
end

-- -------------------------------------------------------------------------
-- Window
local win, scroll, child, header
local rows, used = {}, 0
local W = 660

local function GetRow()
  used = used + 1
  local r = rows[used]
  if not r then
    r = CreateFrame("Button", nil, child)
    r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    r.fs = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.fs:SetPoint("TOPLEFT", 0, -2)
    r.fs:SetJustifyH("LEFT")
    r.fs:SetSpacing(2)
    r.hl = r:CreateTexture(nil, "HIGHLIGHT")
    r.hl:SetAllPoints()
    r.hl:SetColorTexture(1, 1, 1, 0.06)
    r:SetScript("OnClick", function(self, button)
      if self.onClick then self.onClick(button) end
    end)
    r:SetScript("OnEnter", function(self)
      if not self.tip then return end
      GameTooltip:SetOwner(self, "ANCHOR_CURSOR")
      for i, line in ipairs(self.tip) do
        if i == 1 then GameTooltip:SetText(line, 1, 0.82, 0) else GameTooltip:AddLine(line, 1, 1, 1, true) end
      end
      GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    rows[used] = r
  end
  r:Show()
  return r
end

local y
local function AddLine(text, indent, font, onClick, tip)
  local r = GetRow()
  indent = indent or 0
  r.fs:SetFontObject(font or "GameFontHighlight")
  r.fs:SetWidth(W - indent)
  r.fs:SetText(text)
  r:ClearAllPoints()
  r:SetPoint("TOPLEFT", child, "TOPLEFT", indent, -y)
  local h = r.fs:GetStringHeight() + 4
  r:SetSize(W - indent, h)
  r.onClick, r.tip = onClick, tip
  r:EnableMouse(onClick ~= nil or tip ~= nil)
  y = y + h
  return r
end

local function Commas(n) return ns.Commas and ns.Commas(n) or tostring(n) end

local function QuestLine(id, step)
  local q = ns.quests and ns.quests[id]
  local done, inlog = QDone(id), QInLog(id)
  local box = done and "|cff00ff00[done]|r " or inlog and "|cffffd200[in log]|r " or "|cff808080[  ]|r "
  local name = QName(id, step)
  local info = ""
  local qi = R.QI and R.QI[id]
  if qi then
    local lvlc = (UnitLevel("player") or 0) < (qi.req or 0) and "|cffff4040" or "|cffa0a0a0"
    info = ("  %s(L%d, req %d)|r"):format(lvlc, qi.lvl or 0, qi.req or 0)
    if q and (q[ns.F.XP] or 0) > 0 then info = info .. ("  |cff80ff80%s XP|r"):format(Commas(q[ns.F.XP])) end
    local g = Giver(id)
    if g and g[1] > 0 and (g[3] or 0) > 0 then
      info = info .. ("  |cffa0a0a0%s, %s %.1f, %.1f|r"):format(g[2], MapName(g[3]), g[4], g[5])
    elseif g and g[1] > 0 then
      info = info .. ("  |cffa0a0a0%s (inside)|r"):format(g[2])
    else
      info = info .. "  |cffa0a0a0starts from an item or object|r"
    end
    local miss = not done and not inlog and Missing(id)
    if miss then info = info .. "\n        |cffff8040locked until you finish: " .. table.concat(miss, ", ") .. "|r" end
    local rep = DB().reports and DB().reports[id]
    if rep and not done and not inlog then
      info = info .. "\n        |cffff4040" .. rep.npc .. " did not offer this when you talked to them (level " .. rep.level .. ")|r"
    end
  elseif q then
    local F = ns.F
    local lvlc = (UnitLevel("player") or 0) < (q[F.REQ] or 0) and "|cffff4040" or "|cffa0a0a0"
    info = ("  %s(L%d, req %d)|r |cff80ff80%s XP|r"):format(lvlc, q[F.LVL] or 0, q[F.REQ] or 0, Commas(q[F.XP] or 0))
    if (q[F.GMAP] or 0) > 0 and (q[F.GX] or 0) > 0 then
      local who = (q[F.GIVER] or 0) > 0 and ns.givers[q[F.GIVER]] or "giver"
      info = info .. ("  |cffa0a0a0%s, %s %.1f, %.1f|r"):format(who, MapName(q[F.GMAP]), q[F.GX], q[F.GY])
    elseif (q[F.GIVER] or 0) > 0 then
      info = info .. ("  |cffa0a0a0%s (inside)|r"):format(ns.givers[q[F.GIVER]])
    else
      info = info .. "  |cffa0a0a0starts from a drop|r"
    end
  end
  local text = box .. (done and ("|cff808080" .. name .. "|r") or name) .. info
  AddLine(text, 28, "GameFontHighlightSmall", function(button)
    if button == "RightButton" then ns.PointTo(id, "ender") else PinGiver(id) end
  end, { name, "Left-click: pin the quest giver.", "Right-click: pin where you turn it in." })
end

local function Redraw()
  if not win or not win:IsShown() then return end
  for i = 1, used do rows[i]:Hide() end
  used, y = 0, 4
  local db = DB()
  local need, lvl = XPTo60()
  local left = RouteXPLeft()
  local nxt = R.NextStep()
  header:SetText(("Level %d  |  %s XP to 60  |  this route still offers %s XP from quests%s"):format(
    lvl, Commas(need), Commas(left), nxt and ("\n|cffffd200Next:|r " .. nxt.title) or "\n|cff00ff00Route finished.|r"))

  for pi, p in ipairs(R.PHASES) do
    local total, doneN = #p.steps, 0
    for _, s in ipairs(p.steps) do if R.StepDone(s) then doneN = doneN + 1 end end
    AddLine(("|cffffd200%d. %s|r  |cffa0a0a0(level %s, %d/%d done)|r"):format(pi, p.title, p.lvl, doneN, total), 0, "GameFontNormalLarge")
    if not (db.hideDone and doneN == total) then
      AddLine("|cffc0c0c0" .. p.lead .. "|r", 8, "GameFontHighlightSmall")
    end
    for si, s in ipairs(p.steps) do
      local isDone = R.StepDone(s)
      if not (db.hideDone and isDone) then
        local tg = TAG[s.tag] or TAG.XP
        local mark = isDone and "|cff00ff00[done]|r " or (s == nxt and "|cffffd200>>|r " or "|cff808080[  ]|r ")
        local label = tg[2] and (tg[1] .. tg[2] .. ":|r ") or ""
        local where = ""
        if s.at then where = ("  |cffa0a0a0(%s, %s %.1f, %.1f)|r"):format(s.at[4], MapName(s.at[1]), s.at[2], s.at[3])
        elseif s.where then where = "  |cffa0a0a0(" .. s.where .. ")|r" end
        local n, xp = StepLeft(s)
        local xpText = (xp > 0) and ("  |cff80ff80" .. Commas(xp) .. " XP left|r") or ""
        AddLine(mark .. label .. (isDone and ("|cff808080" .. s.title .. "|r") or s.title) .. where .. xpText, 8, "GameFontNormal",
          function(button)
            if button == "RightButton" or IsShiftKeyDown() then
              DB().manual[s.id] = not DB().manual[s.id] or nil
              Redraw()
            else
              PinStep(s)
            end
          end,
          { s.title, "Left-click: pin it on the map.", "Right-click: mark done / not done by hand." })
        if not isDone or not db.hideDone then
          AddLine(s.text, 20, "GameFontHighlightSmall")
          if s.also and not isDone then AddLine("|cffa0c8ff" .. s.also .. "|r", 20, "GameFontHighlightSmall") end
          if s.warn then AddLine("|cffff8040Not confirmed:|r " .. s.warn, 20, "GameFontHighlightSmall") end
          if not isDone then
            for _, id in ipairs(s.q or {}) do
              if not (db.hideDone and QDone(id)) then QuestLine(id, s) end
            end
          end
        end
      end
    end
    y = y + 6
  end
  child:SetHeight(y + 10)
end
R.Redraw = Redraw

local function JumpToNext()
  local nxt = R.NextStep()
  if not nxt or not scroll then return end
  -- find the row that shows it
  for i = 1, used do
    local r = rows[i]
    local t = r.fs:GetText() or ""
    if t:find(nxt.title, 1, true) and t:find(">>", 1, true) then
      local _, _, _, _, top = r:GetPoint(1)
      scroll:SetVerticalScroll(math.min(math.max(0, -(top or 0) - 20), scroll:GetVerticalScrollRange()))
      return
    end
  end
end

local function Button(parent, text, w, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(w, 22)
  b:SetText(text)
  b:SetScript("OnClick", onClick)
  return b
end

local function Create()
  win = CreateFrame("Frame", "AskQuestRouteWindow", UIParent, ns.WindowTemplate())
  win:SetSize(W + 60, 580)
  win:SetPoint("CENTER")
  win:SetFrameStrata("DIALOG")
  win:SetMovable(true); win:EnableMouse(true); win:RegisterForDrag("LeftButton")
  win:SetScript("OnDragStart", win.StartMoving); win:SetScript("OnDragStop", win.StopMovingOrSizing)
  ns.Skin(win, "Road to 60: dungeon quests, attunements, BiS (Forever, Alliance)")
  tinsert(UISpecialFrames, "AskQuestRouteWindow")

  header = win:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  header:SetPoint("TOPLEFT", 14, -40)
  header:SetPoint("RIGHT", win, "RIGHT", -230, 0)
  header:SetJustifyH("LEFT")

  local hide = Button(win, "", 110, function(self)
    DB().hideDone = not DB().hideDone
    self:SetText(DB().hideDone and "Show done" or "Hide done")
    Redraw()
  end)
  hide:SetPoint("TOPRIGHT", -14, -38)
  hide:SetText(DB().hideDone and "Show done" or "Hide done")
  local nextB = Button(win, "Next step", 100, function()
    JumpToNext()
    local nxt = R.NextStep()
    if nxt then PinStep(nxt) end
  end)
  nextB:SetPoint("RIGHT", hide, "LEFT", -6, 0)

  scroll = CreateFrame("ScrollFrame", nil, win, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 12, -76); scroll:SetPoint("BOTTOMRIGHT", -32, 26)
  child = CreateFrame("Frame", nil, scroll)
  child:SetSize(W, 10)
  scroll:SetScrollChild(child)

  local foot = win:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  foot:SetPoint("BOTTOMLEFT", 14, 8)
  foot:SetText("Click a step or quest to pin it on your map. Right-click a step to tick it by hand. Ticks update as you turn quests in.")

  win:SetScript("OnShow", Redraw)
end

function R.Toggle()
  if not win then Create() win:Show() Redraw() return end
  win:SetShown(not win:IsShown())
end

function R.PrintNext()
  local s, p, pi, si = R.NextStep()
  if not s then ns.Print("Road to 60: every step is done.") return end
  ns.Print(("Road to 60, phase %d (%s), step %d: |cffffd200%s|r"):format(pi, p.title, si, s.title))
  print("   " .. s.text)
  for _, id in ipairs(s.q or {}) do
    if not QDone(id) then
      local miss = not QInLog(id) and Missing(id)
      print("   - " .. QName(id, s) .. (QInLog(id) and " (in your log)" or "") .. (miss and (" |cffff8040(locked until: " .. table.concat(miss, ", ") .. ")|r") or ""))
    end
  end
  PinStep(s)
end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "QUEST_TURNED_IN", "QUEST_ACCEPTED", "QUEST_REMOVED", "PLAYER_LEVEL_UP", "PLAYER_XP_UPDATE" }) do
  pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function()
  if win and win:IsShown() and C_Timer then C_Timer.After(0.5, Redraw) end
end)


-- -------------------------------------------------------------------------
-- Self-check: when you talk to a quest giver, compare what they actually offer with what
-- the route expects from them (quests you can take now: level met, prerequisites done,
-- not done, not in your log). A mismatch is printed and saved in AskQuestDB.route.reports
-- so the guide can be corrected. /aqcheck lists the reports.
local function NpcID(unit)
  local guid = UnitGUID and UnitGUID(unit)
  if not guid then return nil end
  local kind, _, _, _, _, id = strsplit("-", guid)
  if kind == "Creature" or kind == "Vehicle" then return tonumber(id) end
end

local function Expected(npc)
  local out, lvl = {}, UnitLevel("player") or 0
  for id, qi in pairs(R.QI or {}) do
    for _, g in ipairs(qi.givers or {}) do
      if g[1] == npc and not QDone(id) and not QInLog(id) and (qi.req or 0) <= lvl and not Missing(id) then
        out[#out + 1] = id
      end
    end
  end
  return out
end

local function Offered()
  local ids, titles = {}, {}
  if C_GossipInfo and C_GossipInfo.GetAvailableQuests then
    local ok, list = pcall(C_GossipInfo.GetAvailableQuests)
    if ok and type(list) == "table" then
      for _, q in ipairs(list) do
        if q.questID then ids[q.questID] = true end
        if q.title then titles[q.title] = true end
      end
    end
  end
  if GetNumAvailableQuests and GetAvailableTitle then
    local ok, n = pcall(GetNumAvailableQuests)
    if ok and n then for i = 1, n do local tt = GetAvailableTitle(i) if tt then titles[tt] = true end end end
  end
  return ids, titles
end

local function CheckNPC()
  local npc = NpcID("npc")
  if not npc or not R.QI then return end
  local exp = Expected(npc)
  if #exp == 0 then return end
  local ids, titles = Offered()
  local db = DB()
  db.reports = db.reports or {}
  local who = UnitName("npc") or ("NPC " .. npc)
  for _, id in ipairs(exp) do
    local qi = R.QI[id]
    if ids[id] or titles[qi.name] then
      db.reports[id] = nil
    else
      if not db.reports[id] then
        ns.Print(("Road to 60 check: %s did not offer |cffffd200%s|r, which the guide expects from them now. Saved; type /aqcheck to list."):format(who, qi.name))
      end
      db.reports[id] = { npc = who, npcID = npc, level = UnitLevel("player") or 0, when = date and date("%Y-%m-%d %H:%M") or "" }
    end
  end
  if win and win:IsShown() then Redraw() end
end
R.CheckNPC = CheckNPC

function R.PrintReports()
  local db, n = DB(), 0
  for id, r in pairs(db.reports or {}) do
    if not QDone(id) then
      n = n + 1
      local qi = R.QI and R.QI[id]
      ns.Print(("%s (%d): %s did not offer it at level %d, %s"):format(qi and qi.name or "quest", id, r.npc, r.level, r.when or ""))
    end
  end
  if n == 0 then ns.Print("Road to 60 check: no mismatches recorded. Every quest giver you talked to offered what the guide expected.") end
end

local chk = CreateFrame("Frame")
for _, e in ipairs({ "GOSSIP_SHOW", "QUEST_GREETING" }) do pcall(chk.RegisterEvent, chk, e) end
chk:SetScript("OnEvent", function()
  if C_Timer then C_Timer.After(0.2, CheckNPC) else CheckNPC() end
end)

SLASH_ASKQUESTROUTECHECK1 = "/aqcheck"
SlashCmdList["ASKQUESTROUTECHECK"] = function() R.PrintReports() end
