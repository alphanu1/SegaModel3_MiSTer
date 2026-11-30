#!/bin/bash
# q41.sh: v40 seed 3 (the killed fit), then v41 on three seeds, one at a time, in wt/probeR
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
cmp -s proto/ipipe40/ipipe.sv wt/probeR/rtl/cpu/cf_ipipe.sv || { echo "probeR is not v40"; exit 1; }
tools/prb.sh probeR probeZ40 3 3; python3 tools/near.py fits/probeZ40_s3/probe_worst.txt | head -8
cp proto/ipipe41/ipipe.sv wt/probeR/rtl/cpu/cf_ipipe.sv
for sd in 1 2 3; do tools/prb.sh probeR probeZ41 $sd 3; python3 tools/near.py fits/probeZ41_s$sd/probe_worst.txt | head -8; done
