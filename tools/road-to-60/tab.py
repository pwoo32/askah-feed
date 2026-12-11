import json, re, sys
exec(open('dq.py').read().split("for z in sorted")[0])   # AQ data: Q (rows), done
exec(open('route.py').read())
AQ = Q
exec(open('fix.py').read())
assert not TEXT_PROBLEMS, TEXT_PROBLEMS                            # QI, PHASES fixed, Q = QuestieDB
exec(open('why.py').read())
exec(open('walk.py').read())
from qlib import Q as QDB, qn
LOG = {l['id']: l for l in json.load(open('log.json'))}
LVL = 56; LEVEL_XP = 187900
DONE_ALL = set(DONE)

def xp_at(q):
    a = AQ.get(q); base = a[4] if a else 0
    ql = QDB.get(q, {}).get('S', {}).get(5) or LVL
    d = LVL - ql
    f = 1 if d <= 5 else {6: .8, 7: .6, 8: .4, 9: .2}.get(d, .1)
    return int(round(base * f / 50.0) * 50) if f < 1 else base, f

def status(q):
    if q in DONE_ALL: return "Done"
    if q in LOG: return "Ready to turn in" if LOG[q]['done'] else "In your log"
    miss = []
    qi = QI.get(q)
    if qi:
        pa = qi['pany']
        if pa and not any(p in DONE_ALL for p in pa): miss.append(qn(pa[0]))
        miss += [qn(p) for p in qi['pall'] if p not in DONE_ALL]
        if miss: return "Locked: finish " + ", ".join(miss) + " first"
        if qi['req'] > LVL: return f"Needs level {qi['req']}"
    return "Not started"

# who unlocks whom, within the route
unlocks = {}
for q, qi in QI.items():
    for p in qi['pany'] + qi['pall']:
        unlocks.setdefault(p, []).append(q)
STEP_OF = {}
for pi, P in enumerate(PHASES, 1):
    for si, s in enumerate(P['steps'], 1):
        for q in s['q']: STEP_OF.setdefault(q, (pi, si, s))

def objective(q):
    t = (QDB.get(q, {}).get('8') or [b''])
    t = t[0] if t else b''
    t = t.decode() if isinstance(t, bytes) else str(t)
    return re.sub(r'\s+', ' ', t).strip()

def why(q, s):
    parts = []
    if q in QUEST_WHY: parts.append(QUEST_WHY[q])
    un = [qn(u) for u in unlocks.get(q, []) if u != q]
    if un: parts.append("Unlocks " + ", ".join(dict.fromkeys(un)) + ".")
    xp, f = xp_at(q)
    if xp:
        pct = 100.0 * xp / LEVEL_XP
        parts.append(f"{xp:,} XP ({pct:.1f}% of a level)" + (" at reduced XP, it is low level for you" if f < 1 else "") + ".")
    if not parts:
        tag = {'ATTUNE': 'Part of the attunement chain.', 'KEY': 'Part of the dungeon key chain.', 'BIS': 'On the BiS route.', 'RAID': 'Raid prep.'}.get(s['tag'], '')
        if tag: parts.append(tag)
    return " ".join(parts)

def step_xp(s):
    return sum(xp_at(q)[0] for q in s['q'] if q not in DONE_ALL)

def stepdone(s):
    if not s['q']: return False
    ok = DONE_ALL | (set(LOG) if s['id'] in PICKUP else set())
    return all(q in ok for q in s['q'])
def nextstep():
    for pi, P in enumerate(PHASES, 1):
        for si, s in enumerate(P['steps'], 1):
            if s['q'] and not stepdone(s): return pi, si, s

OFFROUTE = {
 8375: "Turn in 3 Alterac Valley Marks of Honor at an Alliance Brigadier General (Stormwind or Ironforge). Do it once you have the marks from AV.",
 8371: "Needs 3 marks each from Alterac Valley, Arathi Basin and Warsong Gulch. Only worth it if you play those battlegrounds.",
 6026: "Smokey LaRue (Light's Hope) wants 2 Thorium Bars, a Golden Rod, 8 Hi-Explosive Bombs and 8 Unstable Triggers. Optional; only if the parts are cheap.",
 3373: "Quest level 55, so still full XP, but it needs the Sunken Temple. Skip unless you go there.",
 735: "Low level for you (very little XP). Turn in at Gerrig Bonegrip in Ironforge only if you have the items; otherwise abandon.",
 4450: "Low level, little XP. Krinkle Goodsteel in Gadgetzan: turn in when you visit him for the Scholomance key, if you have the items.",
 2781: "Low level, little XP. Abandon unless you pass Caliph in Tanaris.",
 3362: "Low level, little XP. Abandon.",
 3042: "You have 10 of 20 Vials of Troll Temper. Low level, little XP: abandon unless you finish it while in Gadgetzan.",
 648: "Low level escort, little XP. Abandon.",
 3452: "Low level, little XP. Abandon.",
 3372: "Low level, little XP. Abandon.",
 93601: "Complete, but it turns in at Kog'thug in the Barrens; 390 XP. Abandon.",
}

from docx import Document
from docx.shared import Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH

doc = Document()
st = doc.styles['Normal']; st.font.name = 'Calibri'; st.font.size = Pt(10)

def table(headers, rows):
    t = doc.add_table(rows=1, cols=len(headers))
    t.style = 'Table Grid'
    for i, h in enumerate(headers):
        c = t.rows[0].cells[i]; c.text = ''; r = c.paragraphs[0].add_run(h); r.bold = True
    for row in rows:
        cells = t.add_row().cells
        for i, v in enumerate(row):
            cells[i].text = str(v)
    return t

