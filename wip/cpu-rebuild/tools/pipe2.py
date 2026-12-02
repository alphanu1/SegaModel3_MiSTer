#!/usr/bin/env python3
# pipe2.py FIT...: the integer pipeline's own worst setup at slow 100 and slow -40 (fail_sys_s100.txt / fail_sys_sn40.txt, the
# islands' paths left out; "pass" where none of its paths fails at that corner) and its failing count at each, with the
# worst path's ends; for island and plain fits alike
import re, sys
isl = re.compile(r'u_fd\||u_fs\||fz_l|fp_o|fpr_q|fdr_q|fpx_q|tq_')
nm = lambda x: re.sub(r'.*u_ip\|', '', x.strip())
for d in sys.argv[1:]:
    out = []
    for c in ('fail_sys_s100.txt', 'fail_sys_sn40.txt'):
        try: L = open('fits/%s/%s' % (d, c)).read().split('\n')
        except OSError: out.append('not read'); continue
        v = []
        for l in L:
            if l.startswith('; -'):
                p = l.split(';')
                if isl.search(p[2] + p[3]): continue
                v.append((float(p[1]), nm(p[2]), nm(p[3])))
        if v: m = min(v); out.append('%+.3f (%d) %s -> %s' % (m[0], len(v), m[1][:28], m[2][:28]))
        else: out.append('pass (0)')
    print('%-15s s100 %-70s | s-40 %s' % (d, out[0], out[1]))
