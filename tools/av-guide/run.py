import lupa
from lupa import lua51
L = lua51.LuaRuntime(unpack_returned_tuples=True)
A = '/mnt/project-files/addons/AskQuest/'
L.execute(open('/home/user/av/test/stubs.lua').read())
L.execute('''NS = { quests = {}, F = { NAME = 1, XP = 5 } }
NS.IsDone = function(id) return DONE[id] or false end
NS.InLog = function(id) return LOG[id] ~= nil end
NS.GoToPoint = function(m, x, y, l) PINNED = { m, x, y, l } end
NS.PointTo = function() end
NS.Commas = function(n) return tostring(math.floor(n)) end
AskQuestDB = {}''')
def load(f, extra=''):
    src = open(A + f).read() + extra
    fn = L.execute('return function(src, name) local f, e = loadstring(src, name); if not f then error(e) end; return f end')(src, f)
    fn('AskQuest', L.globals().NS)
load('Style.lua'); load('AV.lua'); load('Route.lua', '\nR._Step = Step\nR._Select = Select\nR._State = function() return selected end\n'); load('AVGuide.lua')
L.execute(open('/home/user/av/test/test.lua').read())