doc.add_heading('Route, step by step, with why', 0)
doc.add_paragraph("Every step and every quest in the Road to 60 route, with what your character already has. "
                  "Status comes from your saved game data (quest log and completed quests, saved at 3:26 PM today). "
                  "\"What you do\" is the quest's own objective text from Forever's quest database, and XP is what you get at level 56 "
                  "(quests far below your level give less). The addon (/aq 60) shows the same live and updates as you play.")

pi, si, s = nextstep()
doc.add_heading('Start here', 1)
doc.add_paragraph(f"Your next step is phase {pi}, step {si}: {s['title']}. "
                  "Several pickups the route lists are already in your log, so the first trip is mostly turn-ins:")
START = []
for P in PHASES[:4]:
    for s_ in P['steps']:
        if s_['id'] in PICKUP and s_['q']:
            have = [qn(q) for q in s_['q'] if q in LOG]
            need = [qn(q) for q in s_['q'] if q not in LOG and q not in DONE_ALL]
            if not need: START.append(f"{s_['title']}: skip it, you already have " + ", ".join(have) + ".")
            elif have: START.append(f"{s_['title']}: you already have " + ", ".join(have) + "; only pick up " + ", ".join(need) + ".")
ready = [qn(q) for q, l in LOG.items() if l['done'] and q in STEP_OF]
if ready: START.insert(0, "Ready to turn in now: " + ", ".join(ready) + " (Marshal Windsor, in the Blackrock Depths prison).")
later = [qn(q) for q in LOG if q in STEP_OF and STEP_OF[q][0] > 4]
if later: START.append("Also already in your log, turned in later in the route: " + ", ".join(later) + ".")
for line in START:
    doc.add_paragraph(line, style='List Bullet')

doc.add_heading('Your quest log right now', 1)
rows = []
for q, l in LOG.items():
    nm = qn(q) if q in QDB else l['n']
    stt = "Ready to turn in" if l['done'] else "In progress"
    if q in STEP_OF:
        p_, s_, S_ = STEP_OF[q]
        plan = f"In the route: phase {p_}, step {s_} ({S_['title']}). " + why(q, S_)
    else:
        plan = OFFROUTE.get(q, "Not part of the route.")
    rows.append((nm, stt, plan))
rows.sort(key=lambda r: (0 if r[2].startswith('In the route') else 1))
table(['Quest', 'Status', 'What to do with it'], rows)

TAGN = {'ATTUNE': 'Attunement', 'KEY': 'Dungeon key', 'BIS': 'BiS', 'RAID': 'Raid', 'XP': 'XP'}
for pi, P in enumerate(PHASES, 1):
    doc.add_heading(f"{pi}. {P['title']} (level {P['lvl']})", 1)
    doc.add_paragraph(P['lead'])
    for si, s in enumerate(P['steps'], 1):
        left = [q for q in s['q'] if q not in DONE_ALL]
        state = "Done" if s['q'] and not left else ("You already have these" if stepdone(s) else "")
        doc.add_heading(f"Step {si}: {s['title']}" + (f" ({state})" if state else ""), 2)
        at = s.get('at'); loc = s.get('where') or (f"{at[3]}, {MAPS[at[0]]} {at[1]}, {at[2]}" if at else "")
        p = doc.add_paragraph(); r = p.add_run("Type: "); r.bold = True; p.add_run(TAGN[s['tag']])
        if loc:
            p = doc.add_paragraph(); r = p.add_run("Where: "); r.bold = True; p.add_run(loc)
        p = doc.add_paragraph(); r = p.add_run("Why: "); r.bold = True
        w = STEP_WHY.get(s['id'], '')
        xp = step_xp(s)
        if xp: w = (w + " " if w else "") + f"Quests left here are worth {xp:,} XP ({100.0*xp/LEVEL_XP:.0f}% of a level)."
        p.add_run(w)
        p = doc.add_paragraph(); r = p.add_run("Notes: "); r.bold = True; p.add_run(s['text'])
        if s.get('walk'):
            p = doc.add_paragraph(); r = p.add_run("Step by step:"); r.bold = True
            for k_, (line, kind, ids) in enumerate(s['walk'], 1):
                donel = (kind == 't' and all(q in DONE_ALL for q in ids)) or (kind == 'a' and all(q in DONE_ALL or q in LOG for q in ids)) or (kind == 'd' and all(q in DONE_ALL or (q in LOG and LOG[q]['done']) for q in ids))
                p = doc.add_paragraph(style='List Bullet')
                r = p.add_run(f"{k_}. "); r.bold = True
                r = p.add_run(("(already done) " if donel else "") + line)
        if s.get('warn'):
            p = doc.add_paragraph(); r = p.add_run("Not confirmed: "); r.bold = True; p.add_run(s['warn'])
        if s['q']:
            rows = []
            for q in s['q']:
                qi = QI.get(q, {})
                xpv, f = xp_at(q)
                g = [x for x in qi.get('givers', []) if x[0] == 'npc']
                giver = g[0][2] if g else 'item or object'
                rows.append((qn(q), status(q), str(qi.get('req', '')), f"{xpv:,}" if xpv else "", f"From {giver}. " + objective(q), why(q, s)))
            table(['Quest', 'Your status', 'Req level', 'XP now', 'What you do', 'Why'], rows)
doc.save('/mnt/user-data/outputs/route_step_by_step.docx')
print('saved')
