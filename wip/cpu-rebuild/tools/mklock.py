#!/usr/bin/env python3
# mklock.py FIT [ff|lab [N]]: a kept fit's placement of the prototype as location assignments (stdout, qsf lines):
# every flip-flop named in the RTL to its LAB (lab, the default) or its own site (ff) and every M10K to its site. Nodes the fitter made itself (duplicates, retimed registers) are left out: they have no name
# that lasts. Reads FIT/loc.txt and FIT/ramloc.txt (tools/loc.tcl, tools/ramloc.tcl).
import sys,re
fit=sys.argv[1]; mode=sys.argv[2] if len(sys.argv)>2 else 'lab'; N=int(sys.argv[3]) if len(sys.argv)>3 else 1      # N: every N-th flip-flop only
def esc(n): return n.replace('[','\\[').replace(']','\\]')
n={'ff':0,'mlab':0,'m10k':0,'skip':0}
for l in open(fit+'/loc.txt'):
    p=l.split()
    if len(p)!=2: continue
    name,loc=p
    if re.search(r'~|_OTERM|_NEW|DUPLICATE|_RTM|_RESYN',name): n['skip']+=1; continue
    m=re.match(r'(FF|MLABCELL)_X(\d+)_Y(\d+)_N(\d+)',loc)
    if not m: continue
    if m.group(1)=='FF':
        n['seen']=n.get('seen',0)+1
        if n['seen']%N: continue
        where=loc if mode=='ff' else 'LAB_X%s_Y%s'%(m.group(2),m.group(3)); n['ff']+=1
    else: n['mlab']+=1; continue      # a flip-flop in an MLAB's LAB: the site name is refused for a register, left free
    print('set_location_assignment %s -to "%s"'%(where,esc(name)))
for l in open(fit+'/ramloc.txt'):
    p=l.split()
    if len(p)==2: print('set_location_assignment %s -to "%s"'%(p[1],esc(p[0]))); n['m10k']+=1
sys.stderr.write(str(n)+'\n')
