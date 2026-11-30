#!/bin/bash
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; W=$A/wt/dmc
tools/fpub.sh $W mc12 "-GMC=1" 400000 "1 2 3"
tools/fpub.sh $W mc11 "-GMC=1 -GP7=0" 400000 "1 2 3"
tools/fpub.sh $W mcb1 "-GMC=1" 400000 "1 2" "+define+MC_BREAK1 +define+MC_NOCHK"
tools/fpub.sh $W mcb1c "-GMC=1" 400000 "1" "+define+MC_BREAK1"
tools/fpub.sh $W mcb2 "-GMC=1" 400000 "1 2" "+define+MC_BREAK2"
tools/fpub.sh $W mcb3 "-GMC=1" 400000 "1 2" "+define+MC_BREAK3"
tools/fpub.sh $W mcb4 "-GMC=1" 400000 "1 2" "+define+MC_BREAK4"
tools/fpub.sh $W base "" 400000 "1"
for t in mc12 mc11 mcb1 mcb1c mcb2 mcb3 mcb4 base; do echo "== $t"; cut -c1-330 logs/fpub_$t.sum; done
