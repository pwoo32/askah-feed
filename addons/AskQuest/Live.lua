-- Live.lua
-- Keeps AskQuest's quest list current from the QuestieDB addon you have
-- installed (CurseForge/WowUp update it several times a week from millions of
-- WoW: Forever player traces). QuestieDB's authors recommend reading it live
-- instead of bundling a snapshot, so this runs at load:
--   * quests QuestieDB knows but QuestData.lua doesn't are added (giver,
--     turn-in, zone, levels, faction/class, real traced XP, chain links),
--   * quest and required levels follow QuestieDB's latest fixes,
--   * XP comes from player traces when Blizzard's data has none.
-- Without QuestieDB this file does nothing and the bundled data is used.
local _, ns = ...

local NAME, ZONE, LVL, REQ, XP, GOLD, FAC, CLS, KIND, POP, GIVER = 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11
local GMAP, GX, GY, ENDER, EMAP, EX, EY, TRAVEL = 12, 13, 14, 15, 16, 17, 18, 19

ns.liveAdded, ns.liveUpdated, ns.liveSource = 0, 0, nil

local L = type(LibQuestieDB) == "table" and LibQuestieDB
local QDB = L and L.Quest
if not (QDB and QDB.GetAllIds and QDB.Get) then return end

local function try(f, ...)
  local ok, a, b = pcall(f, ...)
  if ok then return a, b end
end

-- 64-bit race masks: no bit library, plain arithmetic.
local function Overlaps(a, b)
  if not a or not b or a == 0 or b == 0 then return false end
  local p = 1
  for _ = 0, 52 do
    if p > a or p > b then return false end
    if math.floor(a / p) % 2 == 1 and math.floor(b / p) % 2 == 1 then return true end
    p = p * 2
  end
  return false
end

local masks = L.Enum and L.Enum.factionRaceMasks or {}
local function Faction(races)
  if not races or races == 0 then return 0 end
  local a, h = Overlaps(races, masks.Alliance), Overlaps(races, masks.Horde)
  if a and not h then return 1 elseif h and not a then return 2 end
  return 0
end

-- Zones: QuestieDB uses AreaTable IDs; AskQuest keeps zone names and UI map IDs.
local areaToUi = {}
do
  local zdb = L.Support and try(L.Support.Get, "ZoneDB")
  local src = zdb and zdb.private and zdb.private.areaIdToUiMapId
  if type(src) == "string" then
    local f = loadstring(src)
    local t = f and try(f)
    if type(t) == "table" then areaToUi = t end
  elseif type(src) == "table" then areaToUi = src end
end

local zoneIndex = {}
for i, z in ipairs(ns.zones) do zoneIndex[z] = i end
local mapInfo = {}
local function MapInfo(ui)
  if not ui or ui == 0 then return nil end
  local m = mapInfo[ui]
  if m == nil then
    m = (C_Map and C_Map.GetMapInfo and try(C_Map.GetMapInfo, ui)) or false
    mapInfo[ui] = m
  end
  return m or nil
