import sys,json,os,re;sys.path.insert(0,'/tmp/wl/s')
from lib import *; import verify
PN={2:'Blacksmithing',3:'Enchanting',4:'Engineering',8:'Leatherworking',11:'Tailoring',1:'Alchemy'}
RL={5:'Friendly',6:'Honored',7:'Revered',8:'Exalted'}
RN={250081:'Time-Lost Battalion (Vaelorian)',250079:'The Wild King (Valdrus Blackthorne)',250077:'Kathris the Haunted'}
def text(x):
    o=[]
    for k,v in srcs(x):
        z=Z.get(v.get('zoneId'),'') ; n=RN.get(v.get('npcId')) or N.get(v.get('npcId')) or v.get('npcName') or v.get('otherName') or v.get('name') or ''
        n={"Del'lynar's Effects":"Del'lynar Songwood (Del'lynar's Effects)","Cache of the Warden":"Sonya Darkhallow (Cache of the Warden)"}.get(n,n)
        if k=='rep': n=f"{F.get(v['repFactionId'])} {RL.get(v['repLevel'])}"; k='reputation'
        if k=='crafted': n=PN.get(v.get('profession'),'?')
        if k=='pvp': n='PvP reward'
        o.append(f"{k}: {n}"+(f" ({z})" if z else ''))
    j=verify.J.get(x['id'])
    for a,w in (j[1] if j else []):
        if a=='reals': o.append(f'{w} Tarnished Undermine Reals')
    if x['name'].startswith('Deathmist'): return 'Tier 0.5 quest chain (Deliana, Ironforge)'
    if x['id'] in (19595,19596): return 'reputation vendor: Illiyana Moonblaze (Ashenvale), Silverwing Sentinels'+(' Exalted (rank from guides)' if x['id']==19595 else ' (rank not confirmed)')
    return '; '.join(dict.fromkeys(o))
FEED=open('/tmp/wl/feed_ids.txt').read()
OUT={}
for t in ('aff_wrack_raid_pre','aff_wrack_raid_raid','aff_wrack_dungeon_pre','destro_raid_pre','demo_shadow_brand_raid_pre','destro_raid_raid','demo_shadow_brand_raid_raid'):
    p=f'/tmp/wl/r_{t}.json'
    if not os.path.exists(p): continue
    r=json.load(open(p)); S={}
    for s,v in r['slots'].items():
        L=[];green=0
        for i,su,name,d,h,c,stg in v:
            x=IT[i]
            if re.match(r"Outrider's|Defiler|Darkspear|Warlord|High Warlord|Champion's|Legionnaire|Blood Guard|First Sergeant",name): continue
            if su and x['quality']<3 or (su and 'World Drop' in text(x)):
                green+=1
                if green>2: continue
            f,j,chk,b=verify.facts(i)
            L.append(dict(id=i,suffix=su or None,name=name,dps_vs_best=d,stage=stg,source=text(x),bind=b,quality=x['quality'],
              boss_or_quest_in_journal_addon=bool(j) if j else None,blizzard_api=chk,on_philips_ah=(f'[{i}]=' in FEED)))
            if len(L)==7: break
        S[s]=L
    OUT[t]=dict(dps=r['base'][0],spell_hit_pct=r['base'][1],best_set=r['gear'],slots=S)
os.makedirs('/mnt/project-files/research/warlock-pve',exist_ok=True)
json.dump(OUT,open('/mnt/project-files/research/warlock-pve/gear.json','w'),indent=1)
print({k:v['dps'] for k,v in OUT.items()})
