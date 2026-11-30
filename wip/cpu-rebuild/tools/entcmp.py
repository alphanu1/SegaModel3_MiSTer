#!/usr/bin/env python3
# entcmp.py A B: the map's per-entity ALUTs / registers / memory bits / DSP, B against A, entities that moved
import re, sys
def rd(p):
    t = open(p).read().split("Analysis & Synthesis Resource Utilization by Entity")[2].split("\n\n")[0]
    r = {}
    for l in t.splitlines():
        c = [x.strip() for x in l.split(';')]
        if len(c) > 8 and c[1].startswith('|'):
            name = c[-2] if c[-2].startswith('|') else c[1]
            r[name] = (c[2].split()[0], c[3].split()[0], c[4], c[5])
    return r
a, b = rd(sys.argv[1]), rd(sys.argv[2])
for k in a:
    if a[k] != b.get(k): print(f"{k.split('|')[-1][:40]:40} {a[k]} -> {b.get(k)}")
for k in b:
    if k not in a: print("new", k, b[k])
