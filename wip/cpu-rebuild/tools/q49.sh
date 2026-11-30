#!/bin/bash
# q49.sh: v49 (multiply, divide) on three seeds, then its stub m49 on seed 1, one at a time, in wt/probeR; v49 left in place
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
cp proto/ipipe49/ipipe.sv wt/probeR/rtl/cpu/cf_ipipe.sv
for sd in 1 2 3; do tools/prb.sh probeR probeZ49 $sd 3; python3 tools/near.py fits/probeZ49_s$sd/probe_worst.txt | head -8
  echo "ALM $(grep -m1 'ipipe:u_ip| ' fits/probeZ49_s$sd/output_files/Model3.fit.rpt | tr ';' '\n' | sed -n 3,9p | tr -s ' ' | paste -sd'|')"; done
cp proto/attr43/m49.sv wt/probeR/rtl/cpu/cf_ipipe.sv; tools/prb.sh probeR probeZ49m 1 3
echo "ALM $(grep -m1 'ipipe:u_ip| ' fits/probeZ49m_s1/output_files/Model3.fit.rpt | tr ';' '\n' | sed -n 3,9p | tr -s ' ' | paste -sd'|')"
cp proto/ipipe49/ipipe.sv wt/probeR/rtl/cpu/cf_ipipe.sv
