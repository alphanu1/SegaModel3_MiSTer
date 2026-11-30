#!/usr/bin/env python3
# fam58.py FIT...: section 117's selected families (fail in two or more of the twelve fits, or under +0.3 ns in seven or
# more) in each fit, worst slack at slow 100 C (probe_worst.txt) and slow -40 C (probe_worst40.txt, tools/pz40.tcl),
# against the +0.5 ns aim; '>1.5' where the family has no path under +1.5 ns. (v59) A family whose registers v59 renamed
# is looked up under its new names too (ALIAS), the worst of them taken
import re, collections, sys
F = '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/'
def fam(x): return re.sub(r'(\[\d+\]|~\w+|_OTERM\d+|_NEW\w*)+', '', x.split('|')[-1])[:28]
def load(fn):
    d = collections.defaultdict(lambda: 9.0)
    try:
        for l in open(fn):
            p = l.split(); k = (fam(p[4]), fam(p[5])); d[k] = min(d[k], float(p[0]))
    except FileNotFoundError: return None
    return d
ALIAS = {('op_xb', 'm1_res'): [('op_xb', 'm1_rr'), ('op_xb', 'm1_rf')], ('m2_h4', 'run_e'): [('m2_hw', 'run_e'), ('m2_hw', 'run_w')],
         ('lk_uh', 'm2_h4'): [('lk_paq', 'm2_hw'), ('op_xb', 'lk_paq')], ('lk_uh', 'rl_h4'): [('lk_paq', 'rl_hw')],
         ('fm_m', 'wb_res'): [('fb_sel', 'wb_res')], ('m2_v', 'st_q.S_EI'): [('m2_v', 'sh_q'), ('m2.st', 'sh_q')],
         ('wb_v', 'ram_block1a0'): [('wbv_w', 'ram_block1a0'), ('wbs_w', 'ram_block1a0'), ('run_w', 'ram_block1a0')],
         ('last_i_q', 'm2_res'): [('last_i_q', 'hn1'), ('last_i_q', 'hn2')], ('m1.sprn', 'm2_res'): [('m1_kg', 'm2_res'), ('m1_spc', 'm2_res'), ('ex.sprn', 'm1_spc')]}
sel = []
for l in open(F + 'logs/tally58.txt'):
    m = re.match(r'\| (\S+) -> (\S+) \| (\d+) \| (\d+) \|', l)
    if m and (int(m.group(3)) >= 2 or int(m.group(4)) >= 7): sel.append((m.group(1), m.group(2)))
fits = sys.argv[1:]
D = {f: (load(F + 'fits/' + f + '/probe_worst.txt'), load(F + 'fits/' + f + '/probe_worst40.txt')) for f in fits}
def s(v): return '>1.5' if v > 1.5 else '%+.2f' % v
print('| family | ' + ' | '.join('%s 100 / -40' % f.replace('probe', '') for f in fits) + ' | worst | at +0.5 |')
print('|---|' + '---|' * (len(fits) + 2))
nb = 0; nn = 0
for k in sel:
    c = []; w = 9.0
    for f in fits:
        a, b = D[f]; ks = [k] + ALIAS.get(k, []); va = min(a[x] for x in ks); vb = min(b[x] for x in ks) if b is not None else None
        w = min(w, va, vb if vb is not None else 9.0)
        c.append('%s / %s' % (s(va), s(vb) if vb is not None else '-'))
    nb += w < 0.5; nn += w < 0
    print('| %s -> %s | %s | %s | %s |' % (k[0], k[1], ' | '.join(c), s(w), 'yes' if w >= 0.5 else 'no'))
print('\n%d families; under +0.5 in some fit and corner: %d; negative: %d' % (len(sel), nb, nn))
