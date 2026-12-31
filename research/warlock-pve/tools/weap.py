# re-rank one-hand and off-hand items for Affliction with the +30 Spell Power weapon enchant
import json,subprocess,os,sys
R='/home/user/wowsims/forever/'
E={'head':2544,'neck':8218,'chest':8492,'wrist':7665,'hands':8492,'legs':2544,'feet':8492}
for t in ('aff_wrack_raid_pre','aff_wrack_raid_raid','aff_wrack_dungeon_pre'):
    p=f'/tmp/wl/r_{t}.json'; r=json.load(open(p)); g=r['gear']
    off=r['slots']['off'][0][:2]; mh=r['slots']['1h'][0] if t.endswith('raid_raid') else [22383,0]
    def I(m,o):
        return [([m[0],m[1],2504] if k=='mh' else [o[0],o[1],0] if k=='off' else [v[0],v[1],E.get(k,0) if v[0] else 0]) for k,v in g.items()]
    base=[[v[0],v[1],7662 if k=='mh' else E.get(k,0) if v[0] else 0] for k,v in g.items()]
    J=[('base',base)]+[(f'1h {n}',I(x,off)) for n,x in enumerate(r['slots']['1h'])]+[(f'off {n}',I(mh,x)) for n,x in enumerate(r['slots']['off'])]
    json.dump([dict(Label=l,Build='aff_wrack',Ctx=t.split('_')[2],Items=i) for l,i in J],open('/tmp/wl/w.json','w'))
    ps=[subprocess.Popen(['/tmp/wl/ask.test','-test.run','ZZAsk'],cwd=R+'sim/warlock',stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,env=dict(os.environ,JOBS='/tmp/wl/w.json',OUT='/tmp/wl/w.out',ITERS='5000',SHARD=str(s),OF='4')) for s in range(4)]
    [q.wait() for q in ps]; o={}
    for s in range(4):
        for l in open(f'/tmp/wl/w.out.{s}'): a=l.split('\t'); o[a[0]]=float(a[1]) if a[1]!='ERR' else 0
    for sl in('1h','off'):
        for n,x in enumerate(r['slots'][sl]): x[3]=round(o[f'{sl} {n}']-o['base'],1)
        r['slots'][sl].sort(key=lambda x:-x[3])
        print(t,sl,[(x[2],x[3],x[6]) for x in r['slots'][sl][:5]])
    json.dump(r,open(p,'w'),indent=0)
