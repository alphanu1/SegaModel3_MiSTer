#!/bin/bash
# brdh.sh TAG TREE HZ [verilator args]: the board-like bench of TREE on the heavy Daytona 2 snapshot d2h_7288 and on 4302 / SR2 5620
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; T=$1; R=$2; H=$3; shift 3
EXTRA_SV=$A/main/rtl/mem/m3_sdr_opipe.sv tools/rbuild_brd.sh $T $R -GCLK_HZ=$H "$@" || exit 1
tools/run1.sh $T d2h_7288 5 $T & P1=$!; wait $P1
for s in d2h_7288; do python3 - $A/rep/runs/$T/$s.txt <<'EOP'
import sys,re
v=[float(m.group(2)) for m in re.finditer(r'^frame (\d) busy ([\d.]+)', open(sys.argv[1]).read(), re.M)]
print(sys.argv[1].split('/')[-2], 'd2h_7288 frames', v, 'mean 2-4 %.4f' % (sum(v[1:4])/3) if len(v)>=4 else 'short')
EOP
done
rm -rf obj/rep_$T
