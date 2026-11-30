#!/bin/bash
# qattr2.sh: v41 with group B stubbed (Z41b), seed 1, in wt/probeR; v46 put back after
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
tools/pmap.sh $A/proto/attr43/b41.sv b41 | grep -q "Error" && { echo "b41 does not synthesize"; exit 1; }
cp wt/probeR/rtl/cpu/cf_probe.sv wt/probeR/cf_probe_v42.sv.bak; cp wt/probeR/cf_probe_v41.sv.bak wt/probeR/rtl/cpu/cf_probe.sv   # v41 has no c_xer
cp proto/attr43/b41.sv wt/probeR/rtl/cpu/cf_ipipe.sv; tools/prb.sh probeR probeZ41b 1 3
echo "ALM $(grep -m1 'ipipe:u_ip| ' fits/probeZ41b_s1/output_files/Model3.fit.rpt | tr ';' '\n' | sed -n 3,9p | tr -s ' ' | paste -sd'|')"
cp proto/ipipe46/ipipe.sv wt/probeR/rtl/cpu/cf_ipipe.sv; cp wt/probeR/cf_probe_v42.sv.bak wt/probeR/rtl/cpu/cf_probe.sv
