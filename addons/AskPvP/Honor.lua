-- Honor.lua (AskPvP)
-- Honor and PvP tracker for WoW: Forever: honor (and its 25,000 cap), Rank Points and this
-- week's rank cap, Marks of Honor, battleground reputations, the Field of Honor weekly
-- quests, honor per match / per hour, and what's left for the Premier Plate set.
--
-- How Forever exposes it (client 1.60.1; the classic GetPVP*/UnitPVPRank calls return nothing):
--   Honor        currency 1792 (C_CurrencyInfo), maxQuantity is the cap
--   Rank         renown of major faction 2800 (C_MajorFactions): renownLevel = rank,
--                renownReputationEarned / renownLevelThreshold = Rank Points in this rank,
--                currentWeekProgressiveMaxLevel = highest rank this week allows
--   Marks        items: AV 20560, AB 20559, WSG 20558, Darkspear Islands 274895
--   Reputation   Stormpike 730, League of Arathor 509, Silverwing 890, Theramore 2799
-- Sources: the Forever addons Warkit (bonesoul/warkit, client tables build 1.60.1.71346)
-- and BG Ledger (FabioSM46/wow-bg-ledger, verified in game).
local _, ns = ...
local PREFIX = "|cffe58a8aAskPvP|r: "
ns.Print = function(msg) print(PREFIX .. msg) end
local H = {}
ns.Honor = H

local HONOR_ID = 1792
local RANK_FACTION = 2800
local HONOR_CAP = 25000

local MARKS = {
  { key = "AV",  id = 20560,  name = "Alterac Valley" },
  { key = "AB",  id = 20559,  name = "Arathi Basin" },
  { key = "WSG", id = 20558,  name = "Warsong Gulch" },
  { key = "DI",  id = 274895, name = "Darkspear Islands" },
}

-- Map names the instance reports, to a mark key.
local MAP_KEY = {
  ["Alterac Valley"] = "AV", ["Arathi Basin"] = "AB", ["Warsong Gulch"] = "WSG", ["Darkspear Islands"] = "DI",
}

-- Premier Plate (warrior, level 55, no rank). Prices from Forever's client cost table
-- (build 1.60.1.71346, via Warkit). Alliance item IDs.
-- core = the 6 pieces of the set; wrist and waist are extra pieces from the same vendor.
local SET = {
  { id = 272738, slot = "Head",      name = "Premier Plate Helm",       honor = 9000, mark = "AV",  marks = 15, core = true },
  { id = 272741, slot = "Shoulders", name = "Premier Plate Pauldrons",  honor = 6350, mark = "AB",  marks = 10, core = true },
  { id = 272739, slot = "Chest",     name = "Premier Plate Chestguard", honor = 9350, mark = "AB",  marks = 15, core = true },
  { id = 272717, slot = "Hands",     name = "Premier Plate Gauntlets",  honor = 7500, mark = "WSG", marks = 10, core = true },
  { id = 272740, slot = "Legs",      name = "Premier Plate Leggings",   honor = 9000, mark = "WSG", marks = 15, core = true },
  { id = 272716, slot = "Feet",      name = "Premier Plate Boots",      honor = 7500, mark = "DI",  marks = 10, core = true },
  { id = 272828, slot = "Wrist",     name = "Premier Plate Wristguards", honor = 4500, mark = "WSG", marks = 10 },
  { id = 273325, slot = "Waist",     name = "Premier Plate Girdle",     honor = 6000, mark = "AB",  marks = 10 },
}
-- First epic step: Hands Seal turns the gauntlets into Lieutenant Commander's (rank 10).
local GLOVE_SEAL = { id = 275239, name = "Premier Emboldened Hands Seal", honor = 2250, rank = 10, upgrade = 272793 }

-- Field of Honor weekly quests from Wizzik Dustfizz, Gadgetzan (51.8, 27.2). 96912-96915 are
-- confirmed (weeks 1-4); later weeks are assumed to follow on. A missed week stays open.
local JOURNEY_FIRST, JOURNEY_LAST = 96912, 96921

local S = ns.Style
local function Print(msg) ns.Print(msg) end
local function Commas(n)
  n = math.floor((tonumber(n) or 0) + 0.5)
  local s = tostring(math.abs(n))
  while true do
    local k
    s, k = s:gsub("^(%d+)(%d%d%d)", "%1,%2")
    if k == 0 then break end
  end
  return (n < 0 and "-" or "") .. s
end
H.Commas = Commas

local function Dur(sec)
  sec = math.max(0, math.floor(sec or 0))
  if sec >= 3600 then return ("%dh %02dm"):format(math.floor(sec / 3600), math.floor((sec % 3600) / 60)) end
  return ("%dm %02ds"):format(math.floor(sec / 60), sec % 60)
end

