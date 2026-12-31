-- AV.lua
-- Alterac Valley farm plan for WoW: Forever (Alliance, Prot Warrior) and a
-- match tracker that measures real Forever numbers: reputation, honor and XP
-- per match, match length, time between matches, and hours left to Exalted.
--
-- Plan sources (checked 2026-12-09):
--   Blizzard WoW: Forever hotfixes Nov 17 / Nov 25 / Dec 1 (news.blizzard.com 24315281)
--   Icy Veins "Alterac Valley tuning November 25th"; Wowhead news 383999 (long-match bonus 60 -> 20 min)
--   conquestcapped.com AV guide (Dec 2), warcraftmaps.com/pvp/alterac-valley, xboosty, timesaver.gg
--   Player-reported results: 19 min loss 809 rep, 29 min win 1,102 rep, 70 min loss 957 rep (Wowhead comments)
-- Blizzard does not publish per-objective numbers. The tracker below records
-- yours so the estimates can be replaced with real ones (/aq av stats).
local _, ns = ...
local AV = {}
ns.AV = AV

local AV_MAP_ID = 30
local BONUS_AT = 20 * 60     -- long-match bonus and the General's buff both end at 20:00
local SAFE_AT = 21 * 60      -- one minute of slack, Blizzard doesn't say when the clock starts
local PREP = 120             -- Classic AV preparation phase

AV.PLAN = {
  "|cffffd200Goal|r: Stormpike Guard reputation per hour (Exalted = 42,000 from Neutral). AV is not the best honor map; it is the only source of Stormpike rep (The Immovable Object).",
  "",
  "|cffffd200Why games should last 20 minutes|r (Nov 25 hotfixes)",
  "  - Killing the General now gives little rep and honor. Towers, graveyards, mines, Lieutenants and NPC kills give more.",
  "  - Holding graveyards and mines when a match passes 20:00 pays a large bonus (was 60:00).",
  "  - Drek'Thar and his Warmasters start with 4 stacks (+15% health, damage, attack speed each). Every objective taken removes one. The buff ends at 20:00 anyway.",
  "  - Players report: 19 min loss 809 rep, 29 min win 1,102 rep, 15 min rush ~400. Long wins pay best.",
  "",
  "|cffffd200Before your first game (once)|r",
  "  - Pick up every Stormpike quest at the AV entrance in Alterac Mountains and inside Dun Baldar: Proving Grounds, the Lt. Haggerdin insignia chain, Towers and Bunkers, The Graveyards of Alterac, Capture a Mine (but take Capture a Mine only after The Quartermaster). /aq av lists them in order.",
  "  - They give XP on Forever: Towers and Bunkers, Graveyards, Capture a Mine, Proving Grounds and each insignia upgrade 6,600 XP; first 20 Armor Scraps 6,600 XP.",
  "  - At 58: The Battle of Alterac (Prospector Stonehewer, kill Drek'Thar, 9,950 XP) then Hero of the Stormpike for a free weapon.",
  "  - Skip repeatable item turn-ins (crystals, supplies, stables): Forever's data gives them no XP and no Stormpike rep.",
  "  - Legacy: put points in Diplomat (up to +10% rep at 5/5) if you have them.",
  "  - Queue at a capital battlemaster or the AV entrance (no remote queue in Forever), then leave and keep questing while you wait (8-15 min queues).",
  "",
  "|cffffd200Each game (Alliance route)|r",
  "  1. Gates open: run south with the offense. Skip Stonehearth and Icewing, they are ours.",
  "  2. Iceblood Tower + Tower Point: click the banners, then keep moving (towers burn ~5 min later).",
  "  3. Captain Galvangar at Iceblood Garrison and the Horde Lieutenants around it: you tank them. Lieutenants pay the most rep per kill.",
  "  4. Iceblood GY, then Frostwolf GY. Send 4-5 to Coldtooth Mine (Taskmaster Snivvle).",
  "  5. East + West Frostwolf towers, then Frostwolf Relief Hut GY.",
  "  6. Hold everything. Kill NPCs and Lieutenants while you wait. Do NOT pull Drek'Thar before 21:00 on the AskQuest timer.",
  "  7. After 21:00: Drek'Thar. Warmasters leash to the room now, so kill them inside. Tank one Warmaster off the main tank.",
  "  - Never leave early: leaving loses the end-of-match rep and marks and gives Deserter.",
  "  - Loot every player and NPC you kill: items left on corpses are no longer mailed.",
  "",
  "|cffffd200Prot Warrior job|r",
  "  - Offense tank for Galvangar, Lieutenants, Snivvle and one Warmaster. Shield Wall and Last Stand for the General.",
  "  - In player fights: Shield Bash casters, Intimidating Shout packs, Hamstring runners. Stay with healers.",
  "",
  "|cffffd200Rewards|r (gold only in Forever, no marks; Thanthaldis Snowgleam at the AV entrance)",
  "  - Friendly 3,000: Stormpike Battle Tabard (1g).",
  "  - Honored 9,000: Stormpike Plate Girdle (4.7g), Soldier's Pendant (7.2g), Soldier's Cloak (7.5g).",
  "  - Revered 21,000: Stormstrike Hammer (32g).",
  "  - Exalted 42,000: The Immovable Object (80g), Don Julio's Band (76g), Stormpike Battle Charger (200g outside, 800g inside AV).",
  "  - Spare marks: Remember Alterac Valley! (3 marks = 150 rep first time, 100 after).",
  "",
  "|cffffd200Expected time|r: ~1,000-1,100 rep per 25-30 min game. With a 10 min queue ~1,500 rep/hour,",
  "  so Honored ~6h, Revered ~13h, Exalted ~26h (about 38 games). Faster if you quest while queued.",
  "",
  "|cffffd200Not confirmed for Forever|r: exact rep per objective",
  "  and whether AV kills give XP. /aq av stats shows your own measured numbers.",
}

