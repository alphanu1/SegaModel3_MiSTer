#!/usr/bin/env python3
# imodel.py TRACE.bin: what the re-staged integer pipeline's rules cost and recover on a review140 itrace, counted
# rigidly (every added bubble delays the frame by a cycle; nothing absorbed), in % of the busy frame.
#   - load-use 3 (a load's consumer leaves EX three cycles after the load, today two)
#   - a mid class (rotate-and-mask a cycle later than add / logical) and a late class (shift by register, cntlzw)
#   - store data and mtcrf / mtspr operands taken late
#   - hard redirects: how many, and what a direction predictor would leave of the conditional ones
import sys, collections, numpy as np
sys.path.insert(0, '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/review140/tools'); sys.path.insert(0, '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/tools')
import fpmodel; from idec import idec
fn = sys.argv[1]
T = fpmodel.load(fn)
n = T.n; acc = T.acc; busy = (T.fl & 4) != 0; s0 = (T.fl & 1) != 0
allc = int(acc.sum()) + int(busy.sum())
# EX-leave per uop (every ex_adv event, not only the FP ones fpmodel keeps)
dt = np.dtype([('cyc', '<u4'), ('a', '<u4'), ('b', '<u4'), ('type', 'u1'), ('fl', 'u1'), ('c', 'u1', 12), ('pad', 'u1', 2)])
ev = np.fromfile(fn, dtype=dt); fm = np.nonzero(ev['type'] == 4)[0]; marks = {int(ev['a'][k]): k for k in fm}
ev = ev[marks[1]:marks[4] if 4 in marks else len(ev)]
typ = ev['type']; cyc = ev['cyc'].astype(np.int64); isl = np.nonzero(typ == 1)[0]
k7 = np.nonzero(typ == 7)[0]; pos = np.searchsorted(isl, k7, side='right') - 1
X = np.full(n, -1, np.int64)
for k, i in zip(k7[::-1], pos[::-1]):
    if i >= 0: X[i] = cyc[k]            # the first ex_adv after the issue wins (iterating backwards)
D = {}
def dec(w):
    r = D.get(w)
    if r is None: r = D[w] = idec(w)
    return r
ws = T.w.tolist(); I = T.I
last = [-1] * 32; kind = [''] * 32
add = collections.Counter(); cnt = collections.Counter()
def pct(v): return 100.0 * v / allc
for i in range(n):
    if not s0[i] or T.killed[i]: continue
    r = dec(ws[i]); b = busy[i]
    if b and X[i] >= 0:
        # each operand needed at EX start: (reg, late?) ; late operands (store data, mtcrf / mtspr source) are needed two stages on
        need = [(g, 0) for g in r['asrc']] + [(g, 0) for g in r['osrc']]
        if r['cls'] in ('mtcrf', 'mtspr', 'mtsys'): need = [(g, 1) for g in r['osrc']]
        lu3 = mid = late = lu2 = 0
        for g, lt in need:
            p = last[g]
            if p < 0 or X[p] < 0: continue
            d = X[i] - X[p]
            if d <= 0 or d > 4: continue
            k = kind[g]
            if k == 'load' and not lt:
                lu3 = max(lu3, 4 - d)                    # today: 2 (the trace's own schedule); new: 3
            elif k == 'rot' and not lt: mid = max(mid, 2 - d)
            elif k in ('shift', 'clz', 'mfsys', 'mfcr') and not lt: late = max(late, 3 - d)
            elif k in ('mul',) : pass
        if lu3 > 0: add['load-use 4: consumer of a load, by class ' + r['cls']] += lu3; cnt['lu3'] += 1
        if mid > 0: add['mid class: consumer of rlwinm / rlwimi / rlwnm, by class ' + r['cls']] += mid
        if late > 0: add['late class: consumer of a shift / cntlzw / mfmsr / mfcr'] += late
        # recoveries: today's load-use wait charged to a store's data or to an mtcrf / mtspr source
        if acc[i][5] > 0:
            p = max([last[g] for g in r['dsrc']] + [-1])
            q = max([last[g] for g in r['asrc'] + r['osrc']] + [-1])
            if r['dsrc'] and p >= 0 and kind[r['dsrc'][0]] == 'load' and p > q: add['recovered: store data taken late (today waits in ID)'] -= int(acc[i][5])
    if r['gdst'] >= 0: last[r['gdst']] = i; kind[r['gdst']] = r['cls']
    if r['udst'] >= 0: last[r['udst']] = i; kind[r['udst']] = 'upd'
