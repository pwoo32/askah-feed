-- Timers.lua (AskPvP)
-- Battleground timers. Does nothing outside battlegrounds except read the queue.
--   Gates       the game's own countdown (START_TIMER, PvP begin timer)
--   Captures    a bar per base / tower / graveyard being taken, in the attacker's color.
--               Read from the map's icons (C_AreaPoiInfo): an icon that turns to a faction's
--               "being captured" picture starts the map's capture time. WoW: Forever:
--               Arathi Basin and Darkspear Islands 60 s, Alterac Valley 5 min.
--               Joined mid-capture: the game's own seconds left if it gives them, else the
--               bar says "taking" with no countdown (never a guessed time).
--   Win clock   Arathi Basin / Darkspear Islands: each side's points per second, measured
--               from the score bar, and who reaches the max first and when.
--   Queue       time in queue and the game's estimate; when it pops, how long you have to enter.
-- Forever hides some values in battlegrounds (issecretvalue); every read skips those.
local _, ns = ...
local T = {}
ns.Timers = T
local S = ns.Style

local CAP_TIME = { AB = 60, DI = 60, AV = 300 }
local MAP_KEY = {
  ["Alterac Valley"] = "AV", ["Arathi Basin"] = "AB", ["Warsong Gulch"] = "WSG", ["Darkspear Islands"] = "DI",
}
-- Map icon (textureIndex) of a point being captured -> side taking it. These are the game's
-- standard battleground icons (the same ones the Capping addon has used for years).
local CONTESTED = {
  [4] = "A", [14] = "H",      -- graveyard
  [9] = "A", [12] = "H",      -- tower / bunker
  [17] = "A", [19] = "H",     -- mine
  [22] = "A", [24] = "H",     -- lumber mill
  [27] = "A", [29] = "H",     -- blacksmith
  [32] = "A", [34] = "H",     -- farm
  [37] = "A", [39] = "H",     -- stables
  [137] = "A", [139] = "H", [142] = "A", [144] = "H", [147] = "A", [149] = "H", [152] = "A", [154] = "H",
  [208] = "A", [209] = "H", [213] = "A", [214] = "H", -- Darkspear Islands: market, ruins
  [218] = "A", [219] = "H",                          -- Darkspear Islands: shrine
}
local SHORT = {
  ["Dun Baldar North Bunker"] = "DBN", ["Dun Baldar South Bunker"] = "DBS", ["Icewing Bunker"] = "IWB",
  ["Stonehearth Bunker"] = "SHB", ["Iceblood Tower"] = "IBT", ["Tower Point"] = "TP",
  ["East Frostwolf Tower"] = "EFW", ["West Frostwolf Tower"] = "WFW",
  ["Stormpike Aid Station"] = "Aid", ["Stormpike Graveyard"] = "SPGY", ["Stonehearth Graveyard"] = "SHGY",
  ["Snowfall Graveyard"] = "SFGY", ["Iceblood Graveyard"] = "IBGY", ["Frostwolf Graveyard"] = "FWGY",
  ["Frostwolf Relief Hut"] = "RH",
  ["Lumber Mill"] = "LM", ["Blacksmith"] = "BS", ["Gold Mine"] = "GM", ["Stables"] = "ST", ["Farm"] = "Farm",
}
local COLOR = { A = { 0.25, 0.5, 0.95 }, H = { 0.85, 0.2, 0.15 }, G = { 0.85, 0.7, 0.25 } }
local SIDE_NAME = { A = "Alliance", H = "Horde" }

local function Secret(v) return issecretvalue and issecretvalue(v) end
local function MMSS(s)
  s = math.max(0, math.floor(s + 0.5))
  return ("%d:%02d"):format(math.floor(s / 60), s % 60)
end
local function Opt() AskPvPDB = AskPvPDB or {}; AskPvPDB.timers = AskPvPDB.timers or {}; return AskPvPDB.timers end

