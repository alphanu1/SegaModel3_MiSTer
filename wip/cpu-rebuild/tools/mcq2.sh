#!/bin/bash
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; W=$A/wt/dmc
tools/fpub.sh $W mcb1 "-GMC=1" 400000 "1 2" "+define+MC_BREAK1 +define+MC_NOCHK"
tools/fpub.sh $W mcb4 "-GMC=1" 400000 "1 2" "+define+MC_BREAK4"
tools/fpub.sh $W base "" 400000 "1"
tools/fpub.sh $W mc12 "-GMC=1" 400000 "4 5 6"
for t in mcb1 mcb4 base mc12; do echo "== $t"; cut -c1-330 logs/fpub_$t.sum; done
