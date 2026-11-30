#!/usr/bin/env python3
# price58.py TRACE.bin: price47.py with srawi on the rotator (v58: the rotate's class, mid at ROTF 0) against today's core, on a review140 itrace, counted rigidly as imodel.py
# does (every added bubble a lost cycle, nothing absorbed), in % of the busy frame.
# Today's core forwards every ALU result from EX. In the prototype a result is usable by a uop leaving EX L cycles
# after its producer left EX: fast 1, mid 2 (the rotate with ROTF = 0; cntlzw beside it), late 3 (the shifts by a
# register, sraw / srawi, from M2). The added wait of a consumer is L - d, d its EX-leave distance in the trace.
# Also: carry readers right behind sraw / srawi (EX-leave distance 1), with and without a read of its register:
# the case a forward of sraw's CA into the next carry-in is for.
import sys, collections, numpy as np
sys.path.insert(0, '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/review140/tools'); sys.path.insert(0, '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/tools')
import fpmodel; from idec import idec
fn = sys.argv[1]
T = fpmodel.load(fn)
n = T.n; acc = T.acc; busy = (T.fl & 4) != 0; s0 = (T.fl & 1) != 0
allc = int(acc.sum()) + int(busy.sum()); nb = int(busy.sum())
dt = np.dtype([('cyc', '<u4'), ('a', '<u4'), ('b', '<u4'), ('type', 'u1'), ('fl', 'u1'), ('c', 'u1', 12), ('pad', 'u1', 2)])
ev = np.fromfile(fn, dtype=dt); fm = np.nonzero(ev['type'] == 4)[0]; marks = {int(ev['a'][k]): k for k in fm}
ev = ev[marks[1]:marks[4] if 4 in marks else len(ev)]
typ = ev['type']; cyc = ev['cyc'].astype(np.int64); isl = np.nonzero(typ == 1)[0]
k7 = np.nonzero(typ == 7)[0]; pos = np.searchsorted(isl, k7, side='right') - 1
X = np.full(n, -1, np.int64)
for k, i in zip(k7[::-1], pos[::-1]):
    if i >= 0: X[i] = cyc[k]
def name(w):
    op = w >> 26; xo = (w >> 1) & 0x3FF; rc = w & 1
    if op == 23: return 'rlwnm' + '.' * rc
    if op == 21: return 'rlwinm' + '.' * rc
    if op == 20: return 'rlwimi' + '.' * rc
    if op == 31:
        nm = {24: 'slw', 536: 'srw', 792: 'sraw', 824: 'srawi', 26: 'cntlzw', 954: 'extsb', 922: 'extsh'}.get(xo)
        if nm: return nm + '.' * rc
    return ''
D = {}
def dec(w):
    r = D.get(w)
    if r is None: r = D[w] = idec(w); r['nm'] = name(w)
    return r
CARRY = {138, 136, 202, 234, 200, 232}
LAT = {'sraw': 3, 'srawi': 2, 'slw': 3, 'srw': 3, 'cntlzw': 2, 'rlwnm': 2, 'rlwinm': 2, 'rlwimi': 2, 'extsb': 1, 'extsh': 1}
ws = T.w.tolist()
last = [-1] * 32; lname = [''] * 32
cnt = collections.Counter(); wait = collections.Counter(); ev1 = collections.Counter(); d12 = collections.Counter()
ca = collections.Counter()
prev = -1
for i in range(n):
    if not s0[i] or T.killed[i]: continue
    r = dec(ws[i]); b = busy[i]
    if b and r['nm']: cnt[r['nm']] += 1
    if b and X[i] >= 0:
        need = [g for g in r['asrc']] + [g for g in r['osrc']]
        if r['cls'] in ('mtcrf', 'mtspr', 'mtsys'): need = []
        worst = {}
        for g in need:
            p = last[g]
            if p < 0 or X[p] < 0: continue
            d = X[i] - X[p]
            if d <= 0 or d > 3: continue
            nm = lname[g].rstrip('.')
            if nm in LAT:
                wv = LAT[nm] - d
                if wv > 0 and wv > worst.get(nm, 0): worst[nm] = wv
                if wv > 0: d12[(nm, d)] += 1
        for nm, wv in worst.items(): wait[nm] += wv; ev1[nm] += 1
        # a carry reader with sraw / srawi leaving EX the cycle before it
        if r['cls'] == 'add' and (ws[i] >> 26) == 31 and (((ws[i] >> 1) & 0x1FF) in CARRY) and prev >= 0:
            q = dec(ws[prev])
            if q['nm'].rstrip('.') in ('sraw', 'srawi') and X[prev] >= 0 and X[i] - X[prev] == 1:
                ca['reads its register' if q['gdst'] in r['osrc'] else 'independent'] += 1
            if q['nm'].rstrip('.') in ('sraw', 'srawi'): ca['any distance, next uop'] += 1
    if r['gdst'] >= 0: last[r['gdst']] = i; lname[r['gdst']] = r['nm']
    if r['udst'] >= 0: last[r['udst']] = i; lname[r['udst']] = ''
    prev = i
def pct(v): return 100.0 * v / allc
print('trace', fn.split('/')[-1], 'busy cycles', allc, 'busy uops', nb)
print('ops (busy):', ', '.join('%s %d' % kv for kv in sorted(cnt.items())))
print('added wait against today (rigid), by producer: cycles, consumers delayed, % of the busy frame; consumers at EX distance 1 / 2')
for nm in ('sraw', 'srawi', 'cntlzw', 'rlwnm', 'extsb', 'extsh', 'slw', 'srw', 'rlwinm', 'rlwimi'):
    print('  %-7s L%d %8d %8d %+7.3f%%   d1 %d d2 %d' % (nm, LAT[nm], wait[nm], ev1[nm], pct(wait[nm]), d12[(nm, 1)], d12[(nm, 2)]))
print('  new in v47 (sraw, srawi late; cntlzw, rlwnm mid at ROTF 0): %+.3f%%; cntlzw fast and rlwnm fast (ROTF 1): %+.3f%%' % (
    pct(wait['sraw'] + wait['srawi'] + wait['cntlzw'] + wait['rlwnm']), pct(wait['sraw'] + wait['srawi'])))
print('carry readers behind sraw / srawi:', dict(ca), ' a one-cycle hold for the independent ones at distance 1: %+.4f%%' % pct(ca['independent']))
