# dist.py FITDIR [N]: for the N worst paths of probe_worst.txt, the Manhattan distance between the source and
# destination registers' sites (loc.txt) against the path's routing delay: is the routing distance, or something else?
import sys,re
d=sys.argv[1]; N=int(sys.argv[2]) if len(sys.argv)>2 else 1500
loc={}
for l in open(d+'/loc.txt'):
    m=re.match(r'(\S+) \S*_X(\d+)_Y(\d+)_',l)
    if m: loc[m.group(1)]=(int(m.group(2)),int(m.group(3)))
R=[]
for l in open(d+'/probe_worst.txt'):
    p=l.split()
    if len(p)<6: continue
    a,b=p[4],re.sub(r'~.*','',p[5])
    if a in loc and b in loc:
        (x1,y1),(x2,y2)=loc[a],loc[b]; R.append((float(p[0]),int(p[1]),float(p[2]),abs(x1-x2)+abs(y1-y2),abs(x1-x2)))
R.sort(); R=R[:N]; n=len(R)
print(d.split('/')[-1],'paths with both ends placed:',n)
print('  mean slack %.2f  levels %.2f  routing %.2f ns  end-to-end distance %.1f LABs (X part %.1f)  ns per LAB of distance %.3f'%(sum(r[0] for r in R)/n,sum(r[1] for r in R)/n,sum(r[2] for r in R)/n,sum(r[3] for r in R)/n,sum(r[4] for r in R)/n,sum(r[2] for r in R)/max(1,sum(r[3] for r in R))))
for lo,hi in ((0,6),(6,12),(12,20),(20,30),(30,99)):
    v=[r for r in R if lo<=r[3]<hi]
    if v: print('  distance %2d-%2d LABs: %4d paths, routing %.2f ns, levels %.2f'%(lo,hi,len(v),sum(r[2] for r in v)/len(v),sum(r[1] for r in v)/len(v)))
