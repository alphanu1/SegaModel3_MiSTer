#!/usr/bin/env python3
# census.py census.txt: the failing endpoints of a standalone ppc_cpu fit by what their worst path passes through
import re, sys, collections
def nm(x):
    p = x.split('|'); n = p[-2] if p[-1] in ('combout', 'q', 'sumout', 'cout', 'shareout', 'portbdataout', 'portadataout', 'resulta', 'chainout') else p[-1]
    blk = p[-3] if len(p) >= 3 and p[-1] in ('combout', 'q', 'sumout', 'cout', 'shareout', 'portbdataout', 'portadataout', 'resulta', 'chainout') else ''
    return blk, re.sub(r'(~\d+|_RESYN\d+|_BDD\d+|_OTERM\d+|_DUP\w*|\[\d+\])+', '', n)
P = []
for l in open(sys.argv[1]):
    h, t = l.rstrip('\n').split(' | ')
    f = h.split(); s, lv, ic, ce = float(f[0]), int(f[1]), float(f[2]), float(f[3])
    th = [nm(x) for x in t.split()]
    P.append((s, lv, ic, ce, f[4], f[5], th, t))
n = len(P); tns = sum(p[0] for p in P)
print('failing endpoints', n, 'TNS %.0f' % tns)
if len(sys.argv) > 2 and sys.argv[2] == 'names':
    c = collections.Counter(); cs = collections.Counter()
    for p in P:
        for k in set(x[1] for x in p[6][1:]): c[k] += 1; cs[k] += p[0]
    for k, v in c.most_common(150): print('  %-28s %5d %8.0f' % (k, v, cs[k]))
    sys.exit()
# mechanism classes: first match wins, in this order
HOLD = re.compile(r'^(mh_\w+|m_adv\w*|m_ok\w*|m_dvok|qh_\w+|fh_\w+|f_en|md_start|d_start|q_pop\d|m_kp\d|ex_hold|mem_hold|q_hold|f_hold|wb_hold|ex_adv|m_adv|h_adv|id_adv|mem_adv|wb_adv|ex_go|ex_stall|ex_wait|md_wait|fp_wait|fp_go|ex_leave|pop\w*|push\w*|f_adv|q_pop|q_push)')
def has(p, rx): return any(rx.search(x[1]) for x in p[6][1:])
def blk(p, b): return any(b in x for x in (p[4], p[5]))
def thr(p, b): return any(x[0] == b for x in p[6])
C = [
 ('through a hold / advance net (ex_hold, mem_hold, q_hold, *_adv, pop)', lambda p: has(p, HOLD)),
 ('through a kill / redirect / exception net', lambda p: has(p, re.compile(r'^(redirect|redir|kill|flush|squash|ex_exc|exc_|irq|take_|mem_redir|wb_redir|ex_redir|trap|bmis|br_taken|ex_take)'))),
 ('through load-use / FP hazard / scoreboard', lambda p: has(p, re.compile(r'^(load_use|lu_|fp_haz|fhaz|hd_f|pend|sb_|fs_idle|haz)'))),
 ('D-cache RAM or lookup (in u_dc or from its RAM)', lambda p: 'u_dc' in p[4] or 'u_dc' in p[5] or thr(p, 'u_dc')),
 ('I-cache RAM or lookup', lambda p: 'u_ic' in p[4] or 'u_ic' in p[5] or thr(p, 'u_ic')),
 ('translation compares (micro-TLB / BAT / TLB) in the core', lambda p: has(p, re.compile(r'^(du_|iu_|bat_|dbat|ibat|utlb|sum_is|d_bat|i_bat|tlb|dtlb|itlb|dt_|it_|pa_|x_pa|dxl|ixl|d_xl|i_xl|key|rx_)'))),
 ('FPU internal (both ends in the FPU)', lambda p: 'u_fpu' in p[4] and 'u_fpu' in p[5]),
 ('core <-> FPU (operand select, bypass, results)', lambda p: 'u_fpu' in p[4] or 'u_fpu' in p[5] or has(p, re.compile(r'^(fa_x|fb_x|fc_x|fa_q|fb_q|fc_q|ex_ffw|ex_fbl|fo_|fw_)'))),
 ('queue head decode into EX (from u_q / u_dec / u_pdw)', lambda p: 'u_q' in p[4] or thr(p, 'u_dec') or thr(p, 'u_pdw')),
 ('muldiv', lambda p: 'u_md' in p[4] or 'u_md' in p[5]),
 ('ALU / forwarding into the operand registers', lambda p: thr(p, 'u_alu') or re.search(r'op_[xyscab]\b|op_[xysc]\[', p[5]) is not None),
 ('special registers / commit (m.* into SPRs, CR, MSR)', lambda p: re.search(r'u_core\|m\.', p[4]) is not None or re.search(r'(_q\[|_q$)', p[5]) is not None),
 ('other', lambda p: True)]
agg = collections.OrderedDict((c[0], [0, 0.0, 0.0, 0, 0.0, 0.0]) for c in C)
ex = collections.defaultdict(list)
for p in P:
    for name, fn in C:
        if fn(p):
            a = agg[name]; a[0] += 1; a[1] += p[0]; a[2] = min(a[2], p[0]); a[3] += p[1]; a[4] += p[2]; a[5] += p[3]
            if len(ex[name]) < 3: ex[name].append('%s -> %s' % (p[4].split('|')[-1], p[5].split('|')[-1]))
            break
print('%-72s %6s %6s %7s %6s %5s %5s %5s' % ('mechanism (first match)', 'ends', '%ends', 'TNS', '%TNS', 'worst', 'lvls', 'IC ns'))
for k, a in agg.items():
    if a[0]: print('%-72s %6d %5.1f%% %7.0f %5.1f%% %6.2f %5.1f %5.2f   e.g. %s' % (k, a[0], 100.0 * a[0] / n, a[1], 100.0 * a[1] / tns, a[2], a[3] / a[0], a[4] / a[0], '; '.join(ex[k][:2])))
# any-match shares (a path can pass through several)
print('share of failing endpoints whose worst path passes through (any match):')
for name, fn in C[:3]:
    k = [p for p in P if fn(p)]; print('  %-70s %5d %5.1f%%  TNS %5.1f%%' % (name, len(k), 100.0 * len(k) / n, 100.0 * sum(p[0] for p in k) / tns))
lv = collections.Counter(p[1] for p in P)
print('levels:', sorted(lv.items()))
print('mean IC %.2f cell %.2f; IC per level %.2f' % (sum(p[2] for p in P) / n, sum(p[3] for p in P) / n, sum(p[2] for p in P) / sum(p[1] + 1 for p in P)))
