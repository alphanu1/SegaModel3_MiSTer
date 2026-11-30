#!/usr/bin/env python3
# cov49.py TAG: the COV49 (RTL) and COV5 (model) totals of a v49 run set (logs/cov_TAG.txt): per counter the sum, the
# fewest in a run and the runs where it is not zero
import re, sys, collections
L = open('/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/logs/cov_%s.txt' % sys.argv[1]).read().splitlines()
c49 = [list(map(int, l.split()[1:])) for l in L if l.startswith('COV49')]
print('COV49 runs', len(c49))
for k, x in enumerate(zip(*c49)): print('  %2d sum %8d min %6d runs>0 %d' % (k, sum(x), min(x), sum(1 for v in x if v)))
tot = collections.Counter(); runs = collections.Counter()
for l in L:
    if not l.startswith('COV5 '): continue
    for k, v in re.findall(r'([A-Za-z0-9 /.]+?) (\d+)(?=,|$| \()', l.split(':', 1)[1].replace('(OV set', ', OV set').replace(')', '')):
        tot[k.strip()] += int(v); runs[k.strip()] += int(v) > 0
for k in tot: print('  %-40s %9d in %d runs' % (k, tot[k], runs[k]))
