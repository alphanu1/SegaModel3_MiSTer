#!/bin/bash
# q46.sh: v46 (v45 + the predicted way registered) on three seeds, one at a time, in wt/probeR
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
cp proto/ipipe46/ipipe.sv wt/probeR/rtl/cpu/cf_ipipe.sv
for sd in 1 2 3; do tools/prb.sh probeR probeZ46 $sd 3; python3 tools/near.py fits/probeZ46_s$sd/probe_worst.txt | head -8
  echo "ALM $(grep -m1 'ipipe:u_ip| ' fits/probeZ46_s$sd/output_files/Model3.fit.rpt | awk -F';' '{print $3}')"; done
