#!/usr/bin/env python3
# isl.py FIT...: an island fit split: the pipeline's own worst (slow 100, probe_worst.txt; the islands, their shift register and the
# boundary registers left out), the single and the double unit's own worst, the predecode's depth (F2's word -> d.*), hold
import sys, re
for f in sys.argv[1:]:
    try: L = [l.split() for l in open('fits/%s/probe_worst.txt' % f)]
    except OSError: print('%-14s not read' % f); continue
    isl = re.compile(r'u_f[sd]\||fz_l|fp_o|fpr_q|fdr_q|fpx_q')
    pipe = [float(p[0]) for p in L if not isl.search(p[4]) and not isl.search(p[5])]
    fs = [float(p[0]) for p in L if 'u_fs|' in p[4] and 'u_fs|' in p[5]]; fd = [float(p[0]) for p in L if 'u_fd|' in p[4] and 'u_fd|' in p[5]]
    bi = [float(p[0]) for p in L if not isl.search(p[4]) and re.search(r'u_f[sd]\|', p[5])]; bo = [float(p[0]) for p in L if re.search(r'u_f[sd]\|', p[4]) and re.search(r'fpr_q|fdr_q|fpx_q', p[5])]
    pd = [(float(p[0]), int(p[1])) for p in L if re.search(r'u_ip\|f2_w\[', p[4]) and re.search(r'u_ip\|d\.', p[5])]
    m = lambda v: ('%+.3f' % min(v)) if v else '> +1.5'
    try: hold = min(float(x) for x in re.findall(r'hold worst (-?[\d.]+)', open('fits/%s/probe.txt' % f).read()))
    except Exception: hold = float('nan')
    print('%-14s pipeline %s (paths < 0: %3d)  single %s  double %s  into the units %s  back %s  predecode %s, %s levels  hold %+.3f' % (f, m(pipe), sum(x < 0 for x in pipe), m(fs), m(fd), m(bi), m(bo), m([x[0] for x in pd]), max(x[1] for x in pd) if pd else '?', hold))
