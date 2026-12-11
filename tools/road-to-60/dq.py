import json
d=json.load(open('qd.json'));Q={int(k):v for k,v in d['Q'].items()};Z=d['zones'];G=d['givers'];cn={int(k):v for k,v in d['cn'].items()}
done=set(map(int,open('done.txt').read().split()))
prev={}
for a,b in cn.items(): prev.setdefault(b,[]).append(a)
def gname(i): return G[i-1] if i>0 else 'item/none'
DZ={9,11,21,51,61,37,12}
def show(q):
    r=Q[q]
    return f"{q:>6} {'DONE' if q in done else '    '} {r[0][:42]:42} {Z[r[1]-1][:12]:12} L{r[2]} req{r[3]} xp{r[4]} f{r[6]} c{r[7]} k{r[8]} giver={gname(r[10])}@{r[11]} {r[12]},{r[13]} turnin={gname(r[14])}@{r[15]} {r[16]},{r[17]}"
for z in sorted(DZ):
    print('==',Z[z-1])
    for q in sorted(Q):
        r=Q[q]
        if r[1]==z and r[6]!=2: print(show(q))
