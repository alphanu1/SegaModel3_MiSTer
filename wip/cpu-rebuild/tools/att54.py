#!/usr/bin/env python3
# att54.py FIT...: each fit's failing slack split by whether the same family also fails in probeZ53n s1 (v53 with the
# multiply's products out): "the multiply's" (passes without it) against "fails without it too" (the no-multiply paths)
import re, collections, sys
F = '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/fits/'
def fam(x): return re.sub(r'(\[\d+\]|~\w+|_OTERM\d+|_NEW\w*)+', '', x.split('|')[-1])[:28]
def load(n):
    d = collections.defaultdict(list)
    for l in open(F + n + '/probe_worst.txt'):
        p = l.split(); d[(fam(p[4]), fam(p[5]))].append(float(p[0]))
    return d
ref = load('probeZ53n_s1')
for n in sys.argv[1:]:
    d = load(n); c = collections.Counter(); cnt = collections.Counter(); top = collections.defaultdict(list)
    for k, v in d.items():
        neg = [x for x in v if x < 0]
        if not neg: continue
        r = ref.get(k)
        cl = 'fails without the multiply too' if r and min(r) < 0 else ('passes without the multiply (the multiply\'s)' if r else 'not listed in probeZ53n (seed placement)')
        c[cl] += sum(neg); cnt[cl] += len(neg); top[cl].append((min(neg), k, len(neg), min(r) if r else None))
    tot = sum(c.values())
    print('== %s: negative slack summed %.2f ns over %d endpoints' % (n, tot, sum(cnt.values())))
    for cl in c:
        print('  %-55s %7.2f ns (%4.1f%%) over %3d endpoints' % (cl, c[cl], 100 * c[cl] / tot if tot else 0, cnt[cl]))
        for w, k, m, r in sorted(top[cl])[:6]: print('      %-24s -> %-24s %6.2f (n %d)  Z53n %s' % (k[0], k[1], w, m, ('%+.2f' % r) if r is not None else '-'))
