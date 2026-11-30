#!/usr/bin/env python3
# fam.py worst.txt [n]: failing paths of a prototype fit grouped by register family
import re, sys, collections
P = [l.split() for l in open(sys.argv[1])]; N = int(sys.argv[2]) if len(sys.argv) > 2 else 30
def fam(x): return re.sub(r'(\[\d+\]|~\w+|_OTERM\d+|_NEW\w*)+', '', x.split('|')[-1])[:28]
c = collections.defaultdict(list)
for p in P:
    if float(p[0]) < 0: c[(fam(p[4]), fam(p[5]))].append((float(p[0]), int(p[1]), float(p[2]), float(p[3])))
for k, v in sorted(c.items(), key=lambda x: min(a[0] for a in x[1]))[:N]:
    w = min(v); print('%-30s -> %-28s n %4d worst %6.2f lv %d ic %.2f cell %.2f' % (k[0], k[1], len(v), w[0], w[1], w[2], w[3]))
print(sum(1 for p in P if float(p[0]) < 0), 'failing')
