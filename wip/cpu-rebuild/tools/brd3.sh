#!/bin/bash
# brd3.sh TAG TREE HZ [verilator args]: the board-like bench of TREE on d2r_4302, d2h_7288 and sr2r_5620 (two sims at a time)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; T=$1; R=$2; H=$3; shift 3
EXTRA_SV=$R/rtl/mem/m3_sdr_opipe.sv tools/rbuild_brd.sh $T $R -GCLK_HZ=$H "$@" || exit 1
tools/run1.sh $T d2r_4302 5 $T & P1=$!; tools/run1.sh $T sr2r_5620 5 $T & P2=$!; wait $P1 $P2
tools/run1.sh $T d2h_7288 5 $T
python3 - $A/rep/runs/$T <<'EOP'
import sys,re,os
for s in ('d2r_4302','d2h_7288','sr2r_5620'):
    f=sys.argv[1]+'/'+s+'.txt'
    if not os.path.exists(f): continue
    t=open(f).read(); v=[float(m.group(2)) for m in re.finditer(r'^frame (\d) busy ([\d.]+)', t, re.M)]
    h=re.findall(r'r3dw \d+ ([0-9a-f]+)', t)
    print(os.path.basename(sys.argv[1]), s, 'mean 2-4 %.4f' % (sum(v[1:4])/3) if len(v)>=4 else v, 'frames', v[:5], 'r3d', h[1][:8] if len(h)>1 else '', 'fatal' if 'atal' in t else '')
EOP
rm -rf obj/rep_$T
