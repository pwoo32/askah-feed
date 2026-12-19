local function mock(name)
  local o = {}
  return setmetatable(o, { __index = function(t, k)
    if type(k) ~= "string" then return nil end
    if k:find("Height") or k:find("Width") or k:find("Scroll") or k == "GetNumPoints" then return function() return 12 end end
    if k == "GetPoint" then return function() return "CENTER", nil, "CENTER", 0, 0 end end
    if k == "IsShown" or k == "IsVisible" then return function(self) return rawget(self, "_shown") ~= false end end
    if k == "Show" then return function(self) rawset(self, "_shown", true) end end
    if k == "Hide" then return function(self) rawset(self, "_shown", false) end end
    if k == "SetShown" then return function(self, v) rawset(self, "_shown", v and true or false) end end
    if k == "SetText" then return function(self, v) rawset(self, "_text", v) end end
    if k == "GetText" then return function(self) return rawget(self, "_text") end end
    if k == "SetScript" then return function(self, ev, fn) local s = rawget(self, "_scripts") or {}; s[ev] = fn; rawset(self, "_scripts", s) end end
    if k == "GetScript" then return function(self, ev) local s = rawget(self, "_scripts") or {}; return s[ev] end end
    if k:sub(1, 3) == "Get" or k:sub(1, 2) == "Is" then return function() return nil end end
    return function() return mock(k) end
  end })
end
_G.mock = mock
UIParent = mock("UIParent"); Minimap = mock("Minimap"); GameTooltip = mock("GameTooltip"); WorldMapFrame = mock("WorldMapFrame")
function CreateFrame() return mock("frame") end
UISpecialFrames = {}
tinsert = table.insert; tremove = table.remove; wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
strsplit = function(d, s) local out = {}; for p in (s .. d):gmatch("(.-)" .. d) do out[#out + 1] = p end return unpack(out) end
format = string.format
function GetTime() return 1000 end
function time() return os.time() end
function UnitLevel() return LEVEL or 57 end
function UnitXP() return 1000 end
function UnitXPMax() return 195000 end
function UnitFactionGroup() return "Alliance" end
function UnitName() return "Richard" end
function UnitClass() return "Warrior", "WARRIOR" end
function UnitRace() return "Gnome", "Gnome" end
function GetRealmName() return "Test" end
function IsInInstance() return false end
function IsShiftKeyDown() return false end
function GetLocale() return "enUS" end
function GetBuildInfo() return "1.15.8", "1", "", 11508 end
DONE = {}; LOG = {}; ITEMS = {}; REP = 0
C_QuestLog = { IsQuestFlaggedCompleted = function(id) return DONE[id] or false end,
  IsComplete = function(id) return LOG[id] == "c" end, GetQuestIDForLogIndex = function() return nil end }
function GetQuestLogIndexByID(id) if LOG[id] then return 1 end return 0 end
function GetNumQuestLogEntries() return 0 end
function GetItemCount(id) return ITEMS[id] or 0 end
function IsEquippedItem() return false end
function GetNumFactions() return 1 end
function GetFactionInfo(i) return "Stormpike Guard", "", 4, 0, 3000, REP end
SlashCmdList = {}
print = function(...) local t = {} for i = 1, select("#", ...) do t[#t + 1] = tostring((select(i, ...))) end io.write(table.concat(t, " "), "\n") end
