exec(open('route.py').read())
exec(open('fix.py').read())
def ls(s): return '"'+s.replace('\\','\\\\').replace('"','\\"')+'"'
L=[]
for P in PHASES:
    L.append("  { title = %s, lvl = %s, lead = %s, steps = {" % (ls(P['title']), ls(P['lvl']), ls(P['lead'])))
    for s in P['steps']:
        parts=[f"id = {ls(s['id'])}", f"tag = {ls(s['tag'])}", f"title = {ls(s['title'])}", f"text = {ls(s['text'])}"]
        if s['q']: parts.append("q = { "+", ".join(map(str,s['q']))+" }")
        if s['names']: parts.append("names = { "+", ".join(f"[{k}] = {ls(v)}" for k,v in s['names'].items())+" }")
        if s.get('at'): a=s['at']; parts.append(f"at = {{ {a[0]}, {a[1]}, {a[2]}, {ls(a[3])} }}")
        if s.get('where'): parts.append(f"where = {ls(s['where'])}")
        if s.get('warn'): parts.append(f"warn = {ls(s['warn'])}")
        if s.get('also'): parts.append(f"also = {ls(s['also'])}")
        if s.get('dropped'): parts.append("dropped = { "+", ".join(map(str,s['dropped']))+" }")
        L.append("    { "+", ".join(parts)+" },")
    L.append("  } },")
L.append("}")
L.append("")
L.append("-- Per-quest facts from Forever's QuestieDB (v1.1.12, Dec 9): name, required level, quest level,")
L.append("-- givers {npcId, name, uiMap, x, y} (npcId 0 = item/object), prerequisites any-of / all-of.")
L.append("R.QI = {")
for q,v in sorted(QI.items()):
    gs=[]
    for g in v['givers']:
        if g[0]=='npc':
            gs.append("{ %d, %s, %s, %s, %s }"%(g[1],ls(g[2]),g[3] or 0,round(g[4],1) if g[4] else 0,round(g[5],1) if g[5] else 0))
        else: gs.append("{ 0, %s }"%ls(g[0]+" "+str(g[1])))
    L.append("  [%d] = { name = %s, req = %d, lvl = %d, givers = { %s }, pany = { %s }, pall = { %s }, pnames = { %s } },"%(
        q, ls(v['name']), v['req'], v['lvl'], ", ".join(gs), ", ".join(map(str,v['pany'])), ", ".join(map(str,v['pall'])),
        ", ".join("[%d] = %s"%(p,ls(qn(p))) for p in v['pany']+v['pall'])))
L.append("}"); open("route_data.lua","w").write("\n".join(L))
