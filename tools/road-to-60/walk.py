# Child-simple walkthrough per step: go here, talk to X and accept these, kill these there, turn in here.
import pickle, statistics, re as _re
from qlib import Q as _Q, N as _N, qn as _qn, DONE as _DONE, pre_any as _pa, pre_all as _pl, reach as _reach
_I, _O = pickle.load(open('/home/user/qdb/items.pkl', 'rb'))
INST = {1583: "Blackrock Spire", 1584: "Blackrock Depths", 2017: "Stratholme", 2057: "Scholomance", 2557: "Dire Maul",
        2717: "Molten Core", 2159: "Onyxia's Lair", 25: "Blackrock Mountain", 1585: "Blackrock Depths"}
try: _LOGIDS = set(LOG)
except NameError:
    import json as _json; _LOGIDS = {l['id'] for l in _json.load(open('log.json'))}

def _nm(n): return _sname(_N, n, "a creature")

def _zone(area):
    if area in INST: return INST[area]
    ui = AREA2UI.get(area)
    return MAPS.get(ui) if ui in MAPS else None

def _where(spawns, prefer=None):
    """spawns {area: [[x,y],...]} -> 'Zone x, y' at the middle of the biggest group, or 'inside <dungeon>'."""
    if not spawns: return None
    areas = sorted(spawns.items(), key=lambda kv: (kv[0] != prefer, -len(kv[1])))
    for area, pts in areas:
        z = _zone(area)
        good = [p for p in pts if p and p[0] is not None and p[0] > 0]
        if good:
            x = statistics.median(p[0] for p in good); y = statistics.median(p[1] for p in good)
            return f"{z or 'map'} {x:.0f}, {y:.0f}" if z else None
        if area in INST: return "inside " + INST[area]
    return None

def _sp(tbl, i, key):
    d = tbl.get(i) if isinstance(i, int) else None
    v = d.get(key) if isinstance(d, dict) else None
    return v if isinstance(v, dict) else {}
def _npc_where(n, prefer=None): return _where(_sp(_N, n, '7'), prefer)
def _obj_where(o, prefer=None): return _where(_sp(_O, o, '4'), prefer)
def _sname(tbl, i, dflt):
    d = tbl.get(i) if isinstance(i, int) else None
    S = d.get('S') if isinstance(d, dict) else None
    if isinstance(S, list): S = S[0] if S and isinstance(S[0], dict) else None
    v = S.get(1) if isinstance(S, dict) else None
    return v.decode() if isinstance(v, bytes) else (str(v) if v else dflt)
def _oname(o): return _sname(_O, o, "object")
def _iname(i): return _sname(_I, i, "item")

def _objectives(q):
    o = _Q.get(q, {}).get('10')
    out = {1: [], 2: [], 3: []}
    if isinstance(o, list):
        for k, lst in enumerate(o, 1):
            if k in out: out[k] = lst or []
    elif isinstance(o, dict):
        for k, v in o.items():
            if k in out: out[k] = v or []
    return out

def _ids(e):
    x = e[0] if isinstance(e, (list, tuple)) else e
    if isinstance(x, (list, tuple)):
        return [i for i in x if isinstance(i, int)]
    return [x] if isinstance(x, int) else []

def _how(q, prefer):
    """Lines that say where to do each objective."""
    lines = []
    ob0 = _objectives(q)
    ob = {k: [[i] for e in v for i in _ids(e)] for k, v in ob0.items()}
    talk = {e2[0] for e2 in (ob0.get(1) or []) if isinstance(e2, (list, tuple)) and len(e2) > 2 and e2[2] == 5 and isinstance(e2[0], int)}
    for e in ob[1]:
        n = e[0]; w = _npc_where(n, prefer)
        lines.append(("talk to " if n in talk else "kill ") + _nm(n) + (f" (around {w})" if w else ""))
    for e in ob[2]:
        o = e[0]; w = _obj_where(o, prefer)
        lines.append(f"click {_oname(o)}" + (f" (around {w})" if w else ""))
    for e in ob[3]:
        i = e[0]; it = _I.get(i, {}) if isinstance(_I.get(i), dict) else {}
        src = []
        for n in (it.get('2') or [])[:3]:
            w = _npc_where(n, prefer); src.append(f"{_nm(n)}" + (f" ({w})" if w else ""))
        for o in (it.get('3') or [])[:2]:
            w = _obj_where(o, prefer); src.append(f"{_oname(o)} objects" + (f" ({w})" if w else ""))
        src = list(dict.fromkeys(src))
        lines.append(f"get {_iname(i)}" + (" from " + " or ".join(src) if src else " (the quest text above says how)"))
    t = _Q.get(q, {}).get('9')
    if t and isinstance(t, list) and len(t) > 1 and isinstance(t[1], dict):
        w = _where(t[1], prefer); txt = t[0].decode() if isinstance(t[0], bytes) else str(t[0])
        lines.append(f"{txt}" + (f" ({w})" if w else ""))
    return lines

