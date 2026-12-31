import sys,json,subprocess,os
sys.path.insert(0,'/tmp/wl/s'); from lib import *
build,ctx,mode=sys.argv[1:4]   # mode pre|raid
ORDER=['head','neck','shoulder','back','chest','wrist','hands','waist','legs','feet','ring','ring2','trinket','trinket2','mh','off','wand']
ENCH={'head':2544,'neck':8218,'chest':8492,'wrist':7665,'hands':8492,'legs':2544,'feet':8492}
EXCL={19682,19683,19684}  # Bloodvine: Zul'Gurub materials, raid not open
WATCH={i['id'] for i in db['items'] if any(k=='rep' and v.get('repFactionId')==2819 for k,v in srcs(i))}
def st(i): return 'raid' if i['id'] in WATCH else stage(i)
C={}
for i in db['items']:
    if i['id'] in EXCL or not usable(i) or not slot(i) or not relevant(i): continue
    if i['quality']<2 or (i.get('reqLvl') or 60)<40 and i['type'] not in(11,12): continue
    s=st(i)
    if s=='raid' and mode=='pre': continue
    ss=sufs(i) or [0]
    C.setdefault(slot(i),[]).extend((i['id'],x) for x in ss)
def lin(c):
    i=IT[c[0]]; t=dict(i["scalingOptions"]["0"].get("stats",{}))
    r=i["scalingOptions"]["0"].get("randPropPoints",0)
    v=lambda k: t.get(str(k),0)+((SUF[c[1]]["unitStats"]["stats"][k]*r//10000) if c[1] else 0)
    sch=7 if build in("destro","demo_fire_brand") else 11
    return v(5)+v(sch)+0.35*(v(7)+v(11)-v(sch))+1.3*v(17)+0.8*v(18)+0.8*v(19)+0.35*v(3)+2*v(12)
for s in C:
    keep=set(sorted(C[s],key=lin,reverse=True)[:26])
    C[s]=[c for c in C[s] if c in keep or (not c[1] and (IT[c[0]].get("pseudoStats") or IT[c[0]].get("setId") and IT[c[0]].get("classAllowlist") or s=="trinket" and IT[c[0]].get("itemEffects") or IT[c[0]].get("procRate")))]
g=json.load(open(R+f'ui/specs/warlock/dps/gear_sets/{build}{"_preraid" if mode=="pre" else ""}.gear.json'))['items']
G={o:(x.get('id',0),0) for o,x in zip(ORDER,g)}
if G['ring2'][0]==12545: G['ring2']=(12543,0)
if G['ring'][0]==12545: G['ring']=(12543,0)
def items(G):
    out=[]
    for o in ORDER:
        i,s=G[o]; e=ENCH.get(o,0)
        if o=='mh': e=7662 if i and slot(IT[i])=='2h' else 2504
        out.append([i,s,e if i else 0])
    return out
def valid(G):
    seen={};ids=[v[0] for v in G.values() if v[0]]
    if len(set(ids))<len(ids): return False
    for i in ids:
        lc=IT[i].get('limitCategory')
        if lc:
            if lc in seen: return False
            seen[lc]=1
    return True
tag=f'{build}_{ctx}_{mode}'
def run(cfgs,iters):
    json.dump([dict(Label=str(k),Build=build,Ctx=ctx,Items=items(c)) for k,c in enumerate(cfgs)],open(f'/tmp/wl/j_{tag}.json','w'))
    ps=[subprocess.Popen(['/tmp/wl/ask.test','-test.run','ZZAsk','-test.timeout','0'],cwd=R+'sim/warlock',stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,env=dict(os.environ,JOBS=f'/tmp/wl/j_{tag}.json',OUT=f'/tmp/wl/o_{tag}',ITERS=str(iters),SHARD=str(s),OF='4')) for s in range(4)]
    [p.wait() for p in ps]; r={}
    for s in range(4):
        for l in open(f'/tmp/wl/o_{tag}.{s}'):
            p=l.rstrip('\n').split('\t')
            if p[0].isdigit() and len(p)>=2: r[int(p[0])]=None if p[1]=='ERR' else (float(p[1]),float(p[3]),float(p[4]))
    return r
SLOTS=[('head',['head']),('neck',['neck']),('shoulder',['shoulder']),('back',['back']),('chest',['chest']),('wrist',['wrist']),('hands',['hands']),('waist',['waist']),('legs',['legs']),('feet',['feet']),('ring',['ring','ring2']),('trinket',['trinket','trinket2']),('2h',['mh']),('1h',['mh']),('off',['off']),('wand',['wand'])]
pair={'1h':(22383,0),'off':(13353,0)}
def variants(G,cands):
    V=[]
    for s,oo in SLOTS:
        for c in cands.get(s,[]):
            for o in oo:
                H=dict(G)
                H[o]=c
                if s=='2h': H['off']=(0,0)
                if s=='1h': H['off']=pair['off']
                if s=='off':
                    if slot(IT[H['mh'][0]])=='2h': H['mh']=pair['1h']
                if valid(H): V.append((s,o,c,H))
    return V
def sweep(G,cands,iters):
    V=variants(G,cands); r=run([G]+[v[3] for v in V],iters); base=r[0]
    res={}
    for k,(s,o,c,H) in enumerate(V,1):
        x=r.get(k)
        if x and (c not in res.setdefault(s,{}) or x[0]>res[s][c][0]): res[s][c]=(x[0],x[1],x[2],o,H)
    return base,res
cand=C
for rnd in range(6):
    base,res=sweep(G,cand,800 if rnd==0 else 2500)
    print(rnd,tag,base,{s:len(v) for s,v in cand.items()},flush=True)
    if rnd==0:
        cand={s:[c for c,_ in sorted(v.items(),key=lambda t:-t[1][0])[:12]] for s,v in res.items()}
        for s,oo in SLOTS:
            for o in oo:
                if G[o][0] and slot(IT[G[o][0]])==s and G[o] not in cand[s]: cand[s].append(G[o])
    # best single upgrade in each slot, applied together (rings/trinkets one at a time)
    changed=False; N2=dict(G)
    for s in ('1h','off'): pair[s]=max(res[s].items(),key=lambda t:t[1][0])[0]
    for s,oo in SLOTS:
        if s in('1h','off','2h'): continue
        c,v=max(res[s].items(),key=lambda t:t[1][0])
        if v[0]>base[0]+1.0:
            H=dict(N2); H[v[3]]=c
            if valid(H): N2=H; changed=True
    w=max(((v[0],s,v) for s in('2h','1h','off') for v in res[s].values()),key=lambda t:t[0])
    if w[0]>base[0]+1.0: N2['mh'],N2['off']=w[2][4]['mh'],w[2][4]['off']; changed=True
    if not changed: break
    b2=run([G,N2],4000)
    if b2[1][0]<=b2[0][0]:
        # fall back to the single best change
        s,c,v=max(((s,c,v) for s in res for c,v in res[s].items()),key=lambda t:t[2][0]); N2=v[4]
    G=N2
base,res=sweep(G,cand,5000)
def nm(c): return IT[c[0]]['name']+(' '+SUF[c[1]]['name'] if c[1] else '')
out=dict(tag=tag,base=base,gear={o:[G[o][0],G[o][1],nm(G[o]) if G[o][0] else ''] for o in ORDER},slots={s:[[c[0],c[1],nm(c),round(v[0]-base[0],1),v[1],v[2],st(IT[c[0]])] for c,v in sorted(res[s].items(),key=lambda t:-t[1][0])] for s in res})
json.dump(out,open(f'/tmp/wl/r_{tag}.json','w'),indent=0)
print(tag,base); [print(' ',o,v) for o,v in out['gear'].items()]
