#!/usr/bin/env python3
# anc.py FIT KIND... : location anchors (qsf lines) for the CPU's cells of a kept fit, taken from its allcells.txt
# (every cell's site) and its fit report (the full hierarchy names: entity:instance at every level).
#   dsp    every CPU DSP at its site
#   m10k   every CPU M10K at its site
#   mlab   every CPU memory cell in an MLAB (lutram atoms) at its site
#   re:PAT every CPU cell whose short name matches the regular expression PAT, at its site (registers, LUTs)
# Names in allcells.txt are instance-only (emu|sys3|...); a qsf needs emu:emu|m3_system:sys3|..., so each name is
# rewritten by its longest instance prefix found in the report's "Full Hierarchy Name" column.
import sys, re, os
fit = sys.argv[1]; kinds = sys.argv[2:]
rpt = os.path.join(fit, 'output_files/Model3.fit.rpt')
full = {}
for l in open(rpt, errors='replace'):
    if l.count(';') < 17: continue
    for c in l.split(';'):
        c = c.strip()
        if c.startswith('|sys_top|') and ':' in c:
            f = c[len('|sys_top|'):]
            s = '|'.join(p.split(':', 1)[-1] for p in f.split('|'))
            full[s] = f
def fullname(n):
    p = n.split('|')
    for k in range(len(p) - 1, 0, -1):
        s = '|'.join(p[:k])
        if s in full: return full[s] + '|' + '|'.join(p[k:])
    return None
out = []; miss = 0
for l in open(os.path.join(fit, 'allcells.txt')):
    site, n = l.split(None, 1); n = n.strip()
    if 'g_cpun.u_cpu' not in n: continue
    k = site.split('_X')[0]
    take = False
    for kd in kinds:
        if kd == 'dsp' and k == 'DSP': take = True
        if kd == 'm10k' and k == 'M10K': take = True
        if kd == 'mlab' and k == 'MLABCELL' and '|lutram' in n: take = True
        if kd.startswith('re:') and k in ('FF', 'LABCELL', 'MLABCELL') and re.search(kd[3:], n): take = True
    if not take: continue
    f = fullname(n)
    if f is None: miss += 1; sys.stderr.write('no full name: %s\n' % n); continue
    out.append('set_location_assignment %s -to "%s"' % (site, f))
print('\n'.join(out))
sys.stderr.write('%d anchors, %d without a full name\n' % (len(out), miss))
