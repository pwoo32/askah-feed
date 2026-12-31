import json, sys
prof = sys.argv[1]; key = sys.argv[2]
db = json.load(open('/tmp/ws/forever/assets/database/db.json'))
it = {i['id']: i for i in db['items']}
W = json.load(open('/tmp/ws/weights.json'))[prof]
B = json.load(open('/tmp/ws/base.json'))[prof]
SW = json.load(open(f'/tmp/ws/swaps_{prof}.json'))
user = json.load(open('/tmp/ws/forever/ui/specs/warrior/dps/gear_sets/zz_user.gear.json'))['items']
hs = json.load(open(f'/tmp/ws/sweep_{prof}_hit.json'))
h0 = hs['_hitRating']
hit = sorted((float(k) + h0, v) for k, v in hs.items() if not k.startswith('_'))
def interp(x):
    for (a, ya), (b, yb) in zip(hit, hit[1:]):
        if a <= x <= b: return ya + (yb - ya) * (x - a) / (b - a)
    return hit[0][1] if x < hit[0][0] else hit[-1][1]
perStr = W['_dpsPerStr'][0]
w = {0: 1, 1: W['Agility'][0], 14: W['AttackPower'][0], 18: W['CritRating'][0], 21: W['ExpertiseRating'][0]}
def stats(iid):
    so = it[iid]['scalingOptions']['0']
    st = {int(k): v for k, v in so.get('stats', {}).items()}
    dps = so.get('unroundedDps') or 0
    return st, dps, it[iid].get('weaponSpeed')
def score(st, dps, spd, hitbase, new):
    s = sum(w.get(k, 0) * v for k, v in st.items())
    s += W['PseudoStatMainHandDps'][0] * dps * ((0.6 + 0.4 * spd / 3.3) / (0.6 + 0.4 * 3.6 / 3.3) if spd else 1)
    return s
# old AskAH Arms weights (0.19.16) at level 59 with 6% hit (hit >= 5 -> 0.2)
lf = 59 / 60
oldw = {0: 1, 1: 0.83 * lf, 14: 0.45, 18: 1.07 * lf, 17: 0.2, 2: 0.3}
def oldscore(st, dps, spd):
    s = sum(oldw.get(k, 0) * v for k, v in st.items())
    return s + 7.0 * dps * ((0.6 + 0.4 * spd / 3.3) if spd else 1)
rows = []
base = SW['base']
for label, d in SW.items():
    if label == 'base': continue
    swaps = json.load(open('/tmp/ws/swaps.json'))[label]
    pred = 0; old = 0; hitd = 0
    for idx, iid in swaps:
        n = stats(iid); o = stats(user[idx]['id'])
        pred += score(*n, 0, True) - score(*o, 0, False)
        old += oldscore(*n) - oldscore(*o)
        hitd += n[0].get(17, 0) - o[0].get(17, 0)
    pred_dps = pred * perStr + (interp(h0 + hitd) - interp(h0)) * B['dps'] / hs['0']
    old_dps = (old + 0.2 * hitd) * perStr  # old weights in Str points -> DPS at the sim's Str value
    rows.append((label, d - base, pred_dps, old_dps))
print(f'{prof}: base {base:.1f} DPS')
print('%-36s %8s %8s %8s' % ('swap', 'sim', 'new', 'old'))
for r in sorted(rows, key=lambda r: -r[1]): print('%-36s %8.1f %8.1f %8.1f' % r)
import statistics
def rank(xs): s = sorted(range(len(xs)), key=lambda i: xs[i]); r = [0]*len(xs); [r.__setitem__(i, k) for k, i in enumerate(s)]; return r
def spear(a, b):
    ra, rb = rank(a), rank(b); n = len(a)
    return 1 - 6 * sum((x - y) ** 2 for x, y in zip(ra, rb)) / (n * (n * n - 1))
sim = [r[1] for r in rows]
print('mean abs error new %.1f  old %.1f DPS' % (statistics.mean(abs(r[2]-r[1]) for r in rows), statistics.mean(abs(r[3]-r[1]) for r in rows)))
print('rank match (Spearman) new %.2f  old %.2f' % (spear(sim, [r[2] for r in rows]), spear(sim, [r[3] for r in rows])))
