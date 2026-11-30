#!/usr/bin/env python3
# repsum.py RUNDIR [BASEDIR]: warm frames 2-4 busy mean of each snapshot, and against a base
import sys, re, os
def mean(fn):
    v = [float(m.group(2)) for m in re.finditer(r'^frame (\d) busy ([\d.]+)', open(fn).read(), re.M) if m.group(1) in '234']
    return sum(v) / len(v) if len(v) == 3 else None
d = sys.argv[1]
for s in ('d2r_4302', 'sr2r_5620'):
    f = d + '/' + s + '.txt'
    if not os.path.exists(f): continue
    m = mean(f); t = '%s %s %.4f' % (os.path.basename(d), s, m) if m else '%s %s incomplete' % (os.path.basename(d), s)
    if m and len(sys.argv) > 2:
        b = mean(sys.argv[2] + '/' + s + '.txt'); t += '  %+.2f%% against %s (%.4f)' % (100 * (m / b - 1), os.path.basename(sys.argv[2]), b)
    print(t)
