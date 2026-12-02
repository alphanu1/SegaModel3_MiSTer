#!/usr/bin/env python3
# opnlsum.py FIT [N]: opnl.txt -> each path's hops as "node(X,Y) -dist/delay->" and a per-source-family table of the
# first hop (source register -> its first LUT) against the rest (NOTES 195)
import sys, re, collections
d = sys.argv[1]; N = int(sys.argv[2]) if len(sys.argv) > 2 else 40
P = []; cur = None
def short(n): return re.sub(r'\|(data\w|combout|q|asdata|sclr|ena|portadataout\w*|\w+out)$', '', n.split('u_ip|')[-1])
for l in open(d + '/opnl.txt'):
    s = l.split()
    if s[0] == 'P': cur = {'s': float(s[1]), 'lv': int(s[2]), 'f': short(s[3]), 't': short(s[4]), 'pts': []}; P.append(cur); continue
    m = re.search(r'_X(\d+)_Y(\d+)_', l)
    if m: cur['pts'].append((s[0], float(s[1]), (int(m.group(1)), int(m.group(2))), short(s[-1]), s[2]))
def fam(x): return re.sub(r'(\[\d+\]|~\w+)+', '', x)
rows = []
for c in P:
    hops = []; last = None; lastn = None
    for ty, inc, lc, nm, fo in c['pts']:
        if ty == 'ic' and last:
            hops.append((lastn, nm, abs(lc[0] - last[0]) + abs(lc[1] - last[1]), inc))
        if ty in ('cell', 'utco', 'ic'): last = lc; lastn = nm
    c['hops'] = hops
for c in P[:N]:
    print('%7.3f %d %s -> %s' % (c['s'], c['lv'], c['f'], c['t']))
    print('        ' + '  '.join('%s %d/%.2f' % (fam(a), dd, inc) for a, b, dd, inc in c['hops']))
# by source family: hops 1..n mean distance / delay
F = collections.defaultdict(list)
for c in P: F[(fam(c['f']), c['lv'])].append(c)
print('\nsource family (levels): paths, worst slack, mean distance/delay of each hop in order')
for k, v in sorted(F.items(), key=lambda kv: min(c['s'] for c in kv[1])):
    nh = max(len(c['hops']) for c in v)
    cols = []
    for i in range(nh):
        h = [c['hops'][i] for c in v if len(c['hops']) > i]
        cols.append('%4.1f/%.2f' % (sum(x[2] for x in h) / len(h), sum(x[3] for x in h) / len(h)))
    print('%-14s %d  n %3d worst %6.3f   %s' % (k[0], k[1], len(v), min(c['s'] for c in v), '  '.join(cols)))
