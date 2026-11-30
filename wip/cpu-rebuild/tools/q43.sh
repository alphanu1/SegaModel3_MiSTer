#!/bin/bash
# q43.sh: v43 (B rebuilt smaller, XER) on three seeds, one at a time, in wt/probeR
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
cp proto/ipipe43/ipipe.sv wt/probeR/rtl/cpu/cf_ipipe.sv
for sd in 1 2 3; do tools/prb.sh probeR probeZ43 $sd 3; python3 tools/near.py fits/probeZ43_s$sd/probe_worst.txt | head -8; done
