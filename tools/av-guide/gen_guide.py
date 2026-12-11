import pickle
QI = pickle.load(open('/home/user/av/qi.pkl','rb'))
class Raw(str): pass
def L(v, ind=0):
    if isinstance(v, Raw): return str(v)
    if v is None: return 'nil'
    if isinstance(v, bool): return 'true' if v else 'false'
    if isinstance(v, (int,)): return str(v)
    if isinstance(v, float): return ('%.1f' % v)
    if isinstance(v, str): return '"' + v.replace('\\','\\\\').replace('"','\\"').replace('\n','\\n') + '"'
    if isinstance(v, (list, tuple)): return '{ ' + ', '.join(L(x) for x in v) + ' }'
    if isinstance(v, dict):
        parts = []
        for k, x in v.items():
            if x is None: continue
            key = ('[%d]' % k) if isinstance(k, int) else k
            parts.append('%s = %s' % (key, L(x)))
        return '{ ' + ', '.join(parts) + ' }'
    raise TypeError(v)

FLAV = {
 7261: "Breadcrumb that sends you to Lieutenant Haggerdin. 6,600 XP and +100 Stormpike for a walk you make anyway.",
 7162: "Grab the Stormpike Banner in Icewing Cavern. Rewards Stormpike Insignia Rank 1 and unlocks every insignia rep quest after it.",
 7102: "Tag one Horde tower banner: you do this every game anyway.",
 7081: "Assault one Horde graveyard: you do this every game anyway.",
 7121: "Talk to one NPC in Dun Baldar during the 2-minute prep. Forever's data says taking Capture a Mine first makes this quest disappear, so do it first.",
 7122: "Capture Coldtooth Mine once. 6,600 XP and +100 Stormpike.",
 7301: "Walk past three markers on the route south. 6,600 XP and +100 Stormpike.",
 7282: "Kill Commander Louis Philips at Tower Point, which you attack anyway. Also +100 Stormwind.",
 7223: "Loot 20 Armor Scraps from Horde corpses. Only the first turn-in gives Stormpike rep; the repeat gives Ironforge only.",
 8375: "First turn-in of 3 AV marks: 8,300 XP and +150 Stormpike.",
 8383: "Repeatable: 3 AV marks for +100 Stormpike. Marks cap at 30, so spare marks are free rep.",
 8371: "One-time: 3 marks from each battleground for 8,300 XP and +200 Stormpike (plus League of Arathor and Silverwing rep).",
 7141: "Kill Drek'Thar in a game you win. Needs level 58 in Forever (Nov 17 hotfix). 9,950 XP and +200.",
 8271: "Free 660 XP and a weapon after The Battle of Alterac.",
 7168: "Insignia quest at Friendly: +100 and Insignia Rank 2.",
 7169: "Insignia quest at Honored: +100 and Insignia Rank 3.",
 7170: "Insignia quest at Revered: +150 and Insignia Rank 4.",
 7171: "Insignia quest at Exalted: +200 and Insignia Rank 5.",
 7172: "Last insignia quest: Insignia Rank 6.",
}
REPN = {0:"Neutral", 3000:"Friendly", 9000:"Honored", 21000:"Revered", 42000:"Exalted", 42999:"Exalted (Questie lists 42,999)"}
qi_out = {}
for q, v in QI.items():
    names = {}
    for p in v['pany'] + v['pall']:
        if p in QI: names[p] = QI[p]['name']
    e = dict(name=v['name'], req=v['req'], lvl=v['lvl'], xp=v['xp'], rep=v['rep'] + (" (Questie data)" if v['rep'] else ""),
             why=FLAV.get(q, ""), what=v['what'] or v['name'],
             enders=[list(x) for x in v['enders']], givers=[list(x) for x in v['givers']],
             pany=v['pany'], pall=v['pall'], pnames=names)
    if v['minrep']:
        e['minrep'] = v['minrep']; e['minrepName'] = "Stormpike " + REPN.get(v['minrep'], str(v['minrep']))
    if q == 7141: e['req'] = 58
    qi_out[q] = e

