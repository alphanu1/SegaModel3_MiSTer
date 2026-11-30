#!/usr/bin/env python3
# cmp107.py FIT...: section 107's "old path, same levels, longer routes" families in each fit (worst slack, routing),
# against their v48 best and probeZ53 s1; how many recover (>= 0) and the class's negative slack summed
import re, collections, sys
F = '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/'
def fam(x): return re.sub(r'(\[\d+\]|~\w+|_OTERM\d+|_NEW\w*)+', '', x.split('|')[-1])[:28]
def load(n):
    d = collections.defaultdict(list)
    for l in open(F + 'fits/' + n + '/probe_worst.txt'):
        p = l.split(); d[(fam(p[4]), fam(p[5]))].append((float(p[0]), int(p[1]), float(p[2]), float(p[3])))
    return d
old = []
for l in open(F + 'logs/cls107.txt'):
    if l.startswith('| ') and '->' in l:
        f = [x.strip() for x in l.strip().strip('|').split('|')]
        if f[5].startswith('old, same levels'):
            a, b = f[0].split(' -> '); old.append(((a, b), f[3]))
fits = ['probeZ53_s1'] + sys.argv[1:]
D = {n: load(n) for n in fits}
print('| family | v48 best (slack, lv, route, cells) | ' + ' | '.join(fits) + ' |'); print('|---|---|' + '---|' * len(fits))
rec = collections.Counter(); tns = collections.Counter()
for k, o in old:
    cells = []
    for n in fits:
        v = D[n].get(k)
        if v: w = min(v); cells.append('%+.2f (%.2f)' % (w[0], w[2])); tns[n] += sum(x[0] for x in v if x[0] < 0); rec[n] += w[0] >= 0
        else: cells.append('>= +1.5'); rec[n] += 1
    print('| %s -> %s | %s | %s |' % (k[0], k[1], o, ' | '.join(cells)))
print()
for n in fits: print('%-14s families >= 0: %2d of %d; their negative slack summed %.2f ns' % (n, rec[n], len(old), tns[n]))
