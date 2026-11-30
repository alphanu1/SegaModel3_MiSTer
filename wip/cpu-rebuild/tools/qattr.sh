#!/bin/bash
# qattr.sh: v43 with group B stubbed (Z43b) and with B and XER stubbed (Z43c), seed 1 each, in wt/probeR; v43 put back after
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
for v in b:Z43b bx:Z43c; do cp proto/attr43/${v%%:*}.sv wt/probeR/rtl/cpu/cf_ipipe.sv; tools/prb.sh probeR probe${v##*:} 1 3
  echo "ALM $(grep -m1 'ipipe:u_ip| ' fits/probe${v##*:}_s1/output_files/Model3.fit.rpt | awk -F';' '{print $3}')"; done
cp proto/ipipe43/ipipe.sv wt/probeR/rtl/cpu/cf_ipipe.sv
