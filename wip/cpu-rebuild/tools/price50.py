#!/usr/bin/env python3
# price50.py TRACE.bin: lwbrx / lhbrx a class later (class 3, from WB, as lha: D-93's option 2) against class 2 (lwz's, and
# today's core's latency for them), counted rigidly as price49.py does, in % of the busy frame. X is today's EX-leave
# cycle. A class-2 result is usable by a uop leaving EX 3 cycles after the load, a class-3 one 4 after; a store takes a
# class-2 value late (no wait) but waits for a class-3 one as any reader (4 - d). Also counted: the stores' and loads'
# group C ops, and lwbrx / lhbrx whose access stalled in today's core (its data wait, acc[C_DW] > 0: the paths in WB in the prototype).
import sys, collections
sys.path.insert(0, '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/review140/tools'); sys.path.insert(0, '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/tools')
import fpmodel; from idec import idec
T = fpmodel.load(sys.argv[1]); n = T.n; busy = (T.fl & 4) != 0; s0 = (T.fl & 1) != 0
allc = int(T.acc.sum()) + int(busy.sum()); X = T.X; ws = T.w.tolist()
D = {}
def dec(w):
    r = D.get(w)
    if r is None: r = D[w] = idec(w)
    return r
def brv(w): return (w >> 26) == 31 and ((w >> 1) & 0x3FF) in (534, 790)
last = [-1] * 32; extra = 0; nev = 0; dist = collections.Counter(); nbr = 0; nacc = 0
for i in range(n):
    if not s0[i] or T.killed[i]: continue
    w = ws[i]; r = dec(w)
    if busy[i] and brv(w): nbr += 1; nacc += int(T.acc[i][fpmodel.C_DW] > 0)
    if busy[i] and X[i] >= 0:
        need = r['asrc'] + r['osrc']; dsrc = r['dsrc']; worst = 0
        if r['cls'] in ('mtcrf', 'mtspr', 'mtsys'): need = r['osrc']
        for g in set(need + dsrc):
            p = last[g]
            if p < 0 or X[p] < 0 or not brv(ws[p]): continue
            d = int(X[i] - X[p])
            if d <= 0: continue
            dist[min(d, 6)] += 1
            add = (max(0, 4 - d) - max(0, 3 - d)) if g in need else max(0, 4 - d)
            worst = max(worst, add)
        if worst: extra += worst; nev += 1
    if r['gdst'] >= 0: last[r['gdst']] = i
    if r['udst'] >= 0: last[r['udst']] = i
print('trace', sys.argv[1].split('/')[-1], 'busy cycles', allc, 'lwbrx / lhbrx (busy)', nbr, 'of them with a stalled access in today\'s core', nacc)
print('readers by EX-leave distance:', dict(sorted(dist.items())))
print('class 3 against class 2: %d cycles over %d readers, %+.4f%% of the busy frame' % (extra, nev, 100.0 * extra / allc))
print('one more cycle for each stalled lwbrx / lhbrx (the paths in WB, through S_BRV): %+.4f%%' % (100.0 * nacc / allc))
