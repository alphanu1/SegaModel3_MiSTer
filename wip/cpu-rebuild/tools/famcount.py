# famcount.py OUT fit ...: every register-to-register family of the prototype in the fits' probe_worst.txt (slow 100 C,
# paths under +1.5 ns) that has four or more levels, or is under +0.75 ns, or ends in or starts at a block RAM with
# three or more levels. A family is source register -> destination register with indices stripped. Per family: fits
# it appears in, worst slack, levels (min-max), routing and cells of its worst path, endpoints.
import sys,re,collections
out=sys.argv[1]; F=collections.OrderedDict()
def nm(x):
    x=x.split('u_ip|')[-1]; ram='ram_block' in x or 'altsyncram' in x
    x=re.sub(r'\[\d+\]|~.*|__\d+','',x).split('|')[0]
    return ('RAM:'+re.sub(r'altsyncram:','',x)) if ram else x
for f in sys.argv[2:]:
    tag=f.split('/')[-2].replace('probe','')
    for l in open(f):
        p=l.split()
        if len(p)<6: continue
        try: s=float(p[0]); lv=int(p[1]); ic=float(p[2]); ce=float(p[3])
        except: continue
        a,b=nm(p[4]),nm(p[5]); k=a+' -> '+b; ram=a.startswith('RAM:') or b.startswith('RAM:')
        if not (lv>=4 or s<0.75 or (ram and lv>=3)): continue
        e=F.setdefault(k,{'fits':set(),'w':(9,0,0,0,''),'lv':[9,0],'n':0,'ram':ram})
        e['fits'].add(tag); e['n']+=1; e['lv']=[min(e['lv'][0],lv),max(e['lv'][1],lv)]
        if s<e['w'][0]: e['w']=(s,lv,ic,ce,tag)
R=sorted(F.items(),key=lambda kv: kv[1]['w'][0])
with open(out,'w') as o:
    o.write('family | worst slack (fit) | levels min-max | worst path: levels, routing, cells | fits seen in | endpoints | RAM\n')
    for k,e in R: o.write('%s | %.2f (%s) | %d-%d | %d, %.2f, %.2f | %d | %d | %s\n'%(k,e['w'][0],e['w'][4],e['lv'][0],e['lv'][1],e['w'][1],e['w'][2],e['w'][3],len(e['fits']),e['n'],'ram' if e['ram'] else ''))
n=len(R); print('families',n,'| negative somewhere',sum(1 for k,e in R if e['w'][0]<0),'| under +0.25',sum(1 for k,e in R if e['w'][0]<0.25),'| under +0.75',sum(1 for k,e in R if e['w'][0]<0.75),'| 4+ levels at worst',sum(1 for k,e in R if e['w'][1]>=4),'| max 4+ levels',sum(1 for k,e in R if e['lv'][1]>=4),'| RAM 3+ levels',sum(1 for k,e in R if e['ram'] and e['lv'][1]>=3),'| in 3+ fits and under +0.25',sum(1 for k,e in R if e['w'][0]<0.25 and len(e['fits'])>=3))
src=collections.Counter(); dst=collections.Counter()
for k,e in R:
    if e['w'][0]<0.25: a,b=k.split(' -> '); src[a]+=1; dst[b]+=1
print('under +0.25, by destination:',', '.join('%s %d'%kv for kv in dst.most_common(22)))
print('under +0.25, by source:',', '.join('%s %d'%kv for kv in src.most_common(18)))
