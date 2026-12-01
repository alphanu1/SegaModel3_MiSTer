#!/usr/bin/env python3
# price65.py TRACE.bin (section 165: the re-staged pipeline's latency sets; price63.py's count with the window widened to 8): the cycle forms that would take paths out of EX's cycle, priced against v62 on a review140 itrace,
# counted rigidly as imodel.py / price58.py do (every added bubble a lost cycle, nothing absorbed), in % of the busy frame.
# A result is usable by a uop leaving EX L cycles after its producer left EX; the added wait of a consumer is
# max(L - d) over its sources minus the same under v62's L, d its EX-leave distance in the trace.
#   v62: fast 1, mid 2 (rotate-and-mask, cntlzw, srawi on the rotator), late 3 (slw / srw / sraw, mfmsr / mfcr / mfspr of
#        the system registers), load 3; CR from a compare 1, a record form's CR0 2; CA 1.
#   S1a  the rotator into M1:            mid 3
#   S1b  the compare and the carry in M1: compare CR 2, CA 2
#   S1c  the whole ALU a cycle later:     fast 2, mid 3, late 4, compare CR 2, record CR0 3, CA 2 (loads' address unchanged)
#   S2   M2's load word through a register before the forward: load 4
#   S4   the address adder split from the lookup: load 4 (as S2, a different path)
#   S3   the operand choice a stage of its own in front of EX: every latency +1 (load 4), and every hard redirect a cycle
# Today's core (main): every ALU result 1, load 2, CR 1, CA 1 (printed for reference: v62's own classes against today).
import sys, collections, numpy as np
sys.path.insert(0, '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/review140/tools'); sys.path.insert(0, '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/tools')
import fpmodel; from idec import idec
fn = sys.argv[1]
T = fpmodel.load(fn)
n = T.n; acc = T.acc; busy = (T.fl & 4) != 0; s0 = (T.fl & 1) != 0
allc = int(acc.sum()) + int(busy.sum())
dt = np.dtype([('cyc', '<u4'), ('a', '<u4'), ('b', '<u4'), ('type', 'u1'), ('fl', 'u1'), ('c', 'u1', 12), ('pad', 'u1', 2)])
ev = np.fromfile(fn, dtype=dt); fm = np.nonzero(ev['type'] == 4)[0]; marks = {int(ev['a'][k]): k for k in fm}
ev = ev[marks[1]:marks[4] if 4 in marks else len(ev)]
typ = ev['type']; cyc = ev['cyc'].astype(np.int64); isl = np.nonzero(typ == 1)[0]
k7 = np.nonzero(typ == 7)[0]; pos = np.searchsorted(isl, k7, side='right') - 1
X = np.full(n, -1, np.int64)
for k, i in zip(k7[::-1], pos[::-1]):
    if i >= 0: X[i] = cyc[k]
D = {}
def kind(w, r):
    op = w >> 26; xo = (w >> 1) & 0x3FF
    c = r['cls']
    if c == 'load': return 'load'
    if c in ('rot', 'clz') or (op == 31 and xo == 824): return 'mid'
    if c == 'shift' or c in ('mfsys', 'mfcr'): return 'late'
    if c == 'mul' or c == 'div': return 'mul'
    return 'fast'
CA_SET_X = {10, 8, 138, 136, 202, 200, 234, 232}
CA_RD_X = {138, 136, 202, 200, 234, 232}
def dec(w):
    r = D.get(w)
    if r is None:
        r = D[w] = idec(w); op = w >> 26; xo9 = (w >> 1) & 0x1FF; xo = (w >> 1) & 0x3FF
        r['k'] = kind(w, r)
        r['caset'] = op in (12, 13, 8) or (op == 31 and (xo9 in CA_SET_X or xo in (792, 824)))
        r['card'] = op == 31 and xo9 in CA_RD_X
        bo = (w >> 21) & 31
        r['crneed'] = (r['cls'] == 'bc' and (bo & 0x14) != 0x14) or (r['cls'] in ('bclr', 'bcctr') and (bo & 0x10) == 0) or r['cls'] in ('crlog', 'mfcr')
        r['crk'] = 'cmp' if r['cls'] == 'cmp' else ('rec' if r['crw'] and r['cls'] in ('add', 'log', 'rot', 'shift', 'clz', 'mul', 'div') else 'other')
    return r
