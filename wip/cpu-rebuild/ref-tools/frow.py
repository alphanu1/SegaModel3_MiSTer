#!/usr/bin/env python3
# frow.py FIT ...: one NOTES table row a fit (cpu-func-brd/fits/FIT): chip ALM, the CPU's ALM (fit report), the CPU's own
# setup at the four corners, failing CPU endpoints at slow 100 / slow -40, endpoints under -2.0 (slow 100, cpu_worst.txt),
# the boundary's worst (in / out, slow 100), the CPU's own hold at the four corners, and the anchors: CPU location
# assignments in the report's Ignored Assignments panel (should be 0)
import sys, re
B = "/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func-brd/fits/"
for f in sys.argv[1:]:
    d = B + f
    try: r = open(d + "/result.txt").read()
    except Exception: print("| %s | no result |" % f); continue
    m = re.search(r"ALM ([\d,]+) /", r); chip = m.group(1) if m else "?"
    cpu = "?"; ign = 0; ins = False
    try:
        for l in open(d + "/output_files/Model3.fit.rpt", errors="replace"):
            if cpu == "?" and "|cf_cpu:g_cpun.u_cpu|" in l and l.strip().startswith(";") and "Full" not in l:
                c = l.split(";")
                if len(c) > 3 and c[1].strip().startswith("|cf_cpu:"): cpu = c[2].split("(")[0].strip()
            if l.startswith("; Ignored Assignments"): ins = True
            elif ins and l.startswith("; Location") and "u_cpu" in l: ign += 1
            elif ins and l.strip() == "": ins = False
    except Exception: pass
    if cpu != "?": cpu = "{:,}".format(int(round(float(cpu))))
    S = {}; H = {}; N = {}
    for l in open(d + "/cpu.txt"):
        m = re.match(r"(slow|fast) (-?\d+) (own|in|out) setup worst (\S+) negative (\d+) hold worst (\S+)", l)
        if m: k = m.group(1)[0] + m.group(2); S[(k, m.group(3))] = float(m.group(4)); N[(k, m.group(3))] = int(m.group(5)); H[(k, m.group(3))] = float(m.group(6))
    u2 = sum(1 for l in open(d + "/cpu_worst.txt") if float(l.split()[0]) < -2.0)
    print("| %s | %s | %s | %.3f / %.3f / %+.3f / %+.3f | %d / %d | %d | %.3f / %.3f | %+.3f / %+.3f / %+.3f / %+.3f | %d |" % (
        f, chip, cpu, S[("s100", "own")], S[("s-40", "own")], S[("f100", "own")], S[("f-40", "own")],
        N[("s100", "own")], N[("s-40", "own")], u2, S[("s100", "in")], S[("s100", "out")],
        H[("s100", "own")], H[("s-40", "own")], H[("f100", "own")], H[("f-40", "own")], ign))
