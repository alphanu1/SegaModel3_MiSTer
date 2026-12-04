#!/usr/bin/env python3
# fob.py FIT [MINGAIN]: from a kept fit's fo.txt (cpu-ref/tools/fo.tcl) and allcells.txt, each listed register's site
# against its loads: the farthest load now, and the LAB that makes the farthest load nearest (the 1-centre in the
# Manhattan metric, moved to the nearest LAB or MLAB position that exists). Prints a table on stderr and, for every
# register whose farthest load gets MINGAIN LABs nearer or more (default 4), a LAB-level anchor on stdout.
import sys, re, os, collections
fit = sys.argv[1]; ming = int(sys.argv[2]) if len(sys.argv) > 2 else 4
labs = set()
for l in open(os.path.join(fit, 'allcells.txt')):
    m = re.match(r'(LABCELL|MLABCELL)_X(\d+)_Y(\d+)', l)
    if m: labs.add((int(m.group(2)), int(m.group(3))))
def xy(s):
    m = re.search(r'_X(\d+)_Y(\d+)', s); return (int(m.group(1)), int(m.group(2))) if m else None
regs = []; cur = None
for l in open(os.path.join(fit, 'fo.txt')):
    p = l.split()
    if p[0] == 'R': cur = [p[1], xy(p[2]), int(p[3]), []]; regs.append(cur)
    elif p[0] == 'L' and cur: q = xy(p[1]); q and cur[3].append(q)
def far(c, L): return max(abs(c[0]-x)+abs(c[1]-y) for x, y in L)
for n, s, fo, L in regs:
    if not L or not s: continue
    u = [x+y for x, y in L]; v = [x-y for x, y in L]
    cu = (min(u)+max(u))/2; cv = (min(v)+max(v))/2
    c = (round((cu+cv)/2), round((cu-cv)/2))
    best = min(labs, key=lambda q: (far(q, L), abs(q[0]-c[0])+abs(q[1]-c[1])))
    f0 = far(s, L); f1 = far(best, L)
    sys.stderr.write('%-70s fo %3d at %s farthest %2d -> %s farthest %2d\n' % (n.split('ipipe:u_ip|')[-1][:70], fo, s, f0, best, f1))
    if f0 - f1 >= ming:
        print('set_location_assignment LAB_X%d_Y%d_N0 -to "%s"' % (best[0], best[1], n))