---------------------------------------------------------------------------
-- Reading the game
---------------------------------------------------------------------------

function H.ReadHonor()
  if C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo then
    local ok, info = pcall(C_CurrencyInfo.GetCurrencyInfo, HONOR_ID)
    if ok and type(info) == "table" and info.quantity then
      local cap = tonumber(info.maxQuantity) or 0
      return tonumber(info.quantity) or 0, (cap > 0) and cap or HONOR_CAP
    end
  end
  return nil, HONOR_CAP
end

-- { rank, earned, need, weekCap, maxRank, week, total }
function H.ReadRank()
  local M = C_MajorFactions
  if not M then return nil end
  local info
  for _, fn in ipairs({ M.GetMajorFactionProgressionInfo or false, M.GetMajorFactionData or false }) do
    if fn and not info then
      local ok, v = pcall(fn, RANK_FACTION)
      if ok and type(v) == "table" and v.renownLevel then info = v end
    end
  end
  if not info then return nil end
  local r = {
    rank = tonumber(info.renownLevel) or 0,
    earned = tonumber(info.renownReputationEarned) or 0,
    need = tonumber(info.renownLevelThreshold) or 0,
    weekCap = tonumber(info.currentWeekProgressiveMaxLevel),
    maxRank = tonumber(info.maxLevel) or 14,
    week = tonumber(info.weekNumber),
  }
  if M.GetTotalReputationForRenownLevel then
    local ok, base = pcall(M.GetTotalReputationForRenownLevel, RANK_FACTION, r.rank)
    if ok and tonumber(base) then r.total = tonumber(base) + r.earned end
  end
  return r
end

local function ItemCount(id)
  local f = (C_Item and C_Item.GetItemCount) or GetItemCount
  if not f then return 0 end
  local ok, n = pcall(f, id, true)
  return (ok and tonumber(n)) or 0
end

function H.ReadMarks()
  local t = {}
  for _, m in ipairs(MARKS) do t[m.key] = ItemCount(m.id) end
  return t
end

local function Owned(id)
  if ItemCount(id) > 0 then return true end
  if IsEquippedItem then
    local ok, v = pcall(IsEquippedItem, id)
    if ok and v then return true end
  end
  return false
end

local function QuestTitle(id)
  local t
  if C_QuestLog and C_QuestLog.GetTitleForQuestID then
    local ok, v = pcall(C_QuestLog.GetTitleForQuestID, id); if ok then t = v end
  end
  if not t and QuestUtils_GetQuestName then
    local ok, v = pcall(QuestUtils_GetQuestName, id); if ok then t = v end
  end
  return (t and t ~= "") and t or nil
end

local function QuestDone(id)
  local f = (C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted) or IsQuestFlaggedCompleted
  if not f then return false end
  local ok, v = pcall(f, id)
  return ok and v and true or false
end

local function QuestInLog(id)
  if C_QuestLog and C_QuestLog.GetLogIndexForQuestID then
    local ok, v = pcall(C_QuestLog.GetLogIndexForQuestID, id)
    if ok and v and v > 0 then return true end
  end
  if GetQuestLogIndexByID then
    local ok, v = pcall(GetQuestLogIndexByID, id)
    if ok and v and v > 0 then return true end
  end
  return false
end

local function Side() return UnitFactionGroup("player") == "Horde" and "Horde" or "Alliance" end

---------------------------------------------------------------------------
-- Saved data
---------------------------------------------------------------------------

local db       -- AskPvPDB.chars[character]
local session = { start = time(), honor = 0, spent = 0, rp = 0, marks = {} }
local match    -- the battleground in progress, or the one just left (settling)
local last = {} -- last honor / rank total / marks read

local function CharKey()
  return (UnitName("player") or "?") .. "-" .. (GetRealmName and GetRealmName() or "")
end

local function DB()
  if db then return db end
  AskPvPDB = AskPvPDB or {}
  AskPvPDB.chars = AskPvPDB.chars or {}
  local k = CharKey()
  AskPvPDB.chars[k] = AskPvPDB.chars[k] or {}
  db = AskPvPDB.chars[k]
  db.matches = db.matches or {}   -- newest last, up to 100
  db.days = db.days or {}         -- ["2026-12-16"] = { honor, rp, matches, wins, secs }, last 60 days
  db.byMap = db.byMap or {}       -- [key] = { n, wins, honor, marks, rp, secs }
  H.RepairSplits(db)
  local cut = date("%Y-%m-%d", time() - 60 * 86400)
  for k in pairs(db.days) do if k < cut then db.days[k] = nil end end
  return db
end

