#!/usr/bin/env python3
# cov50.py logs/cov_TAG.txt: group C's coverage over a round's runs: the model's COV6 counts and the RTL's COV50 cases
# (sums, and the runs where each is not zero)
import sys, re
L = open(sys.argv[1]).read().split('\n')
names50 = ['byte load byte 1 not zero in M1', 'brev load value from M2', 'brev load through WB paths', 'brev store data late',
           'stwcx. right behind lwarx', 'stwcx. with an lwarx in flight', 'stwcx. without reservation', 'CR0 reader right behind stwcx.',
           'alignment lwarx/stwcx.', 'alignment lmw/stmw', 'alignment dcbz W/I', 'dcbz resident line', 'dcbz allocating',
           'dcbz modified victim cast out', 'dcbf of a modified line', 'dcbst of a modified line', 'dcbi of a modified line',
           'touch fill', 'touch of W/I/G: nothing', 'touch fault: nothing', 'icbi write', 'icbi waiting for a fill', 'reservation restored by a flush, changed', 'user-mode dcbi']
s = [0] * 24; nz = [0] * 24; runs = 0
for l in L:
    if l.startswith('COV50'):
        v = list(map(int, l.split()[1:])); runs += 1
        for k in range(24): s[k] += v[k]; nz[k] += v[k] > 0
print('RTL (COV50) over %d runs:' % runs)
for k in range(24): print('  %2d %-42s %9d  (%d runs)' % (k, names50[k], s[k], nz[k]))
s6 = {}; r6 = {}
for l in L:
    if l.startswith('COV6'):
        for m in re.finditer(r'([a-zA-Z/.\- ]+?) (\d+)', l.split(':', 1)[1]):
            k = m.group(1).strip(' ,(;'); s6[k] = s6.get(k, 0) + int(m.group(2)); r6[k] = r6.get(k, 0) + (int(m.group(2)) > 0)
print('model (COV6):', ', '.join('%s %d (%d runs)' % (k, s6[k], r6[k]) for k in s6))