AV, AM, IF, SW = 1459, 1416, 1455, 1453
def at(m, x, y, label): return [m, x, y, label]
C = Raw  # lua code
QD = lambda *ids: C("function() return " + " and ".join("QD(%d)" % i for i in ids) + " end")
CMP = lambda *ids: C("function() return " + " and ".join("Ready(%d)" % i for i in ids) + " end")
LOG = lambda *ids: C("function() return " + " and ".join("(QD(%d) or InLog(%d))" % (i, i) for i in ids) + " end")

def step(**k): return k
P = []

# ---------------- Phase 1
P.append(dict(title="Set up once (about 10 minutes)", sub="one time, before your first game",
  lead="Pick up the free credit quests on your way to your first game. Forever has no queue-from-anywhere button: you queue at a battlemaster in Ironforge or Stormwind, or by walking into the Alterac Valley portal, and then you can go anywhere while you wait.",
  steps=[
  step(id="av_s1", tag="AVQ", title="Ironforge: The Sovereign Imperative, then queue",
    text="Lieutenant Rotimer stands in the Great Forge area of Ironforge. Take his quest, then walk to the Military Ward and queue for Alterac Valley at Glordrum Steelbeard. Queue for Warsong Gulch or Arathi Basin at the same time if you like: you can sit in two queues.",
    q=[7261], pickup=True, at=at(IF, 32.2, 63.3, "Lieutenant Rotimer"),
    why="This quest is a breadcrumb: Forever's data lists it as leading to Proving Grounds, so you want it in your log before you meet Haggerdin. It is 6,600 XP and +100 Stormpike for a walk you have to make anyway.",
    walk=[["Talk to Lieutenant Rotimer and accept: The Sovereign Imperative.", "a", [7261], at(IF, 32.2, 63.3, "Lieutenant Rotimer")],
          ["Queue for Alterac Valley at Glordrum Steelbeard, the AV battlemaster.", "g", [], at(IF, 69.8, 90.4, "Glordrum Steelbeard (AV battlemaster)")]]),
  step(id="av_s2", tag="AVQ", title="AV entrance, Alterac Mountains (39, 81)",
    text="Fly to Southshore in Hillsbrad and ride north into the Alterac Mountains; the Stormpike camp sits right outside the Alterac Valley tunnel. Turn in The Sovereign Imperative and take three quests here. Do NOT take Capture a Mine from Sergeant Durgen yet: do The Quartermaster in your first game first.",
    q=[7162, 7102, 7081], pickup=True, at=at(AM, 39.5, 81.2, "Lieutenant Haggerdin"),
    warn="Capture a Mine is held back on purpose. Forever's quest data marks The Quartermaster as unavailable once Capture a Mine is taken or done, and that loses 660 XP and the Quartermaster's rep.",
    why="These three quests are credit for things you do every game (grab a banner, tag a tower, assault a graveyard): 19,800 XP and +300 Stormpike for no extra work.",
    walk=[["Go to Lieutenant Haggerdin and turn in: The Sovereign Imperative.", "t", [7261], at(AM, 39.5, 81.2, "Lieutenant Haggerdin")],
          ["Talk to Lieutenant Haggerdin and accept: Proving Grounds.", "a", [7162], at(AM, 39.5, 81.2, "Lieutenant Haggerdin")],
          ["Talk to Sergeant Durgen Stormpike and accept: Towers and Bunkers, Alterac Valley Graveyards. Leave Capture a Mine for later.", "a", [7102, 7081], at(AM, 36.8, 77.2, "Sergeant Durgen Stormpike")],
          ["If you are not queued yet, walk into the Alterac Valley portal to queue.", "g", [], at(AM, 39.5, 81.2, "AV portal, beside Lieutenant Haggerdin's camp")]]),
  step(id="av_s3", tag="REP", title="Take the Diplomat Legacy perk",
    text="Forever's Legacy perks include Diplomat in the Resourcefulness tree: +2/4/6/8/10% reputation from all sources. It unlocks after you spend 5 points in Resourcefulness. Right-click this step when you have it.",
    where="Legacy perks window",
    warn="The +2-10% values come from a community perk planner, not from Blizzard's patch notes. AskQuest cannot read your perks, so this step is ticked by hand.",
    why="Every rep point in this guide is multiplied by it: at 10% it saves about 4 games on the way to Exalted.",
    walk=[["Open your Legacy perks, spend 5 points in Resourcefulness, then put points into Diplomat. Right-click this step when done.", "g", []]]),
]))

