#!/usr/bin/env python3
# rank.py SET FIT...: the failing paths of gate fits ranked by family and by block. Slow 100 from probe_worst.txt (one path an
# endpoint: slack, levels, routing, cell), slow -40 from fail_sys_sn40.txt. A family is (source register, sink register) with
# bit indices and duplicates folded; a block is the part of the design the family's sink (else source) belongs to.
import re, sys, collections
def nm(x):
    x = re.sub(r'.*u_ip\|', '', x); x = re.sub(r'~DUPLICATE', '', x); x = re.sub(r'\[[^\]]*\]', '', x)
    if 'cf_regfile' in x: return 'regfile'
    if 'altsyncram' in x or 'altdpram' in x or 'ram_block' in x or 'lutrama' in x: return 'ram:' + re.sub(r'[|:].*', '', x.split('altsyncram:')[-1].split('altdpram:')[-1])
    return x
def fpstage(t):
    t = t.split('|')[-1]
    m = re.match(r'r(\d)_q', t)
    if m: return 'S%d' % int(m.group(1))
    if t.startswith('o_') or t in ('fp_o',): return 'S7/out'
    if t.startswith('k3_'): return 'S3'
    return 'S?' if not t.startswith('g_m') else 'S2/DSP'
OPS = re.compile(r'^op_(x|y|s)(b|a|m|c)?$')
import os
MERGE = os.environ.get('MERGE') == '1'
def block(f, t):
    if MERGE and ('u_fs|' in f or 'u_fs|' in t): return 'FP single unit (all stages)'
    if 'u_fs|' in f or 'u_fs|' in t: return 'FP single unit ' + fpstage(t)
    if 'u_fd|' in f or 'u_fd|' in t: return 'FP double unit'
    F, T = f.split('|')[-1] if 'u_f' in f else f, t
    if 'ipdiv' in f or 'ipdiv' in t or T.startswith('m1_p') or (OPS.match(F) and F.endswith('m')): return 'multiply / divide'
    if OPS.match(T): return 'operand registers (into)'
    if T in ('crl_q', 'crl2_q', 'cr_q', 'exq_b', 'ex_crf_q', 'm2_crv', 'c_cr', 'ca_q'): return 'CR / XER bits (record forms, compare, carry)'
    if T.startswith('lk_'): return 'D-side lookup (micro-TLB from EX)'
    if T.startswith('run_') or T in ('h_v', 'undo_q', 'hz_q', 'h_pq', 'hp', 'ex_v') or T.startswith('h.') or T.startswith('hr_') or T.startswith('ht_'): return 'hold / head / issue'
    if T in ('flq', 'flq_d', 'redir_q', 'exc_q', 'fa_q') or T.startswith('rp_') or T == 'rpl_ea_q': return 'flush / replay / miss state'
    if T in ('imu_q',) : return 'fetch: MRU early read'
    if T in ('srr1_q', 'dlru', 'ilru', 'sprg_q', 'exc_tgt_q', 'so_q', 'pf_pg', 'pf_pa', 'pf_at', 'pf_pr', 'ft_q') or T.startswith('ib_') or T.startswith('db_') or T.startswith('du_') or T.startswith('c_'): return 'exception entry / commit (WB -> SPRs, TLB LRU)'
    if T.startswith('ram:g_iw') or T.startswith('ram:btb') or T in ('tw_d', 'tw_set', 'ilru', 'ic_blk', 'ic2_q', 'fs_y') or T.startswith('ram:itm') or T.startswith('ram:imru'): return 'fetch (other)'
    if T.startswith('ram:') or T in ('dtw_d', 'ddw_way') or 'dty' in T: return 'D-cache arrays and their writes'
    if T.startswith('d.') or T.startswith('f2_k') or T.startswith('d2'): return 'predecode'
    if T in ('pc_q', 'fl_v', 'il_pg', 'tw_set', 'f_sp', 'bw_d', 'redir_tgt_q') or T.startswith('fr_') or T.startswith('f1_') or T.startswith('f2_') or T.startswith('f3_') or 'ram:btb' in T or 'ram:idm' in T or 'ram:itm' in T: return 'fetch (other)'
    if T == 'fb_sel' or T == 'wb_raw': return 'store log merge (H3 / FM1)'
    if T.startswith('wb') or T.startswith('m2') or T.startswith('m1') or T in ('undo_q', 'qm_ne', 's_l3', 'ev_k.01') or T.startswith('st_') or T.startswith('sh_'): return 'M1 / M2 / WB data and control'
    return 'other (' + T + ')'
