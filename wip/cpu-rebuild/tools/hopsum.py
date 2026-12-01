# hopsum.py FITDIR: hops.txt -> per hop: routing delay against the distance that hop travels; per path: travelled against end-to-end
import sys,re,collections
d=sys.argv[1]; P=[]; cur=None
for l in open(d+'/hops.txt'):
    p=l.split()
    if p[0]=='P': cur={'s':float(p[1]),'pts':[],'ft':(p[3],p[4])}; P.append(cur); continue
    m=re.search(r'_X(\d+)_Y(\d+)_',l)
    cur['pts'].append((p[0],float(p[1]),(int(m.group(1)),int(m.group(2))) if m else None, p[-1]))
H=[]; tr=[]; ee=[]
for c in P:
    last=None; t=0
    locs=[q[2] for q in c['pts'] if q[2]]
    for ty,inc,lc,nm in c['pts']:
        if ty=='ic' and lc and last: dd=abs(lc[0]-last[0])+abs(lc[1]-last[1]); H.append((dd,inc,nm)); t+=dd
        if lc: last=lc
    tr.append(t); ee.append(abs(locs[0][0]-locs[-1][0])+abs(locs[0][1]-locs[-1][1]))
n=len(P); print(d.split('/')[-1],'paths',n,'hops',len(H))
print('  per path: travelled %.1f LABs, end to end %.1f; routing %.2f ns'%(sum(tr)/n,sum(ee)/n,sum(h[1] for h in H)/n))
for lo,hi in ((0,2),(2,5),(5,10),(10,20),(20,35),(35,99)):
    v=[h for h in H if lo<=h[0]<hi]
    if v: print('  hop of %2d-%2d LABs: %4d hops (%4.1f %% of the routing delay), mean %.2f ns'%(lo,hi,len(v),100*sum(h[1] for h in v)/sum(h[1] for h in H),sum(h[1] for h in v)/len(v)))
# the long hops' sinks
c=collections.Counter()
for dd,inc,nm in H:
    if dd>=20: c[re.sub(r'\[\d+\]|~\d+|\|data[a-f]|\|port\w+|\|\w+$','',nm.split('u_ip|')[-1])[:40]]+=1
print('  sinks of hops of 20 LABs or more:',', '.join('%s %d'%kv for kv in c.most_common(12)))