# ---------------- Phase 2
P.append(dict(title="First games: one-time quest credit", sub="games 1-3",
  lead="About 70,000 XP and about 1,500 Stormpike rep from quests, done during the games you play anyway. Follow the steps in order: two of them only work in this order.",
  steps=[
  step(id="av_f1", tag="AVQ", title="Game 1, prep time: Dun Baldar pickups",
    text="You get 2 minutes in Dun Baldar before the gates open. Do The Quartermaster now (two NPCs a few steps apart), then take Fallen Sky Lords and Armor Scraps. If you are level 58, also take The Battle of Alterac from Prospector Stonehewer here.",
    q=[7121, 7301, 7223], pickup=True, at=at(AV, 45.6, 16.7, "Mountaineer Boombellow"),
    check=C("function() return QD(7121) and (QD(7301) or InLog(7301)) and (QD(7223) or InLog(7223)) end"),
    why="The Quartermaster must be done before you take Capture a Mine. Fallen Sky Lords and Armor Scraps are done on the route south, so you want them before the gates open.",
    walk=[["Talk to Mountaineer Boombellow and accept: The Quartermaster.", "a", [7121], at(AV, 45.6, 16.7, "Mountaineer Boombellow")],
          ["Go to the Stormpike Quartermaster and turn in: The Quartermaster.", "t", [7121], at(AV, 43.1, 17.6, "Stormpike Quartermaster")],
          ["Talk to Murgot Deepforge and accept: Armor Scraps.", "a", [7223], at(AV, 43.5, 15.5, "Murgot Deepforge")],
          ["Talk to Commander Duffy and accept: Fallen Sky Lords.", "a", [7301], at(AV, 49.0, 14.6, "Commander Duffy")],
          ["Level 58 only: talk to Prospector Stonehewer and accept: The Battle of Alterac.", "a", [7141], at(AV, 42.6, 13.5, "Prospector Stonehewer"),
           C("function() return Lvl() < 58 or QD(7141) or InLog(7141) end")]]),
  step(id="av_f2", tag="AVQ", title="Game 1: banner, tower, graveyard, markers, Louis Philips",
    text="Ride out with the group. Grab Brotherly Love from Commander Karl Philips at Icewing Bunker as you pass, then do the normal route south. The banner for Proving Grounds is in Icewing Cavern, a short detour west of the road: do it on the way out or after you die and respawn at the Stormpike Aid Station.",
    q=[7162, 7102, 7081, 7301, 7282],
    check=CMP(7162, 7102, 7081, 7301, 7282),
    why="Every objective here is on the route the raid takes anyway, so the quests pay out without slowing the game. Loot Horde corpses for Armor Scraps as you go: since the Nov 25 hotfix, loot left on corpses is no longer mailed to you.",
    walk=[["Talk to Commander Karl Philips at Icewing Bunker and accept: Brotherly Love.", "a", [7282], at(AV, 50.6, 31.4, "Commander Karl Philips")],
          ["Proving Grounds: click the Stormpike Banner deep in Icewing Cavern.", "d", [7162], at(AV, 41.9, 36.2, "Stormpike Banner")],
          ["Towers and Bunkers: click the banner at Iceblood Tower.", "d", [7102], at(AV, 48.3, 58.5, "Iceblood Tower")],
          ["Alterac Valley Graveyards: click the flag at Iceblood Graveyard.", "d", [7081], at(AV, 51.6, 57.1, "Iceblood Graveyard")],
          ["Brotherly Love: kill Commander Louis Philips near Tower Point.", "d", [7282], at(AV, 50.7, 65.7, "Commander Louis Philips")],
          ["Fallen Sky Lords: walk past Wing Commander Slidore's marker.", "d", [7301], at(AV, 50.0, 65.0, "Slidore marker")],
          ["Fallen Sky Lords: walk past Wing Commander Vipore's marker.", "d", [7301], at(AV, 50.0, 81.0, "Vipore marker")],
          ["Fallen Sky Lords: walk past Wing Commander Ichman's marker.", "d", [7301], at(AV, 48.0, 84.0, "Ichman marker")],
          ["Armor Scraps: loot Horde player corpses until you have 20 (keep going in later games if short).", "d", [7223]]]),
  step(id="av_f3", tag="AVQ", title="After game 1: turn in at the entrance, take Capture a Mine",
    text="When the game ends you are put back at the Alterac Valley entrance, right next to Haggerdin and Durgen. Requeue at the portal first, then turn in.",
    q=[7162, 7102, 7081], at=at(AM, 36.8, 77.2, "Sergeant Durgen Stormpike"),
    why="Three turn-ins worth 19,800 XP and +300 Stormpike, and Capture a Mine is now safe to take because The Quartermaster is done.",
    walk=[["Walk into the Alterac Valley portal to requeue.", "g", [], at(AM, 39.5, 81.2, "AV portal, beside Lieutenant Haggerdin's camp"), C("function() return false end")],
          ["Go to Lieutenant Haggerdin and turn in: Proving Grounds.", "t", [7162], at(AM, 39.5, 81.2, "Lieutenant Haggerdin")],
          ["Go to Sergeant Durgen Stormpike and turn in: Towers and Bunkers, Alterac Valley Graveyards.", "t", [7102, 7081], at(AM, 36.8, 77.2, "Sergeant Durgen Stormpike")],
          ["Talk to Sergeant Durgen Stormpike and accept: Capture a Mine.", "a", [7122], at(AM, 36.8, 77.2, "Sergeant Durgen Stormpike")]]),
  step(id="av_f4", tag="AVQ", title="Game 2: inside turn-ins and Capture a Mine",
    text="In prep time, turn in Fallen Sky Lords and (if you have 20 scraps) Armor Scraps. On the way south turn in Brotherly Love at Icewing Bunker. Then help take Coldtooth Mine by killing Taskmaster Snivvle. Turn Capture a Mine in at Durgen after the game.",
    q=[7301, 7223, 7282, 7122], at=at(AV, 49.0, 14.6, "Commander Duffy"),
    why="The quest givers inside AV only exist during a game, so these turn-ins happen in the next game's prep. Coldtooth Mine is just west of Tower Point, on the route.",
    walk=[["Go to Commander Duffy and turn in: Fallen Sky Lords.", "t", [7301], at(AV, 49.0, 14.6, "Commander Duffy")],
          ["Go to Murgot Deepforge and turn in: Armor Scraps (needs 20).", "t", [7223], at(AV, 43.5, 15.5, "Murgot Deepforge")],
          ["Go to Commander Karl Philips at Icewing Bunker and turn in: Brotherly Love.", "t", [7282], at(AV, 50.6, 31.4, "Commander Karl Philips")],
          ["Capture a Mine: kill Taskmaster Snivvle in Coldtooth Mine.", "d", [7122], at(AV, 44.2, 68.5, "Taskmaster Snivvle")],
          ["After the game, go to Sergeant Durgen Stormpike and turn in: Capture a Mine.", "t", [7122], at(AM, 36.8, 77.2, "Sergeant Durgen Stormpike")]]),
  step(id="av_f5", tag="AVQ", title="Marks: Remember Alterac Valley! (first time)",
    text="Bring 3 Alterac Valley Marks of Honor to an Alliance Brigadier General. One stands at the AV entrance, one in the Ironforge Military Ward and one in Stormwind. A win gives 3 marks, a loss 1.",
    q=[8375], at=at(AM, 39.3, 82.3, "Alliance Brigadier General"),
    why="The first turn-in is 8,300 XP and +150 Stormpike. Do this before Concerted Efforts because it needs only AV marks.",
    walk=[["Have 3 Alterac Valley Marks of Honor.", "d", [], None, C("function() return QD(8375) or Marks(20560) >= 3 end")],
          ["Go to the Alliance Brigadier General and turn in: Remember Alterac Valley!", "t", [8375], at(AM, 39.3, 82.3, "Alliance Brigadier General")]]),
  step(id="av_f6", tag="AVQ", title="Marks: Concerted Efforts",
    text="Bring 3 marks from each battleground (AV, Arathi Basin, Warsong Gulch) to the same Brigadier General. Your bags held 1 AB mark and 2 WSG marks on Dec 11, so you need 2 more AB marks and 1 more WSG mark. Queue WSG alongside AV: since Dec 10 a flag capture there gives 180 honor.",
    q=[8371], at=at(IF, 70.4, 91.1, "Alliance Brigadier General"),
    why="One-time 8,300 XP and +200 Stormpike (plus +150 League of Arathor and +150 Silverwing). The repeat version gives +150 for 9 marks, which is worse than Remember Alterac Valley!, so only do it once.",
    walk=[["Have 3 Alterac Valley marks.", "d", [], None, C("function() return QD(8371) or Marks(20560) >= 3 end")],
          ["Have 3 Arathi Basin marks.", "d", [], None, C("function() return QD(8371) or Marks(20559) >= 3 end")],
          ["Have 3 Warsong Gulch marks.", "d", [], None, C("function() return QD(8371) or Marks(20558) >= 3 end")],
          ["Go to an Alliance Brigadier General and turn in: Concerted Efforts.", "t", [8371], at(IF, 70.4, 91.1, "Alliance Brigadier General")]]),
  step(id="av_f7", tag="AVQ", title="Level 58: The Battle of Alterac, Hero of the Stormpike",
    text="Take The Battle of Alterac from Prospector Stonehewer (inside Dun Baldar during prep, or at the entrance). It completes when Drek'Thar dies in a game you are in. Turn it in, then take Hero of the Stormpike from him and turn it straight back in.",
    q=[7141, 8271], at=at(AV, 42.6, 13.5, "Prospector Stonehewer"),
    warn="Hero of the Stormpike rewards a choice of Cold Forged Hammer, Ice Barbed Spear, Bloodseeker or Wand of Biting Cold. Compare the tooltips in game; AskQuest does not know Forever's item stats.",
    why="Forever raised this quest to level 58 on Nov 17. It is 9,950 XP and +200 Stormpike, then 660 XP and a weapon.",
    walk=[["Reach level 58.", "g", [], None, C("function() return Lvl() >= 58 end")],
          ["Talk to Prospector Stonehewer and accept: The Battle of Alterac.", "a", [7141], at(AV, 42.6, 13.5, "Prospector Stonehewer")],
          ["The Battle of Alterac: win a game where Drek'Thar dies.", "d", [7141], at(AV, 47.2, 87.0, "Drek'Thar")],
          ["Go to Prospector Stonehewer and turn in: The Battle of Alterac.", "t", [7141], at(AM, 40.6, 79.6, "Prospector Stonehewer")],
          ["Talk to Prospector Stonehewer, accept and turn in: Hero of the Stormpike.", "t", [8271], at(AM, 40.6, 79.6, "Prospector Stonehewer")]]),
]))

