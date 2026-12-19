import pickle,re
Q,N=pickle.load(open('/home/user/qdb/qdb.pkl','rb'))
DONE=set(map(int,open('/home/user/work/done.txt').read().split()))
BASE='/mnt/user-data/uploads/_forever_/Interface/AddOns/Questie/Database/Corrections/'
BL={}
for line in open(BASE+'QuestieQuestBlacklist.lua',encoding='utf-8'):
    m=re.match(r'\s*\[(\d+)\]\s*=\s*(.+?),\s*(--.*)?$',line)
    if not m: continue
    e=m.group(2).strip()
    if e=='true' or e=='Questie.IsForever' or (' or Questie.IsForever' in e and 'not Questie.IsForever' not in e):
        BL[int(m.group(1))]=(m.group(3) or '').strip()
PH={}; cur=None
for line in open(BASE+'ContentPhases/Forever.lua',encoding='utf-8'):
    m=re.match(r'\s*\[(\d+)\]\s*=\s*\{',line)
    if m and int(m.group(1))<10: cur=int(m.group(1)); continue
    m=re.match(r'\s*\[(\d+)\]\s*=\s*true',line)
    if m and cur: PH[int(m.group(1))]=cur
def qn(i): return Q.get(i,{}).get('S',{}).get(1,b'?').decode()
def nm(i): return N.get(i,{}).get('S',{}).get(1,b'?').decode()
def alliance(r):
    if r is None or r==0: return True
    if r & (1<<32): return True          # Forever's Alliance flag
    if r & (1<<33): return False         # Forever's Horde flag
    return (r & 0xFFFFFFFF) & 77 != 0
# Richard's professions (AskAH saved data, Dec 10): skill line id -> skill
SKILLS = {185: 300, 356: 164, 197: 232, 129: 300, 171: 291}
SKILL_NAMES = {164: 'Blacksmithing', 165: 'Leatherworking', 171: 'Alchemy', 182: 'Herbalism', 185: 'Cooking', 186: 'Mining',
               197: 'Tailoring', 202: 'Engineering', 333: 'Enchanting', 356: 'Fishing', 393: 'Skinning', 129: 'First Aid', 755: 'Jewelcrafting'}
def skill_req(q):
    r = Q.get(q, {}).get('18')
    return (r[0], r[1]) if r else None
def has_skill(q):
    r = skill_req(q)
    return r is None or r[0] in SKILLS
def valid(q):
    d=Q.get(q)
    if not d or q in BL or PH.get(q,0)>=3: return False
    S=d['S']; r=S.get(6); c=S.get(7)
    if not alliance(r): return False
    if not has_skill(q): return False
    if c and not c&1: return False
    return True
def starters(d):
    st=d.get('2'); out=[]
    if isinstance(st,list):
        for k,lst in enumerate(st):
            for n in (lst or []): out.append((['npc','obj','item'][k],n))
    elif isinstance(st,dict):
        for k,v in st.items(): out+=[({1:'npc',2:'obj',3:'item'}[k],n) for n in v]
    return out
def enders(d):
    st=d.get('3'); out=[]
    if isinstance(st,list):
        for k,lst in enumerate(st):
            for n in (lst or []): out.append((['npc','obj','x'][k],n))
    elif isinstance(st,dict):
        for k,v in st.items(): out+=[({1:'npc',2:'obj'}.get(k,'x'),n) for n in v]
    return out
def pre_any(q): return list(Q.get(q,{}).get('13') or [])
def pre_all(q): return list(Q.get(q,{}).get('12') or [])
_R={}
def reach(q,stack=()):
    if q in DONE: return True
    if q in _R: return _R[q]
    if q in stack: return False
    ok=valid(q)
    if ok:
        pa=pre_any(q)
        if pa and not any(reach(p,stack+(q,)) for p in pa): ok=False
        if ok and not all(reach(p,stack+(q,)) for p in pre_all(q)): ok=False
    _R[q]=ok; return ok