print('trace', fn.split('/')[-1], 'busy cycles', allc)
tot = collections.Counter()
for k, v in sorted(add.items(), key=lambda x: -abs(x[1])):
    tot[k.split(',')[0].split(':')[0]] += v
    if abs(v) > allc * 0.0002: print('  %-78s %8d %+6.2f%%' % (k, v, pct(v)))
print('totals (rigid):')
for k, v in tot.items(): print('  %-30s %8d %+6.2f%%' % (k, v, pct(v)))
# branches: outcomes from the retirement pcs; hard redirects from the trace
pcs = T.pc; idx = [i for i in range(n) if s0[i] and not T.killed[i] and pcs[i] != 0]
hard = (acc[:, 7] > 0)
nb = nt = hr_after_bc = 0; mis_bim = mis_gs = mis_static = 0
tabs = {256: {}, 1024: {}, 4096: {}}; mis_tab = collections.Counter()
bim = {}; gs = {}; gh = 0
hrk = collections.Counter(); hrc = collections.Counter()
for a, b2 in zip(idx[:-1], idx[1:]):
    r = dec(ws[a])
    if hard[b2] and busy[b2]:
        hrk[r['cls']] += 1; hrc[r['cls']] += int(acc[b2][7:11].sum())
    if r['cls'] != 'bc' or not busy[a]: continue
    w = ws[a]; pc = int(pcs[a]); tk = int(pcs[b2]) != pc + 4
    bo = (w >> 21) & 31
    nb += 1; nt += tk
    if hard[b2]: hr_after_bc += 1
    if (bo & 0x14) == 0x14: continue
    # static: backward taken, forward not, the y bit reverses
    bd = w & 0x8000; y = bo & 1; st = bool(bd) ^ bool(y)
    mis_static += st != tk
    c = bim.get(pc, 2 if st else 1); mis_bim += (c >= 2) != tk; bim[pc] = min(3, c + 1) if tk else max(0, c - 1)
    for sz, tb in tabs.items():
        kk = (pc >> 2) & (sz - 1); c = tb.get(kk, 1); mis_tab[sz] += (c >= 2) != tk; tb[kk] = min(3, c + 1) if tk else max(0, c - 1)
    key = (pc >> 2 ^ gh) & 0xFFF
    c = gs.get(key, 2 if st else 1); mis_gs += (c >= 2) != tk; gs[key] = min(3, c + 1) if tk else max(0, c - 1)
    gh = ((gh << 1) | tk) & 0xFFF
print('hard redirects (issues with redirect cycles before them) by the instruction before, and the cycles lost (redirect + refill + miss):')
for k, v in hrk.most_common(8): print('  %-8s %7d events %8d cycles %5.2f%%  (%.1f each)' % (k, v, hrc[k], pct(hrc[k]), hrc[k] / v))
print('bc executed (busy) %d, taken %d (%.1f%%); followed by a hard redirect %d (%.1f%%)' % (nb, nt, 100.0 * nt / nb, hr_after_bc, 100.0 * hr_after_bc / nb))
print('mispredicts of bc: the static rule alone %d (%.1f%%), a 2-bit counter per branch %d (%.1f%%), gshare 4096 x 2 bits %d (%.1f%%)' %
      (mis_static, 100.0 * mis_static / nb, mis_bim, 100.0 * mis_bim / nb, mis_gs, 100.0 * mis_gs / nb))
per = hrc['bc'] / max(1, hrk['bc'])
print('  -> hard redirects after bc today %d at %.1f cycles; with the counter %d: %+.2f%% of the busy frame; with gshare %+.2f%%' %
      (hrk['bc'], per, mis_bim, pct((mis_bim - hrk['bc']) * per), pct((mis_gs - hrk['bc']) * per)))
for sz in tabs: print('  a table of %d 2-bit counters indexed by the pc (no tag, starts weakly not taken): %d mispredicts (%.1f%%): %+.2f%% of the busy frame' % (sz, mis_tab[sz], 100.0 * mis_tab[sz] / nb, pct((mis_tab[sz] - hrk['bc']) * per)))
print('  each stage added in front of EX costs every hard redirect a cycle: %+.2f%% (rigid); after the counter %+.2f%%' %
      (pct(sum(hrk.values())), pct(sum(hrk.values()) - hrk['bc'] + mis_bim)))