# ---------------- Phase 3
E = lambda **k: dict(k, every=True)
P.append(dict(title="Every game: the Forever objective route", sub="every game",
  lead="Since the Nov 25 hotfix, Drek'Thar gives much less rep and honor, while towers, graveyards, captains and lieutenants give more. Drek'Thar and his warmasters also start with 4 stacks of a +15% buff for 20 minutes, and each objective you take removes a stack. Games past 20 minutes get a bonus. So: take every objective on the way south, then kill Drek'Thar after about 21:00.",
  steps=[
  E(id="av_e1", tag="PVP", title="Queue, then do something useful",
    text="Queue at the Alterac Valley portal (or a battlemaster in a capital), then leave. Queue Warsong Gulch or Arathi Basin too until you have the marks for Concerted Efforts. When the queue pops you have a short window to accept.",
    at=at(AM, 39.5, 81.2, "AV portal, beside Lieutenant Haggerdin's camp"),
    why="Queue time is the biggest waste in an AV farm. Two queues at once fill it with marks and honor.",
    walk=[["Queue at the Alterac Valley portal or a battlemaster.", "g", [], at(AM, 39.5, 81.2, "AV portal, beside Lieutenant Haggerdin's camp")],
          ["Optional: also queue Warsong Gulch or Arathi Basin.", "g", []]]),
  E(id="av_e2", tag="PVP", title="Prep in Dun Baldar",
    text="Turn in anything for Duffy, Murgot or Karl Philips, buff, and wait at the south gate. If you are short of marks for a reward, this is also when to check your bags.",
    where="Dun Baldar, south gate",
    why="Being at the gate when it opens puts you with the group that takes the first tower.",
    walk=[["Stand at Dun Baldar's south gate before the timer ends.", "g", []]]),
  E(id="av_e3", tag="PVP", title="Iceblood Tower and Captain Galvangar",
    text="Ride straight down the road past Stonehearth. Click the banner at Iceblood Tower. If the raid pulls Captain Galvangar, help: his Lieutenants and Commander Dardosh are around him.",
    at=at(AV, 48.3, 58.5, "Iceblood Tower"),
    gain="tower + captain",
    warn="The exact rep for each objective after the Nov 25 change is not published. Blizzard only said objectives, Lieutenants and NPC kills give more and the General gives much less.",
    why="Each tower you take removes one stack of the General's 20-minute buff and gives objective rep. Captains and Lieutenants were buffed in rep on Nov 25.",
    walk=[["Click the banner at Iceblood Tower.", "g", [], at(AV, 48.3, 58.5, "Iceblood Tower")],
          ["Help kill Captain Galvangar if the raid pulls him.", "g", [], at(AV, 46.0, 57.7, "Captain Galvangar")],
          ["Kill Lieutenant Lewis and Lieutenant Vol'talar nearby.", "g", [], at(AV, 46.2, 55.8, "Lieutenant Lewis")],
          ["Kill Lieutenant Rugba and Lieutenant Stronghoof.", "g", [], at(AV, 51.6, 60.0, "Lieutenant Stronghoof")]]),
  E(id="av_e4", tag="PVP", title="Iceblood Graveyard",
    text="Click the flag at Iceblood Graveyard and stand near it so the Horde can't take it back.",
    at=at(AV, 51.6, 57.1, "Iceblood Graveyard"),
    why="It moves your respawn point halfway down the map, and it is an objective for rep.",
    walk=[["Click the flag at Iceblood Graveyard.", "g", [], at(AV, 51.6, 57.1, "Iceblood Graveyard")]]),
  E(id="av_e5", tag="PVP", title="Tower Point and Coldtooth Mine",
    text="Click the banner at Tower Point; Lieutenants Grummus and Murp stand by it. Coldtooth Mine is just to the west: kill Taskmaster Snivvle to take it.",
    at=at(AV, 50.6, 65.5, "Tower Point"),
    why="Another tower (another stack off the General's buff), two Lieutenants, and a mine that feeds Alliance reinforcements.",
    walk=[["Click the banner at Tower Point.", "g", [], at(AV, 50.6, 65.5, "Tower Point")],
          ["Kill Lieutenant Grummus and Lieutenant Murp.", "g", [], at(AV, 50.1, 64.3, "Lieutenants Grummus and Murp")],
          ["Kill Taskmaster Snivvle to take Coldtooth Mine.", "g", [], at(AV, 44.2, 68.5, "Taskmaster Snivvle")]]),
  E(id="av_e6", tag="PVP", title="Frostwolf Graveyard",
    text="Click the flag at Frostwolf Graveyard.",
    at=at(AV, 49.3, 76.7, "Frostwolf Graveyard"),
    why="Puts your respawn next to the keep and is another objective.",
    walk=[["Click the flag at Frostwolf Graveyard.", "g", [], at(AV, 49.3, 76.7, "Frostwolf Graveyard")]]),
  E(id="av_e7", tag="PVP", title="West and East Frostwolf Towers",
    text="Click both banners in front of Frostwolf Keep. Commander Malgor stands at the west tower.",
    at=at(AV, 48.3, 84.3, "West Frostwolf Tower"),
    why="The last two towers: with four towers down, Drek'Thar's buff stacks are gone.",
    walk=[["Click the banner at West Frostwolf Tower.", "g", [], at(AV, 48.3, 84.3, "West Frostwolf Tower")],
          ["Click the banner at East Frostwolf Tower.", "g", [], at(AV, 49.4, 84.4, "East Frostwolf Tower")],
          ["Kill Commander Malgor if he is up.", "g", [], at(AV, 48.5, 84.5, "Commander Malgor")]]),
  E(id="av_e8", tag="PVP", title="Frostwolf Relief Hut",
    text="Take the graveyard behind the keep. Commander Mulfort stands nearby.",
    at=at(AV, 49.3, 88.5, "Frostwolf Relief Hut"),
    why="The last Horde graveyard: once it falls, dead Horde respawn far away and Drek'Thar is easy.",
    walk=[["Click the flag at Frostwolf Relief Hut.", "g", [], at(AV, 49.3, 88.5, "Frostwolf Relief Hut")],
          ["Kill Commander Mulfort.", "g", [], at(AV, 49.8, 88.9, "Commander Mulfort")]]),
  E(id="av_e9", tag="PVP", title="Hold until 21:00, then kill Drek'Thar",
    text="AskQuest's AV timer bar turns green when 21:00 has passed. Until then, hold the graveyards and kill Horde. Then pull Drek'Thar. His warmasters now leash, so fight him in his room.",
    at=at(AV, 47.2, 87.0, "Drek'Thar"),
    why="The long-match bonus starts at 20 minutes and the General's buff runs out at 20 minutes, so killing him earlier is both harder and worth less. A win gives 3 marks instead of 1.",
    walk=[["Wait for the timer bar to pass 21:00.", "g", []],
          ["Kill Drek'Thar.", "g", [], at(AV, 47.2, 87.0, "Drek'Thar")]]),
  E(id="av_e10", tag="PVP", title="After the game: spare marks and requeue",
    text="Requeue at the portal. Once Remember Alterac Valley! and Concerted Efforts are done, turn in spare AV marks 3 at a time at the Brigadier General for +100 Stormpike each.",
    at=at(AM, 39.3, 82.3, "Alliance Brigadier General"),
    why="Marks cap at 30, and Forever guides list Stormpike gear for gold only (no marks), so spare marks are best spent as rep.",
    walk=[["Walk into the Alterac Valley portal to requeue.", "g", [], at(AM, 39.5, 81.2, "AV portal, beside Lieutenant Haggerdin's camp")],
          ["With 3+ AV marks: turn in Remember Alterac Valley! (repeatable) at the Brigadier General.", "g", [], at(AM, 39.3, 82.3, "Alliance Brigadier General")]]),
  E(id="av_e11", tag="PVP", title="Skip list: what is not worth it",
    text="Skip these, they give no Stormpike rep in Forever's data:\n- Supply, stable, crystal and ram turn-ins in Dun Baldar (Ironforge rep only)\n- More Armor Scraps (10 Ironforge rep only)\n- Korrak the Bloodrager (no spawn in Forever's data)\n- Defending Dun Baldar or Stonehearth Bunker for long",
    why="Every minute on these is a minute not taking objectives, which are what pay rep since Nov 25.",
    walk=[]),
]))

