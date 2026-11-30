#!/bin/bash
# full59.sh VER: the whole bench in one queue (one sim at a time): tb59 52, tb59k (TBK_UK, TBK_ISI) 52, wrong BTB targets,
# real mode, D- and I-eviction stress, v59's planted faults (8 seeds each)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; V=${1:-59}; TB=proto/ipipe59/tb59.cpp
tools/sim59.sh $V v${V}_t59 26
tools/sim59k.sh $V v${V}_t59k 26 "-CFLAGS -DTBK_UK -CFLAGS -DTBK_ISI"
[ "$V" = 59 ] || exit 0
tools/sim59.sh $V v${V}bt 6 "-GBTINJ=1'b1"
tools/sim59.sh $V v${V}real 6 "" 1
tools/simx.sh $V $TB v${V}ev 16 "0 0 0 0 0 0 10 0"
tools/simx.sh $V $TB v${V}iev 16 "20 400 0 0 0 10 0 0"
for f in MRS_BREAK PAQ_BREAK SPB_BREAK RPB_BREAK HIN_BREAK DWE_BREAK DIM_BREAK BTK_BREAK FBS_BREAK STW_BREAK SHQ_BREAK; do tools/sim59.sh $V v${V}_$f 8 "+define+$f"; done
for t in v${V}_t59 v${V}_t59k v${V}bt v${V}real v${V}ev v${V}iev; do echo "$t: PASS $(grep -c PASS logs/sim_$t.txt), not $(grep -vc PASS logs/sim_$t.txt)"; done
for f in MRS_BREAK PAQ_BREAK SPB_BREAK RPB_BREAK HIN_BREAK DWE_BREAK DIM_BREAK BTK_BREAK FBS_BREAK STW_BREAK SHQ_BREAK; do echo "$f: runs failing $(grep -c 'FAIL\|Fatal' logs/sim_v${V}_$f.txt) of 16"; done
