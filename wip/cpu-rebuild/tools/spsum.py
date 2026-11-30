#!/usr/bin/env python3
# spsum.py DIR: a spike fit's summary: setup / hold / recovery / removal (worst, TNS) at every corner from the flow's
# STA report, ALMs / registers / M10K / DSP, the entity table (ALMs needed) for the CPU's blocks, and the failing
# endpoints at slow 100 C grouped by from-block -> to-block with each group's worst.
import sys, re, os, collections
d = sys.argv[1]
rpt = open(os.path.join(d, 'output_files/sub_spike.sta.rpt'), errors='replace').read().split('\n')
def table(title):
    out = []
    for i, l in enumerate(rpt):
        if l.startswith('; ' + title + ' '): break
    else: return out
    for l in rpt[i+3:]:
        if l.startswith('+'):
            if out: break
            continue
        f = [x.strip() for x in l.strip(';').split(';')]
        if len(f) >= 3 and f[0] != 'Clock': out.append(f)
    return out
corners = [('Slow 1100mV 100C', 's100'), ('Slow 1100mV -40C', 's-40'), ('Fast 1100mV 100C', 'f100'), ('Fast 1100mV -40C', 'f-40')]
print('fit', os.path.basename(d.rstrip('/')))
for kind in ('Setup', 'Hold', 'Recovery', 'Removal'):
    row = []
    for c, t in corners:
        tb = table(c + ' Model ' + kind + ' Summary')
        row.append('%s %s' % (t, ' '.join('%s (TNS %s)' % (f[1], f[2]) for f in tb) if tb else 'none'))
    print('%-8s ' % kind + ' | '.join(row))
fm = table('Slow 1100mV 100C Model Fmax Summary'); fm2 = table('Slow 1100mV -40C Model Fmax Summary')
print('Fmax s100 %s  s-40 %s' % (fm[0][0] if fm else '?', fm2[0][0] if fm2 else '?'))
fr = open(os.path.join(d, 'output_files/sub_spike.fit.rpt'), errors='replace').read()
for p in (r'; ALMs needed \[=A-B\+C\] +; ([\d,]+)', r'; Total LABs:  partially or completely used\s*;\s*([\d,]+ / [\d,]+)',
          r'; Dedicated logic registers +; ([\d,]+)', r'; M10K blocks +; ([\d,]+)', r'; Total DSP Blocks +; ([\d,]+)',
          r'\[d\] ALMs used for memory[^;]*; +([\d.,]+)'):
    m = re.search(p, fr); print('  %s: %s' % (p.split(';')[1].strip()[:30], m.group(1) if m else '?'))
rows = fr.split('\n')
try:
    i = next(k for k, l in enumerate(rows) if l.startswith('; Fitter Resource Utilization by Entity'))
    for l in rows[i + 4:]:
        if l.startswith('+') and 'ppc' in ''.join(rows[i+4:i+8]): pass
        f = l.split(';')
        if len(f) < 16: 
            if l.startswith('+-') and 'done' in locals(): break
            continue
        nm = f[15].strip(); done = 1
        leaf = nm.split('|')[-1]
        if nm.count('|') <= 4 and ('ppc' in leaf or leaf.startswith('sub_spike')):
            print('  %-60s ALM %8s  reg %6s  M10K %3s  DSP %s' % (nm.split('|')[-1][:60], f[2].strip(), f[8].strip(), f[11].strip(), f[13].strip() if len(f) > 13 else ''))
except StopIteration: pass
import collections
def mod(n):
    parts = n.split('|')
    ents = [p.split(':')[0] for p in parts[:-1] if ':' in p]
    ents = [e for e in ents if e not in ('ppc_cpu',)]
    m = ents[0] if ents else 'top'
    if m == 'ppc_core' and len(ents) > 1 and ents[1].startswith(('ppc_fpu','ppc_fetchq','ppc_btb','ppc_muldiv','ppc_regfile','ppc_fpregfile')): m = ents[1]
    if m.startswith('ppc_fpu') and len(ents) > 2: m = ents[2] if ents[1]=='ppc_fpu_fast' else ents[1]
    reg = re.sub(r'\[.*$|~.*$', '', parts[-1])
    return m.replace('ppc_',''), reg
for t in ('slow100', 'slow-40'):
    p = os.path.join(d, 'worst_%s.txt' % t)
    if not os.path.exists(p): continue
    fl = [l for l in open(p) if re.match(r'^; -', l)]
    print('failing endpoints listed at %s: %d (cap 20000)' % (t, len(fl)))
    hist = collections.Counter(int(-float(l.split(';')[1])/0.5) for l in fl)
    print('   slack histogram (0.5 ns bins from 0): ' + ' '.join('%d' % hist[k] for k in range(max(hist)+1)))
    if t != 'slow100': continue
    h = collections.Counter(); w = {}; hm = collections.Counter(); wm = {}
    for l in fl:
        f = l.split(';'); s = float(f[1]); a = mod(f[2].strip()); b = mod(f[3].strip())
        k = '%s.%s -> %s.%s' % (a[0], a[1], b[0], b[1]); h[k] += 1; w[k] = min(w.get(k, 0), s)
        km = '%s -> %s' % (a[0], b[0]); hm[km] += 1; wm[km] = min(wm.get(km, 0), s)
    print('  by block:')
    for k, n in hm.most_common(20): print('   %5d  worst %7.3f  %s' % (n, wm[k], k))
    print('  by register family (worst 40):')
    for k in sorted(w, key=lambda k: w[k])[:40]: print('   %5d  worst %7.3f  %s' % (h[k], w[k], k))
