#!/usr/bin/env python3
# price49.py TRACE.bin: multiply and divide (v49) against today's core, on a review140 itrace, counted rigidly as
# price47.py does (every added bubble a lost cycle, every removed one a gained cycle, nothing absorbed), in % of the
# busy frame. X is today's EX-leave cycle of each instruction.
# Today's core: a multiply holds EX three cycles (two held), a divide 36 (35 held; 4, three held, for the special
# cases), and the result is forwarded from EX's result as the op leaves: a consumer may leave EX one cycle after it.
# v49: a multiply leaves EX after one cycle and its result is usable by a uop leaving EX L cycles after it: L = 3 (class
# 2, from M2: the default) or L = 4 (class 3, from WB: the fallback). The uops behind it gain the two held cycles.
# A divide leaves EX after one cycle, the two uops behind it go ahead, the hold falls as it reaches M2 (the load-miss
# fix path) and is lifted so that the uop issued then leaves EX when today's next uop would; a consumer of the
# quotient leaves EX at today's time. So the gain per divide is the number of uops among the next two that are not
# its consumers and go before the first that is, less one when the third was issued and taken back (rigid). Record forms of either serialize (nothing issues behind
# them until their CR0 can be forwarded): no gain, no loss.
import sys, collections, numpy as np
sys.path.insert(0, '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/review140/tools'); sys.path.insert(0, '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/tools')
import fpmodel; from idec import idec
fn = sys.argv[1]
T = fpmodel.load(fn)
n = T.n; acc = T.acc; busy = (T.fl & 4) != 0; s0 = (T.fl & 1) != 0
allc = int(acc.sum()) + int(busy.sum()); nb = int(busy.sum())
X = T.X
def name(w):
    op = w >> 26; xo = (w >> 1) & 0x1FF; rc = w & 1; oe = (w >> 10) & 1
    if op == 7: return 'mulli'
    if op == 31:
        nm = {235: 'mullw', 75: 'mulhw', 11: 'mulhwu', 491: 'divw', 459: 'divwu'}.get(xo)
        if nm: return nm + 'o' * oe + '.' * rc
    return ''
D = {}
def dec(w):
    r = D.get(w)
    if r is None: r = D[w] = idec(w); r['nm'] = name(w)
    return r
ws = T.w.tolist()
cnt = collections.Counter(); prevd = collections.Counter(); dist = collections.Counter()
wait3 = collections.Counter(); wait4 = collections.Counter(); ev3 = collections.Counter(); ev4 = collections.Counter()
dgain = collections.Counter(); serial = collections.Counter()
last = [-1] * 32
seq = [i for i in range(n) if s0[i] and not T.killed[i]]
pos = {i: k for k, i in enumerate(seq)}
for k, i in enumerate(seq):
    r = dec(ws[i]); b = busy[i]
    nm = r['nm']
    if b and nm:
        cnt[nm] += 1
        base = nm.rstrip('.').rstrip('o')
        if nm.endswith('.'): serial[base] += 1
        if k > 0 and X[i] >= 0 and X[seq[k - 1]] >= 0: prevd[(base, min(int(X[i] - X[seq[k - 1]]), 40))] += 1
        if base.startswith('div') and not nm.endswith('.') and not nm.endswith('o'):
            # the uops behind that go ahead: up to two, until a consumer (or a second divide, held behind the first);
            # with both gone ahead, the third, if it is not a consumer either, was issued as the divide reached M2 and is
            # taken back, and issues a cycle after the hold rises (the undo's wait): it gains one, not two
            g = 0; nxt = seq[k + 1:k + 4]
            def cons(j):
                q = dec(ws[j]); return r['gdst'] in q['asrc'] + q['osrc'] + q['dsrc'] or q['nm'].startswith('div')
            for j in nxt[:2]:
                if cons(j): break
                g += 1
            if g == 2 and len(nxt) == 3 and not cons(nxt[2]): g = 1
            dgain[base] += g
    if b and X[i] >= 0:
        need = r['asrc'] + r['osrc']; dsrc = r['dsrc']
        if r['cls'] in ('mtcrf', 'mtspr', 'mtsys'): need = r['osrc']
        w3 = {}; w4 = {}
        for g in set(need + dsrc):
            p = last[g]
            if p < 0 or X[p] < 0: continue
            pn = dec(ws[p])['nm']
            if not pn.startswith('mul') or pn.endswith('.'): continue
            d = int(X[i] - X[p])
            base = pn.rstrip('.').rstrip('o')
            if 0 < d <= 4: dist[(base, d)] += 1
            if 0 < d < 3 and g in need: w3[base] = max(w3.get(base, 0), 3 - d)      # (a store takes a late result as its data late: no wait)
            if 0 < d < 4: w4[base] = max(w4.get(base, 0), 4 - d)
        for nm2, v in w3.items(): wait3[nm2] += v; ev3[nm2] += 1
        for nm2, v in w4.items(): wait4[nm2] += v; ev4[nm2] += 1
    if r['gdst'] >= 0: last[r['gdst']] = i
    if r['udst'] >= 0: last[r['udst']] = i
def pct(v): return 100.0 * v / allc
print('trace', fn.split('/')[-1], 'busy cycles', allc, 'busy uops', nb)
print('ops (busy):', ', '.join('%s %d' % kv for kv in sorted(cnt.items())) or 'none')
print("today's EX-leave distance from the instruction before (the hold seen in the trace), by op:")
for base in sorted({b for b, _ in prevd}):
    print('  %-7s' % base, ' '.join('d%d:%d' % (d, prevd[(base, d)]) for d in sorted(dd for bb, dd in prevd if bb == base)))
print('consumers of a multiply by EX-leave distance (today): ', dict(sorted(dist.items())))
tot_gain = 0; tot3 = 0; tot4 = 0
for base in ('mulli', 'mullw', 'mulhw', 'mulhwu'):
    nmul = sum(v for k2, v in cnt.items() if k2.rstrip('.').rstrip('o') == base and not k2.endswith('.') and not k2.endswith('o'))   # (record and OE forms serialize: no gain)
    g = 2 * nmul; tot_gain += g; tot3 += wait3[base]; tot4 += wait4[base]
    print('  %-7s %7d (not record) gain %8d (%.3f%%); class 2 wait %7d over %6d consumers (%+.3f%%); class 3 wait %7d over %6d (%+.3f%%); record forms %d (serialized: 0)' % (
        base, nmul, g, pct(g), wait3[base], ev3[base], pct(wait3[base]), wait4[base], ev4[base], pct(wait4[base]), serial[base]))
print('multiply, net against today: class 2 %+.3f%% (%+d cycles), class 3 %+.3f%% (%+d cycles)' % (pct(tot3 - tot_gain), tot3 - tot_gain, pct(tot4 - tot_gain), tot4 - tot_gain))
dg = sum(dgain.values())
print('divide: %s; gain from the two uops behind going ahead %d (%.3f%%); record forms %s' % (
    dict((k2, v) for k2, v in cnt.items() if k2.startswith('div')), dg, pct(dg), dict((k2, v) for k2, v in serial.items() if k2.startswith('div'))))
print('class 3 for mulhw / mulhwu only (mullw / mulli class 2): net %+.3f%%' % pct(tot3 - wait3['mulhw'] - wait3['mulhwu'] + wait4['mulhw'] + wait4['mulhwu'] - tot_gain))
