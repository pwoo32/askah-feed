local ns = NS
local R = ns.Route
assert(R.GUIDES.av, "av guide not registered")
assert(R.GUIDES.road, "road guide missing")
local function walk_all(label)
  -- visit every step in the current guide so DrawDetail runs for each
  local n = 0
  local g = R.GUIDES.av
  for pi, p in ipairs(g.phases) do for si, s in ipairs(p.steps) do R._Select(s, pi, si); n = n + 1 end end
  print(label .. ": drew " .. n .. " steps")
end
ns.AV.Command("")              -- /aq av -> opens the AV guide
print("next:", (R.NextStep()).id)
walk_all("fresh save")
-- Missing / lock checks
assert(R.Missing(7168), "Rise and Be Recognized should need Proving Grounds")
assert(R.Missing(8271), "Hero needs Battle of Alterac")
-- progress simulation
LOG[7261] = "i"; R.Redraw(); print("after taking 7261, next:", (R.NextStep()).id)
DONE[7261] = true; LOG[7261] = nil; LOG[7162] = "i"; LOG[7102] = "i"; LOG[7081] = "i"; R.Redraw()
print("after entrance pickups, next:", (R.NextStep()).id)
AskQuestDB.route.manual["av_s3"] = true; R.Redraw(); print("after diplomat, next:", (R.NextStep()).id)
DONE[7121] = true; LOG[7301] = "i"; LOG[7223] = "i"; R.Redraw(); print("after prep, next:", (R.NextStep()).id)
for _, q in ipairs({7162, 7102, 7081, 7301}) do LOG[q] = "c" end; LOG[7282] = "c"; R.Redraw(); print("after game 1 objectives, next:", (R.NextStep()).id)
for _, q in ipairs({7162, 7102, 7081}) do DONE[q] = true; LOG[q] = nil end; R.Redraw(); print("after turn-ins, next:", (R.NextStep()).id)
for _, q in ipairs({7301, 7223, 7282, 7122}) do DONE[q] = true; LOG[q] = nil end; R.Redraw(); print("after game 2, next:", (R.NextStep()).id)
ITEMS[20560] = 3; DONE[8375] = true; R.Redraw(); print("after remember, next:", (R.NextStep()).id)
DONE[8371] = true; R.Redraw(); print("after concerted, next:", (R.NextStep()).id)
LEVEL = 58; DONE[7141] = true; DONE[8271] = true; R.Redraw(); print("after battle, next:", (R.NextStep()).id)
REP = 3500; R.Redraw(); print("rep 3500 header:", select(4, R.GUIDES.av.header()))
DONE[7168] = true; REP = 9100; R.Redraw(); print("next:", (R.NextStep()).id)
walk_all("mid save")
-- pins
R._Select(R.GUIDES.av.phases[2].steps[2], 2, 2)
-- QI locks
REP = 0
print("PrintNext:"); R.PrintNext("av")
-- switch back to road and render
R.Toggle("road"); print("road next:", (R.NextStep()).id)
R.Toggle("av"); print("av again, ok")
ns.AV.Command("plan"); print("plan window ok")
print("ALL OK")
