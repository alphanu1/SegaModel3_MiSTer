#!/usr/bin/env python3
# shape.py FIT ...: the shape of a fit's failing CPU paths (cpu_worst.txt: slack, levels, routing, cells, from, to; one path
# an endpoint): endpoints by slack band; for paths under -2 ns routing against cell delay and the levels; the sources
# with the most failing endpoints; the hard blocks (M10K, MLAB, DSP) at either end
import sys, re, collections
B = "/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func-brd/fits/"
def nm(x):
    x = x.split("g_cpun.u_cpu|")[-1]; x = re.sub(r"~DUPLICATE|~_Duplicate_\d+|\[\d+\]|~\d+|_OTERM\d+", "", x)
    p = [re.sub(r"^\w+:", "", q) for q in x.split("|")]
    return "|".join(p[-2:])
def hard(x):
    if re.search(r"ram_block|altsyncram|M10K", x): return "M10K"
    if re.search(r"lutram|altdpram|MLAB|_rtl_\d+\|auto_generated", x): return "MLAB"
    if re.search(r"mac|Mult|altera_mult|lpm_mult|DSP", x): return "DSP"
    return ""
for f in sys.argv[1:]:
    P = [l.split() for l in open(B + f + "/cpu_worst.txt") if len(l.split()) >= 6]
    P = [(float(a[0]), int(a[1]), float(a[2]), float(a[3]), a[4], a[5]) for a in P]
    fail = [p for p in P if p[0] < 0]
    print(f"== {f}: {len(fail)} failing CPU-to-CPU endpoints at slow 100")
    bands = [(-9, -2.5), (-2.5, -2.0), (-2.0, -1.5), (-1.5, -1.0), (-1.0, -0.5), (-0.5, 0)]
    print("  slack band   endpoints  " + "  ".join(f"[{a},{b})={sum(1 for p in fail if a <= p[0] < b)}" for a, b in bands))
    d = [p for p in P if p[0] < -2.0]
    if d:
        r = sum(p[2] for p in d) / len(d); c = sum(p[3] for p in d) / len(d)
        lv = collections.Counter(p[1] for p in d)
        print(f"  under -2 ns: {len(d)} paths, routing {r:.2f} ns against cells {c:.2f} ns a path ({100 * r / (r + c):.0f} % routing); levels " +
              " ".join(f"{k}:{lv[k]}" for k in sorted(lv)))
        lvl = sum(p[1] for p in d) / len(d); print(f"  mean levels {lvl:.1f}, routing a level {r / max(lvl, 1):.2f} ns, cell a level {c / max(lvl, 1):.2f} ns")
        hs = collections.Counter((hard(p[4]) or "logic") + " -> " + (hard(p[5]) or "logic") for p in d)
        print("  ends (under -2): " + ", ".join(f"{k} {v}" for k, v in hs.most_common()))
    src = collections.Counter(nm(p[4]) for p in fail); dst = collections.Counter(nm(p[5]) for p in fail)
    print("  sources with the most failing endpoints: " + ", ".join(f"{k} {v}" for k, v in src.most_common(12)))
    print("  destinations with the most: " + ", ".join(f"{k} {v}" for k, v in dst.most_common(12)))
