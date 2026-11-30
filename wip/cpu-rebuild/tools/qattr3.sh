#!/bin/bash
# qattr3.sh: v46 with group B stubbed at the decode and at the queue's read (Z46b), seed 1, in wt/probeR; v46 put back after
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
tools/pmap.sh $A/proto/attr43/b46.sv b46
cp proto/attr43/b46.sv wt/probeR/rtl/cpu/cf_ipipe.sv; tools/prb.sh probeR probeZ46b 1 3
echo "ALM $(grep -m1 'ipipe:u_ip| ' fits/probeZ46b_s1/output_files/Model3.fit.rpt | tr ';' '\n' | sed -n 3,9p | tr -s ' ' | paste -sd'|')"
cp proto/ipipe46/ipipe.sv wt/probeR/rtl/cpu/cf_ipipe.sv
