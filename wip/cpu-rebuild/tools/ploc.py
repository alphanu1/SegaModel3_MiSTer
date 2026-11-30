#!/usr/bin/env python3
# ploc.py FIT...: where the probe's groups of registers sit (mean X / Y, the spread) and the DSPs the multiply uses
import re, sys, statistics as st, collections
G = [('EX operands', r'u_ip\|op_(x|y|s|xb|yb|xa|ya)\['), ('copies mp_*', r'u_ip\|mp_'), ('DSP out m1_p*', r'u_ip\|m1_p(ll|md|hh)\['),
     ('head hr_*/h', r'u_ip\|(hr_[abs]|h\.)'), ('M2 m2_res/val', r'u_ip\|m2_(res|word)\['), ('WB wb_res', r'u_ip\|wb_res\['),
     ('reg file MLAB', r'u_rf\|'), ('WB state st_q', r'u_ip\|st_q'), ('exc_tgt_q', r'u_ip\|exc_tgt_q'), ('divider', r'u_dv\|'),
     ('fetch f2_*', r'u_ip\|f2_'), ('D-cache tags', r'u_ip\|(lk_|m2_h4|m2_ph)'), ('all FF', r'^FF')]
for f in sys.argv[1:]:
    L = [l.split(None, 1) for l in open(f)]
    print('==', f.split('/')[-2])
    for name, pat in G:
        xs, ys = [], []
        for loc, nm in L:
            if re.search(pat, nm if name != 'all FF' else loc):
                m = re.match(r'\w+_X(\d+)_Y(\d+)', loc)
                if m: xs.append(int(m.group(1))); ys.append(int(m.group(2)))
        if xs: print('  %-15s n %5d  X mean %5.1f sd %4.1f [%2d-%2d]  Y mean %5.1f sd %4.1f [%2d-%2d]' % (name, len(xs), st.mean(xs), st.pstdev(xs), min(xs), max(xs), st.mean(ys), st.pstdev(ys), min(ys), max(ys)))
    d = sorted(set(loc for loc, nm in L if loc.startswith('DSP') and re.search(r'm1_p|mp_', nm)))
    print('  DSPs of the multiply:', ' '.join(d))
