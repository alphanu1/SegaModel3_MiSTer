#!/usr/bin/env python3
# icensus.py TRACE.bin: where the busy cycles of a review140 itrace go, by cause and instruction class, and the
# integer dependency distances a re-staged pipeline is priced with.
import sys, collections, numpy as np
sys.path.insert(0, '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/review140/tools'); sys.path.insert(0, sys.path[1].replace('review140', 'cpu-rebuild'))
import fpmodel; from idec import idec
CN = ['issue', 'dwait', 'muldiv', 'fpbusy', 'hold_o', 'loaduse', 'fpdep', 'redir', 'imiss', 'fslow', 'fbub', 'other']
T = fpmodel.load(sys.argv[1])
n = T.n; acc = T.acc; busy = (T.fl & 4) != 0
tot = acc.sum(axis=0); nb = int(busy.sum()); allc = int(tot.sum()) + nb
print('uops', n, 'busy issues', nb, 'busy cycles', allc)
for k in range(12):
    v = int(tot[k]) + (nb if k == 0 else 0)
    print('  %-8s %9d %6.2f%%' % (CN[k], v, 100.0 * v / allc))
D = {}
def dec(w):
    r = D.get(w)
    if r is None: r = D[w] = idec(w)
    return r
ws = T.w.tolist(); fl = T.fl.tolist(); s0 = [(f & 1) for f in fl]
# per class: uops, and the waits charged before each
ccnt = collections.Counter(); cw = collections.defaultdict(lambda: np.zeros(12, np.int64))
for i in range(n):
    if not busy[i]: continue
    c = dec(ws[i])['cls'] if s0[i] else 'uop2+'
    ccnt[c] += 1; cw[c] += acc[i]
print('class        uops   %uops |  waits before its issue, % of busy cycles: ' + ' '.join('%7s' % x for x in CN[1:]))
for c, k in ccnt.most_common():
    print('  %-8s %8d %6.2f | ' % (c, k, 100.0 * k / nb) + ' '.join('%7.2f' % (100.0 * cw[c][j] / allc) for j in range(1, 12)))
# load-use: the wait charged to a consumer, by how it uses the load's register
lastw = [-1] * 32   # last uop index writing each GPR
kind = [''] * 32
lu = collections.Counter(); luc = collections.Counter(); dist = collections.Counter()
agi = collections.Counter()
crlast = -1; crkind = ''
brd = collections.Counter()
hard = collections.Counter(); hardc = 0
for i in range(n):
    if not s0[i]: continue
    r = dec(ws[i])
    lw = int(acc[i][5])
    # which use meets the youngest producer
    for use, regs in (('addr', r['asrc']), ('data', r['dsrc']), ('op', r['osrc'])):
        for g in regs:
            p = lastw[g]
            if p < 0: continue
            dd = i - p
            if dd <= 3 and busy[i]:
                dist[(kind[g], use if use != 'op' else 'op:' + r['cls'], dd)] += 1
    if lw and busy[i]:
        # attribute to the youngest load producer among its sources
        best = None
        for use, regs in (('addr', r['asrc']), ('data', r['dsrc']), ('op', r['osrc'])):
            for g in regs:
                p = lastw[g]
                if p >= 0 and kind[g] in ('load', 'upd') or (p >= 0 and kind[g] == 'load'):
                    if best is None or p > best[0]: best = (p, use if use != 'op' else 'op:' + r['cls'], kind[g])
        key = (best[1] if best else 'none:' + r['cls'])
        lu[key] += lw; luc[key] += 1
    if r['br'] and r['crr'] and busy[i]:
        brd[(crkind, min(i - crlast, 6) if crlast >= 0 else 9)] += 1
    if r['crw']: crlast = i; crkind = r['cls']
    if r['gdst'] >= 0: lastw[r['gdst']] = i; kind[r['gdst']] = r['cls']
    if r['udst'] >= 0: lastw[r['udst']] = i; kind[r['udst']] = 'upd'
print('load-use wait cycles by the consumer\'s use (cycles, events):')
for k, v in lu.most_common(25): print('  %-16s %8d %7d  %5.2f%%' % (k, v, luc[k], 100.0 * v / allc))
print('producer class -> use, uop distance 1 / 2 / 3 (events, % of busy uops):')
agg = collections.defaultdict(lambda: [0, 0, 0])
for (pk, use, dd), v in dist.items(): agg[(pk, use)][dd - 1] += v
for k, v in sorted(agg.items(), key=lambda x: -sum(x[1]))[:60]:
    print('  %-8s -> %-12s %8d %8d %8d   %5.2f %5.2f %5.2f' % (k[0], k[1], v[0], v[1], v[2], 100.0 * v[0] / nb, 100.0 * v[1] / nb, 100.0 * v[2] / nb))
print('conditional branches by the CR producer before them and its distance:')
for k, v in sorted(brd.items(), key=lambda x: -x[1])[:30]: print('  %-8s d%d %8d %5.2f%%' % (k[0], k[1], v, 100.0 * v / nb))
# hard redirects: an issue with redirect cycles before it
hr = (acc[:, 7] > 0) & busy
print('issues after a hard redirect:', int(hr.sum()), 'redirect cycles', int(acc[hr][:, 7].sum()), 'fbub+fslow+imiss behind them', int(acc[hr][:, 8:11].sum()))
fb = (acc[:, 10] > 0) & busy & ~hr
print('issues after fetch bubbles only:', int(fb.sum()), 'cycles', int(acc[fb][:, 10].sum()), 'histogram', np.bincount(np.minimum(acc[fb][:, 10], 8)).tolist())
# what precedes a fetch bubble: the class of the previous first uop
pb = collections.Counter(); pbc = collections.Counter()
prev = -1
for i in range(n):
    if not s0[i]: continue
    if busy[i] and acc[i][10] > 0 and prev >= 0:
        c = dec(ws[prev])['cls']; pb[c] += int(acc[i][10]); pbc[c] += 1
    prev = i
print('fetch bubbles by the class of the instruction before:')
for k, v in pb.most_common(12): print('  %-8s %8d cycles %8d events %5.2f%%' % (k, v, pbc[k], 100.0 * v / allc))
