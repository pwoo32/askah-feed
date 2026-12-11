# Post-pass: make the route obey Forever's quest DB. Exec'd after route.py.
import sys; sys.path.insert(0,'/home/user/qdb')
from qlib import Q, DONE, valid, reach, has_skill, skill_req, SKILL_NAMES, alliance, pre_any, pre_all, qn, BL, PH
FIXLOG=[]
def _pos():
    p={}
    for pi,P in enumerate(PHASES):
        for si,s in enumerate(P['steps']):
            for k,q in enumerate(s['q']): p.setdefault(q,(pi,si,k))
    return p
def _last():
    l={}
    for pi,P in enumerate(PHASES):
        for si,s in enumerate(P['steps']):
            for k,q in enumerate(s['q']): l[q]=(pi,si,k)
    return l
def _ok(p,pos,here):
    # the prerequisite must be finished (its last listing) no later than this spot
    if p in DONE: return True
    l=_LAST.get(p)
    return l is not None and (l[:2]<here[:2] or (l[:2]==here[:2] and pos.get(p,l)<here))
for it in range(3000):
    changed=False; pos=_pos(); _LAST=_last()
    for pi,P in enumerate(PHASES):
        for si,s in enumerate(P['steps']):
            if s.get('locked'): continue
            for k,q in enumerate(list(s['q'])):
                if q in DONE: continue
                here=(pi,si,s['q'].index(q))
                # drop quests Forever doesn't offer
                if not reach(q):
                    s['q'].remove(q); s.setdefault('dropped',[]).append(q)
                    import re as _re
                    m=_re.search(r'replaced by (\d+)',BL.get(q,''))
                    if m and valid(int(m.group(1))): s['q'].append(int(m.group(1)))
                    FIXLOG.append(f"dropped {q} {qn(q)} ({'blacklisted' if q in BL else 'not released' if PH.get(q,0)>=3 else ('needs '+SKILL_NAMES.get(skill_req(q)[0],'a profession')+' '+str(skill_req(q)[1])) if not has_skill(q) else 'wrong faction/class' if not valid(q) else 'its prerequisite is not available to an Alliance warrior'})")
                    changed=True; break
                need=[]
                pa=pre_any(q)
                if pa and not any(_ok(p,pos,here) for p in pa):
                    inroute=[p for p in pa if p in pos]
                    if inroute: need.append(min(inroute,key=lambda p:pos[p]))
                    else:
                        c=[p for p in pa if reach(p)]
                        if c: need.append(c[0])
                        else: need.append(None)
                for p in pre_all(q):
                    if not _ok(p,pos,here): need.append(p if reach(p) else None)
                if None in need:
                    s['q'].remove(q); s.setdefault('dropped',[]).append(q)
                    FIXLOG.append(f"dropped {q} {qn(q)} (its prerequisite is not available to an Alliance warrior)")
                    changed=True; break
                if not need: continue
                for p in need:
                    if p in pos:   # finished later in the route: move q right after where it is finished
                        s['q'].remove(q)
                        tp,ts,tk=_LAST[p]; T=PHASES[tp]['steps'][ts]['q']
                        T.insert(T.index(p)+1,q)
                        FIXLOG.append(f"moved {q} {qn(q)} after {p} {qn(p)} ({PHASES[tp]['steps'][ts]['id']})")
                    else:
                        s['q'].insert(s['q'].index(q),p)
                        FIXLOG.append(f"added {p} {qn(p)} before {q} {qn(q)} ({s['id']})")
                    changed=True; break
                if changed: break
            if changed: break
        if changed: break
    if not changed: break

for P in PHASES:
    for s in P['steps']:
        s['q']=list(dict.fromkeys(s['q']))

# ---- per-quest facts from QuestieDB, and "picked up elsewhere" notes
from qlib import N, nm, starters, enders
AREA2UI={616:2482,618:1452,1519:1453,1537:1455,46:1428,28:1422,139:1423,440:1446,357:1444,33:1434,15:1445,490:1449,16:1447,
         1657:1457,141:1438,331:1440,405:1443,1377:1451,493:1450,51:1427,3:1418,85:1420,130:1421,267:1424,47:1425,1:1426,12:1429,
         10:1431,38:1432,44:1433,40:1436,11:1437,1638:1456,1637:1454,148:1439,8:1435,45:1417,36:1416,4:1419,17:1413,215:1412,
         400:1441,406:1442,14:1411,361:1448,1497:1458,2597:1459,3277:1460,3358:1461}
def giver_info(q):
    d=Q.get(q) or {}
    out=[]
    for k,n in starters(d):
        if k!='npc': out.append((k,n,None,None,None,None)); continue
        sp=N.get(n,{}).get('7') or {}
        best=None
        for area,pts in sp.items():
            for x,y in pts:
                if x>0 and area in AREA2UI: best=(AREA2UI[area],x,y); break
            if best: break
        out.append(('npc',n,nm(n),*(best or (None,None,None))))
    return out
QI={}
for P in PHASES:
    for s in P['steps']:
        for q in s['q']:
            if q in QI or q not in Q: continue
            S=Q[q]['S']
            gi=giver_info(q)
            en=[]
            for k,n in enders(Q[q]):
                if k!='npc': en.append(('obj',n,None,None,None,None)); continue
                sp=N.get(n,{}).get('7') or {}; best=None
                for area,pts in sp.items():
                    for x,y in pts:
                        if x>0 and area in AREA2UI: best=(AREA2UI[area],x,y); break
                    if best: break
                en.append(('npc',n,nm(n),*(best or (None,None,None))))
            QI[q]=dict(name=S[1].decode(), req=S.get(4) or 0, lvl=S.get(5) or 0, givers=gi, enders=en,
                       pany=[p for p in pre_any(q) if valid(p) or p in DONE], pall=pre_all(q))
import math
_first=_pos()
for pi,P in enumerate(PHASES):
    for si,s in enumerate(P['steps']):
        at=s.get('at')
        if not at: continue
        far=[]
        blob=(s['text']+' '+s['title']+' '+at[3]).lower()
        for q in s['q']:
            if q in DONE or q not in QI: continue
            if _first[q][:2] < (pi,si): continue
            gnames=[x[2] for x in QI[q]['givers'] if x[0]=='npc']
            if any(w.lower() in blob for g in gnames for w in g.replace('"',' ').split() if len(w)>=4 and w.lower() not in ('third','with','from')): continue
            g=[x for x in QI[q]['givers'] if x[0]=='npc' and x[3]]
            if not g: continue
            if any(x[3]==at[0] and math.hypot(x[4]-at[1],x[5]-at[2])<6 for x in g): continue
            x=g[0]
            far.append(f"{QI[q]['name']} ({x[2]}, {MAPS.get(x[3], 'map '+str(x[3]))} {x[4]:.1f}, {x[5]:.1f})")
        if far: s['also']="Givers away from this spot: "+"; ".join(far)+"."

# Step texts that still name a quest the route dropped: these must be rewritten by hand.
TEXT_PROBLEMS=[]
for P in PHASES:
    for s in P['steps']:
        for d in s.get('dropped', []):
            n=qn(d)
            for P2 in PHASES:
                for s2 in P2['steps']:
                    if n in s2['text'] or n in s2['title']:
                        TEXT_PROBLEMS.append(f"{s2['id']} mentions dropped quest {n}")
