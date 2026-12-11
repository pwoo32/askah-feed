import json,re
exec(open('dq.py').read().split("for z in sorted")[0])
exec(open('route.py').read())
def qname(i,names): return Q[i][0] if i in Q else names.get(i,f"quest {i}")
def where(i):
    if i not in Q: return ""
    r=Q[i]
    g=gname(r[10])
    if r[11] and r[12]: return f"{g}, {MAPS.get(r[11],'?')} {r[12]:.1f}, {r[13]:.1f}"
    if r[10]>0: return f"{g} (inside the dungeon)"
    return "starts from an item"
# ---------- markdown
xpneed=187900+195000+202300+209800
out=[]
total_left=0
for P in PHASES:
    rows=[]
    seenq=set()
    for n,s in enumerate(P['steps'],1):
        qs=s['q']
        left=[i for i in qs if i not in done]
        xp=sum(Q[i][4] for i in left if i in Q and i not in seenq)
        seenq.update(qs)
        total_left+=xp
        if qs: status="Done" if not left else ("Partly done" if len(left)<len(qs) else "To do")
        else: status="Do it"
        ql=[]
        for i in qs:
            nm=qname(i,s['names'])
            lv=f" (L{Q[i][2]}, req {Q[i][3]}, {Q[i][4]:,} XP)" if i in Q else ""
            ql.append(("~~"+nm+"~~ done" if i in done else nm+lv))
        cell="; ".join(ql) if ql else ""
        text=s['text']
        if s.get('warn'): text+=" **Not confirmed:** "+s['warn']
        at=s.get('at')
        loc=f"{at[3]}, {MAPS[at[0]]} {at[1]}, {at[2]}" if at else ""
        rows.append((n,s['title'],s['tag'],loc,text,cell,status,xp))
    P['rows']=rows
json.dump([{k:v for k,v in P.items() if k!='steps'} for P in PHASES],open('phases.json','w'),indent=0)
print('XP in route (not done):',total_left,'need',xpneed)
for P in PHASES: print(P['key'], sum(r[7] for r in P['rows']))
