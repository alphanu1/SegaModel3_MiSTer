#!/usr/bin/env python3
# row.py FIT ...: the reference row for each full-chip fit in cpu-func-brd/fits: the CPU's own worst setup and hold at
# every corner (cpu.txt from cpu-func's cpurep.tcl), its worst path in ns (7.407 less the worst setup slack), its failing
# setup endpoints (counted over the 8,000 worst, so 8000 means 8,000 or more), the chip's ALM / LABs / M10K (result.txt)
# and the CPU's ALM (the fitter's entity table, Model3.fit.rpt).
import sys, re
B = "/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func-brd/fits/"
P = 7.407
print("| fit | chip ALM | LABs | M10K | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | worst path s100 / s-40 (ns) | failing s100 / s-40 | CPU hold s100 / s-40 / f100 / f-40 |")
print("|---|---:|---:|---:|---:|---|---|---|---|")
for f in sys.argv[1:]:
    d = B + f
    r = open(d + "/result.txt").read()
    m = re.search(r"ALM ([\d,]+) / [\d,]+ .*LABs ([\d,]+) / [\d,]+ \| M10K (\d+)", r)
    alm, lab, m10k = m.group(1), m.group(2), m.group(3)
    cpu = "?"
    for l in open(d + "/output_files/Model3.fit.rpt", errors="replace"):
        if re.search(r"\|(ppc_cpu|cf_cpu):g_cpu[on]\.u_cpu\|", l) and l.startswith(";"):
            c = l.split(";")
            if len(c) > 3 and re.match(r"\s*\|(ppc_cpu|cf_cpu)", c[1]):
                cpu = c[2].strip().split()[0]; break
    S = {}; H = {}; N = {}
    for l in open(d + "/cpu.txt"):
        t = l.split()
        if t[2] != "own": continue
        k = t[0] + t[1]; S[k] = float(t[5]); N[k] = int(t[7]); H[k] = float(t[10])
    ks = ["slow100", "slow-40", "fast100", "fast-40"]
    print("| %s | %s | %s | %s | %s | %s | %.2f / %.2f | %d / %d | %s |" % (f, alm, lab, m10k, cpu,
          " / ".join("%+.3f" % S[k] for k in ks), P - S["slow100"], P - S["slow-40"], N["slow100"], N["slow-40"],
          " / ".join("%+.3f" % H[k] for k in ks)))
