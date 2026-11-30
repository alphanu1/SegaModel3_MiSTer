#!/usr/bin/env python3
# net122.py FIT...: each fit's failing slack (slow 100 C, probe_worst.txt; slow -40 C, probe_worst40.txt where kept) split
# into the operand / forward network, the hold network and the rest (section 122's classes)
import re, collections, sys
F = '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/fits/'
def fam(x): return re.sub(r'(\[\d+\]|~\w+|_OTERM\d+|_NEW\w*)+', '', x.split('|')[-1])[:28]
OPS = {'op_x', 'op_y', 'op_s', 'op_xa', 'op_ya', 'op_xb', 'op_yb', 'rf_qa', 'rf_qb'}      # (v60) rf_qa / rf_qb: the file's word read a cycle early, an operand source
HEAD = {'h_v', 'qm_ne', 'h.dm', 'h.more', 's_l1', 's_l2', 's_l3', 'hr_s', 'hr_a', 'hr_b', 'fs_s', 'hz_q', 'sh', 'ht_s'}
def cls(f, t):
    if t in OPS or f in OPS: return 'fwd'
    if f.startswith('run_') or t.startswith('run_') or t in HEAD: return 'hold'
    return 'rest'
def one(fn):
    s = collections.Counter(); n = collections.Counter(); fams = collections.defaultdict(float)
    try:
        for l in open(fn):
            p = l.split(); v = float(p[0])
            if v < 0: f, t = fam(p[4]), fam(p[5]); c = cls(f, t); s[c] += v; n[c] += 1; fams[(c, f, t)] += v
    except FileNotFoundError: return None
    return s, n, fams
print('| fit | forward: slack (endpoints) | hold | rest | total | slow -40 C: forward / hold / rest |')
print('|---|---|---|---|---|---|')
T = collections.Counter(); TN = collections.Counter(); T40 = collections.Counter(); ALL = collections.defaultdict(float)
for f in sys.argv[1:]:
    s, n, fams = one(F + f + '/probe_worst.txt'); r40 = one(F + f + '/probe_worst40.txt')
    for k in s: T[k] += s[k]; TN[k] += n[k]
    for k, v in fams.items(): ALL[k] += v
    tot = sum(s.values())
    c40 = '-'
    if r40: c40 = ' / '.join('%.2f' % r40[0][k] for k in ('fwd', 'hold', 'rest')); [T40.__setitem__(k, T40[k] + r40[0][k]) for k in r40[0]]
    print('| %s | %.2f (%d) | %.2f (%d) | %.2f (%d) | %.2f | %s |' % (f, s['fwd'], n['fwd'], s['hold'], n['hold'], s['rest'], n['rest'], tot, c40))
tot = sum(T.values())
print('| all | %.2f (%d, %.0f %%) | %.2f (%d, %.0f %%) | %.2f (%d, %.0f %%) | %.2f | %s |' % (T['fwd'], TN['fwd'], 100 * T['fwd'] / tot, T['hold'], TN['hold'], 100 * T['hold'] / tot,
      T['rest'], TN['rest'], 100 * T['rest'] / tot, tot, ' / '.join('%.2f' % T40[k] for k in ('fwd', 'hold', 'rest'))))
for c in ('fwd', 'hold', 'rest'):
    top = sorted([(v, k) for k, v in ALL.items() if k[0] == c])[:12]
    print('\n%s, largest families summed: ' % c + '; '.join('%s -> %s %.2f' % (k[1], k[2], v) for v, k in top))
