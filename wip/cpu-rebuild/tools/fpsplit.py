#!/usr/bin/env python3
# fpsplit.py VER: alone fits of a variant with the FP islands: by seed the whole's MHz, the islands' own worst path at 140
# and the pipeline's own worst (aworst.txt: paths under +0.6 at 140), and the pipeline paths under +0.6
import sys,re,glob
v=sys.argv[1]
for d in sorted(glob.glob('fits/a%s_s[0-9]'%v)):
    r=open(d+'/output_files/p.sta.rpt',errors='replace').read(); sl=[]
    for c in ('Slow 1100mV 100C','Slow 1100mV -40C'):
        m=re.search(r'; '+re.escape(c)+r' Model Setup Summary[^\n]*\n(?:[^\n]*\n){3}; clk\s*;\s*([-\d.]+)',r); sl.append(float(m.group(1)))
    isl=[];pipe=[]
    for l in open(d+'/aworst.txt'):
        p=l.split(); (isl if re.search(r'u_fd|u_fs|fz_l|fp_o',p[4]+p[5]) else pipe).append((float(p[0]),p[4].split('|')[-1][:24],p[5].split('|')[-1][:24]))
    isl.sort(); pipe.sort()
    print('%s: whole %.1f MHz; islands worst %s; pipeline worst %s, %d paths under +0.6'%(d[-2:],1000/(6.25-min(sl)),('%+.3f (%s -> %s)'%isl[0]) if isl else 'none under +0.6',('%+.3f (%s -> %s)'%pipe[0]) if pipe else 'none under +0.6',len(pipe)))
