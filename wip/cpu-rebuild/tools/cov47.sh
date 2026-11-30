#!/bin/bash
# cov47.sh TAG: totals (and runs with a non-zero count) of the v47 counters in logs/cov_TAG.txt: the model's COV4 and the RTL's COV47
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; F=$A/logs/cov_$1.txt
python3 - "$F" <<'PY'
import sys, re
M = ['sraw', 'srawi', 'by 32+', 'CA set', 'cntlzw', 'rlwnm', 'late rec', 'ext', 'carry rdr behind sraw', 'CR0 rdr behind late rec', 'mfcr behind late rec']
R = ['late CR0 != M1 reg', 'CR0 rdr issued behind late rec, changed', 'mfcr behind late rec, not EQ', 'carry rdr behind sraw, changed', 'sraw sets CA',
     'sraw >= 32 negative', 'ext from EX, sign changes it', 'cntlzw taken by the uop behind', 'rlwnm amount in flight', 'late rec in M1', 'srawi amount via head term', 'CR0 rdr held behind late rec']
sm = [0] * 11; nm = [0] * 11; sr = [0] * 12; nr = [0] * 12; runs = 0
for l in open(sys.argv[1]):
    if l.startswith('COV4 '):
        v = [int(x) for x in re.findall(r'\d+', l.split(':', 1)[1].replace('by 32 or more', 'by').replace('CR0', 'CRz'))]
        for k in range(11): sm[k] += v[k]; nm[k] += v[k] > 0
        runs += 1
    if l.startswith('COV47 '):
        v = [int(x) for x in l.split()[1:]]
        for k in range(12): sr[k] += v[k]; nr[k] += v[k] > 0
print('runs', runs)
for k in range(11): print('  model %-26s %9d  (%d runs)' % (M[k], sm[k], nm[k]))
for k in range(12): print('  RTL   %-40s %9d  (%d runs)' % (R[k], sr[k], nr[k]))
PY
