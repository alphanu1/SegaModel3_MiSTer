#!/usr/bin/env python3
# fam2.py LIMIT file ...: the prototype's families (source -> destination, indices stripped) under LIMIT ns in probe2.tcl's
# path lists (both slow corners may be given: a family's worst over the files)
import sys,re,collections
L=float(sys.argv[1]); F={}
def nm(x):
    x=x.split('u_ip|')[-1]; ram='ram_block' in x or 'altsyncram' in x
    x=re.sub(r'\[\d+\]|~.*|__\d+|_OTERM\d+|_NEW\w*','',x).split('|')[0]
    return ('RAM:'+re.sub(r'altsyncram:','',x)) if ram else x
for f in sys.argv[2:]:
    for l in open(f):
        p=l.split()
        if len(p)<6: continue
        s=float(p[0])
        if s>=L: continue
        k=nm(p[4])+' -> '+nm(p[5]); e=F.setdefault(k,[9,0,0,0,0])
        e[4]+=1
        if s<e[0]: e[:4]=[s,int(p[1]),float(p[2]),float(p[3])]
for k,e in sorted(F.items(),key=lambda kv:kv[1][0]): print('%-44s %6.3f lv %d ic %.2f cell %.2f n %d'%(k,*e))
print(len(F),'families under',L)
