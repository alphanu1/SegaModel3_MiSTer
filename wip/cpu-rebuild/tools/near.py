#!/usr/bin/env python3
# near.py probe_worst.txt [limit]: the probe's families under a slack limit (default 0.45 ns) at slow 100 C
import re, sys, collections
P=[l.split() for l in open(sys.argv[1])]; L=float(sys.argv[2]) if len(sys.argv)>2 else 0.45
def fam(x): return re.sub(r'(\[\d+\]|~\w+|_OTERM\d+|_NEW\w*)+', '', x.split('|')[-1])[:26]
c=collections.defaultdict(list)
for p in P:
    if float(p[0])<L: c[(fam(p[4]),fam(p[5]))].append((float(p[0]),int(p[1]),float(p[2]),float(p[3])))
for k,v in sorted(c.items(), key=lambda x: min(a[0] for a in x[1]))[:14]:
    w=min(v); print('%-28s -> %-26s n %3d worst %5.2f lv %d ic %.2f cell %.2f'%(k[0],k[1],len(v),w[0],w[1],w[2],w[3]))
print(sum(1 for p in P if float(p[0])<L),'under %.2f;'%L,sum(1 for p in P if float(p[0])<0.25),'under 0.25')
