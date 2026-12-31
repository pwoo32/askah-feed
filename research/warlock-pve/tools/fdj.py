import re
B='/mnt/user-data/uploads/AddOns/ForeverDungeonJournal/'
def load():
    J={}
    def add(i,n,w): J.setdefault(int(i),(n,[]))[1].append(w)
    st=[]; 
    for l in open(B+'Data/Dungeons.lua',encoding='utf8'):
        ind=len(l)-len(l.lstrip())
        m=re.match(r'\s*(?:name|title)\s*=\s*"((?:[^"\\]|\\.)*)"',l)
        k=re.match(r'\s*\["([^"]+)"\]\s*=\s*\{',l)
        if m or k:
            while st and st[-1][0]>=ind: st.pop()
            st.append((ind,(m or k).group(1)))
        q='quest' if 'rewardItems' in l else 'drop'
        for a in re.finditer(r'\{(\d{3,6}),\s*"((?:[^"\\]|\\.)*)"',l):
            add(a[1],a[2],(q,' > '.join(x[1] for x in st)))
    cur=None
    for n,l in enumerate(open(B+'Systems/Raids.lua',encoding='utf8'),1):
        k=re.match(r'        \["([^"]+)"\]\s*=\s*\{',l)
        if k: cur=k[1]
        elif re.match(r'    \},?\s*$',l): cur=None
        if cur and n<2345:
            for a in re.finditer(r'\{(\d{3,6}),\s*"((?:[^"\\]|\\.)*)"',l): add(a[1],a[2],('raid',cur))
    u=open(B+'Systems/UndermineReals.lua',encoding='utf8').read()
    nm=dict(re.findall(r'\[(\d+)\] = "([^"]+)"',u))
    for i,c in re.findall(r'\{ (\d{6}), (\d+) \},',u): add(i,nm.get(i,'?'),('reals',c))
    return J
if __name__=='__main__':
    J=load(); print(len(J))
    for i in (22267,18691,18467,13968,278495,278539,278441,280208,278229,272438,278981,18497,280057,19050,14146,22383,11934,862,13937,22342,18403): print(i,J.get(i))
