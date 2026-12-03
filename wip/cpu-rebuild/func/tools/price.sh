#!/bin/bash
# price.sh: today's core at 200 MHz with WV, RPE, RPX each turned off (one at a time), on D2 frames 1-4 and SR2 frames 1-6;
# runs/price_<tag>/. The price of each feature is its busy against h_rr200 (all on).
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; cd $A
for f in WV RPE RPX; do tools/rbuild.sh ref rp_$f 200000000 +define+REF_${f}0 2>&1 | tail -1; done
for f in WV RPE RPX; do (TMO=9000 tools/run1.sh rp_$f d2r_4302 4 price_$f &); TMO=9000 tools/run1.sh rp_$f sr2r_5620 6 price_$f & done; wait
