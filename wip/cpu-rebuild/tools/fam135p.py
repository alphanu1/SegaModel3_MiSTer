#!/usr/bin/env python3
# fam135p.py FIT...: (fam135.py for fits with the FP islands: the islands' own paths are left out; the path that is the CR's
# read into EX is its own family, G)
# fam135.py FIT...: the failing paths of chip fits at 135 (fail_sys_s100.txt, fail_sys_sn40.txt) by family; for each fit its
# worst path's family and what the fit would read with that family gone (the worst of the others, 0 if none fail)
import re, sys, collections
def norm(x):
    x = x.strip().replace('emu:emu|cf_probe:u_cfp|ipipe:u_ip|', ''); x = re.sub(r'~DUPLICATE', '', x); x = re.sub(r'\[[^\]]*\]', '', x)
    if 'cf_regfile' in x: return 'file'
    if 'ipdiv' in x: return 'ipdiv'
    if 'altsyncram' in x or 'altdpram' in x: return 'ram'
    return re.sub(r'.*\|', '', x)
OPS = re.compile(r'^op_(x|y|s)(b|a|m)?$')
def fam(f, t):
    if f == 'ipdiv' or t == 'ipdiv' or t.startswith('m1_p') or OPS.match(f) and f.endswith('m'): return 'E multiply / divide'
    if OPS.match(t): return 'A into the operand registers'
    if t in ('exq_b', 'ex_crf_q'): return 'G the CR read into EX'
    if t.startswith('run_') or t in ('flq', 'flq_d', 'rp_q.01', 'rp_on_q', 'rpl_ea_q', 'h_pq') or f == 'run_ah': return 'C the hold and the flush'
    if OPS.match(f): return 'B operand registers into EX / M1'
    if t in ('imu_q', 'il_pg', 'f2_k', 'f_sp') or t.startswith('d.') or t.startswith('f2_') or f in ('qn', 'f2_w', 'f2_ph'): return 'D fetch and predecode'
    if t in ('cr_q', 'crl_q'): return 'B operand registers into EX / M1'
    return 'F the rest (M2 / WB)'
tot = collections.defaultdict(lambda: [0, 0, 0.0, 0.0]); cnt = collections.Counter()
for d in sys.argv[1:]:
    w = collections.defaultdict(float)
    for c in ('fail_sys_s100.txt', 'fail_sys_sn40.txt'):
        try: L = open('fits/%s/%s' % (d, c)).read().split('\n')
        except OSError: continue
        for l in L:
            if l.startswith('; -'):
                p = l.split(';')
                if re.search(r'u_fd\||u_fs\||fz_l|fp_o', p[2] + p[3]): continue
                k = fam(norm(p[2]), norm(p[3])); w[k] = min(w[k], float(p[1])); cnt[d, k] += 1
    if not w: print('%-14s passes' % d); continue
    o = sorted(w.items(), key=lambda kv: kv[1]); rest = o[1][1] if len(o) > 1 else 0.0
    print('%-14s worst %.3f in %-34s without it %.3f   (%s)' % (d, o[0][1], o[0][0], rest, ', '.join('%s %.3f x%d' % (k[0], v, cnt[d, k]) for k, v in o)))
    for k, v in w.items(): tot[k][0] += 1; tot[k][3] = min(tot[k][3], v)
    tot[o[0][0]][1] += 1; tot[o[0][0]][2] += o[0][1] - rest
print()
for k, v in sorted(tot.items()): print('%-36s fails in %2d fits, the worst family in %d (mean gain if gone %.3f), worst %.3f' % (k, v[0], v[1], v[2] / v[1] if v[1] else 0, v[3]))
