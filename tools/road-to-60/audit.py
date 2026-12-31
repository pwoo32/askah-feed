import pickle,re,sys,json
sys.path.insert(0,'/home/user/work')
Q,N=pickle.load(open('/home/user/qdb/qdb.pkl','rb'))
done=set(map(int,open('/home/user/work/done.txt').read().split()))
src=open('/home/user/work/dq.py').read().split("for z in sorted")[0]
g={}; exec(src,g); AQ=g['Q']; G=g['G']
r={}; exec(open('/home/user/work/route.py').read(),r); exec(open('/home/user/work/fix.py').read(),r); PHASES=r['PHASES']
from qlib import alliance
# blacklist
bl={}
for line in open('/mnt/user-data/uploads/_forever_/Interface/AddOns/Questie/Database/Corrections/QuestieQuestBlacklist.lua',encoding='utf-8'):
    m=re.match(r'\s*\[(\d+)\]\s*=\s*(.+?),\s*(--.*)?$',line)
    if not m: continue
    e=m.group(2).strip()
    val = (e=='true') or ('Questie.IsForever' in e and 'not Questie.IsForever' not in e and ' or Questie.IsForever' in e) or e=='Questie.IsForever'
    if val: bl[int(m.group(1))]=(m.group(3) or '').strip()
# phases
ph={}; cur=None
for line in open('/mnt/user-data/uploads/_forever_/Interface/AddOns/Questie/Database/Corrections/ContentPhases/Forever.lua',encoding='utf-8'):
    m=re.match(r'\s*\[(\d+)\]\s*=\s*\{',line)
    if m and cur is None or (m and int(m.group(1))<10): cur=int(m.group(1)); continue
    m=re.match(r'\s*\[(\d+)\]\s*=\s*true',line)
    if m and cur: ph[int(m.group(1))]=cur
def npcname(i): return N.get(i,{}).get('S',{}).get(1,b'?').decode()
order={}; pos=0
for pi,P in enumerate(PHASES):
    for si,s in enumerate(P['steps']):
        for q in s['q']:
            order.setdefault(q,(pi,si))
issues=[]
for q,(pi,si) in sorted(order.items(),key=lambda kv:kv[1]):
    if q in done: continue
    step=PHASES[pi]['steps'][si]
    if step.get('locked'): continue
    d=Q.get(q); tag=f"[{pi+1}.{si+1} {step['title'][:30]}] {q}"
    if not d: issues.append(f"{tag}: NOT IN QuestieDB"); continue
    S=d['S']; name=S[1].decode()
    if q in bl: issues.append(f"{tag} {name}: BLACKLISTED on Forever {bl[q]}")
    if q in ph and ph[q]>=3: issues.append(f"{tag} {name}: phase-locked (Forever phase {ph[q]}, not released)")
    races=S.get(6)
    if not alliance(races): issues.append(f"{tag} {name}: not Alliance (races {races})")
    cls=S.get(7)
    if cls and not cls & 1: issues.append(f"{tag} {name}: not for warriors (class {cls})")
    st=d.get('2')
    starts=[]
    if isinstance(st,list):
        if st and st[0]: starts += [('npc',n) for n in st[0]]
        if len(st)>1 and st[1]: starts += [('obj',n) for n in st[1]]
        if len(st)>2 and st[2]: starts += [('item',n) for n in st[2]]
    elif isinstance(st,dict):
        for k,v in st.items(): starts += [({1:'npc',2:'obj',3:'item'}[k],n) for n in v]
    names=[npcname(n) if k=='npc' else f"{k}:{n}" for k,n in starts]
    a=AQ.get(q)
    if a:
        gv=G[a[10]-1] if a[10]>0 else None
        pass
    for k,n in starts:
        if k=='npc' and not N.get(n,{}).get('7'): issues.append(f"{tag} {name}: starter {npcname(n)} has no spawn in Forever data")
    pre=d.get('13') or []
    if pre and not any(p in done for p in pre):
        ok=[p for p in pre if p in order and order[p]<= (pi,si)]
        if not ok: issues.append(f"{tag} {name}: needs one of {[(p, Q.get(p,{}).get('S',{}).get(1,b'?').decode()) for p in pre]} first, not done and not earlier in route")
    preg=d.get('12') or []
    for p in preg:
        if p not in done and not (p in order and order[p]<=(pi,si)):
            issues.append(f"{tag} {name}: needs {p} {Q.get(p,{}).get('S',{}).get(1,b'?').decode()} (group prereq), not done/not earlier")
    ex=d.get('16') or []
    if any(e in done for e in ex): issues.append(f"{tag} {name}: closed off, you did exclusive quest {[e for e in ex if e in done]}")
print(len(order),'quests checked'); print("\n".join(issues))