-- Join match records that were one match cut in pieces (same map, the earlier piece has no
-- result, and the next one starts within 60 s of it ending).
function H.RepairSplits(d)
  local list, out, merged = d.matches, {}, 0
  for _, m in ipairs(list) do
    local prev = out[#out]
    if prev and prev.map == m.map and not prev.result and m.t and prev.t
      and m.t - (prev.t + (prev.secs or 0)) <= 60 and m.t >= prev.t then
      prev.secs = m.t + (m.secs or 0) - prev.t
      prev.honor = (prev.honor or 0) + (m.honor or 0)
      prev.rp = (prev.rp or 0) + (m.rp or 0)
      prev.marks = (prev.marks or 0) + (m.marks or 0)
      prev.result = m.result
      merged = merged + 1
      local b = d.byMap[m.key or m.map]
      if b then b.n = math.max(1, b.n - 1) end
      local day = d.days and d.days[date("%Y-%m-%d", m.t)]
      if day then day.matches = math.max(1, day.matches - 1) end
    else
      out[#out + 1] = m
    end
  end
  if merged > 0 then
    for i = #list, 1, -1 do list[i] = nil end
    for i, m in ipairs(out) do list[i] = m end
  end
  return merged
end

local function Today() return date("%Y-%m-%d") end
local function Day()
  local d = DB().days
  local k = Today()
  d[k] = d[k] or { honor = 0, rp = 0, matches = 0, wins = 0, secs = 0 }
  return d[k]
end

---------------------------------------------------------------------------
-- Tracking
---------------------------------------------------------------------------

local SETTLE = 25 -- seconds after leaving in which late honor/marks still count for that match

local function CurrentBG()
  local inInst, kind = IsInInstance()
  if inInst and kind == "pvp" then
    local name = GetInstanceInfo()
    return name or "Battleground"
  end
end

local function Refresh() if H.frame and H.frame:IsShown() then H.Update() end; H.UpdateMini() end

local function PerHour(honor, secs) return secs > 0 and Commas(honor / secs * 3600) or "?" end

local function FinishMatch()
  if not match or match.saved then return end
  match.saved = true
  local secs = (match.ended or time()) - match.start
  if secs < 60 and match.honor == 0 and match.marks == 0 and not match.result then match = nil; return end -- a blip, not a match
  local d = DB()
  local rec = {
    map = match.map, key = match.key, t = match.start, secs = secs,
    honor = match.honor, rp = match.rp, marks = match.marks, result = match.result, late = match.late,
  }
  table.insert(d.matches, rec)
  while #d.matches > 5000 do table.remove(d.matches, 1) end -- keep every match (about 0.5 MB at 5,000)
  local m = d.byMap[rec.key or rec.map] or { n = 0, wins = 0, honor = 0, marks = 0, rp = 0, secs = 0 }
  d.byMap[rec.key or rec.map] = m
  m.n, m.honor, m.rp, m.secs = m.n + 1, m.honor + rec.honor, m.rp + rec.rp, m.secs + rec.secs
  m.marks = m.marks + (rec.marks or 0)
  if rec.result == "win" then m.wins = m.wins + 1 end
  if rec.late then m.late, m.lateHonor = (m.late or 0) + 1, (m.lateHonor or 0) + rec.honor end
  local day = Day()
  day.matches, day.secs = day.matches + 1, day.secs + rec.secs
  if rec.result == "win" then day.wins = day.wins + 1 end
  if rec.honor > 0 or rec.marks > 0 then
    local res = rec.result == "win" and (S.GREEN .. "win|r") or rec.result == "loss" and (S.RED .. "loss|r") or "done"
    local full = m.n - (m.late or 0)
    local avg = rec.late and ", joined late" or (full > 1 and (", your %s average %s"):format(rec.key or rec.map,
      Commas((m.honor - (m.lateHonor or 0)) / full)) or "")
    Print(("%s %s: %s+%s honor points|r (%s/hour%s), +%s Rank Points, +%d marks, %s. /pvp matches for all."):format(rec.key or rec.map, res,
      S.GOLD, Commas(rec.honor), PerHour(rec.honor, rec.secs), avg, Commas(rec.rp), rec.marks or 0, Dur(rec.secs)))
  end
  match = nil
  Refresh()
end

-- Joined late: the battleground had been running over 3 minutes when you arrived (the gates
-- open about 2 minutes in). Such a match is kept but left out of honor-per-match averages.
local LATE_MS = 180000
local function CheckLate(m)
  if not GetBattlefieldInstanceRunTime then return end
  local ok, ms = pcall(GetBattlefieldInstanceRunTime)
  if ok and type(ms) == "number" and not (issecretvalue and issecretvalue(ms)) and ms > LATE_MS then
    m.late = true
  end
end

local function StartMatch(name)
  if match then FinishMatch() end
  local m = { map = name, key = MAP_KEY[name], start = time(), honor = 0, rp = 0, marks = 0 }
  match = m
  C_Timer.After(5, function() if match == m then CheckLate(m) end end)
end

local warned
local function CheckCap(honor, cap)
  if not honor then return end
  if honor >= cap then
    if warned ~= "cap" then warned = "cap"; Print(S.RED .. "Honor is at the cap (" .. Commas(cap) .. "). Anything more is lost: spend some first.|r") end
  elseif honor >= cap - 1500 then
    if not warned then warned = "near"; Print(S.GOLD .. ("Honor %s of %s: %s to the cap.|r"):format(Commas(honor), Commas(cap), Commas(cap - honor))) end
  else
    warned = nil
  end
end

local function Sample()
  local honor, cap = H.ReadHonor()
  if honor then
    if last.honor then
      local delta = honor - last.honor
      if delta > 0 then
        session.honor = session.honor + delta
        Day().honor = Day().honor + delta
        if match then match.honor = match.honor + delta end
      elseif delta < 0 then
        session.spent = session.spent - delta
      end
    end
    last.honor = honor
    CheckCap(honor, cap)
  end
  local r = H.ReadRank()
  if r and r.total then
    if last.rp and r.total > last.rp then
      local delta = r.total - last.rp
      session.rp = session.rp + delta
      Day().rp = Day().rp + delta
      if match then match.rp = match.rp + delta end
    end
    last.rp = r.total
  end
end

local function SampleMarks()
  local now = H.ReadMarks()
  if last.marks then
    for k, n in pairs(now) do
      local delta = n - (last.marks[k] or 0)
      if delta > 0 then
        session.marks[k] = (session.marks[k] or 0) + delta
        if match then match.marks = match.marks + delta end
      end
    end
  end
  last.marks = now
end

-- Forever briefly reports "not in a battleground" in the middle of a match (seen in
-- Warsong Gulch on Dec 16: one match was cut into 5 records a few seconds apart). So a match
-- only ends once you've been out for SETTLE seconds, and coming back to the same map before
-- that carries on the same match.
local function ZoneCheck()
  local bg = CurrentBG()
  if bg then
    if match and match.ended and not match.saved and match.map == bg and not match.result then
      match.ended = nil -- back in the same match
    elseif not match or match.ended then
      StartMatch(bg)
    end
  elseif match and not match.ended then
    match.ended = time()
    local m = match
    C_Timer.After(SETTLE, function()
      if match ~= m or not m.ended then return end -- came back, or already saved
      if CurrentBG() then m.ended = nil; return end
      Sample(); SampleMarks(); FinishMatch()
    end)
  end
end

-- Winner: 0 Horde, 1 Alliance (classic API); the scoreboard event fires through the match.
local function ScoreCheck()
  if not match or match.result or not GetBattlefieldWinner then return end
  local ok, w = pcall(GetBattlefieldWinner)
  if ok and w then
    local mine = (Side() == "Alliance") and 1 or 0
    match.result = (w == mine) and "win" or (w == 255 or w == 2) and "draw" or "loss"
  end
end

---------------------------------------------------------------------------
-- The plan: Premier Plate set
---------------------------------------------------------------------------

-- Averages from this character's own matches (per map), or a guess until there are some.
local function AvgHonorPerMatch()
  local n, h = 0, 0
  for _, m in pairs(DB().byMap) do n, h = n + m.n - (m.late or 0), h + m.honor - (m.lateHonor or 0) end
  if n >= 3 then return h / n, true end
  return 450, false
end

local function AvgMarksPerMatch(key)
  local m = DB().byMap[key]
  if m and m.n >= 3 and m.marks > 0 then return m.marks / m.n, true end
  return 2, false -- 3 for a win, 1 for a loss
end

function H.Plan(includeExtras)
  local honorLeft, marksNeed, pieces = 0, { AV = 0, AB = 0, WSG = 0, DI = 0 }, {}
  for _, p in ipairs(SET) do
    if p.core or includeExtras then
      local have = Owned(p.id) or (p.id == 272717 and Owned(GLOVE_SEAL.upgrade))
      pieces[#pieces + 1] = { p = p, have = have }
      if not have then
        honorLeft = honorLeft + p.honor
        marksNeed[p.mark] = marksNeed[p.mark] + p.marks
      end
    end
  end
  return honorLeft, marksNeed, pieces
end

---------------------------------------------------------------------------
-- Report text (window and /askah honor report)
---------------------------------------------------------------------------

local function Lines()
  local L = {}
  local function add(s) L[#L + 1] = s or "" end
  local function head(s) add(" "); add(S.BLUE .. s .. "|r") end
  Sample(); SampleMarks()
  local d = DB()

  -- Only what the game doesn't show you: totals for honor, rank, marks and reputation are
  -- in the game's own Currency, PvP and Reputation panels, so they aren't repeated here.
  local honor, cap = H.ReadHonor()
  head("Honor this session")
  if honor and honor >= cap - 1500 then
    add((honor >= cap and S.RED or S.GOLD) .. ("%s to the honor cap: spend some.|r"):format(Commas(math.max(0, cap - honor))))
  end
  local secs = time() - session.start
  local rate = secs > 60 and session.honor / secs * 3600 or 0
  add(("%s+%s|r honor points in %s (%s%s/hour|r)%s"):format(S.GREEN, Commas(session.honor), Dur(secs), S.GOLD,
    Commas(rate), session.spent > 0 and (", spent " .. Commas(session.spent)) or ""))
  local day = Day()
  add(("Today: +%s honor points, +%s Rank Points, %d matches (%d won)"):format(Commas(day.honor), Commas(day.rp), day.matches, day.wins))
  if match then
    add(("%sNow: %s|r  +%s honor points, +%s Rank Points, +%d marks, %s"):format(S.GOLD, match.map, Commas(match.honor), Commas(match.rp),
      match.marks, Dur(time() - match.start)))
  end

  local r = H.ReadRank()
  if session.rp > 0 then add("+" .. Commas(session.rp) .. " Rank Points this session") end
  local marks = H.ReadMarks()

  -- Set plan
  local honorLeft, need, pieces = H.Plan(AskPvPDB.extras)
  head("Premier Plate set (no rank needed, level 55)")
  for _, it in ipairs(pieces) do
    local p = it.p
    if it.have then
      add(("  %s%s|r  %s  %sowned|r"):format(S.GREEN, p.slot, p.name, S.GREEN))
    else
      local ok = (honor or 0) >= p.honor and (marks[p.mark] or 0) >= p.marks
      add(("  %s%s|r  %s  %s honor + %d %s%s"):format(S.GOLD, p.slot, p.name, Commas(p.honor), p.marks, p.mark,
        ok and (S.GREEN .. "  can buy now|r") or ""))
    end
  end
  if honorLeft == 0 then
    add(S.GREEN .. "Set done." .. "|r")
  else
    local short = math.max(0, honorLeft - (honor or 0))
    local per, real = AvgHonorPerMatch()
    add(("Still to buy: %s%s honor|r (you have %s; %s more to earn)"):format(S.GOLD, Commas(honorLeft), Commas(honor or 0), Commas(short)))
    local mparts = {}
    for _, m in ipairs(MARKS) do
      local miss = math.max(0, need[m.key] - (marks[m.key] or 0))
      if need[m.key] > 0 then
        local avg = AvgMarksPerMatch(m.key)
        mparts[#mparts + 1] = ("%s %d/%d%s"):format(m.key, math.min(marks[m.key] or 0, need[m.key]), need[m.key],
          miss > 0 and (" (~" .. math.ceil(miss / avg) .. " games)") or S.GREEN .. " ok|r")
      end
    end
    add("Marks: " .. table.concat(mparts, ", "))
    if short > 0 then
      local est = ("About %d more matches at %s honor each%s"):format(math.ceil(short / per), Commas(per), real and "" or " (a guess until you've played 3)")
      if rate > 0 then est = est .. (", or %s at this session's pace"):format(Dur(short / rate * 3600)) end
      add(S.MUTED .. est .. ".|r")
    end
    if honorLeft > cap then add(S.MUTED .. "The set costs more than the honor cap: buy pieces as you go.|r") end
  end
  local rk = r and r.rank or 0
  add(S.MUTED .. ("Epic step: %s (%s honor, rank %d) upgrades the gauntlets to Lieutenant Commander's.%s|r"):format(
    GLOVE_SEAL.name, Commas(GLOVE_SEAL.honor), GLOVE_SEAL.rank, rk >= GLOVE_SEAL.rank and "" or (" You're rank " .. rk .. ".")))

  -- Weekly quests
  head("Field of Honor weekly quests (Wizzik Dustfizz, Gadgetzan 51.8, 27.2)")
  local shown = 0
  for id = JOURNEY_FIRST, JOURNEY_LAST do
    local done, inLog = QuestDone(id), QuestInLog(id)
    local title = QuestTitle(id)
    if done or inLog or title then
      shown = shown + 1
      add(("  %s  %s"):format(done and (S.GREEN .. "done|r") or inLog and (S.GOLD .. "in your log|r") or (S.MUTED .. "not done|r"),
        title or ("quest " .. id)))
    end
  end
  if shown == 0 then add(S.MUTED .. "  None seen yet. Level 60; each pays 300 honor and 500 Rank Points.|r") end
  if r and r.week then add(S.MUTED .. ("  Season week %d: weeks you missed stay open.|r"):format(r.week)) end

  add(" "); add(S.MUTED .. "Honor per match and your match history: the Matches tab.|r")
  return L
end

---------------------------------------------------------------------------
-- Matches tab: per battleground and per match (honor per match and per hour,
-- Rank Points, marks, length, result). The game's scoreboard shows one match at a
-- time and never per hour or across matches.
---------------------------------------------------------------------------

function H.HistoryLines()
  local L = {}
  local function add(s) L[#L + 1] = s or "" end
  local d = DB()
  add(S.BLUE .. "All time, per battleground|r")
  local any, tot = false, { n = 0, wins = 0, honor = 0, rp = 0, marks = 0, secs = 0, late = 0, lateHonor = 0 }
  for _, m in ipairs(MARKS) do
    local b = d.byMap[m.key]
    if b and b.n > 0 then
      any = true
      for k in pairs(tot) do tot[k] = tot[k] + (b[k] or 0) end
      add(("%s%s|r  %d games, %d%% won"):format(S.GOLD, m.name, b.n, math.floor(b.wins * 100 / b.n + 0.5)))
      local full = b.n - (b.late or 0)
      local perMatch = full > 0 and Commas((b.honor - (b.lateHonor or 0)) / full) or "-"
      add(("   %s honor points/match, %s honor points/hour, %s RP/match, %.1f marks/match, %s per match"):format(
        perMatch, PerHour(b.honor, b.secs), Commas((b.rp or 0) / b.n), b.marks / b.n, Dur(b.secs / b.n)))
      if (b.late or 0) > 0 then
        add(S.MUTED .. ("   %d joined late: left out of honor points/match (still in honor points/hour).|r"):format(b.late))
      end
    end
  end
  if not any then
    add(S.MUTED .. "No matches recorded yet. Each battleground you finish is saved here.|r")
    return L
  end
  local totFull = tot.n - tot.late
  add(("%sAll|r  %d games, %d%% won, %s honor points/match, %s honor points/hour"):format(S.GOLD, tot.n,
    math.floor(tot.wins * 100 / tot.n + 0.5), totFull > 0 and Commas((tot.honor - tot.lateHonor) / totFull) or "-",
    PerHour(tot.honor, tot.secs)))
  local first = d.matches[1] and d.matches[1].t
  add(("   %s honor points, %s Rank Points and %d marks from battlegrounds, %s played%s"):format(Commas(tot.honor), Commas(tot.rp),
    tot.marks, Dur(tot.secs), first and (" since " .. date("%m/%d/%Y", first)) or ""))
  local best, bestRate
  for _, m in ipairs(MARKS) do
    local b = d.byMap[m.key]
    if b and b.n >= 3 and b.secs > 0 and (not bestRate or b.honor / b.secs > bestRate) then best, bestRate = m.name, b.honor / b.secs end
  end
  if best then add(S.GREEN .. ("Best honor points per hour so far: %s.|r"):format(best)) end

  -- Today
  local day = Day()
  if day.matches > 0 then
    add(" "); add(S.BLUE .. "Today|r")
    add(("%d matches (%d won), +%s honor points, +%s RP, %s honor points/hour in battlegrounds"):format(day.matches, day.wins,
      Commas(day.honor), Commas(day.rp), PerHour(day.honor, day.secs)))
  end

  add(" "); add(S.BLUE .. ("Every match (%d), newest first|r"):format(#d.matches))
  add(S.MUTED .. "date  map  result  honor pts  pts/hour  RP  marks  length|r")
  for i = #d.matches, 1, -1 do
    local m = d.matches[i]
    local res = m.result == "win" and (S.GREEN .. "Win|r") or m.result == "loss" and (S.RED .. "Loss|r") or "-"
    add(("%s  %s  %s  %s+%s|r  %s/h  +%s  +%d  %s%s"):format(date("%m/%d %H:%M", m.t), m.key or m.map, res, S.GOLD,
      Commas(m.honor), PerHour(m.honor, m.secs), Commas(m.rp or 0), m.marks or 0, Dur(m.secs),
      m.late and (S.MUTED .. "  joined late|r") or ""))
  end
  return L
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function Build()
  local f = CreateFrame("Frame", "AskPvPWindow", UIParent, S.Template())
  f:SetSize(560, 600)
  f:SetPoint("CENTER", 220, 0)
  f:SetFrameStrata("HIGH")
  f:SetMovable(true); f:EnableMouse(true); f:SetClampedToScreen(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  tinsert(UISpecialFrames, "AskPvPWindow")
  S.Skin(f, "AskPvP |cffffffffHonor|r", 34)

  local sf = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
  sf:SetPoint("TOPLEFT", 12, -70); sf:SetPoint("BOTTOMRIGHT", -32, 36)

  -- Tabs: Honor, then one per battleground guide.
  local tabs = { { "honor", "Honor" }, { "history", "Matches" } }
  if ns.Guide then for _, k in ipairs(ns.Guide.ORDER) do tabs[#tabs + 1] = { k, k } end end
  f.tabs = {}
  for i, t in ipairs(tabs) do
    local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    local wide = (i <= 2)
    b:SetSize(wide and 70 or 52, 22)
    b:SetPoint("TOPLEFT", 12 + (i <= 2 and (i - 1) * 74 or 148 + (i - 3) * 56), -40)
    b:SetText(t[2])
    b:SetScript("OnClick", function() H.mode = t[1]; H.Update() end)
    b.mode = t[1]
    f.tabs[#f.tabs + 1] = b
  end
  local child = CreateFrame("Frame", nil, sf)
  child:SetSize(510, 10)
  sf:SetScrollChild(child)
  local text = child:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  text:SetPoint("TOPLEFT"); text:SetWidth(510)
  text:SetJustifyH("LEFT"); text:SetJustifyV("TOP")
  text:SetSpacing(2)
  f.text, f.child = text, child

  local foot = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  foot:SetPoint("BOTTOMLEFT", 14, 14)
  foot:SetText("/pvp help for all commands")

  f:SetScript("OnShow", function() H.Update() end)
  local acc = 0
  f:SetScript("OnUpdate", function(_, e)
    acc = acc + e
    if acc > 5 then acc = 0; H.Update() end
  end)
  H.frame = f
  return f
end

function H.Update()
  local f = H.frame
  if not f then return end
  if not H.mode then
    local k = CurrentBG() and ns.Timers and ns.Timers.state.key
    H.mode = (k and ns.Guide and ns.Guide.BG[k]) and k or "honor"
  end
  for _, b in ipairs(f.tabs or {}) do
    if b.mode == H.mode then b:LockHighlight() else b:UnlockHighlight() end
  end
  local lines
  if H.mode == "history" then lines = H.HistoryLines()
  elseif H.mode == "honor" or not ns.Guide then lines = Lines()
  else lines = ns.Guide.Lines(H.mode) end
  f.text:SetText(table.concat(lines, "\n"))
  f.child:SetHeight(f.text:GetStringHeight() + 10)
end

function H.Toggle()
  local f = H.frame or Build()
  if f:IsShown() then f:Hide() else f:Show() end
end

---------------------------------------------------------------------------
-- Mini bar: one line you can leave on screen (in battlegrounds by default)
---------------------------------------------------------------------------

local mini
local function MiniMode() return AskPvPDB and AskPvPDB.mini or "off" end -- off unless /pvp mini on|bg

function H.UpdateMini()
  local mode = MiniMode()
  local want = mode == "on" or (mode == "bg" and (CurrentBG() ~= nil or (ns.Timers and ns.Timers.Queued())))
  if not want then if mini then mini:Hide() end return end
  if not mini then
    mini = CreateFrame("Button", "AskPvPMini", UIParent, S.Template())
    mini:SetSize(360, 22)
    mini:SetPoint("TOP", 0, -120)
    mini:SetMovable(true); mini:EnableMouse(true); mini:SetClampedToScreen(true)
    mini:RegisterForDrag("LeftButton")
    mini:SetScript("OnDragStart", mini.StartMoving)
    mini:SetScript("OnDragStop", mini.StopMovingOrSizing)
    mini:SetScript("OnClick", H.Toggle)
    if mini.SetBackdrop then
      mini:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })
      mini:SetBackdropColor(0.05, 0.05, 0.07, 0.7)
    end
    mini.text = mini:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    mini.text:SetPoint("CENTER")
  end
  local honor, cap = H.ReadHonor()
  local secs = time() - session.start
  local rate = secs > 60 and session.honor / secs * 3600 or 0
  local s = ("Honor %s%s|r/%s  +%s (%s/h)"):format(honor and honor >= cap - 1500 and S.GOLD or S.TEXT, Commas(honor or 0),
    Commas(cap), Commas(session.honor), Commas(rate))
  if match then s = s .. ("  |  this game +%s, %d marks"):format(Commas(match.honor), match.marks) end
  local q = ns.Timers and ns.Timers.QueueText()
  if q then s = s .. "  |  " .. q end
  mini.text:SetText(s)
  mini:SetWidth(mini.text:GetStringWidth() + 20)
  mini:Show()
end

---------------------------------------------------------------------------
-- Slash: /pvp, /honor, /askpvp
---------------------------------------------------------------------------

function H.Slash(rest)
  local v = strtrim((rest or ""):lower())
  if v == "" then H.mode = nil; H.Toggle()
  elseif v == "mini" or v:match("^mini%s") then
    local m = v:match("^mini%s+(%S+)")
    if m == "on" or m == "off" or m == "bg" then AskPvPDB.mini = m end
    Print("honor bar: " .. MiniMode() .. "  (on = always, bg = in battlegrounds and queues, off)")
    H.UpdateMini()
  elseif v:match("^guide") and ns.Guide then
    local k = (v:match("^guide%s+(%S+)") or ""):upper()
    if not ns.Guide.BG[k] then k = (ns.Timers and ns.Timers.state.key) or "WSG" end
    if not ns.Guide.BG[k] then k = "WSG" end
    H.mode = k
    local f = H.frame or Build()
    if f:IsShown() then H.Update() else f:Show() end
  elseif v:match("^minimap") and ns.MinimapSlash then
    ns.MinimapSlash(v:match("^minimap%s*(%S*)"))
  elseif v == "matches" or v == "history" then
    H.mode = "history"
    local f = H.frame or Build()
    if f:IsShown() then H.Update() else f:Show() end
  elseif v == "rates" and ns.Timers then
    ns.Print("scoring measured in your matches:")
    ns.Timers.PrintRates()
  elseif v:match("^timers") and ns.Timers then
    ns.Timers.Slash(v:match("^timers%s*(.*)$"))
  elseif v == "extras" then
    AskPvPDB.extras = not AskPvPDB.extras
    Print("set plan " .. (AskPvPDB.extras and "includes" or "leaves out") .. " the Premier Plate wristguards and girdle.")
    Refresh()
  elseif v == "reset" then
    session = { start = time(), honor = 0, spent = 0, rp = 0, marks = {} }
    Print("honor session restarted.")
    Refresh()
  elseif v == "report" then
    for _, l in ipairs(Lines()) do if l ~= " " then print(l) end end
  else
    Print("commands:")
    print("   |cffffd200/pvp|r  honor pace, set plan, weekly quests, match history")
    print("   |cffffd200/pvp matches|r  honor per match and per hour, by battleground, and every match")
    print("   |cffffd200/pvp mini on|off|bg|r  a small honor-per-hour bar (off by default)")
    print("   |cffffd200/pvp guide [wsg|ab|di|av]|r  how to win, the plan, your job as Arms")
    print("   |cffffd200/pvp timers on|off|lock|unlock|test|r  capture, flag respawn and win timers (plan on|off: also show the plan on screen at the gates)")
    print("   |cffffd200/pvp minimap on|off|r  the minimap button (hover: plan, click: guide)")
    print("   |cffffd200/pvp rates|r  Arathi Basin / Darkspear Islands scoring measured from your matches")
    print("   |cffffd200/pvp extras|r  add wristguards and girdle to the set plan")
    print("   |cffffd200/pvp reset|r  restart this session's honor count")
    print("   |cffffd200/pvp report|r  the window's text in chat")
  end
end

SLASH_ASKPVP1 = "/pvp"
SLASH_ASKPVP2 = "/honor"
SLASH_ASKPVP3 = "/askpvp"
SlashCmdList.ASKPVP = H.Slash

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------

local ev = CreateFrame("Frame")
local function Reg(e) pcall(ev.RegisterEvent, ev, e) end
for _, e in ipairs({ "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "CURRENCY_DISPLAY_UPDATE",
  "BAG_UPDATE_DELAYED", "UPDATE_BATTLEFIELD_SCORE", "UPDATE_FACTION", "QUEST_TURNED_IN",
  "MAJOR_FACTION_RENOWN_LEVEL_CHANGED", "PLAYER_LOGOUT", "UPDATE_BATTLEFIELD_STATUS" }) do Reg(e) end

local pending
local function Soon()
  if pending then return end
  pending = true
  C_Timer.After(0.5, function() pending = nil; Sample(); Refresh() end)
end

ev:SetScript("OnEvent", function(_, e)
  if e == "PLAYER_LOGIN" then
    DB()
    session.start = time()
    Sample(); SampleMarks()
    -- Rank and honor can arrive a moment after login.
    C_Timer.After(5, function() if not last.honor then Sample() end; if not last.rp then Sample() end end)
  elseif e == "PLAYER_ENTERING_WORLD" or e == "ZONE_CHANGED_NEW_AREA" then
    ZoneCheck(); Refresh()
  elseif e == "BAG_UPDATE_DELAYED" then
    SampleMarks(); Refresh()
  elseif e == "UPDATE_BATTLEFIELD_SCORE" then
    ScoreCheck()
  elseif e == "UPDATE_BATTLEFIELD_STATUS" then
    H.UpdateMini()
  elseif e == "PLAYER_LOGOUT" then
    if match then match.ended = match.ended or time(); FinishMatch() end
  else
    Soon()
  end
end)

-- Keep the mini bar's numbers moving in a battleground.
C_Timer.NewTicker(5, function() if mini and (mini:IsShown() or MiniMode() ~= "off") then H.UpdateMini() end end)
