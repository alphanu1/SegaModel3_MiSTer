#!/usr/bin/env python3
# row.py FIT ...: one line a fit from its probe.txt, probe_worst.txt and fit report: worst setup slow 100 / -40 (failing),
# the 100th- and 300th-worst endpoint at slow 100, worst hold over the corners, the prototype's ALM, the fit's time
import sys,re,os
for f in sys.argv[1:]:
    d='fits/'+f
    try: P=open(d+'/probe.txt').read()
    except Exception: print('%-18s no probe.txt'%f); continue
    su=re.findall(r'(slow|fast) (-?\d+) setup worst (\S+) endpoints \d+ negative (\d+)',P); ho=[float(x) for x in re.findall(r'hold worst (\S+)',P)]
    s=sorted(float(l.split()[0]) for l in open(d+'/probe_worst.txt')); g=lambda k: s[k-1] if len(s)>=k else 9.0
    alm='?'
    for l in open(d+'/output_files/Model3.fit.rpt',errors='replace'):
        if 'ipipe:u_ip| ' in l or '|ipipe:u_ip ' in l: alm=l.split(';')[2].split('(')[0].strip(); break
    t=open('logs/%s.log'%f).read().split() if os.path.exists('logs/%s.log'%f) else []
    print('%-18s %6.3f (%s) / %6.3f (%s)  r100 %6.3f r300 %6.3f  hold %+.3f  ALM %s  %s-%s'%(f,float(su[0][2]),su[0][3],float(su[1][2]),su[1][3],g(100),g(300),min(ho),alm,t[0] if t else '',t[-2] if len(t)>4 else ''))
