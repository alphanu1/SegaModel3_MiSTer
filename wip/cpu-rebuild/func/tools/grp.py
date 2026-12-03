#!/usr/bin/env python3
# grp.py cpu_worst.txt [N]: the worst CPU endpoints grouped by source register and destination register (indexes and
# duplicate marks dropped; the destination shortened to its block and name): worst slack, its levels, endpoints
import sys, re, collections
g = collections.OrderedDict()
def nm(x):
    x = x.split("g_cpun.u_cpu|")[-1]; x = re.sub(r"~DUPLICATE|~_Duplicate_\d+|\[\d+\]|~\d+", "", x)
    p = x.split("|"); p = [re.sub(r"^\w+:", "", q) for q in p]
    return "|".join(p[-3:])
for l in open(sys.argv[1]):
    f = l.split()
    if len(f) < 6: continue
    k = (nm(f[4]), nm(f[5]))
    if k not in g: g[k] = [float(f[0]), int(f[1]), 0]
    g[k][2] += 1
for (a, b), (s, lv, n) in list(g.items())[:int(sys.argv[2]) if len(sys.argv) > 2 else 14]:
    print(f"| {s:.3f} | {lv} | {n} | {a} -> {b} |")
