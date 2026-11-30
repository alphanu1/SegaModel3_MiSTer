#!/usr/bin/env python3
# tally58.py: every path family failing (slow 100 C) in any of probeZ54..57 s1-3 or probeZ53n, with the fits it fails in,
# the fits it is under +0.3 in, its worst (slack, levels, routing, cells), and its best in v48 (probeZ48 s1-3, under +1.5)
import re, collections
F = '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/fits/'
def fam(x): return re.sub(r'(\[\d+\]|~\w+|_OTERM\d+|_NEW\w*)+', '', x.split('|')[-1])[:28]
def load(n):
    d = collections.defaultdict(list)
    for l in open(F + n + '/probe_worst.txt'):
        p = l.split(); d[(fam(p[4]), fam(p[5]))].append((float(p[0]), int(p[1]), float(p[2]), float(p[3])))
    return d
FITS = ['probeZ%d_s%d' % (v, s) for v in (54, 55, 56, 57) for s in (1, 2, 3)]
D = {n: load(n) for n in FITS}; N53 = load('probeZ53n_s1'); V48 = [load('probeZ48_s%d' % s) for s in (1, 2, 3)]
fams = set()
for d in list(D.values()) + [N53]:
    for k, v in d.items():
        if min(v)[0] < 0: fams.add(k)
rows = []
for k in fams:
    w = [min(D[n][k]) if k in D[n] else None for n in FITS]
    nf = sum(1 for x in w if x and x[0] < 0); n3 = sum(1 for x in w if x and x[0] < 0.3)
    worst = min([x for x in w if x] + ([min(N53[k])] if k in N53 else []))
    f53 = min(N53[k])[0] if k in N53 else None
    o = [min(d[k]) for d in V48 if k in d]; o = min(o) if o else None
    tns = sum(sum(y[0] for y in D[n][k] if y[0] < 0) for n in FITS if k in D[n])
    rows.append((nf, n3, worst, f53, o, tns, k))
rows.sort(key=lambda r: (-r[0], r[2][0]))
print('| family | fails in (of 12) | under +0.3 in (of 12) | worst slack, levels, routing / cells | probeZ53n | v48 best (under +1.5) | summed negative, 12 fits |')
print('|---|---|---|---|---|---|---|')
for nf, n3, w, f53, o, tns, k in rows:
    print('| %s -> %s | %d | %d | %+.2f, %d, %.2f / %.2f | %s | %s | %.2f |' % (k[0], k[1], nf, n3, w[0], w[1], w[2], w[3],
          ('%+.2f' % f53) if f53 is not None else '-', ('%+.2f (%d lv)' % (o[0], o[1])) if o else 'not under +1.5', tns))
print()
print('families failing in any fit:', len(rows), '; in two or more:', sum(1 for r in rows if r[0] >= 2), '; under +0.3 in seven or more:', sum(1 for r in rows if r[1] >= 7))
