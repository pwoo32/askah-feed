exec(open('dq.py').read().split("for z in sorted")[0])
exec(open('route.py').read())
AQ=Q
exec(open('fix.py').read())
LVL=56
def esc(t): return t.replace('|','/').replace('\n',' ')
parts=[]
for pi,P in enumerate(PHASES,1):
    L=[f"### {pi}. {P['title']} (level {P['lvl']})","",P['lead'],"","| # | Step | Where | What to do | Quests | Status |","| --- | --- | --- | --- | --- | --- |"]
    for n,s in enumerate(P['steps'],1):
        qs=s['q']; left=[i for i in qs if i not in done and i not in DONE]
        status=("Done" if not left else "Partly done" if len(left)<len(qs) else "To do") if qs else "Do it"
        ql=[]
        for i in qs:
            nm=QI[i]['name'] if i in QI else s['names'].get(i,str(i))
            if i in done or i in DONE: ql.append(f"~~{nm}~~"); continue
            bits=[]
            if i in QI and QI[i]['req']>LVL: bits.append(f"req {QI[i]['req']}")
            if i in AQ and AQ[i][4]: bits.append(f"{AQ[i][4]:,} XP")
            ql.append(nm+(f" ({', '.join(bits)})" if bits else ""))
        at=s.get('at'); loc=s.get("where") or (f"{at[3]}, {MAPS[at[0]]} {at[1]}, {at[2]}" if at else "Inside the dungeon" if s['tag'] in ('KEY','ATTUNE','BIS','RAID') and qs else "")
        text=s['text']+((" "+s['also']) if s.get('also') else "")+((" Not confirmed: "+s['warn']) if s.get('warn') else "")
        tag={'ATTUNE':'Attunement: ','KEY':'Key: ','BIS':'BiS: ','RAID':'Raid: ','XP':''}[s['tag']]
        L.append(f"| {n} | {esc(tag+s['title'])} | {esc(loc)} | {esc(text)} | {esc('; '.join(ql))} | {status} |")
    parts.append("\n".join(L))
open('route_md_1.md','w').write("## The route\n\nEach row lists its quests with their Forever XP and, where it is above 56, the level you must be to accept them (from Forever's current quest database); struck-through quests are already done on Richard. Coordinates are Forever map coordinates from QuestieDB player traces; for Eastern Plaguelands, Stormwind and Redridge they differ from Classic guides because Forever redrew those maps.\n\n"+"\n\n".join(parts[:4]))
open('route_md_2.md','w').write(parts[4])
open('route_md_3.md','w').write("\n\n".join(parts[5:]))