def _objtext(q):
    t = (_Q.get(q, {}).get('8') or [b''])
    t = t[0] if t else b''
    return _re.sub(r'\s+', ' ', t.decode() if isinstance(t, bytes) else str(t)).strip()

def _starter(q):
    for k, n in starters(_Q.get(q, {})):
        if k == 'npc': return ('npc', n)
        if k == 'item': return ('item', n)
        if k == 'obj': return ('obj', n)
    return (None, None)

def _ender(q):
    for k, n in enders(_Q.get(q, {})):
        return (k, n)
    return (None, None)

LAST = {}
for _pi, _P in enumerate(PHASES):
    for _si, _s in enumerate(_P['steps']):
        for _q in _s['q']: LAST[_q] = (_pi, _si)

def walkthrough(s, done0, have0, here=None):
    """done0/have0: sets of quest ids done / in the log before this step."""
    prefer = None
    if s.get('at'):
        inv = {v: k for k, v in AREA2UI.items()}
        prefer = inv.get(s['at'][0])
    done, have = set(done0), set(have0)
    qs = [q for q in s['q'] if q in _Q]
    out = []
    if s.get('at'):
        a = s['at']; out.append((f"Go to {a[3]} in {MAPS.get(a[0], 'the zone')} ({a[1]:.0f}, {a[2]:.0f}).", 'g', []))
    elif s.get('where'):
        out.append((f"Go to {s['where']}.", 'g', []))
    for rnd in range(60):
        # 1. pick up everything that is offered now, grouped by giver
        avail = [q for q in qs if q not in done and q not in have and
                 (not _pa(q) or any(p in done for p in _pa(q))) and all(p in done for p in _pl(q))]
        groups = {}
        for q in avail:
            k, n = _starter(q)
            groups.setdefault((k, n), []).append(q)
        for (k, n), lst in groups.items():
            names = ", ".join(_qn(q) for q in lst)
            if k == 'npc':
                w = _npc_where(n, prefer)
                out.append((f"Talk to {_nm(n)}" + (f" ({w})" if w else "") + f" and accept: {names}.", 'a', lst))
            elif k == 'item':
                out.append((f"Loot {_iname(n)} (it drops in the area or the dungeon) and right-click it to start: {names}.", 'a', lst))
            elif k == 'obj':
                out.append((f"Click {_oname(n)}" + (f" ({_obj_where(n, prefer)})" if _obj_where(n, prefer) else "") + f" to start: {names}.", 'a', lst))
            have |= set(lst)
        # 2. do the objectives of everything you hold from this step (quests listed again later are only taken here)
        todo = [q for q in qs if q in have and q not in done and LAST.get(q) == here]
        if not todo: break
        for q in todo:
            t = _objtext(q); hw = _how(q, prefer)
            line = f"{_qn(q)}: {t}" if t else f"{_qn(q)}."
            if hw: line += "  Where: " + "; ".join(dict.fromkeys(hw)) + "."
            out.append((line, 'd', [q]))
        # 3. turn in, grouped by who takes them
        groups = {}
        for q in todo:
            groups.setdefault(_ender(q), []).append(q)
        def _gkey(item):
            (k, n), lst = item
            w = _npc_where(n, prefer) if k == 'npc' else None
            return (w is None or w.startswith('inside'), w or '')
        for (k, n), lst in sorted(groups.items(), key=_gkey, reverse=False):
            names = ", ".join(_qn(q) for q in lst)
            if k == 'npc':
                w = _npc_where(n, prefer)
                out.append((f"Go to {_nm(n)}" + (f" ({w})" if w else "") + f" and turn in: {names}.", 't', lst))
            else:
                out.append((f"Turn in {names} at {(_oname(n) if k == 'obj' else 'the quest object')}.", 't', lst))
        done |= set(todo); have -= set(todo)
    # the "go to" line only helps when nothing else says where to go
    if len(out) > 1 and out[0][1] == 'g': out = out[1:]
    return out, done, have

_d, _h = set(_DONE), set()
for _pi, P in enumerate(PHASES):
    for _si, s in enumerate(P['steps']):
        if s.get('locked'): continue
        s['walk'], _d, _h = walkthrough(s, _d, _h, (_pi, _si))
