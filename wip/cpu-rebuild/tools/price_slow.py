#!/usr/bin/env python3
# price_lha.py TRACE.bin: the load mix of a review140 itrace and what sign-extending loads a cycle later would cost.
# For every sign-extending load (lha, lhau, lhax, lhaux; lwa does not exist on a 32-bit part): the nearest later uop
# that reads its register, by distance in issue order. A cycle later exposes a wait when that consumer is 1 .. 3 uops
# behind (today's load-use 3 already covers 1 .. 2): upper bound one cycle each (other waits may hide it).
import sys, collections, numpy as np
sys.path.insert(0, '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/review140/tools'); sys.path.insert(0, '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/tools')
import fpmodel; from idec import idec
T = fpmodel.load(sys.argv[1]); busy = (T.fl & 4) != 0; s0 = (T.fl & 1) != 0
ws = T.w.tolist(); n = T.n; nb = int(busy.sum()); allc = int(T.acc.sum()) + nb
D = {}
def dec(w):
    r = D.get(w)
    if r is None: r = D[w] = idec(w)
    return r
SLOW = set(sys.argv[2].split(',')) if len(sys.argv) > 2 else {'lha'}
kinds = collections.Counter(); dist = collections.Counter(); nlha = 0; nload = 0
for i in range(n):
    if not busy[i] or not s0[i]: continue
    w = ws[i]; op = w >> 26; xo = (w >> 1) & 0x3FF; r = dec(w)
    if r['mem'] != 'L' or r['fp']: continue
    nload += 1
    k = {32: 'lwz', 33: 'lwz', 34: 'lbz', 35: 'lbz', 40: 'lhz', 41: 'lhz', 42: 'lha', 43: 'lha', 46: 'lmw'}.get(op)
    if op == 31: k = {23: 'lwz', 55: 'lwz', 87: 'lbz', 119: 'lbz', 279: 'lhz', 311: 'lhz', 343: 'lha', 375: 'lha', 534: 'lwbrx', 790: 'lhbrx', 20: 'lwarx'}.get(xo, 'other')
    kinds[k] += 1
    if k not in SLOW: continue
    nlha += 1; g = r['gdst']; d = 0
    for j in range(i + 1, min(n, i + 12)):
        if not s0[j]: continue
        d += 1; q = dec(ws[j])
        if g in q['asrc'] or g in q['osrc'] or g in q['dsrc']: break
        if q['gdst'] == g or q['udst'] == g: d = 99; break
    else: d = 99
    dist[d] += 1
print(sys.argv[1].split('/')[-1], 'busy uops', nb, 'busy cycles', allc, 'integer loads', nload)
for k, v in kinds.most_common(): print('  %-6s %8d  %5.2f%% of loads  %5.2f%% of uops' % (k, v, 100.0 * v / nload, 100.0 * v / nb))
e3 = sum(v for d, v in dist.items() if d <= 3); e1 = dist[3]
print('  ' + '+'.join(sorted(SLOW)) + ': consumer at distance 1 / 2 / 3 / 4+ or none: %d / %d / %d / %d' % (dist[1], dist[2], dist[3], nlha - dist[1] - dist[2] - dist[3]))
print('  a cycle later: at most %d cycles (consumer within 3) = +%.3f%% of busy cycles; at least the distance-3 ones newly exposed %d = +%.3f%%' % (e3, 100.0 * e3 / allc, e1, 100.0 * e1 / allc))