-- -------------------------------------------------------------------------
-- State
local function DB()
  AskQuestDB = AskQuestDB or {}
  AskQuestDB.av = AskQuestDB.av or { matches = {} }
  return AskQuestDB.av
end

local cur            -- the match in progress
local lastLeave      -- GetTime()-independent: time() when we last left AV

local function RepFaction()
  return (UnitFactionGroup("player") == "Horde") and "Frostwolf Clan" or "Stormpike Guard"
end

function AV.InAV()
  local inInst, itype = IsInInstance()
  if not inInst or itype ~= "pvp" then return false end
  local mapID = GetInstanceInfo and select(8, GetInstanceInfo())
  if mapID == AV_MAP_ID then return true end
  return GetRealZoneText and GetRealZoneText() == "Alterac Valley"
end

local function RunTime()
  local ms = GetBattlefieldInstanceRunTime and GetBattlefieldInstanceRunTime()
  return ms and ms > 0 and ms / 1000 or nil
end

-- Seconds since the gates opened (best guess when we joined late).
local function GateClock()
  if not cur then return nil end
  if cur.gateAt then return GetTime() - cur.gateAt end
  local rt = RunTime()
  if rt then return rt - PREP end
  return nil
end

local function FactionStanding(name)
  local n = GetNumFactions and GetNumFactions() or 0
  for i = 1, n do
    local fname, _, standing, barMin, barMax, value = GetFactionInfo(i)
    if fname == name then return value, standing, barMin, barMax end
  end
  if C_Reputation and C_Reputation.GetNumFactions and C_Reputation.GetFactionDataByIndex then
    for i = 1, C_Reputation.GetNumFactions() do
      local d = C_Reputation.GetFactionDataByIndex(i)
      if d and d.name == name then return d.currentStanding, d.reaction, d.currentReactionThreshold, d.nextReactionThreshold end
    end
  end
  return nil
end

-- Read the watched faction's progress through its current standing. This is
-- read-only: the player's watched faction is never changed.
local function WatchedFactionProgress()
  if C_Reputation and C_Reputation.GetWatchedFactionData then
    local d = C_Reputation.GetWatchedFactionData()
    if d and d.name and d.currentStanding then
      local standing = tonumber(d.reaction)
      local total = d.currentStanding
      local min, next = d.currentReactionThreshold, d.nextReactionThreshold
      local maxed = standing and standing >= 8 or false
      if min and next and next > min and not maxed then
        local needed = next - min
        local current = math.max(0, math.min(needed, total - min))
        return d.name, standing, total, current, needed, next, false
      end
      if maxed then return d.name, standing, total, nil, nil, nil, true end
    end
  end
  if GetWatchedFactionInfo then
    local name, standing, barMin, barMax, total = GetWatchedFactionInfo()
    if name and total then
      standing = tonumber(standing)
      local maxed = standing and standing >= 8 or false
      if barMin and barMax and barMax > barMin and not maxed then
        local needed = barMax - barMin
        local current = math.max(0, math.min(needed, total - barMin))
        return name, standing, total, current, needed, barMax, false
      end
      if maxed then return name, standing, total, nil, nil, nil, true end
    end
  end
