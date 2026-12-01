#!/usr/bin/env python3
# fpchip.py FIT ...: a chip fit with the FP islands: from probe_worst.txt (slow 100) the islands' own worst path, the
# integer pipeline's own worst, and the pipeline's paths under 0 / under +0.5
import sys,re
for f in sys.argv[1:]:
    isl=[];pipe=[]
    for l in open('fits/%s/probe_worst.txt'%f):
        p=l.split(); (isl if re.search(r'u_fd|u_fs|fz_l|fp_o',p[4]+p[5]) else pipe).append((float(p[0]),int(p[1]),p[4].split('|')[-1][:22],p[5].split('|')[-1][:22]))
    isl.sort(); pipe.sort()
    print('%-18s islands worst %s; pipeline worst %s; pipeline paths <0: %d, <+0.5: %d'%(f,('%+.3f lv %d (%s -> %s)'%isl[0]) if isl else 'none',('%+.3f lv %d (%s -> %s)'%pipe[0]) if pipe else 'none',sum(x[0]<0 for x in pipe),sum(x[0]<0.5 for x in pipe)))
