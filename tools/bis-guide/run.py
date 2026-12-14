from lupa import lua51
L = lua51.LuaRuntime(unpack_returned_tuples=True)
import os
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..')+'/'
A=R+'addons/AskQuest/'
comp = L.execute('return function(src, name) local f, e = loadstring(src, name); if not f then error(e) end; return f end')
for f in ['addons/AskQuest/Core.lua','addons/AskQuest/Route.lua','addons/AskQuest/BiSGuide.lua','addons/AskAH/BiS.lua','addons/AskAH/Shop.lua']:
    comp(open(R+f,encoding='utf-8').read(), f); print('compiles:', f)
L.execute(open(R+'tools/av-guide/stubs.lua').read())
L.execute('''NS = { quests = {}, F = { NAME = 1, XP = 5 } }
NS.IsDone = function(id) return DONE[id] or false end
NS.InLog = function(id) return LOG[id] ~= nil end
NS.GoToPoint = function(m, x, y, l) PINNED = { m, x, y, l } end
NS.PointTo = function() end
NS.Print = function(s) print("PRINT", s) end
NS.Commas = function(n) return tostring(math.floor(n)) end
AskQuestDB = {}''')
def load(f, extra=''):
    comp(open(A+f,encoding='utf-8').read()+extra, f)('AskQuest', L.globals().NS)
load('Style.lua'); load('Route.lua', '\nR._Select = Select\nR._List = function(v) listMode = v; Redraw() end\nR._Rows = function() local t = {} for i = 1, qlUsed do local r = qlPool[i]; t[#t + 1] = (r.name:GetText() or "") .. " | " .. (r.cols[1]:GetText() or "") .. " | " .. (r.cols[2]:GetText() or "") .. " | " .. (r.cols[3]:GetText() or "") end return t end\n'); load('BiSGuide.lua')
L.execute(r'''
local R = NS.Route
assert(R.GUIDES.bis, "bis not registered")
local function walk(label)
  local n = 0
  for pi, p in ipairs(R.GUIDES.bis.phases) do for si, s in ipairs(p.steps) do R._Select(s, pi, si); n = n + 1 end end
  print(label .. ": drew " .. n .. " steps")
end
R.Toggle("bis")
R._List(true)
local rows = R._Rows()
print("quest list rows:", #rows, "quests:", #R.QuestList())
for i = 1, 8 do print("  " .. rows[i]:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "*")) end
assert(#R.QuestList() > 60, "quest list too short")
R._List(false)
print("header:", select(4, R.GUIDES.bis.header()))
print("next:", (R.NextStep()).id)
walk("empty bags")
ITEMS[11755] = 1; ITEMS[16735] = 1; ITEMS[16736]=1
DONE[83934] = true
print("next after collar+bracers+belt+reals quest:", (R.NextStep()).id)
ITEMS[226865] = 1; DONE[84154] = true
ITEMS[16735] = 0
assert(NS.BiSGuide.Has(16735), "bracers should count via Wristguards")
print("header:", select(4, R.GUIDES.bis.header()))
ITEMS[226404] = 80
print("header:", select(4, R.GUIDES.bis.header()))
for _, s in ipairs(NS.BiSGuide.SLOTS) do if s[2] > 0 then ITEMS[s[2]] = 1 end end; for _, q in ipairs({84170,84186,84202}) do DONE[q] = true end
DONE[93848] = true
print("header full:", select(4, R.GUIDES.bis.header()))
walk("full bags")
R._List(true); print("list rows when all done:", #R._Rows())
AskQuestDB.route.hideDone = true; R._List(true); print("list rows, done hidden:", #R._Rows()); AskQuestDB.route.hideDone = nil
R.Toggle("road"); R._List(true); print("road to 60 quest list rows:", #R._Rows()); R.Toggle("bis")
R.PrintNext("bis")
R.Toggle("road"); R.Toggle("bis"); print("ALL OK")
''')
