#!/usr/bin/env python3
# rmreg.py A.map.rpt B.map.rpt: the "Registers Removed During Synthesis" lists of two map reports compared (names and
# reasons), and their register totals
import sys, re
def rd(fn):
    t = open(fn, errors='replace').read()
    i = t.index('; Registers Removed During Synthesis'); j = t.index('; Total Number of Removed Registers', i)
    rows = set()
    for l in t[i:j].split('\n'):
        m = re.match(r';\s*(\S[^;]*?)\s*;\s*(\S[^;]*?)\s*;', l)
        if m and m.group(1) not in ('Register name',): rows.add((m.group(1), m.group(2)))
    tot = re.search(r'; Total registers\s*;\s*(\d+)', t)
    return rows, tot.group(1) if tot else '?'
a, ta = rd(sys.argv[1]); b, tb = rd(sys.argv[2])
print('registers: %s %s / %s %s' % (sys.argv[1].split('/')[-2], ta, sys.argv[2].split('/')[-2], tb))
for r in sorted(a - b): print('  only in A:', r)
for r in sorted(b - a): print('  only in B:', r)
