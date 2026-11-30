#!/usr/bin/env python3
# cls107.py: every family failing in probeZ52 s1-3 / probeZ53 s1-2 against the same family in probeZ48 s1-3 (and
# probeZ51m): its worst slack, levels, routing and cells; each failing path's negative slack summed by class
import re, collections
F = '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/fits/'
def fam(x): return re.sub(r'(\[\d+\]|~\w+|_OTERM\d+|_NEW\w*)+', '', x.split('|')[-1])[:28]
def load(n):
    d = collections.defaultdict(list)
    for l in open(F + n + '/probe_worst.txt'):
        p = l.split()
        d[(fam(p[4]), fam(p[5]))].append((float(p[0]), int(p[1]), float(p[2]), float(p[3])))
    return d
NEW = ['probeZ52_s1', 'probeZ52_s2', 'probeZ52_s3', 'probeZ53_s1', 'probeZ53_s2']
OLD = ['probeZ48_s1', 'probeZ48_s2', 'probeZ48_s3']
nd = {n: load(n) for n in NEW}; od = {n: load(n) for n in OLD}; md = load('probeZ51m_s1')
# registers that v48 does not have
NEWREG = re.compile(r'^(mp_|m1_p|ipdiv|d_|dv_|wb_sl|wb_rdk|m2_wm|sq_|ex_kq|ex_clzq|ic_blk|mk_|lk_b|res_s|c_res|zh_q|dfl_z|ev_k|m2_lb1|m2_alg|m2_chk|S_ICX|S_IC|S_BRV|S_DIV)')
fams = collections.defaultdict(dict)
for n in NEW:
    for k, v in nd[n].items():
        neg = [x for x in v if x[0] < 0]
        if neg: fams[k][n] = (min(neg), len(neg), sum(x[0] for x in neg))
def best_old(k):
    c = [min(od[n][k]) for n in OLD if k in od[n]]
    return min(c) if c else None
cls_tns = collections.Counter(); rows = []
for k, per in fams.items():
    o = best_old(k); m = min(md[k]) if k in md else None
    lv_new = min(per.values())[0][1]; ic_new = min(per.values())[0][2]; ce_new = min(per.values())[0][3]
    tns = sum(t for (_, _, t) in per.values())
    newreg = bool(NEWREG.match(k[0]) or NEWREG.match(k[1]))
    if o is None: cl = 'new registers' if newreg else 'v48 >= +1.5 or not a path'
    elif o[1] == lv_new: cl = 'old, same levels, longer routes' if ic_new > o[2] else 'old, same levels, slower cells'
    elif lv_new > o[1]: cl = 'old, more levels'
    else: cl = 'old, fewer levels'
    cls_tns[cl] += tns
    rows.append((tns, k, per, o, m, cl, lv_new, ic_new, ce_new))
rows.sort()
print('| family | worst in Z52 s1/s2/s3, Z53 s1/s2 (ns) | levels / route / cells now | v48 best of 3 (slack, levels, route, cells) | Z51m | class |')
print('|---|---|---|---|---|---|')
for tns, k, per, o, m, cl, lv, ic, ce in rows:
    w = ' / '.join(('%.2f' % per[n][0][0]) if n in per else '-' for n in NEW)
    os_ = ('%+.2f, %d, %.2f, %.2f' % o) if o else 'none under +1.5'
    ms = ('%+.2f' % m[0]) if m else '-'
    print('| %s -> %s | %s | %d / %.2f / %.2f | %s | %s | %s |' % (k[0], k[1], w, lv, ic, ce, os_, ms, cl))
tot = sum(cls_tns.values())
print()
for c, t in cls_tns.most_common(): print('%-36s TNS %8.2f ns  %5.1f%%' % (c, t, 100 * t / tot))
print('total TNS of failing paths over the five fits: %.2f ns' % tot)