SC = {
  'today': dict(fast=1, mid=1, late=1, load=2, mul=0, cmp=1, rec=1, other=1, ca=1),
  'v62':   dict(fast=1, mid=2, late=3, load=3, mul=0, cmp=1, rec=2, other=1, ca=1),
  # one piece at a time against v62 (section 165)
  'mid3':  dict(fast=1, mid=3, late=3, load=3, mul=0, cmp=1, rec=2, other=1, ca=1),
  'mid4':  dict(fast=1, mid=4, late=3, load=3, mul=0, cmp=1, rec=2, other=1, ca=1),
  'late4': dict(fast=1, mid=2, late=4, load=3, mul=0, cmp=1, rec=2, other=1, ca=1),
  'load4': dict(fast=1, mid=2, late=3, load=4, mul=0, cmp=1, rec=2, other=1, ca=1),
  'load5': dict(fast=1, mid=2, late=3, load=5, mul=0, cmp=1, rec=2, other=1, ca=1),
  'load6': dict(fast=1, mid=2, late=3, load=6, mul=0, cmp=1, rec=2, other=1, ca=1),
  'cmp2':  dict(fast=1, mid=2, late=3, load=3, mul=0, cmp=2, rec=2, other=1, ca=1),
  'rec3':  dict(fast=1, mid=2, late=3, load=3, mul=0, cmp=1, rec=3, other=1, ca=1),
  'oth2':  dict(fast=1, mid=2, late=3, load=3, mul=0, cmp=1, rec=2, other=2, ca=1),
  'ca2':   dict(fast=1, mid=2, late=3, load=3, mul=0, cmp=1, rec=2, other=1, ca=2),
  'fast2': dict(fast=2, mid=2, late=3, load=3, mul=0, cmp=1, rec=2, other=1, ca=1),
  # the re-staged pipelines whole
  'RA':    dict(fast=1, mid=3, late=4, load=4, mul=0, cmp=1, rec=2, other=2, ca=1),      # the operand choice split alone, EX's own bypass kept
  'RB':    dict(fast=1, mid=4, late=4, load=5, mul=0, cmp=2, rec=3, other=2, ca=1),      # every stage at two levels, EX's own bypass kept
  'RC':    dict(fast=1, mid=4, late=4, load=6, mul=0, cmp=2, rec=3, other=2, ca=1),      # ... and the load word through a register
  'RD':    dict(fast=2, mid=4, late=5, load=6, mul=0, cmp=2, rec=3, other=2, ca=2),      # ... and no bypass at EX's own input
}
ws = T.w.tolist()
lastg = [-1] * 32; lastk = [''] * 32; lastcr = -1; lastcrk = 'other'; lastca = -1
wait = collections.Counter()
for i in range(n):
    if not s0[i] or T.killed[i]: continue
    r = dec(ws[i])
    if busy[i] and X[i] >= 0:
        src = []
        for g in r['asrc'] + r['osrc']:
            p = lastg[g]
            if p >= 0 and X[p] >= 0: src.append((lastk[g], X[i] - X[p]))
        if r['crneed'] and lastcr >= 0 and X[lastcr] >= 0: src.append((lastcrk, X[i] - X[lastcr]))
        if r['card'] and lastca >= 0 and X[lastca] >= 0: src.append(('ca', X[i] - X[lastca]))
        for s, L in SC.items():
            wv = 0
            for k, d in src:
                if 0 < d <= 8: wv = max(wv, L[k] - d)
            wait[s] += wv
    if r['gdst'] >= 0: lastg[r['gdst']] = i; lastk[r['gdst']] = r['k']
    if r['udst'] >= 0: lastg[r['udst']] = i; lastk[r['udst']] = 'fast'
    if r['crw']: lastcr = i; lastcrk = r['crk']
    if r['caset']: lastca = i
hard = int(((acc[:, 7] > 0) & busy).sum())
def pct(v): return 100.0 * v / allc
print('trace', fn.split('/')[-1], 'busy cycles', allc, 'hard redirects (busy)', hard)
print('  v62 against today (the classes only): %+d cycles %+.3f%%' % (wait['v62'] - wait['today'], pct(wait['v62'] - wait['today'])))
for s in list(SC)[2:]:
    v = wait[s] - wait['v62']
    print('  %-6s against v62: operand waits %+8d (%+.3f%%)' % (s, v, pct(v)))
