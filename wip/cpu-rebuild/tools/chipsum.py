#!/usr/bin/env python3
# chipsum.py FIT ...: a full-chip fit's reading: the prototype's worst setup and hold at every corner (probe.txt), the
# chip's worst setup and hold a clock a corner (the flow's Model3.sta.rpt), and the failing endpoints by block
# (chipfail.txt, tools/chipfail.tcl): setup at the two slow corners, hold at all four
import sys,re,collections
def blk(n):
    m=re.search(r'm3_system:sys3\|([^|]+)',n)
    if m:
        b=m.group(1); b=re.sub(r'^[A-Za-z0-9_]+:','',b); b=re.sub(r'\[\d+\]|~.*','',b)
        return b if ('u_' in b or b.startswith('g_')) else 'sys3 (own)'
    if 'cf_probe:u_cfp' in n: return 'u_cfp'
    m=re.search(r'emu:emu\|([^|]+)',n)
    if m: return 'emu: '+re.sub(r'\[\d+\]|~.*','',re.sub(r'^[A-Za-z0-9_]+:','',m.group(1)))[:20]
    return 'framework: '+re.sub(r'\[\d+\]|~.*','',n.split('|')[0])[:24]
def ck(n):
    m=re.search(r'\[(\d)\]\.[^|]*\|divclk',n)
    if m and 'emu|pll|' in n: return {'0':'pll 20','1':'system','2':'SDRAM pin 1','3':'SDRAM pin 2','4':'capture 1','5':'capture 2','6':'clk_hps'}.get(m.group(1),n)
    return re.sub(r'.*\|','',n)[:28] if '|' in n else n[:28]
for f in sys.argv[1:]:
    d='fits/'+f; print('==',f)
    try: print(open(d+'/probe.txt').read().rstrip())
    except Exception as e: print('no probe.txt')
    r=open(d+'/output_files/Model3.sta.rpt',errors='replace').read()
    for c in ('Slow 1100mV 100C','Slow 1100mV -40C','Fast 1100mV 100C','Fast 1100mV -40C'):
        for k in ('Setup','Hold'):
            m=re.search(r'; '+re.escape(c)+r' Model '+k+r' Summary[^\n]*\n(.*?)\n\n',r,re.S)
            if not m: continue
            rows=[x.split(';') for x in m.group(1).split('\n') if x.startswith('; ') and not x.startswith('; Clock')]
            print('  %s %s: %s'%(c.replace(' 1100mV',''),k.lower(),'; '.join('%s %s (TNS %s)'%(ck(x[1].strip()),x[2].strip(),x[3].strip()) for x in rows[:9])))
    try: L=[l.split() for l in open(d+'/chipfail.txt')]
    except Exception: print('  no chipfail.txt'); continue
    for cor,kind in (('slow100','setup'),('slow-40','setup'),('slow100','hold'),('slow-40','hold'),('fast100','hold'),('fast-40','hold')):
        C=collections.Counter(); W={}
        for l in L:
            if l[0]==cor and l[1]==kind: b=blk(l[6]); C[b]+=1; W[b]=min(W.get(b,9),float(l[2]))
        print('  failing %s at %s: %d endpoints: %s'%(kind,cor,sum(C.values()),', '.join('%s %d (%.3f)'%(b,n,W[b]) for b,n in C.most_common(14))))
