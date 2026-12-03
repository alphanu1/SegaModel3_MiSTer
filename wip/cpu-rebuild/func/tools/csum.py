#!/usr/bin/env python3
# csum.py FIT ...: a full-chip gate fit's reading (cpu-func-brd/fits/FIT): the fill (result.txt), the CPU's own worst
# setup and hold at every corner and its boundary paths (cpu.txt, tools/cpurep.tcl), the chip's worst a clock
# (result.txt's table), the failing endpoints by block (chipfail.txt, cpu-rebuild's chipfail.tcl)
import sys, re, collections
B = "/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func-brd/fits/"
def blk(n):
    m = re.search(r"m3_system:sys3\|([^|]+)", n)
    if m:
        b = re.sub(r"\[\d+\]|~.*", "", re.sub(r"^[A-Za-z0-9_]+:", "", m.group(1)))
        return b if ("u_" in b or b.startswith("g_")) else "sys3 (own)"
    m = re.search(r"emu:emu\|([^|]+)", n)
    if m: return "emu: " + re.sub(r"\[\d+\]|~.*", "", re.sub(r"^[A-Za-z0-9_]+:", "", m.group(1)))[:20]
    return "framework: " + re.sub(r"\[\d+\]|~.*", "", n.split("|")[0])[:24]
for f in sys.argv[1:]:
    d = B + f; print("==", f, open(d + "/build.txt").read().strip())
    r = open(d + "/result.txt").read().split("\n")
    print("\n".join(l for l in r if l.startswith("ALM") or l.startswith("| system") or l.startswith("| clk_hps") or l.startswith("| capture") or l.startswith("| HDMI") or l.startswith("hold, least")))
    try: print(open(d + "/cpu.txt").read().rstrip())
    except Exception: print("no cpu.txt")
    try: L = [l.split() for l in open(d + "/chipfail.txt")]
    except Exception: print("no chipfail.txt"); continue
    for cor, kind in (("slow100", "setup"), ("slow-40", "setup"), ("slow100", "hold"), ("slow-40", "hold"), ("fast100", "hold"), ("fast-40", "hold")):
        C = collections.Counter(); W = {}
        for l in L:
            if l[0] == cor and l[1] == kind: b = blk(l[6]); C[b] += 1; W[b] = min(W.get(b, 9), float(l[2]))
        print("  failing %s at %s: %d endpoints: %s" % (kind, cor, sum(C.values()), ", ".join("%s %d (%.3f)" % (b, n, W[b]) for b, n in C.most_common(16))))
