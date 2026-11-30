#!/bin/bash
# full55k.sh VER: tb55k's round (52 runs, no TBK switches) and the MMU planted faults on it; one sim at a time
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; V=${1:-55}
tools/sim55k.sh $V v${V}k 26
for f in $FAULTS; do tools/sim55k.sh $V v${V}k_$f 8 "+define+$f"; done
