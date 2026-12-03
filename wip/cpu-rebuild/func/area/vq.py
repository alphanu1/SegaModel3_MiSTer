#!/usr/bin/env python3
# vq.py CPU.vqm [PREFIX] [-g GROUPS.txt] [-n N]: prices the post-map netlist by function.
# Every register is counted under its own name (indexes dropped). Every LUT is counted under what it feeds: its fan-out
# is followed through LUTs to the first registers, memories, DSP blocks and module ports, and the LUT is shared out
# equally between the distinct names it reaches. So "the queue's value registers" carries its own input muxes, and a
# mux read by three consumers is split three ways. PREFIX keeps only the cells whose own name starts with it (a block's
# own logic: cells of a child instance are listed under the child). GROUPS.txt: lines "regex label", first match wins,
# to add names up into functions. ALM here = max(LUTs, registers / 2) of a group is NOT used: the table gives LUTs and
# registers; the fitter's ALM figure is read from a fit.
import sys, re, collections
a = sys.argv[1:]; grp = None; topn = 60
if "-g" in a: i = a.index("-g"); grp = a[i + 1]; del a[i:i + 2]
if "-n" in a: i = a.index("-n"); topn = int(a[i + 1]); del a[i:i + 2]
f = a[0]; pre = a[1] if len(a) > 1 else ""
OUT = {"combout", "sumout", "cout", "shareout", "q", "portadataout", "portbdataout", "resulta", "resultb", "o", "dataout", "eccstatus"}
inst = []          # (type, name, {port: [nets]})
alias = {}
tok = re.compile(r"\\\S+|[A-Za-z_][\w\[\]]*")
prt = re.compile(r"\.(\w+)\(((?:[^()]|\([^()]*\))*)\)", re.S)
buf = None
def nm(x): return x.lstrip("\\").replace("__ALT_INV__", "")
for l in open(f, errors="replace"):
    s = l.strip()
    if buf is None:
        m = re.match(r"^(\w+)\s+(\\?\S+)\s*\(", s)
        if m and m.group(1) not in ("module", "defparam", "assign", "wire", "input", "output"):
            buf = [m.group(1), nm(m.group(2)), s[m.end():]]
        elif s.startswith("assign"):
            m = re.match(r"^assign\s+(\S+)\s*=\s*~?\s*(\S+?)\s*;$", s)
            if m: alias[nm(m.group(1))] = nm(m.group(2))
        if buf is None: continue
    else: buf[2] += " " + s
    if s.endswith(");"):
        p = {}
        for m in prt.finditer(buf[2]):
            p[m.group(1)] = [nm(t) for t in tok.findall(m.group(2)) if t not in ("gnd", "vcc") and "unconnected_wire" not in t]
        inst.append((buf[0], re.sub(r"~I$", "", buf[1]), p)); buf = None
def res(x):
    k = 0
    while x in alias and k < 8: x = alias[x]; k += 1
    return x
drv = {}
for k, (t, n, p) in enumerate(inst):
    for port, nets in p.items():
        if port in OUT:
            for x in nets: drv[x] = k
fan = collections.defaultdict(set)
for k, (t, n, p) in enumerate(inst):
    for port, nets in p.items():
        if port in OUT: continue
        for x in nets:
            x = res(x)
            if x in drv: fan[drv[x]].add(k)
def base(n):
    n = re.sub(r"~\w+$", "", n)
    n = re.sub(r"\[\d+\]", "", n)
    n = re.sub(r"~\d+$", "", n)
    n = re.sub(r"__dual$|_rtl_\d+.*$", "", n)
    return n
iscomb = [t.endswith("lcell_comb") for t, n, p in inst]
isreg = [t == "dffeas" for t, n, p in inst]
memo = {}
sys.setrecursionlimit(100000)
def dest(k):
    if k in memo: return memo[k]
    memo[k] = frozenset()            # (a combinational loop would stop here)
    d = set()
    if not fan[k]: d.add("(port) " + base(inst[k][1]))
    for j in fan[k]:
        if iscomb[j]: d |= dest(j)
        else: d.add(base(inst[j][1]))
    memo[k] = frozenset(d); return memo[k]
lut = collections.Counter(); reg = collections.Counter(); oth = collections.Counter()
G = []
if grp:
    for l in open(grp):
        l = l.strip()
        if l and not l.startswith("#"):
            r, lab = l.split(None, 1); G.append((re.compile(r), lab))
def lab(n):
    for r, x in G:
        if r.search(n): return x
    return n
nl = nr = 0
for k, (t, n, p) in enumerate(inst):
    if pre and not n.startswith(pre): continue
    if pre and "|" in n[len(pre):]: continue          # a child instance's cell
    if iscomb[k]:
        d = dest(k) or {"(none)"}; nl += 1
        ls = collections.Counter(lab(x) for x in d)
        for x, c in ls.items(): lut[x] += c / len(d)
    elif isreg[k]:
        reg[lab(base(n))] += 1; nr += 1
    else: oth[t] += 1
print("%s %s: %d LUT cells, %d registers, other %s" % (f, pre, nl, nr, dict(oth)))
ks = sorted(set(lut) | set(reg), key=lambda x: -(lut[x] + reg[x] / 2))
print("%-70s %8s %6s" % ("feeds / name", "LUTs", "regs"))
for x in ks[:topn]: print("%-70s %8.1f %6d" % (x[-70:], lut[x], reg[x]))
r = ks[topn:]
if r: print("%-70s %8.1f %6d" % ("(%d more)" % len(r), sum(lut[x] for x in r), sum(reg[x] for x in r)))
