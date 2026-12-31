import json,re
R='/home/user/wowsims/forever/'
OFF={5}; WAND=5
db=json.load(open(R+'assets/database/db.json'))
IT={i['id']:i for i in db['items']}; Z={z['id']:z['name'] for z in db['zones']}; N={n['id']:n['name'] for n in db['npcs']}
F={f['id']:f.get('name') for f in db['factions']}
SUF={s['id']:s for s in db['randomSuffixes']}
RAIDZ={16597,16871,2159}; CLOSED={3428,3456,2677,3429,1977,2717}
PROF={}
SLOT={1:'head',2:'neck',3:'shoulder',4:'back',5:'chest',6:'wrist',7:'hands',8:'waist',9:'legs',10:'feet',11:'ring',12:'trinket'}
def slot(i):
    t=i.get('type')
    if t in SLOT: return SLOT[t]
    if t==13:
        if i.get('handType')==4: return '2h'
        if i.get('weaponType') in OFF: return 'off'
        return '1h'
    if t==14: return 'wand' if i.get('rangedWeaponType')==WAND else None
def srcs(i):
    out=[]
    for s in i.get('sources',[]):
        for k,v in s.items():
            if 2 in (v.get('faction'),v.get('factionId')): continue
            if k=='drop' and v.get('zoneId') in CLOSED: continue
            out.append((k,v))
    return out
def usable(i):
    if i.get('factionRestriction')==2 or i.get('phase',1)>1 or 'type' not in i: return False
    if i.get('classAllowlist') and 9 not in i['classAllowlist']: return False
    if i.get('reqLvl',0)>60: return False
    if i['type']<11 and i.get('armorType') not in (None,0,1): return False
    return bool(srcs(i))
def stage(i):
    """raid if every way to get it is a raid drop"""
    s=srcs(i)
    if any(k=='drop' and v.get('zoneId') in RAIDZ for k,v in s) or i['id'] in T1: return 'raid'
    if any(k=='pvp' for k,v in s): return 'pvp'
    return 'pre'
T1=set()
SPELL=(3,4,5,7,11,12,17,18,19)
def sufs(i):
    out=[]
    for s in i.get('randomSuffixOptions',[]):
        st=SUF[s].get('unitStats',{}).get('stats') or []
        if len(st)>11 and (st[5] or st[11] or st[7]): out.append(s)
    return out
def relevant(i):
    st=i['scalingOptions']['0'].get('stats',{})
    return any(str(k) in st for k in (4,5,7,11,12,17,18,19)) or bool(i.get('itemEffects')) and i['type'] in (11,12) or i.get('pseudoStats') or bool(sufs(i)) or i.get('setId') and i.get('classAllowlist')
