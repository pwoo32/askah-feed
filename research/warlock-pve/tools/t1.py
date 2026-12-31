import json,subprocess,os,itertools
R='/home/user/wowsims/forever/'
E={'head':2544,'neck':8218,'chest':8492,'wrist':7665,'hands':8492,'legs':2544,'feet':8492}
T={'head':280887,'shoulder':280882,'chest':280883,'hands':280888,'legs':280886,'feet':280889}
for b in('aff_wrack','destro','demo_shadow_brand'):
    g=json.load(open(f'/tmp/wl/r_{b}_raid_raid.json'))['gear']
    J=[]
    for n in(0,2,4):
        for c in itertools.combinations(T,n):
            J.append(dict(Label='+'.join(c) or 'base',Build=b,Ctx='raid',Items=[[T[k] if k in c else v[0],0 if k in c else v[1],7662 if k=='mh' else E.get(k,0) if v[0] else 0] for k,v in g.items()]))
    json.dump(J,open('/tmp/wl/x.json','w'))
    ps=[subprocess.Popen(['/tmp/wl/ask.test','-test.run','ZZAsk'],cwd=R+'sim/warlock',stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,env=dict(os.environ,JOBS='/tmp/wl/x.json',OUT='/tmp/wl/x.out',ITERS='2000',SHARD=str(s),OF='4')) for s in range(4)]
    [q.wait() for q in ps]
    o=sorted((( float(a[1]),a[0]) for s in range(4) for a in (l.split('\t') for l in open(f'/tmp/wl/x.out.{s}')) if len(a)>2 and a[1]!='ERR'),reverse=True)
    print(b,[x for x in o if x[1]=='base'],o[:4],flush=True)
