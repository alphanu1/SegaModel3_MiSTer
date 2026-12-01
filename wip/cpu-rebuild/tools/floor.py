#!/usr/bin/env python3
# floor.py: the prototype's worst paths in the chip for v48, v64 without its multiply and divider, and v65 (three seeds
# each; probe_worst.txt: slow 100 C, every path under +1.5 ns): the 20 worst a seed (slack, levels, routing / cells,
# family), then by family the worst slack in each fit and the number of the nine fits it is under +0.5 in.
import re,collections
V=[('v48','probeZ48o'),('64nd','probeZ64nd'),('v65','probeZ65')]
def nm(x):
    x=x.split('u_ip|')[-1]; ram='ram_block' in x or 'altsyncram' in x
    x=re.sub(r'\[\d+\]|~.*|__\d+|_OTERM\d+|_NEW\w*','',x)
    x='u_dv' if x.startswith('ipdiv') else 'u_rf' if x.startswith('cf_regfile') or x.startswith('ppc_regfile') else x.split('|')[0]
    return ('RAM:'+re.sub(r'altsyncram:|altdpram:','',x)) if ram else x
F=collections.defaultdict(dict); L=collections.defaultdict(dict); top={}
for v,p in V:
    for s in (1,2,3):
        P=sorted(((float(a[0]),int(a[1]),float(a[2]),float(a[3]),nm(a[4])+' -> '+nm(a[5])) for a in (l.split() for l in open('fits/%s_s%d/probe_worst.txt'%(p,s)))),key=lambda t:t[0])
        top[(v,s)]=P[:20]
        for t in P:
            k=t[4]
            if t[0]<F[k].get((v,s),9): F[k][(v,s)]=t[0]; L[k][(v,s)]=(t[1],t[2],t[3])
for v,_ in V:
    for s in (1,2,3):
        print('== %s seed %d: the 20 worst (slack, levels, routing, cells, family)'%(v,s))
        for t in top[(v,s)]: print('  %+.3f  %d  %.2f / %.2f  %s'%t)
K=[(v,s) for v,_ in V for s in (1,2,3)]
def w(k,v): return min([F[k].get((v,s),1.5) for s in (1,2,3)])
def n05(k,v): return sum(1 for s in (1,2,3) if F[k].get((v,s),1.5)<0.5)
rows=[]
for k in F:
    a,b,c=w(k,'v48'),w(k,'64nd'),w(k,'v65')
    if min(a,b,c)<0.5: rows.append((k,a,b,c,n05(k,'v48'),n05(k,'64nd'),n05(k,'v65')))
def lv(k):
    x=[L[k][q] for q in L[k]]; return '%d-%d'%(min(t[0] for t in x),max(t[0] for t in x))
print('\n== families under +0.5 in some fit: worst slack v48 / 64nd / v65 (seeds under +0.5: v48 64nd v65) levels')
for tag,sel in (("the floor since v48: under +0.5 in v48 and in 64nd or v65",lambda r:r[1]<0.5 and min(r[2],r[3])<0.5),
                ("v48's own, gone since: under +0.5 in v48 only",lambda r:r[1]<0.5 and min(r[2],r[3])>=0.5),
                ("new since v48 without the units: under +0.5 in 64nd, not in v48",lambda r:r[1]>=0.5 and r[2]<0.5),
                ("with the units only: under +0.5 in v65 alone",lambda r:r[1]>=0.5 and r[2]>=0.5 and r[3]<0.5)):
    R=sorted([r for r in rows if sel(r)],key=lambda r:min(r[1],r[2],r[3]))
    print('-- %s: %d families'%(tag,len(R)))
    for r in R[:40]: print('  %-34s %+.2f / %+.2f / %+.2f  (%d %d %d)  lv %s'%(r[0][:34],r[1],r[2],r[3],r[4],r[5],r[6],lv(r[0])))