end
local function ZoneIdx(name)
  if not name or name == "" then return nil end
  local i = zoneIndex[name]
  if not i then
    ns.zones[#ns.zones + 1] = name
    i = #ns.zones
    zoneIndex[name] = i
  end
  return i
end

-- First spawn of an NPC or object: uiMap, x, y, name.
local function Spawn(db, id)
  if not (db and id) then return nil end
  local name = try(db.Get, id, "name")
  local spawns = try(db.Get, id, "spawns")
  if type(spawns) == "table" then
    for area, list in pairs(spawns) do
      local p = type(list) == "table" and list[1]
      local ui = areaToUi[area]
      if p and ui and p[1] and p[1] >= 0 then return ui, p[1], p[2], name end
    end
  end
  return nil, nil, nil, name
end

local function Starter(t)
  if type(t) ~= "table" then return nil end
  if type(t[1]) == "table" and t[1][1] then return L.Npc, t[1][1] end
  if type(t[2]) == "table" and t[2][1] then return L.Object, t[2][1] end
end

-- QuestData keeps giver/turn-in NPCs as indexes into ns.givers (0 = item or object).
ns.givers = ns.givers or {}
local giverIndex = {}
for i, n in ipairs(ns.givers) do giverIndex[n] = i end
local function GiverIdx(db, name)
  if db ~= L.Npc or type(name) ~= "string" or name == "" then return 0 end
  local i = giverIndex[name]
  if not i then
    ns.givers[#ns.givers + 1] = name
    i = #ns.givers
    giverIndex[name] = i
  end
  return i
end

local function Round2(v) return v and math.floor(v * 100 + 0.5) / 100 or 0 end

local xpdb = L.Support and try(L.Support.Get, "QuestXP")
xpdb = type(xpdb) == "table" and type(xpdb.db) == "table" and xpdb.db or {}
local function TracedXP(id)
  local e = xpdb[id]
  return type(e) == "table" and tonumber(e[2]) or nil
end

local REPEATABLE = 1
local KEYS = { "name", "startedBy", "finishedBy", "requiredLevel", "questLevel", "requiredRaces",
  "requiredClasses", "objectivesText", "zoneOrSort", "nextQuestInChain", "specialFlags", "sourceItemId" }

local ids = try(QDB.GetAllIds) or {}
ns.chainNext = ns.chainNext or {}
ns.steps = ns.steps or {}
for _, id in ipairs(ids) do
  local q = ns.quests[id]
  local v = try(QDB.GetAll, id, KEYS)
  if v then
    local name, startedBy, finishedBy, req, lvl, races, classes, objText, zoneOrSort, nxt, special =
      v[1], v[2], v[3], v[4], v[5], v[6], v[7], v[8], v[9], v[10], v[11]
    if q then
      -- existing quest: follow QuestieDB's newer level data
      local changed = false
      if type(lvl) == "number" and lvl > 0 and lvl ~= q[LVL] then q[LVL] = lvl; changed = true end
      if type(req) == "number" and req > 0 and req ~= q[REQ] then q[REQ] = req; changed = true end
      if not (ns.blizzXP and ns.blizzXP[id]) then
        local tx = TracedXP(id)
        if tx and tx > 0 and tx ~= q[XP] then q[XP] = tx; changed = true end
      end
      if changed then ns.liveUpdated = ns.liveUpdated + 1 end
    elseif type(name) == "string" and name ~= "" and type(lvl) == "number" and lvl > 0
      and not (type(special) == "number" and special % 2 == REPEATABLE and (TracedXP(id) or 0) == 0) then
      -- new quest: build a full row
      local gdb, gid = Starter(startedBy)
      local gui, gx, gy, gname = Spawn(gdb, gid)
      local edb, eid = Starter(finishedBy)
      local eui, ex, ey, ename = Spawn(edb, eid)
      local zoneUi = (type(zoneOrSort) == "number" and zoneOrSort > 0) and areaToUi[zoneOrSort] or nil
      local zm = MapInfo(zoneUi) or MapInfo(gui) or MapInfo(eui)
      local zi = zm and ZoneIdx(zm.name)
      if zi then
        local btype = ns.blizzType and ns.blizzType[id]
        local kind = 0
        if btype == 81 or btype == 62 or (zm.mapType == 4) then kind = 2 elseif btype == 1 then kind = 1 end
        local xp = (ns.blizzXP and ns.blizzXP[id]) or TracedXP(id) or 0
        if lvl >= 60 and TracedXP(id) and xp < TracedXP(id) * 0.5 then xp = TracedXP(id) end
        ns.quests[id] = {
          name, zi, lvl, (type(req) == "number" and req > 0) and req or math.max(1, lvl - 5), xp,
          (ns.blizzGold and ns.blizzGold[id]) or -1, Faction(races), classes or 0, kind,
          (type(nxt) == "number" and nxt > 0) and 55 or 40,
          GiverIdx(gdb, gname), gui or 0, Round2(gx), Round2(gy), GiverIdx(edb, ename), eui or 0, Round2(ex), Round2(ey),
          (gui and eui and gui ~= eui) and 1 or 0,
        }
        ns.isNew = ns.isNew or {}
        ns.isNew[id] = true -- not in the Classic-based list: new in Forever
        if not ns.steps[id] and type(objText) == "table" and type(objText[1]) == "string" and objText[1] ~= "" then
          ns.steps[id] = { "#" .. objText[1] }
        end
        ns.liveAdded = ns.liveAdded + 1
      end
    end
    if type(nxt) == "number" and nxt > 0 and not ns.chainNext[id] then ns.chainNext[id] = nxt end
  end
end
ns.liveSource = "QuestieDB " .. (C_AddOns and C_AddOns.GetAddOnMetadata and try(C_AddOns.GetAddOnMetadata, "QuestieDB", "Version")
  or (GetAddOnMetadata and try(GetAddOnMetadata, "QuestieDB", "Version")) or "?")
