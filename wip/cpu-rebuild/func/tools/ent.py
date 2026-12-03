#!/usr/bin/env python3
# ent.py FIT.rpt [NAME] [DEPTH]: the fitter's "Resource Utilization by Entity" rows under the instance NAME (default the
# CPU, u_cpu), down DEPTH levels: ALMs needed (own), ALUTs, registers, memory bits, DSP blocks
import sys, re
f = sys.argv[1]; nm = sys.argv[2] if len(sys.argv) > 2 else "u_cpu|"; dep = int(sys.argv[3]) if len(sys.argv) > 3 else 3
on = False; d0 = 0
for l in open(f, errors="replace"):
    if not l.startswith(";") or "|" not in l.split(";")[1]: 
        continue
    c = l.split(";")
    if len(c) < 14: continue
    n = c[1]; d = len(n) - len(n.lstrip())
    if not on:
        if nm in n and re.search(r"\d+\.\d+ \(", c[2]): on = True; d0 = d
        else: continue
    elif d <= d0: break
    if (d - d0) // 3 <= dep: print("%-58s needed %-18s ALUT %-14s regs %-13s bits %-8s dsp %s" % (" " * (d - d0) + n.strip(), c[2].strip(), c[7].strip(), c[8].strip(), c[10].strip(), c[11].strip()))
