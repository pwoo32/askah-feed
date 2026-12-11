local done = {}
for id in DONE:gmatch("%d+") do done[tonumber(id)] = true end
local function obj()
  local o = {}
  return setmetatable(o, { __index = function(t, k)
    if k == "GetStringHeight" then return function() return 14 end end
    if k == "GetText" then return function(self) return self._t end end
    if k == "SetText" then return function(self, x) self._t = x end end
    if k == "IsShown" then return function(self) return self._shown end end
    if k == "Show" then return function(self) self._shown = true end end
    if k == "SetShown" then return function(self, v) self._shown = v end end
    if k == "GetPoint" then return function() return "TOPLEFT", nil, "TOPLEFT", 0, -100 end end
    if k == "GetVerticalScrollRange" then return function() return 1000 end end
    if k:match("^Create") then return function() return obj() end end
    return function() end
  end })
end
CreateFrame = function() return obj() end
UIParent = obj(); UISpecialFrames = {}
tinsert = table.insert
GameTooltip = obj()
UnitLevel = function() return 56 end
UnitXP = function() return 50000 end
UnitXPMax = function() return 187900 end
IsShiftKeyDown = function() return false end
C_Timer = { After = function(_, f) f() end }
AskQuestDB = {}
SlashCmdList = {}
date = function() return "2026-12-10 14:00" end
strsplit = function(sep, s) local r = {} for p in (s .. sep):gmatch("(.-)%" .. sep) do r[#r+1] = p end return table.unpack(r) end
NPCGUID = nil
UnitGUID = function(u) return NPCGUID end
UnitName = function(u) return "Test NPC" end
OFFER = {}
C_GossipInfo = { GetAvailableQuests = function() return OFFER end }
strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
local out = {}
print = function(...) local t = {} for i = 1, select("#", ...) do t[#t+1] = tostring(select(i, ...)) end out[#out+1] = table.concat(t, " ") end
local ns = {}
ns.Print = function(m) print("AQ: " .. m) end
ns.WindowTemplate = function() return nil end
ns.Skin = function() end
ns.Commas = function(n) return tostring(n) end
ns.GoToPoint = function(m, x, y, l) print("PIN", m, x, y, l) return true end
ns.PointTo = function(id, w) print("POINT", id, w) end
ns.InLog = function() return false end
assert(load(QD))("AskQuest", ns)
ns.F = { NAME = 1, ZONE = 2, LVL = 3, REQ = 4, XP = 5, GIVER = 11, GMAP = 12, GX = 13, GY = 14 }
ns.IsDone = function(id) return done[id] or false end
assert(load(ROUTE))("AskQuest", ns)
local R = ns.Route
R.PrintNext()
R.Toggle()
R.Redraw()
-- toggle hide done and redraw
AskQuestDB.route.hideDone = true
R.Redraw()
-- self-check: Punchy (npc of A Shaw Deal) with Gathering Storm done, offering nothing
local g = R.QI[96529].givers[1]
done[96494] = true
NPCGUID = "Creature-0-1-2-3-" .. g[1] .. "-0000"
R.CheckNPC()
R.PrintReports()
OFFER = { { questID = 96529, title = "A Shaw Deal" } }
R.CheckNPC()
R.PrintReports()
print("missing for 96676:", table.concat(R.Missing(96676) or {"none"}, ","))
R.Redraw()
return table.concat(out, "\n")
