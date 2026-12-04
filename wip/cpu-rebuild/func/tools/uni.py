#!/usr/bin/env python3
# uni.py LIMIT FIT... : the union of CPU families (source register -> destination register, grp.py's names) worse than
# LIMIT on any of the fits' cpu_worst.txt (slow 100); a row a family: the worst on each fit, levels, endpoints
import sys, re, collections
lim = float(sys.argv[1]); fits = sys.argv[2:]
def nm(x):
    x = x.split("g_cpun.u_cpu|")[-1]; x = re.sub(r"~DUPLICATE|~_Duplicate_\d+|\[\d+\]|~\d+", "", x)
    p = x.split("|"); p = [re.sub(r"^\w+:", "", q) for q in p]
    return "|".join(p[-2:])
g = collections.defaultdict(lambda: [None] * len(fits)); lv = {}; ne = collections.Counter()
for i, f in enumerate(fits):
    for l in open(f"/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func-brd/fits/{f}/cpu_worst.txt"):
        a = l.split()
        if len(a) < 6: continue
        s = float(a[0])
        if s > lim: break
        k = (nm(a[4]), nm(a[5]))
        if g[k][i] is None: g[k][i] = s; lv[k] = a[1]
        ne[k] += 1
rows = sorted(g.items(), key=lambda kv: min(x for x in kv[1] if x is not None))
for (a, b), v in rows:
    print(" ".join(f"{x:7.3f}" if x is not None else "      -" for x in v), f"{lv[(a, b)]:>3} {ne[(a, b)]:>4}  {a} -> {b}")
