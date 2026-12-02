#!/usr/bin/env python3
# sinkfits.py FIT...: failing endpoints grouped by sink register (bits and duplicates folded), at either slow corner: in how
# many fits each sink fails, its worst at slow 100 / -40, and the sources seen (NOTES 203)
import re, sys, collections
def nm(x):
    x = re.sub(r'.*u_ip\|', '', x); x = re.sub(r'~DUPLICATE', '', x); x = re.sub(r'\[[^\]]*\]', '', x)
    x = re.sub(r'\|altsyncram_\w+:auto_generated\|ram_block\w+~\S*', '', x)
    return x
S = collections.defaultdict(lambda: dict(f=set(), w100=0.0, w40=0.0, src=collections.Counter()))
for d in sys.argv[1:]:
    for l in open('fits/%s/probe_worst.txt' % d):
        p = l.split(); s = float(p[0])
        if s >= 0: continue
        f, t = nm(p[4]), nm(p[5])
        if 'fz_l' in f or 'fp_o' in t: continue
        S[t]['f'].add(d); S[t]['w100'] = min(S[t]['w100'], s); S[t]['src'][f.split('|')[-1]] += 1
    for l in open('fits/%s/fail_sys_sn40.txt' % d).read().split('\n'):
        if not l.startswith('; -'): continue
        q = l.split(';'); f, t = nm(q[2].strip()), nm(q[3].strip())
        if 'fz_l' in f or 'fp_o' in t: continue
        S[t]['f'].add(d); S[t]['w40'] = min(S[t]['w40'], float(q[1])); S[t]['src'][f.split('|')[-1]] += 1
for t, v in sorted(S.items(), key=lambda kv: (-len(kv[1]['f']), min(kv[1]['w100'], kv[1]['w40']))):
    if len(v['f']) < 2: continue
    print('%-44s fits %d  worst %6.3f / %6.3f  seeds %s  from %s' % (t[-44:], len(v['f']), v['w100'], v['w40'],
          ','.join(sorted(x.split('_s')[-1] for x in v['f'])), ', '.join('%s %d' % kv for kv in v['src'].most_common(4))))
