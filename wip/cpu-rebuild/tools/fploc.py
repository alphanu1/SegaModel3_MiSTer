#!/usr/bin/env python3
# fploc.py FIT...: where the integer pipeline and the FP islands sit in a kept fit (ploc.txt of tools/ploc.tcl): for each
# group the count, the median X / Y, the 5-95 % span in X and Y (LAB columns / rows), and for the pipeline's groups the
# share of their registers that lie inside each FP unit's 5-95 % box; the DSP and M10K columns each side uses
import re, sys, statistics as st
G = [('fetch F0-F3', r'^(pc_|f1_|f2_|f3_|d\.|fr_|ft_|nf_|iq_|ipw|bt|bw|b3|im|imu|it|il|fl_|vic|seq|iu_|sv_|ix_|xw|fw|tw|idir|rsm|f_sp)'),
     ('queue / head', r'^(h\.|hr_|ht_|hs|fs_|qn|hp|wp|s_|hz|qm|x1|dq|hl|issue|drain)'),
     ('operand registers', r'^op_'), ('EX', r'^(ex\.|ex_|redir|flq|lr_q|ctr_q|cr_q|crl|e_sp|sx_q|sy_q|vm_|exq)'),
     ('M1', r'^m1'), ('M2 and the lookup', r'^(m2|lk_|du_|dq_w|dt|hit)'), ('WB and the state', r'^(wb|st_q|sh_q|run_|sl_|fb_sel|fm_|rpl|rp_|dfl|dfw|cb|wbk|co_|c_|exc|msr|srr|sprg|dar|dsisr|dec|pw_)'),
     ('multiply / divide', r'^(u_dv|mk_|op_xm|op_ym|m1_p)')]
def xy(loc):
    m = re.search(r'_X(\d+)_Y(\d+)', loc); return (int(m.group(1)), int(m.group(2))) if m else None
def box(P):
    xs = sorted(p[0] for p in P); ys = sorted(p[1] for p in P); n = len(P); a = int(0.05 * n); b = max(a, int(0.95 * n) - 1)
    return xs[a], xs[b], ys[a], ys[b], st.median(xs), st.median(ys)
for f in sys.argv[1:]:
    pipe = []; fs = []; fd = []; grp = {g: [] for g, _ in G}; dsp = {'pipeline': set(), 'single': set(), 'double': set()}
    for l in open('fits/%s/ploc.txt' % f):
        p = l.split(None, 1)
        if len(p) < 2: continue
        loc, name = p[0], p[1].strip(); c = xy(loc)
        if not c: continue
        m = re.search(r'u_ip\|(.*)', name)
        if not m: continue
        n = m.group(1); side = 'single' if 'u_fs|' in n else 'double' if 'u_fd|' in n else 'pipeline'
        if loc.startswith('DSP'): dsp[side].add(c)
        if n.startswith('fz_l') or n.startswith('fp_o'): continue
        if side == 'single': fs.append(c)
        elif side == 'double': fd.append(c)
        else:
            pipe.append(c); n2 = re.sub(r'^.*\|(?=[^|]*$)', '', n) if n.startswith('ipdiv') else n
            for g, r in G:
                if re.match(r, 'u_dv' if n.startswith('ipdiv') else n): grp[g].append(c); break
    print('== %s' % f)
    B = {}
    for nm, P in (('the integer pipeline', pipe), ('the single FP unit', fs), ('the double FP unit', fd)):
        if not P: continue
        b = box(P); B[nm] = b
        print('  %-22s %5d keepers  median X %3d Y %3d   X %3d-%3d  Y %3d-%3d   box %4d LABs' % (nm, len(P), b[4], b[5], b[0], b[1], b[2], b[3], (b[1] - b[0] + 1) * (b[3] - b[2] + 1)))
    inb = lambda c, b: b[0] <= c[0] <= b[1] and b[2] <= c[1] <= b[3]
    for g, P in grp.items():
        if not P: continue
        b = box(P)
        print('    %-20s %5d  median X %3d Y %3d  X %3d-%3d Y %3d-%3d   inside the single unit\'s box %3.0f %%, the double\'s %3.0f %%' % (g, len(P), b[4], b[5], b[0], b[1], b[2], b[3],
              100 * sum(inb(c, B['the single FP unit']) for c in P) / len(P) if 'the single FP unit' in B else 0, 100 * sum(inb(c, B['the double FP unit']) for c in P) / len(P) if 'the double FP unit' in B else 0))
    if fs: print('  of the single unit\'s keepers inside the pipeline\'s box: %.0f %%; of the double\'s: %.0f %%' % (100 * sum(inb(c, B['the integer pipeline']) for c in fs) / len(fs), 100 * sum(inb(c, B['the integer pipeline']) for c in fd) / len(fd) if fd else 0))
    print('  DSP blocks: ' + '; '.join('%s %s' % (k, sorted(v)) for k, v in dsp.items() if v))