end

local function StandingLabel(standing)
  standing = tonumber(standing)
  if not standing then return nil end
  local label = _G and _G["FACTION_STANDING_LABEL" .. standing]
  if label then return label end
  local fallback = { "Hated", "Hostile", "Unfriendly", "Neutral", "Friendly", "Honored", "Revered", "Exalted" }
  return fallback[standing]
end

local hookedReputationBars = setmetatable({}, { __mode = "k" })
local function FindReputationBars()
  local bars = {}
  if ReputationWatchBar then bars[#bars + 1] = ReputationWatchBar end

  -- WoW: Forever uses StatusTrackingBarManager. The old global
  -- ReputationWatchBar does not exist on this client.
  local manager = StatusTrackingBarManager
  local enum = StatusTrackingBarInfo and StatusTrackingBarInfo.BarsEnum
  local reputationIndex = enum and enum.Reputation
  if manager and reputationIndex then
    local containers = manager.barContainers
    if type(containers) == "table" then
      for _, container in ipairs(containers) do
        local bar = container.bars and container.bars[reputationIndex]
        if bar then bars[#bars + 1] = bar end
      end
    end
    -- Some client builds expose the containers as named child frames instead
    -- of (or as well as) a barContainers array.
    if manager.GetChildren then
      for _, container in ipairs({ manager:GetChildren() }) do
        local bar = container.bars and container.bars[reputationIndex]
        if bar then bars[#bars + 1] = bar end
      end
    end
  end
  return bars
end

local function HookReputationWatchBar()
  local bars = FindReputationBars()
  for _, watchBar in ipairs(bars) do
    if watchBar and watchBar.HookScript and not hookedReputationBars[watchBar] then
      hookedReputationBars[watchBar] = true
      local function ShowReputationTooltip(frame)
        local name, standing, total, current, needed, nextThreshold, maxed = WatchedFactionProgress()
        if not name or total == nil or not GameTooltip then return end
        GameTooltip:SetOwner(frame, "ANCHOR_TOP")
        GameTooltip:SetText(name, 1, 1, 1)
        local currentLabel = StandingLabel(standing)
        if currentLabel then GameTooltip:AddLine(("Current standing: %s"):format(currentLabel), 1, 1, 1) end
        GameTooltip:AddLine(("Total faction reputation: %s"):format(ns.Commas(total)), 1, 1, 1)
        if maxed then
          GameTooltip:AddLine(currentLabel and (currentLabel .. " is the highest standing") or "Highest standing", 1, 0.82, 0)
        elseif current and needed and needed > 0 then
          local percent = math.floor(math.max(0, math.min(1, current / needed)) * 100 + 0.5)
          GameTooltip:AddLine(("Progress: %s / %s (%d%%)"):format(ns.Commas(current), ns.Commas(needed), percent), 1, 1, 1)
          local toNext = math.max(0, needed - current)
          local nextLabel = StandingLabel(standing and standing + 1)
          if nextLabel then
            GameTooltip:AddLine(("%s reputation to %s"):format(ns.Commas(toNext), nextLabel), 1, 0.82, 0)
          else
            GameTooltip:AddLine(("%s reputation to next standing"):format(ns.Commas(toNext)), 1, 0.82, 0)
          end
        end
        GameTooltip:Show()
      end
      -- Put the hitbox directly over the actual reputation bar returned by the
      -- manager, and above its artwork so the hover event reaches AskQuest.
      local hover = CreateFrame("Frame", nil, watchBar)
      hover:SetAllPoints(watchBar)
      local topLevel = watchBar:GetFrameLevel()
      if watchBar.GetChildren then
        for _, child in ipairs({ watchBar:GetChildren() }) do
          if child.GetFrameLevel then topLevel = math.max(topLevel, child:GetFrameLevel()) end
        end
      end
      hover:SetFrameLevel(topLevel + 1)
      hover:SetFrameStrata("TOOLTIP")
      hover:EnableMouse(true)
      if hover.SetMouseClickEnabled then hover:SetMouseClickEnabled(false) end
      hover:SetScript("OnEnter", function() ShowReputationTooltip(hover) end)
      hover:SetScript("OnLeave", function()
        if GameTooltip and GameTooltip.GetOwner and GameTooltip:GetOwner() == hover then
          GameTooltip:Hide()
        end
      end)
    end
  end
end

-- The manager can create its bars after addon files load, so retry at the
-- lifecycle points that follow UI construction and faction-bar updates.
HookReputationWatchBar()

function AV.Rep()
  local v = FactionStanding(RepFaction())
  return v or 0
end

-- Average rep per recorded match, and how many matches.
function AV.AvgRep()
  local m = DB().matches
  if not m or #m == 0 then return nil, 0 end
  local rep = 0
  for _, r in ipairs(m) do rep = rep + (r.rep or 0) end
  return rep / #m, #m
end

local function OpenGuide()
  if ns.Route and ns.Route.GUIDES and ns.Route.GUIDES.av and ns.Route.Allowed(ns.Route.GUIDES.av) then ns.Route.Toggle("av") else AV.Toggle() end
end
AV.OpenGuide = OpenGuide

local function XPNow() return UnitXP("player") or 0, UnitXPMax("player") or 0, UnitLevel("player") or 0 end

-- -------------------------------------------------------------------------
-- Timer bar shown inside AV
local bar
local function Fmt(s) s = math.max(0, math.floor(s or 0)); return ("%d:%02d"):format(math.floor(s / 60), s % 60) end

local function BarText()
  local t = GateClock()
  local head
  if not t or t < 0 then
    head = "|cffffd200AV|r  gates not open yet"
  elseif t < BONUS_AT then
    head = ("|cffffd200AV %s|r  |cffff6060hold, no Drek before 21:00|r (%s left)"):format(Fmt(t), Fmt(SAFE_AT - t))
  elseif t < SAFE_AT then
    head = ("|cffffd200AV %s|r  |cffffff00bonus time: hold GYs and mines|r"):format(Fmt(t))
  else
    head = ("|cffffd200AV %s|r  |cff40ff40Drek is fine now, keep GYs and mines|r"):format(Fmt(t))
  end
  local line2 = ("+%d rep   +%d honor   +%d xp"):format(cur and cur.rep or 0, cur and cur.honor or 0, cur and cur.xp or 0)
  return head .. "\n" .. line2
end

local function EnsureBar()
  if bar then return bar end
  bar = CreateFrame("Frame", "AskQuestAVBar", UIParent, ns.WindowTemplate())
  bar:SetSize(330, 44)
  bar:SetFrameStrata("MEDIUM")
  if bar.SetBackdrop then
    bar:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
      edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    bar:SetBackdropColor(0.05, 0.05, 0.07, 0.85)
    bar:SetBackdropBorderColor(0.5, 0.5, 0.55, 1)
  end
  bar:SetMovable(true); bar:EnableMouse(true); bar:RegisterForDrag("LeftButton")
  bar:SetScript("OnDragStart", bar.StartMoving)
  bar:SetScript("OnDragStop", function(f)
    f:StopMovingOrSizing()
    local p, _, rp, x, y = f:GetPoint()
    DB().barPos = { p, rp, x, y }
  end)
  local pos = DB().barPos
  if pos then bar:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4]) else bar:SetPoint("TOP", UIParent, "TOP", 0, -120) end
  bar.text = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  bar.text:SetPoint("TOPLEFT", 8, -7); bar.text:SetPoint("BOTTOMRIGHT", -8, 6)
  bar.text:SetJustifyH("LEFT")
  local acc = 0
  bar:SetScript("OnUpdate", function(f, el)
    acc = acc + el
    if acc < 0.5 then return end
    acc = 0
    f.text:SetText(BarText())
  end)
  bar:SetScript("OnMouseUp", function(_, b) if b == "RightButton" then OpenGuide() end end)
  return bar
end

local function ShowBar(on)
  if DB().noBar then on = false end
  if on then EnsureBar():Show() elseif bar then bar:Hide() end
end

-- -------------------------------------------------------------------------
-- Match bookkeeping
local function StartMatch()
  if cur then return end
  local x, mx, lv = XPNow()
  cur = { start = time(), rep = 0, honor = 0, xp = 0, xp0 = x, xpMax = mx, lv = lv,
          gap = lastLeave and (time() - lastLeave) or nil }
  local rt = RunTime()
  if rt and rt > PREP + 30 then cur.late = true end
  ShowBar(true)
end

local function EndMatch()
  if not cur then return end
  ShowBar(false)
  cur.dur = time() - cur.start
  if cur.dur >= 120 then
    local d = DB()
    table.insert(d.matches, { t = cur.start, dur = cur.dur, rep = cur.rep, honor = cur.honor, xp = cur.xp,
      won = cur.won, gap = cur.gap, late = cur.late, clock = cur.endClock })
    while #d.matches > 60 do table.remove(d.matches, 1) end
    ns.Print(("AV done%s: +%d rep, +%d honor, +%d xp in %s%s."):format(
      cur.won == true and " (win)" or cur.won == false and " (loss)" or "",
      cur.rep, cur.honor, cur.xp, Fmt(cur.dur),
      cur.gap and cur.gap < 1800 and (", %s since your last AV"):format(Fmt(cur.gap)) or ""))
  end
  lastLeave = time()
  cur = nil
end

local function OnXP()
  if not cur then return end
  local x, mx, lv = XPNow()
  if lv > cur.lv then
    cur.xp = cur.xp + (cur.xpMax - cur.xp0) + x
  else
    cur.xp = cur.xp + (x - cur.xp0)
  end
  cur.xp0, cur.xpMax, cur.lv = x, mx, lv
end

local function LastNumber(msg)
  local n
  for d in tostring(msg):gmatch("%d+") do n = d end
  return tonumber(n)
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("UPDATE_FACTION")
f:RegisterEvent("ZONE_CHANGED_NEW_AREA")
f:RegisterEvent("CHAT_MSG_COMBAT_FACTION_CHANGE")
f:RegisterEvent("CHAT_MSG_COMBAT_HONOR_GAIN")
f:RegisterEvent("CHAT_MSG_BG_SYSTEM_NEUTRAL")
f:RegisterEvent("UPDATE_BATTLEFIELD_STATUS")
f:RegisterEvent("PLAYER_XP_UPDATE")
f:SetScript("OnEvent", function(_, ev, msg)
  if ev == "PLAYER_LOGIN" or ev == "ADDON_LOADED" or ev == "UPDATE_FACTION" then
    HookReputationWatchBar()
  elseif ev == "PLAYER_ENTERING_WORLD" or ev == "ZONE_CHANGED_NEW_AREA" then
    if AV.InAV() then StartMatch() else EndMatch() end
  elseif not cur then
    return
  elseif ev == "CHAT_MSG_COMBAT_FACTION_CHANGE" then
    if msg and msg:find(RepFaction(), 1, true) and not msg:find("decrease") then
      local by = msg:match("by (%d+)") or LastNumber(msg)
      cur.rep = cur.rep + (tonumber(by) or 0)
    end
  elseif ev == "CHAT_MSG_COMBAT_HONOR_GAIN" then
    cur.honor = cur.honor + (LastNumber(msg) or 0)
  elseif ev == "CHAT_MSG_BG_SYSTEM_NEUTRAL" then
    if msg and msg:lower():find("has begun") then cur.gateAt = GetTime() end
  elseif ev == "UPDATE_BATTLEFIELD_STATUS" then
    local w = GetBattlefieldWinner and GetBattlefieldWinner()
    if w and cur.won == nil then
      cur.won = (w == ((UnitFactionGroup("player") == "Horde") and 0 or 1))
      cur.endClock = GateClock()
    end
  elseif ev == "PLAYER_XP_UPDATE" then
    OnXP()
  end
end)

-- -------------------------------------------------------------------------
-- Stats
function AV.Stats()
  local m = DB().matches
  local value, standing = FactionStanding(RepFaction())
  if #m == 0 then
    ns.Print("no AV matches recorded yet. Play one and AskQuest records rep, honor, XP and time.")
  else
    local n, rep, hon, xp, dur, cyc, wins, wl = #m, 0, 0, 0, 0, 0, 0, 0
    for _, r in ipairs(m) do
      rep, hon, xp, dur = rep + r.rep, hon + r.honor, xp + (r.xp or 0), dur + r.dur
      -- Queue time counts only when it looks like a queue (under 30 min).
      cyc = cyc + r.dur + ((r.gap and r.gap < 1800) and r.gap or 600)
      if r.won ~= nil then wl = wl + 1; if r.won then wins = wins + 1 end end
    end
    local perHour = rep / (cyc / 3600)
    ns.Print(("%d AV matches: avg %d rep, %d honor, %d xp, %s long%s."):format(n, rep / n, hon / n, xp / n,
      Fmt(dur / n), wl > 0 and (", won %d of %d"):format(wins, wl) or ""))
    ns.Print(("About %d rep and %d honor per hour, counting queue time."):format(perHour, hon / (cyc / 3600)))
    local last = m[#m]
    ns.Print(("Last: %s, +%d rep, +%d honor in %s."):format(last.won and "win" or last.won == false and "loss" or "?",
      last.rep, last.honor, Fmt(last.dur)))
    if value and perHour > 0 then
      local function eta(target, label)
        if value < target then
          print(("     |cffffd200%s|r in %.1f h (%d games)"):format(label, (target - value) / perHour,
            math.ceil((target - value) / (rep / n))))
        end
      end
      eta(9000, "Honored"); eta(21000, "Revered"); eta(42000, "Exalted")
    end
  end
  if value then ns.Print(("%s: %d / 42,000 toward Exalted."):format(RepFaction(), value)) end
end

-- -------------------------------------------------------------------------
-- Plan window
-- The job and reward lines are written for a Prot warrior; other classes get their own or none.
local JOB = {
  WARLOCK = {
    "|cffffd200Warlock job|r",
    "  - Put Corruption on everyone in the middle fights and Fear their healers.",
    "  - Hit anyone clicking a tower flag. Stay with your healers.",
    "  - Bosses: damage spells up, then Wrack. The tanks take Galvangar and Drek'Thar.",
    "",
  },
}
function AV.PlanLines()
  local _, class = UnitClass("player")
  if class == "WARRIOR" then return AV.PLAN end
  local out, skip = {}, false
  for _, l in ipairs(AV.PLAN) do
    if l:find("Prot Warrior job", 1, true) then
      skip = true
      for _, j in ipairs(JOB[class] or {}) do out[#out + 1] = j end
    elseif l:find("^|cffffd200") then skip = false end
    if l:find("^  %- Honored 9,000") or l:find("^  %- Revered 21,000") then l = nil
    elseif l:find("^  %- Exalted 42,000") then l = "  - Exalted 42,000: Stormpike Battle Charger (200g outside, 800g inside AV)." end
    if l and not skip then
      out[#out + 1] = (l:gsub("around it: you tank them%.", "around it."):gsub(" Tank one Warmaster off the main tank%.", ""))
    end
  end
  return out
end

local win
function AV.Toggle()
  if win then win:SetShown(not win:IsShown()) return end
  win = CreateFrame("Frame", "AskQuestAVWindow", UIParent, ns.WindowTemplate())
  win:SetSize(620, 520)
  win:SetPoint("CENTER")
  win:SetFrameStrata("DIALOG")
  win:SetMovable(true); win:EnableMouse(true); win:RegisterForDrag("LeftButton")
  win:SetScript("OnDragStart", win.StartMoving); win:SetScript("OnDragStop", win.StopMovingOrSizing)
  ns.Skin(win, "Alterac Valley farm (Forever, Alliance)")
  tinsert(UISpecialFrames, "AskQuestAVWindow")
  local sf = CreateFrame("ScrollFrame", nil, win, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", 12, -38); sf:SetPoint("BOTTOMRIGHT", -32, 12)
  local child = CreateFrame("Frame", nil, sf)
  child:SetSize(570, 10)
  sf:SetScrollChild(child)
  local fs = child:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  fs:SetPoint("TOPLEFT"); fs:SetWidth(570)
  fs:SetJustifyH("LEFT"); fs:SetSpacing(2)
  fs:SetText(table.concat(AV.PlanLines(), "\n"))
  child:SetHeight(fs:GetStringHeight() + 10)
end

function AV.Command(rest)
  rest = rest or ""
  if rest == "stats" then return AV.Stats() end
  if rest == "bar off" then DB().noBar = true; ShowBar(false); ns.Print("AV timer hidden. /aq av bar on brings it back.") return end
  if rest == "bar on" then DB().noBar = nil; ShowBar(cur ~= nil); ns.Print("AV timer on (shows inside Alterac Valley).") return end
  if rest == "reset" then DB().matches = {}; ns.Print("AV match log cleared.") return end
  if rest == "plan" then return AV.Toggle() end
  OpenGuide()
end
