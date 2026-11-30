#!/bin/bash
# q45.sh: v45 (v44 + the decode slimmed) on three seeds, one at a time, in wt/probeR
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
cp proto/ipipe45/ipipe.sv wt/probeR/rtl/cpu/cf_ipipe.sv
for sd in 1 2 3; do tools/prb.sh probeR probeZ45 $sd 3; python3 tools/near.py fits/probeZ45_s$sd/probe_worst.txt | head -8
  echo "ALM $(grep -m1 'ipipe:u_ip| ' fits/probeZ45_s$sd/output_files/Model3.fit.rpt | awk -F';' '{print $3}')"; done
