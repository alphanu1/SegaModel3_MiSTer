#!/usr/bin/env python3
# asum.py VER ...: alone fits fits/aVER_s1..N: MHz by seed, mean, standard deviation; and from the path lists (aworst.txt), the
# families under +0.25 ns at 140 with the number of seeds each is under it in, split into the multiply's / divider's own
# (a name with u_dv, Mult, m1_p, dm_, dbg_, d_x, d_y, op_xm, op_ym) and the pipeline's
import sys,re,glob,collections,statistics as st
def nm(x):
    x=x.split('u_ip|')[-1]; ram='ram_block' in x or 'altsyncram' in x
    x=re.sub(r'\[\d+\]|~.*|__\d+|_OTERM\d+|_NEW\w*','',x)
    x=x.split('|')[0] if not x.startswith('ipdiv') else 'u_dv'
    return ('RAM:'+re.sub(r'altsyncram:','',x)) if ram else x
own=re.compile(r'u_dv|Mult|m1_p(ll|md|hh)|dm_|dbg_|op_xm|op_ym|sx_q|sy_q')
for v in sys.argv[1:]:
    mh=[]; F=collections.defaultdict(dict); w={}
    for d in sorted(glob.glob('fits/a%s_s[0-9]'%v)):
        sd=d[-1]; r=open(d+'/output_files/p.sta.rpt',errors='replace').read(); sl=[]
        for c in ('Slow 1100mV 100C','Slow 1100mV -40C'):
            m=re.search(r'; '+re.escape(c)+r' Model Setup Summary[^\n]*\n(?:[^\n]*\n){3}; clk\s*;\s*([-\d.]+)',r); sl.append(float(m.group(1)))
        mh.append(1000/(6.25-min(sl)))
        try:
            for l in open(d+'/aworst.txt'):
                p=l.split(); s=float(p[0]); k=nm(p[4])+' -> '+nm(p[5])
                if s<F[k].get(sd,9): F[k][sd]=s
        except FileNotFoundError: pass
    print('%-6s MHz %s  mean %.1f sd %.1f'%(v,' / '.join('%.1f'%x for x in mh),st.mean(mh),st.stdev(mh) if len(mh)>1 else 0))
    rows=[(sum(1 for x in d.values() if x<0.25),min(d.values()),k) for k,d in F.items() if min(d.values())<0.25]
    o=[r for r in rows if own.search(r[2])]; pl=[r for r in rows if not own.search(r[2])]
    print('   under +0.25 at 140: own-unit families %d (seed-hits %d), pipeline families %d (seed-hits %d)'%(len(o),sum(r[0] for r in o),len(pl),sum(r[0] for r in pl)))
    for tag,L in (('own',o),('pipeline',pl)):
        for r in sorted(L,key=lambda r:(-r[0],r[1]))[:12]: print('   %-8s %d seeds  worst %+.2f  %s'%(tag,r[0],r[1],r[2]))