# ---------------- Phase 4
def gear(item, name, rep_need, repName, price):
    return ["Buy %s at Thanthaldis Snowgleam (%s, about %s)." % (name, repName, price), "g", [], at(AM, 39.5, 81.7, "Thanthaldis Snowgleam"),
            C("function() return Has(%d) end" % item)]
P.append(dict(title="Rep milestones and rewards", sub="Friendly to Exalted",
  lead="Each standing unlocks an insignia quest at Lieutenant Haggerdin and new gear at Thanthaldis Snowgleam at the AV entrance. Gear costs gold only, no marks. Buy the Stormpike Battle Charger outside (about 200g), not from Gaelden Hammersmith inside Dun Baldar (about 800g). Exalted also completes the account-wide Master of Alterac Valley achievement, worth one Legacy point. Steps turn on by themselves when your rep is high enough.",
  steps=[
  step(id="av_m1", tag="REP", title="Friendly: Rise and Be Recognized", q=[7168], at=at(AM, 39.5, 81.2, "Lieutenant Haggerdin"),
    text="Turn in your Insignia Rank 1 to Haggerdin for Rank 2.",
    why="+100 Stormpike, 6,600 XP and a better insignia (trinket that also summons you to the graveyard).",
    walk=[["Reach Stormpike Friendly (3,000).", "g", [], None, C("function() return Rep() >= 3000 end")],
          ["Talk to Lieutenant Haggerdin, accept and turn in: Rise and Be Recognized.", "t", [7168], at(AM, 39.5, 81.2, "Lieutenant Haggerdin")]]),
  step(id="av_m2", tag="REP", title="Honored: insignia quest and first gear", q=[7169], at=at(AM, 39.5, 81.2, "Lieutenant Haggerdin"),
    text="Insignia Rank 3, then the Honored gear: Stormpike Soldier's Cloak, Stormpike Soldier's Pendant and Stormpike Plate Girdle are the tank-useful pieces.",
    why="+100 Stormpike and gear with stamina for tanking.",
    walk=[["Reach Stormpike Honored (9,000).", "g", [], None, C("function() return Rep() >= 9000 end")],
          ["Talk to Lieutenant Haggerdin, accept and turn in: Honored Amongst the Guard.", "t", [7169], at(AM, 39.5, 81.2, "Lieutenant Haggerdin")],
          gear(19084, "Stormpike Soldier's Cloak", 9000, "Honored", "7.5g"),
          gear(19097, "Stormpike Soldier's Pendant", 9000, "Honored", "7.2g"),
          gear(19091, "Stormpike Plate Girdle", 9000, "Honored", "4.7g")]),
  step(id="av_m3", tag="REP", title="Revered: insignia quest and Stormstrike Hammer", q=[7170], at=at(AM, 39.5, 81.2, "Lieutenant Haggerdin"),
    text="Insignia Rank 4, then Stormstrike Hammer.",
    why="+150 Stormpike, 8,300 XP, and a one-handed mace.",
    walk=[["Reach Stormpike Revered (21,000).", "g", [], None, C("function() return Rep() >= 21000 end")],
          ["Talk to Lieutenant Haggerdin, accept and turn in: Earned Reverence.", "t", [7170], at(AM, 39.5, 81.2, "Lieutenant Haggerdin")],
          gear(19104, "Stormstrike Hammer", 21000, "Revered", "32g")]),
  step(id="av_m4", tag="REP", title="Exalted: The Immovable Object, Don Julio's Band, the ram", q=[7171, 7172], at=at(AM, 39.5, 81.2, "Lieutenant Haggerdin"),
    text="The last two insignia quests, then the Exalted rewards. The Immovable Object is a shield, the main reason a tank farms this rep.",
    why="Exalted is the goal of the whole guide: The Immovable Object (tank shield), Don Julio's Band, the Stormpike Battle Charger and a Legacy point.",
    walk=[["Reach Stormpike Exalted (42,000).", "g", [], None, C("function() return Rep() >= 42000 end")],
          ["Talk to Lieutenant Haggerdin, accept and turn in: Legendary Heroes.", "t", [7171], at(AM, 39.5, 81.2, "Lieutenant Haggerdin")],
          ["Talk to Lieutenant Haggerdin, accept and turn in: The Eye of Command.", "t", [7172], at(AM, 39.5, 81.2, "Lieutenant Haggerdin")],
          gear(19321, "The Immovable Object", 42000, "Exalted", "80g"),
          gear(19325, "Don Julio's Band", 42000, "Exalted", "76g"),
          gear(19030, "Stormpike Battle Charger", 42000, "Exalted", "200g here, 800g inside AV")]),
]))

def phase_lua(p):
    steps = []
    for s in p['steps']:
        s = dict(s)
        if 'walk' in s:
            w2 = []
            for w in s['walk']:
                w = list(w)
                while len(w) < 5: w.append(None)
                # Lua table with possible nil holes: emit positional with nil
                w2.append(Raw('{ ' + ', '.join(L(x) for x in w).rstrip() + ' }'))
            s['walk'] = w2
        order = ['id','tag','title','text','q','at','where','warn','why','pickup','every','gain','check','walk']
        parts = []
        for k in order:
            if k in s and s[k] is not None: parts.append('%s = %s' % (k, L(s[k])))
        steps.append('    { ' + ', '.join(parts) + ' },')
    head = '  { title = %s, sub = %s, lvl = "", lead = %s, steps = {\n' % (L(p['title']), L(p['sub']), L(p['lead']))
    return head + '\n'.join(steps) + '\n  } },\n'

out = open('/home/user/av/AVGuide.body.lua', 'w')
out.write('local QI = {\n')
for q in sorted(qi_out): out.write('  [%d] = %s,\n' % (q, L(qi_out[q])))
out.write('}\n\nlocal PHASES = {\n')
for p in P: out.write(phase_lua(p))
out.write('}\n')
out.close()
print('ok')
