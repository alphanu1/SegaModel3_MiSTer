#!/usr/bin/env python3
# acct.py NEW.txt REF.txt [REF2.txt]: the cycle accounting of one replay, the new CPU (ipipe's PROF buckets, "nb" on each
# frame line: busy cycles only) against today's (the replay's own causes on each frame line), averaged over the frames
# both have. Prints a markdown table: cycles a frame and the difference as % of today's busy frame.
import sys, re

NB = {0: "issue (uops)", 1: "D micro-TLB refill (walk)", 2: "DTLB miss detected (walk, fault)", 3: "D micro-TLB: page guess wrong (samepg)",
      4: "D miss", 5: "wrong predicted way", 6: "store log merge", 7: "line being filled", 8: "cast-out buffer's line", 9: "cache op",
      10: "inhibited / W access (single)", 11: "misaligned split", 12: "M2 lookup stale", 13: "divide", 14: "FP Rc = 1 wait", 15: "snoop",
      16: "fault / sync to S_FIX (exceptions, rfi, mtmsr)", 17: "icache op", 18: "other slow path", 32: "hold in S_RUN",
      33: "fetch: I fill", 34: "fetch: refill after flush / redirect", 35: "fetch: other empty", 36: "int hazard: load-use", 37: "int hazard: lha (from WB)",
      38: "int hazard: SPR / mfcr / mfmsr read", 39: "int hazard: multiply", 40: "int hazard: slow shift / rotate", 41: "int hazard: other late producer",
      42: "int hazard: LR / CTR", 43: "int hazard: CR0 to a branch", 44: "int hazard: serializer", 45: "int hazard: divide behind divide",
      46: "int hazard: store data from lha", 47: "int hazard: none found (registered lag)", 48: "FP: none (fz with no reason)", 49: "FP: Rc = 1 serializer",
      50: "FP: read of a done, uncommitted FPR", 51: "FP: read waits for an FP load", 52: "FP: read waits for the double unit",
      53: "FP: read waits for the single unit / cvt / div", 54: "FP: read waits for the small unit / FPSCR op", 55: "FP: store's frS not ready",
      56: "FP: queue full", 57: "FP: FPSCR writer in flight", 58: "FP: FPSCR op waits for empty queue", 59: "FP: unit slot busy",
      60: "FP: store's later step", 61: "flush", 62: "drain", 63: "other"}
GROUP = [("issue", [0]), ("D micro-TLB (refill + page guess)", [1, 3]), ("DTLB miss detection", [2]), ("D miss path", [4, 7, 8]),
         ("other D slow paths (way, store log, cache ops, singles, split, stale, snoop)", [5, 6, 9, 10, 11, 12, 15]),
         ("multiply / divide", [13, 39, 45]), ("FP issue and hazards", [14] + list(range(48, 61))),
         ("integer hazards (load-use, lha, SPR, shift, LR/CTR, CR0, serializer, other)", [36, 37, 38, 40, 41, 42, 43, 44, 46, 47]),
         ("front end (I fill, refetch, empty)", [33, 34, 35]), ("exceptions / syncs / flush", [16, 17, 61]), ("hold, drain, other", [18, 32, 62, 63])]
REFG = {"issue": ["issue"], "D micro-TLB (refill + page guess)": [], "DTLB miss detection": [], "D miss path": ["dwait"],
        "other D slow paths (way, store log, cache ops, singles, split, stale, snoop)": ["hold_o"], "multiply / divide": ["muldiv"],
        "FP issue and hazards": ["fpbusy", "fpdep"], "integer hazards (load-use, lha, SPR, shift, LR/CTR, CR0, serializer, other)": ["loaduse"],
        "front end (I fill, refetch, empty)": ["imiss", "fslow", "fbub", "redir"], "exceptions / syncs / flush": [], "hold, drain, other": ["other"]}

def frames(fn):
    out = []
    for ln in open(fn):
        if not ln.startswith("frame "): continue
        d = {"busy": float(ln.split()[3])}
        m = re.search(r"cycles r3dw \d+ \S+ (.*?) \|", ln)
        t = m.group(1).split()
        for k in range(0, len(t) - 1, 2): d[t[k]] = int(t[k + 1])
        m = re.search(r"\| nb ([\d ]+)", ln)
        if m: d["nb"] = [int(x) for x in m.group(1).split()]
        d["ins"] = int(re.search(r" ins (\d+)", ln).group(1))
        out.append(d)
    return out

new, ref = frames(sys.argv[1]), frames(sys.argv[2])
n = min(len(new), len(ref))
new, ref = new[:n], ref[:n]
avg = lambda xs: sum(xs) / len(xs)
nb = [avg([f["nb"][k] for f in new]) for k in range(64)]
rc = {k: avg([f[k] for f in ref]) for k in ["issue", "dwait", "muldiv", "fpbusy", "hold_o", "loaduse", "fpdep", "redir", "imiss", "fslow", "fbub", "other"]}
rb = sum(rc.values()); nbt = sum(nb)
print(f"frames {n}; busy today {avg([f['busy'] for f in ref]):.4f}, new {avg([f['busy'] for f in new]):.4f}; busy cycles a frame today {rb:,.0f}, new {nbt:,.0f} "
      f"(+{100 * (nbt - rb) / rb:.1f} %); instructions today {avg([f['ins'] for f in ref]):,.0f}, new {avg([f['ins'] for f in new]):,.0f}")
print()
print("| group | today (cycles) | new (cycles) | difference | % of today's busy frame |")
print("|---|---:|---:|---:|---:|")
for g, ks in GROUP:
    a = sum(rc[k] for k in REFG[g]); b = sum(nb[k] for k in ks)
    print(f"| {g} | {a:,.0f} | {b:,.0f} | {b - a:+,.0f} | {100 * (b - a) / rb:+.1f} |")
print(f"| total | {rb:,.0f} | {nbt:,.0f} | {nbt - rb:+,.0f} | {100 * (nbt - rb) / rb:+.1f} |")
print()
print("| new CPU bucket | cycles a frame | % of today's busy frame |")
print("|---|---:|---:|")
for k in sorted(NB, key=lambda k: -nb[k]):
    if nb[k] >= 0.0005 * rb: print(f"| {NB[k]} | {nb[k]:,.0f} | {100 * nb[k] / rb:.1f} |")
print()
print("today's causes:", ", ".join(f"{k} {v:,.0f}" for k, v in rc.items()))
