#!/bin/bash
# full54.sh VER: the whole bench in one queue (one sim at a time): 52, wrong BTB targets, real mode, D- and I-eviction stress, planted faults
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; V=${1:-54}; TB=proto/ipipe54/tb54.cpp
tools/sim54.sh $V v${V} 26
tools/sim54.sh $V v${V}bt 6 "-GBTINJ=1'b1"
tools/sim54.sh $V v${V}real 6 "" 1
tools/simx.sh $V $TB v${V}ev 16 "0 0 0 0 0 0 10 0"
tools/simx.sh $V $TB v${V}iev 16 "20 400 0 0 0 10 0 0"
for f in $FAULTS; do tools/sim54.sh $V v${V}_$f 8 "+define+$f"; done
tools/simx.sh $V $TB v${V}ev_CWGO 16 "0 0 0 0 0 0 10 0" "+define+CWGO_BREAK"
tools/simx.sh $V $TB v${V}iev_TW 16 "20 400 0 0 0 10 0 0" "+define+TW_BREAK"
