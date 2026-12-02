#!/usr/bin/env python3
# tonlsum.py FILE [N]: tonl.txt -> each path as "slack lv from -> to" and its cells with (X,Y) and the hop before each (NOTES 199)
import sys, re
N = int(sys.argv[2]) if len(sys.argv) > 2 else 99
def short(n): return re.sub(r'\|(data\w|combout|q|asdata|sclr|ena|sload|clk|portadataout\w*|\w+out\d*)$', '', n.split('u_ip|')[-1])
out = []; cur = None
for l in open(sys.argv[1]):
    s = l.split()
    if s[0] == 'P': cur = [float(s[1]), s[2], short(s[3]), short(s[4]), []]; out.append(cur); continue
    m = re.search(r'_X(\d+)_Y(\d+)_', l)
    if m and s[0] in ('ic', 'cell', 'utco'): cur[4].append((s[0], float(s[1]), int(m.group(1)), int(m.group(2)), short(s[-1]), s[2]))
for c in out[:N]:
    print('%7.3f %s %s -> %s' % tuple(c[:4]))
    seq = []; ic = 0
    for ty, inc, x, y, nm, fo in c[4]:
        if ty == 'ic': ic = inc
        elif ty == 'cell': seq.append('[%.2f] %s(%d,%d %.2f %s)' % (ic, nm, x, y, inc, fo)); ic = 0
    print('     ' + ' '.join(seq))