fam = collections.defaultdict(lambda: dict(worst=0.0, n=0, fits=set(), tns=0.0, lv=[], ic=[], cell=[], wfits=0, w40=0.0))
blk = collections.defaultdict(lambda: dict(worst=0.0, n=0, fits=set(), tns=0.0, wfits=0, ep=0))
fits = sys.argv[2:]
for d in fits:
    paths = []
    for l in open('fits/%s/probe_worst.txt' % d):
        p = l.split()
        s = float(p[0])
        if s >= 0: continue
        f, t = nm(p[4]), nm(p[5])
        if 'fz_l' in f or 'fp_o' in t or 'fpx_q' in t: continue
        paths.append((s, int(p[1]), float(p[2]), float(p[3]), f, t))
    for c in ('fail_sys_sn40.txt',):
        for l in open('fits/%s/%s' % (d, c)).read().split('\n'):
            if l.startswith('; -'):
                q = l.split(';'); f, t = nm(q[2].strip()), nm(q[3].strip())
                if 'fz_l' in f or 'fp_o' in t: continue
                k = (f, t)
                fam[k]['w40'] = min(fam[k]['w40'], float(q[1]))
    if not paths: continue
    wk = None; wb = None
    for s, lv, ic, ce, f, t in sorted(paths):
        k = (f if 'u_f' in f else f, t); b = block(f, t)
        F = fam[k]; F['worst'] = min(F['worst'], s); F['n'] += 1; F['fits'].add(d); F['tns'] += s; F['lv'].append(lv); F['ic'].append(ic); F['cell'].append(ce); F['blk'] = b
        B = blk[b]; B['worst'] = min(B['worst'], s); B['ep'] += 1; B['fits'].add(d); B['tns'] += s
        if wk is None: wk, wb = k, b
    fam[wk]['wfits'] += 1; blk[wb]['wfits'] += 1
print('== %s: %d fits; by block (slow 100, endpoints with negative slack)' % (sys.argv[1], len(fits)))
print('%-46s %5s %5s %8s %7s %8s' % ('block', 'worst', 'fails', 'TNS ns', 'endpts', 'worst ns'))
for b, B in sorted(blk.items(), key=lambda kv: kv[1]['tns']):
    print('%-46s %5d %5d %8.2f %7d %8.3f' % (b[:46], B['wfits'], len(B['fits']), B['tns'], B['ep'], B['worst']))
print('== %s: the 25 families by total negative slack' % sys.argv[1])
print('%-58s %-34s %5s %5s %7s %8s %8s %6s %10s' % ('family (from -> to)', 'block', 'worst', 'fails', 'TNS', 'worst100', 'worst-40', 'levels', 'ic / cell'))
for k, F in sorted(fam.items(), key=lambda kv: kv[1]['tns'])[:25]:
    if not F['fits']: continue
    n = len(F['lv']); src = k[0].split('|')[-1]; snk = k[1].split('|')[-1]
    print('%-58s %-34s %5d %5d %7.2f %8.3f %8.3f %6s %10s' % ((src + ' -> ' + snk)[:58], F['blk'][:34], F['wfits'], len(F['fits']), F['tns'], F['worst'], F['w40'],
          '%d-%d' % (min(F['lv']), max(F['lv'])), '%.1f / %.1f' % (sum(F['ic']) / n, sum(F['cell']) / n)))
