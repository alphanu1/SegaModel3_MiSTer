#!/usr/bin/env python3
# h3tab.py FIT...: one line a fit at 135: the whole (probe.txt) slow 100 / -40 with failing counts; the integer pipeline's own
# worst at both slow corners (fail_sys_*, the islands left out); each FP unit's own worst (probe_worst.txt, slow 100); hold; ALM
import re, sys
isl = re.compile(r'u_fd\||u_fs\||fz_l|fp_o|fpr_q|fdr_q|fpx_q|tq_')
for f in sys.argv[1:]:
    d = 'fits/' + f; P = open(d + '/probe.txt').read()
    su = re.findall(r'slow (-?\d+) setup worst (\S+) endpoints \d+ negative (\d+)', P); ho = min(float(x) for x in re.findall(r'hold worst (\S+)', P))
    pp = []
    for c in ('fail_sys_s100.txt', 'fail_sys_sn40.txt'):
        v = [float(l.split(';')[1]) for l in open(d + '/' + c).read().split('\n') if l.startswith('; -') and not isl.search(l.split(';')[2] + l.split(';')[3])]
        pp.append(min(v) if v else None)
    L = [l.split() for l in open(d + '/probe_worst.txt')]
    fs = [float(p[0]) for p in L if 'u_fs|' in p[4] and 'u_fs|' in p[5]]; fd = [float(p[0]) for p in L if 'u_fd|' in p[4] and 'u_fd|' in p[5]]
    alm = '?'
    for l in open(d + '/output_files/Model3.fit.rpt', errors='replace'):
        if 'ipipe:u_ip| ' in l or '|ipipe:u_ip ' in l: alm = l.split(';')[2].split('(')[0].strip(); break
    m = lambda v: ('%+.3f' % min(v)) if v else '>+1.5'
    q = lambda x: 'pass' if x is None else '%+.3f' % x
    print('%-15s whole %+.3f (%s) / %+.3f (%s)  pipeline %s / %s  single %s  double %s  hold %+.3f  ALM %s' % (f, float(su[0][1]), su[0][2], float(su[1][1]), su[1][2], q(pp[0]), q(pp[1]), m(fs) if (fs or fd or 'g' in f or 'i' in f) else '-', m(fd) if (fs or fd or 'g' in f or 'i' in f) else '-', ho, alm))