local state = { key = nil, live = {}, calm = {}, owner = {}, gate = 0, hist = { A = {}, H = {} } }
T.state = state

local function MapKey()
  local inInst, kind = IsInInstance()
  if not (inInst and kind == "pvp") then return nil end
  local name = GetInstanceInfo()
  return MAP_KEY[name] or "?"
end

-- Base owner from the map point's description ("Alliance Controlled", "Horde Controlled", "... In Conflict").
local function OwnerOf(desc)
  if type(desc) ~= "string" or Secret(desc) then return "N" end
  local d = desc:lower()
  if d:find("conflict") or d:find("assault") or d:find("contest") then return "C" end
  if d:find("horde") then return "H" end
  if d:find("alliance") then return "A" end
  return "N"
end

local function MatchOver()
  if not GetBattlefieldWinner then return false end
  local ok, w = pcall(GetBattlefieldWinner)
  return ok and w ~= nil and not Secret(w)
end

---------------------------------------------------------------------------
-- Captures
---------------------------------------------------------------------------

function T.Scan(now)
  now = now or GetTime()
  local cap = CAP_TIME[state.key or ""]
  if not cap or MatchOver() then wipe(state.live); return end
  if not (C_Map and C_AreaPoiInfo) then return end
  local ok, ui = pcall(C_Map.GetBestMapForUnit, "player")
  if not (ok and ui) then return end
  local okA, ids = pcall(C_AreaPoiInfo.GetAreaPOIForMap, ui)
  if not (okA and type(ids) == "table") then return end -- a failed read keeps the bars we have
  local seen, read = {}, {}
  for _, id in ipairs(ids) do
    local okD, p = pcall(C_AreaPoiInfo.GetAreaPOIInfo, ui, id)
    if okD and type(p) == "table" and type(p.name) == "string" and not Secret(p.name)
      and type(p.textureIndex) == "number" and not Secret(p.textureIndex) then
      read[p.name] = true
      local side = CONTESTED[p.textureIndex]
      state.owner[p.name] = side and "C" or OwnerOf(p.description)
      if not side then
        state.calm[p.name] = true
      else
        seen[p.name] = true
        local t = state.live[p.name]
        local function gameLeft()
          if not C_AreaPoiInfo.GetAreaPOISecondsLeft then return nil end
          local okL, s = pcall(C_AreaPoiInfo.GetAreaPOISecondsLeft, id)
          if okL and type(s) == "number" and not Secret(s) and s > 0 and s <= cap + 5 then return s end
        end
        if t and t.side == side and not t.ends then
          local s = gameLeft(); if s then t.ends = now + s end
        end
        if not t or t.side ~= side then
          local left = gameLeft()
          local sawStart = left or state.calm[p.name] or t
          state.live[p.name] = { side = side, name = SHORT[p.name] or p.name, total = cap,
            ends = sawStart and (now + (left or cap)) or nil }
        end
      end
    end
  end
  -- Only a point read this time and no longer contested has ended.
  for name in pairs(state.live) do
    if read[name] and not seen[name] then state.live[name] = nil end
  end
end

---------------------------------------------------------------------------
-- Score and win clock (bases maps)
---------------------------------------------------------------------------

local function ReadScore()
  local W = C_UIWidgetManager
  if not (W and W.GetTopCenterWidgetSetID and W.GetAllWidgetsBySetID and W.GetDoubleStatusBarWidgetVisualizationInfo) then return nil end
  local okS, set = pcall(W.GetTopCenterWidgetSetID)
  if not (okS and set) then return nil end
  local okW, ws = pcall(W.GetAllWidgetsBySetID, set)
  for _, w in ipairs(okW and type(ws) == "table" and ws or {}) do
    local okX, vi = pcall(W.GetDoubleStatusBarWidgetVisualizationInfo, w.widgetID)
    if okX and type(vi) == "table" and vi.leftBarMax and not (Secret(vi.leftBarValue) or Secret(vi.rightBarValue) or Secret(vi.leftBarMax)) then
      return tonumber(vi.leftBarValue) or 0, tonumber(vi.rightBarValue) or 0, tonumber(vi.leftBarMax) or 0
    end
  end
