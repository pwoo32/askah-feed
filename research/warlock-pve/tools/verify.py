import sys,json,re;sys.path.insert(0,'/tmp/wl/s')
from lib import *; import fdj
J=fdj.load()
bz=open('/mnt/user-data/uploads/AddOns/AskAH/BlizzData.lua',encoding='utf8').read()
g=bz.split('gear',2)[-1]
feed={}
def blizz(i):
    for m in re.finditer(r'^T\[%d\]="([^\n]*)"$'%i,bz,re.M):
        if ':' in m[1] and '||' in m[1]: return m[1]
    return None
K={3:'INT',2:'STA',5:'SP',17:'HIT',18:'CRIT',13:'SPI'}
def facts(i):
    x=IT[i]; s=[]
    for k,v in srcs(x):
        z=Z.get(v.get('zoneId'),''); 
        n=N.get(v.get('npcId')) or v.get('npcName') or v.get('otherName') or v.get('name') or ''
        if k=='rep': n=F.get(v['repFactionId'],'')+' rep '+str(v['repLevel'])
        if k=='crafted': n='profession %s'%v.get('profession')
        s.append(f'{k}:{n}{" / "+z if z else ""}')
    j=J.get(i)
    b=blizz(i); chk='no Blizzard row'
    if b:
        d=dict(p.split(':') for f in b.split('|') for p in f.split(',') if re.fullmatch(r'[A-Z0-9]+:-?\d+',p))
        st=x['scalingOptions']['0'].get('stats',{})
        diff=[f'{n} sim {st.get(str(k),0)} api {d.get(n,0)}' for k,n in K.items() if int(d.get(n,0))!=int(st.get(str(k),0))]
        chk='stats match' if not diff else 'DIFF '+'; '.join(diff)+' raw '+b[:120]
    return s,(j and [(a,w.split(' > ')[-1]) for a,w in j[1]]),chk,{1:'BoP',2:'BoE',3:'BoU'}.get(x.get('bindType'),'?')
if __name__=='__main__':
    ids=set()
    for t in ('aff_wrack_raid_pre','aff_wrack_raid_raid'):
        r=json.load(open(f'/tmp/wl/r_{t}.json'))
        for s,v in r['slots'].items(): ids|={x[0] for x in v[:6]}
    for i in sorted(ids): print(i,IT[i]['name'],*facts(i),sep=' | ')
