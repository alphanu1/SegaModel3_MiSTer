# locsum.py loc.txt ...: where the prototype's registers sit, by group (median X, Y, the 5-95 % span, count)
import sys,re,collections
G=[('front F0-F3 pc/f1/f2/f3/d.',r'^(pc_|f1_|f2_|f3_|d\.|fr_|ft_|nf_|iq_|ipw|bt|im|i_|it|il|fl_|vic)'),('queue/head h. hr_ fs_',r'^(h\.|hr_|ht_|hs|fs_|fsg|qn|hp|wp|s_|hz|pd_|en_)'),('operand regs op_',r'^op_'),('EX ex. ex_',r'^(ex\.|ex_|lr_q|ctr_q|ca_q|cr_q|crl|redir|sx_q|sy_q)'),('M1 m1. m1_ lk_',r'^(m1\.|m1_|lk_|du_)'),('M2 m2. m2_',r'^(m2\.|m2_)'),('WB wb. wb_ c_',r'^(wb\.|wb_|c_|sl_|pw_)'),('hold run_ st/sh',r'^(run_|st_q|sh_q|rn_)'),('MMU/SPR bats srr msr',r'^(ib|db|sr|msr|sprg|dmiss|dcmp|imiss|icmp|rpa|sdr1|dsisr|dar|dec|t_|x_|exc|xer|sg_|bw_)'),('D fill/cast-out dfl cb rpl',r'^(dfl|dfw|cb|co_|ck_|vt_|rpl|rp_|ev|wcnt|rl_|dvic|dty|fm_|fb_|dbm|bm)')]
for f in sys.argv[1:]:
    P=[]
    for l in open(f):
        m=re.match(r'.*u_ip\|(\S+) \S*_X(\d+)_Y(\d+)_',l)
        if m: P.append((m.group(1),int(m.group(2)),int(m.group(3))))
    def st(v):
        xs=sorted(p[1] for p in v); ys=sorted(p[2] for p in v); n=len(v); q=lambda a,t: a[min(n-1,int(t*n))]
        return 'n %5d  X med %2d (%2d-%2d)  Y med %2d (%2d-%2d)'%(n,q(xs,.5),q(xs,.05),q(xs,.95),q(ys,.5),q(ys,.05),q(ys,.95))
    print('==',f.split('/')[-2]); print('  %-30s %s'%('all',st(P)))
    used=set()
    for nm,rx in G:
        v=[p for p in P if re.match(rx,p[0]) and '|' not in p[0]]
        for p in v: used.add(p)
        if v: print('  %-30s %s'%(nm,st(v)))
    v=[p for p in P if p not in used]; print('  %-30s %s'%('other (incl. inside RAMs)',st(v)))