end

local WINDOW = 45 -- seconds of score history used for the rate
local function Rate(h, now)
  -- oldest sample at least 15 s old, within the window
  local first
  for _, s in ipairs(h) do if now - s[1] <= WINDOW then first = s; break end end
  local last = h[#h]
  if not first or not last or last[1] - first[1] < 15 then return nil end
  local r = (last[2] - first[2]) / (last[1] - first[1])
  return r >= 0 and r or nil
end

function T.WinClock(now)
  if state.key ~= "AB" and state.key ~= "DI" then return nil end
  local a, h, max = ReadScore()
  if not a or not max or max <= 0 then return nil end
  for side, v in pairs({ A = a, H = h }) do
    local list = state.hist[side]
    local lastS = list[#list]
    if not lastS or lastS[2] ~= v then list[#list + 1] = { now, v }; T.Learn(side, v, now) end
    if v < (lastS and lastS[2] or 0) then wipe(list); list[1] = { now, v } end -- a new match
    while #list > 2 and now - list[1][1] > WINDOW + 30 do table.remove(list, 1) end
  end
  local rA, rH = Rate(state.hist.A, now), Rate(state.hist.H, now)
  state.score = { A = a, H = h, max = max, rA = rA, rH = rH }
  -- The score itself is on the game's own bar: only the prediction goes here.
  local s
  if rA and rH and (rA > 0 or rH > 0) then
    local tA = rA > 0 and (max - a) / rA or math.huge
    local tH = rH > 0 and (max - h) / rH or math.huge
    local win = tA < tH and "A" or "H"
    local t = math.min(tA, tH)
    if t < math.huge then
      local mine = UnitFactionGroup("player") == "Horde" and "H" or "A"
      local col = (win == mine) and S.GREEN or S.RED
      s = ("%s%s win in %s|r"):format(col, SIDE_NAME[win], MMSS(t))
    end
  end
  return s
end

---------------------------------------------------------------------------
-- Learning the real scoring from your own matches. No site or API publishes Darkspear
-- Islands' points per tick or flag value, and Arathi Basin's are Classic's (unconfirmed on
-- Forever), so every score change is saved by map and bases held:
--   AskPvPDB.rates[map][bases] = { pts, secs, n, flags = { points of each flag run } }
-- After 5 ticks at a base count, the hints use these instead of the built-in numbers.
---------------------------------------------------------------------------

local function Held()
  local held = { A = 0, H = 0 }
  for _, o in pairs(state.owner) do if held[o] then held[o] = held[o] + 1 end end
  return held
end

local function Learned(key, k)
  AskPvPDB = AskPvPDB or {}
  AskPvPDB.rates = AskPvPDB.rates or {}
  AskPvPDB.rates[key] = AskPvPDB.rates[key] or {}
  local L = AskPvPDB.rates[key][k]
  if not L then L = { pts = 0, secs = 0, n = 0, flags = {} }; AskPvPDB.rates[key][k] = L end
  return L
end

local FLAG_RESPAWN = 20 -- Darkspear Islands flag respawn (client data)
state.lc = { A = nil, H = nil }
function T.Learn(side, v, now)
  local key = state.key
  if key ~= "AB" and key ~= "DI" then return end
  local k = Held()[side]
  local lc = state.lc[side]
  if lc and v > lc.v and lc.k == k and k > 0 and now - lc.t <= 30 then
    local d, dt = v - lc.v, now - lc.t
    local L = Learned(key, k)
    local typical = L.n >= 3 and L.pts / L.n or nil
    if key == "DI" and d >= 40 and (not typical or d > typical * 3) then
      table.insert(L.flags, d)
      while #L.flags > 30 do table.remove(L.flags, 1) end
      state.flagAt = now + FLAG_RESPAWN
    elseif not typical or d <= typical * 3 then
      L.pts, L.secs, L.n = L.pts + d, L.secs + dt, L.n + 1
    end
  end
  state.lc[side] = { t = now, v = v, k = k }
end

-- Measured points per second at k bases, or nil before 5 ticks.
function T.LearnedRate(key, k)
  local r = AskPvPDB and AskPvPDB.rates and AskPvPDB.rates[key] and AskPvPDB.rates[key][k]
  if r and r.n >= 5 and r.secs > 0 then return r.pts / r.secs, r end
end

function T.FlagValue(key, k)
  local r = AskPvPDB and AskPvPDB.rates and AskPvPDB.rates[key] and AskPvPDB.rates[key][k]
  if not (r and r.flags and #r.flags > 0) then return nil end
  local sum = 0
  for _, f in ipairs(r.flags) do sum = sum + f end
  return sum / #r.flags, #r.flags
end

-- /pvp rates: what has been measured so far.
function T.PrintRates()
  local any = false
  for _, key in ipairs({ "AB", "DI" }) do
    local t = AskPvPDB and AskPvPDB.rates and AskPvPDB.rates[key]
    for k = 1, 5 do
      local r = t and t[k]
      if r and r.n > 0 then
        any = true
        local line = ("%s, %d bases: %d ticks, %.1f points per tick, one every %.1f s (%.2f/s)"):format(key, k, r.n,
          r.pts / r.n, r.secs / r.n, r.secs > 0 and r.pts / r.secs or 0)
        local fv, fn = T.FlagValue(key, k)
        if fv then line = line .. (", flag %d (%d runs)"):format(fv, fn) end
        print("   " .. line)
      end
    end
  end
  if not any then ns.Print("no scores measured yet: play an Arathi Basin or Darkspear Islands match.") end
end

-- What wins from here (Arathi Basin / Darkspear Islands). Needs the score and owners.
-- Arathi Basin: Classic's points per second for 0-5 bases, scaled to what we measure this match.
-- Darkspear Islands: no published rates, so until measured, points per base are taken as even;
-- flag runs are added as a second path once a flag capture has been measured.
local AB_RATE = { [0] = 0, 10 / 12, 10 / 9, 10 / 6, 10 / 3, 30 }
local BASES = { AB = 5, DI = 4 }
-- Darkspear Islands: flag runs needed to win while holding only "have" bases.
-- Uses the measured flag value; each run takes at least a respawn plus a carry (about 60 s).
local FLAG_RUN_SECS = 60
local function FlagPath(sc, mine, them, have, n, rate)
  local fv = T.FlagValue("DI", have)
  if not fv then
    for k = 1, 4 do fv = fv or T.FlagValue("DI", k) end
  end
  local rt = rate(n - have)
  local theirT = (rt and rt > 0) and (sc.max - sc[them]) / rt or math.huge
  local S = ns.Style
  if not fv or fv <= 0 then
    return " " .. S.GOLD .. ("Or hold %d and run flags: AskPvP will count how many once it has seen a flag capture.|r"):format(have)
  end
  local r = rate(have) or 0
  for f = 1, 5 do
    local left = sc.max - sc[mine] - f * fv
    local t = left <= 0 and f * FLAG_RUN_SECS or math.max(left / math.max(r, 0.0001), f * FLAG_RUN_SECS)
    if r <= 0 and left > 0 then t = math.huge end
    if t < theirT then
      return " " .. S.GOLD .. ("Or hold %d + %d flag run%s wins (flag worth about %d).|r"):format(have, f, f > 1 and "s" or "", math.floor(fv))
    end
  end
  return ""
end

function T.Hint()
  local sc, n = state.score, BASES[state.key or ""]
  if not sc or not n then return nil end
  local mine = UnitFactionGroup("player") == "Horde" and "H" or "A"
  local them = mine == "A" and "H" or "A"
  local held = Held()
  local measured = true
  local function rate(k)
    if k <= 0 then return 0 end
    local lr = T.LearnedRate(state.key, k)
    if lr then return lr end
    measured = false
    if state.key == "AB" then
      local base = AB_RATE[k] or 0
      local m, mh = sc["r" .. mine], held[mine]
      if m and m > 0 and mh > 0 and AB_RATE[mh] > 0 then base = base * (m / AB_RATE[mh]) end
      return base
    end
    local per
    if sc["r" .. mine] and held[mine] > 0 then per = sc["r" .. mine] / held[mine]
    elseif sc["r" .. them] and held[them] > 0 then per = sc["r" .. them] / held[them] end
    return per and per * k or nil
  end
  if not rate(1) or rate(1) <= 0 then return nil end
  local need
  for k = 1, n do
    local mineT = (sc.max - sc[mine]) / rate(k)
    local rt = rate(n - k)
    local theirT = (rt and rt > 0) and (sc.max - sc[them]) / rt or math.huge
    if mineT < theirT then need = k; break end
  end
  local S = ns.Style
  local have = held[mine]
  if not need then return S.RED .. "Even holding all bases you'd lose on points now: fight for kills and the flag.|r" end
  local est = (not measured and state.key == "DI") and " (estimate until your matches teach it the rates)" or ""
  local fv = state.key == "DI" and T.FlagValue("DI", have)
  if fv then est = est .. (". A flag run is worth about %d now"):format(fv) end
  if have >= need then
    local spare = have - need
    return S.GREEN .. ("You hold %d, you need %d to win%s. %s|r"):format(have, need, est,
      spare > 0 and ("You can lose " .. spare .. " and still win.") or "Defend what you have.")
  end
  local line = S.GOLD .. ("You hold %d; take %d more (hold %d) to win%s.|r"):format(have, need - have, need, est)
  if state.key == "DI" and have > 0 then line = line .. FlagPath(sc, mine, them, have, n, rate) end
  return line
end

---------------------------------------------------------------------------
-- Queue
---------------------------------------------------------------------------

local MAX_BF = 3
function T.Queued()
  if not GetBattlefieldStatus then return false end
  for i = 1, (GetMaxBattlefieldID and GetMaxBattlefieldID() or MAX_BF) do
    local ok, status = pcall(GetBattlefieldStatus, i)
    if ok and (status == "queued" or status == "confirm") then return true end
  end
  return false
end

function T.QueueText()
  if not GetBattlefieldStatus then return nil end
  local parts = {}
  for i = 1, (GetMaxBattlefieldID and GetMaxBattlefieldID() or MAX_BF) do
    local ok, status, map = pcall(GetBattlefieldStatus, i)
    if ok and type(map) == "string" and not Secret(map) then
      local key = MAP_KEY[map] or map
      if status == "queued" then
        local waited = GetBattlefieldTimeWaited and tonumber(GetBattlefieldTimeWaited(i)) or 0
        local est = GetBattlefieldEstimatedWaitTime and tonumber(GetBattlefieldEstimatedWaitTime(i)) or 0
        parts[#parts + 1] = ("%s queue %s%s"):format(key, MMSS(waited / 1000), est > 0 and (" (est " .. MMSS(est / 1000) .. ")") or "")
      elseif status == "confirm" then
        local left = GetBattlefieldPortExpiration and tonumber(GetBattlefieldPortExpiration(i)) or nil
        parts[#parts + 1] = S.GOLD .. key .. " is ready" .. (left and (": " .. MMSS(left) .. " to enter") or "") .. "|r"
      end
    end
  end
  return #parts > 0 and table.concat(parts, ", ") or nil
end

---------------------------------------------------------------------------
-- Display: a header line (score / win clock) and up to 12 bars
---------------------------------------------------------------------------

local frame, header, bars = nil, nil, {}
local BAR_W, BAR_H = 200, 16

local function Bar(i, top)
  if bars[i] then bars[i]:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -top - (i - 1) * (BAR_H + 2)); return bars[i] end
  local b = CreateFrame("StatusBar", nil, frame)
  b:SetSize(BAR_W, BAR_H)
  b:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
  b:SetMinMaxValues(0, 1)
  b:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -top - (i - 1) * (BAR_H + 2))
  local bg = b:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints(); bg:SetColorTexture(0, 0, 0, 0.5)
  b.label = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  b.label:SetPoint("LEFT", 4, 0)
  b.time = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  b.time:SetPoint("RIGHT", -4, 0)
  bars[i] = b
  return b
end

local function Build()
  frame = CreateFrame("Frame", "AskPvPTimers", UIParent)
  frame:SetSize(BAR_W + 8, 20)
  local o = Opt()
  if o.point then
    frame:SetPoint(o.point, UIParent, o.rel or o.point, o.x or 0, o.y or 0)
  else
    frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 260, -160)
  end
  frame:SetMovable(true); frame:SetClampedToScreen(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", function(f)
    f:StopMovingOrSizing()
    if f.locked then C_Timer.After(0, function() T.Lock(true) end) end
    local p, _, rp, x, y = f:GetPoint()
    o.point, o.rel, o.x, o.y = p, rp, x, y
  end)
  frame.bg = frame:CreateTexture(nil, "BACKGROUND")
  frame.bg:SetAllPoints(); frame.bg:SetColorTexture(0.05, 0.05, 0.07, 0)
  header = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  header:SetPoint("TOPLEFT", 4, -4)
  header:SetWidth(340)
  header:SetJustifyH("LEFT")
  local acc = 0
  frame:SetScript("OnUpdate", function(_, e)
    acc = acc + e
    if acc >= 0.5 then acc = 0; T.Draw() end -- twice a second is enough for m:ss bars (Dec 16 lag fix)
  end)
end

-- Locked, the box ignores the mouse so it never blocks clicks in a fight. Holding Shift
-- makes it grabbable for a moment: Shift + drag moves it any time.
local function Lock(locked)
  if not frame then return end
  frame.locked = locked
  local grab = (not locked) or IsShiftKeyDown()
  frame:EnableMouse(grab)
  frame.bg:SetColorTexture(0.05, 0.05, 0.07, locked and (IsShiftKeyDown() and 0.4 or 0) or 0.6)
end
T.Lock = Lock

local lastScan = 0
function T.Draw()
  local now = GetTime()
  if now - lastScan >= 1 then lastScan = now; T.Scan(now) end
  local rows = {}
  -- (No gate bar: the game shows its own countdown.)
  if state.flagAt and state.flagAt > now then
    rows[#rows + 1] = { label = "Flag respawns", ends = state.flagAt, total = FLAG_RESPAWN, side = "G" }
  end
  for _, t in pairs(state.live) do
    rows[#rows + 1] = { label = t.name .. " (" .. SIDE_NAME[t.side] .. ")", ends = t.ends, total = t.total, side = t.side }
  end
  table.sort(rows, function(a, b) return (a.ends or math.huge) < (b.ends or math.huge) end)
  if state.test then
    for _, r in ipairs(state.test) do rows[#rows + 1] = r end
  end
  local head = T.WinClock(now)
  local hint = T.Hint()
  if hint then head = head and (head .. "\n" .. hint) or hint end
  if state.gate > now and ns.Guide and Opt().plan == true then -- off: the plan is on the minimap button
    local plan = ns.Guide.Plan(state.key)
    if plan then head = (head and (head .. "\n") or "") .. S.GOLD .. "Plan:|r " .. table.concat(plan, "\n") end
  end
  header:SetText(head or "")
  local top = 4 + (head and header:GetStringHeight() or 14)
  local n = math.min(#rows, 12)
  for i = 1, n do
    local r, b = rows[i], Bar(i, top)
    local c = COLOR[r.side] or COLOR.G
    b:SetStatusBarColor(c[1], c[2], c[3], 0.85)
    b.label:SetText(r.label)
    if r.ends then
      local left = math.max(0, r.ends - now)
      b:SetValue(r.total > 0 and left / r.total or 0)
      b.time:SetText(MMSS(left))
    else
      b:SetValue(1)
      b.time:SetText("taking")
    end
    b:Show()
  end
  for i = n + 1, #bars do bars[i]:Hide() end
  frame:SetHeight(top + n * (BAR_H + 2) + 4)
end

local function Apply()
  local o = Opt()
  state.key = MapKey()
  local want = o.enabled ~= false and (state.key ~= nil or state.test ~= nil)
  if not want then
    if frame then frame:Hide() end
    return
  end
  if not frame then Build() end
  Lock(o.locked ~= false)
  frame:Show()
end

function T.Slash(v)
  v = strtrim(v or "")
  local o = Opt()
  if v == "on" or v == "off" then
    o.enabled = (v == "on"); ns.Print("battleground timers " .. v .. ".")
  elseif v == "unlock" or v == "lock" then
    o.locked = (v == "lock"); ns.Print(v == "unlock" and "timers unlocked: drag them, then /pvp timers lock." or "timers locked (Shift + drag still moves them).")
  elseif v == "plan on" or v == "plan off" then
    o.plan = (v == "plan on"); ns.Print("plan during the gate countdown: " .. (o.plan and "on" or "off") .. ".")
  elseif v == "test" then
    if state.test then state.test = nil else
      local now = GetTime()
      state.test = { { label = "LM (Horde)", ends = now + 42, total = 60, side = "H" },
        { label = "ST (Alliance)", ends = now + 55, total = 60, side = "A" }, { label = "Flag respawns", ends = now + 15, total = 20, side = "G" } }
      if o.locked ~= false then o.locked = false end
    end
    ns.Print(state.test and "test bars on (drag to move, /pvp timers test again to hide, then /pvp timers lock)." or "test bars off.")
  else
    ns.Print("/pvp timers on|off|lock|unlock|test, /pvp timers plan on|off")
  end
  Apply()
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------

local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "START_TIMER", "STOP_TIMER_OF_TYPE", "AREA_POIS_UPDATED",
  "MODIFIER_STATE_CHANGED" }) do
  pcall(ev.RegisterEvent, ev, e)
end
local PVP_BEGIN = (Enum and Enum.StartTimerType and Enum.StartTimerType.PvPBeginTimer) or 0
ev:SetScript("OnEvent", function(_, e, a1, a2)
  if e == "PLAYER_ENTERING_WORLD" or e == "ZONE_CHANGED_NEW_AREA" then
    local was = state.key
    state.key = MapKey()
    if state.key ~= was then
      wipe(state.live); wipe(state.calm); wipe(state.owner); wipe(state.hist.A); wipe(state.hist.H)
      state.gate, state.score, state.flagAt = 0, nil, nil
      state.lc = { A = nil, H = nil }
    end
    Apply()
  elseif e == "START_TIMER" or e == "STOP_TIMER_OF_TYPE" then
    if Secret(a1) or Secret(a2) or a1 ~= PVP_BEGIN then return end
    local secs = (e == "START_TIMER") and tonumber(a2) or 0
    state.gate = (secs and secs > 0) and (GetTime() + secs) or 0
  elseif e == "MODIFIER_STATE_CHANGED" then
    if frame and frame:IsShown() and frame.locked and not (frame.IsDragging and frame:IsDragging()) then Lock(true) end
  elseif e == "AREA_POIS_UPDATED" then
    if state.key and frame and frame:IsShown() then lastScan = GetTime(); T.Scan() end
  end
end)
