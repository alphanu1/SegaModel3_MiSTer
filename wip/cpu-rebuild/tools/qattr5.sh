#!/bin/bash
# qattr5.sh: v48 with XER stubbed at the decode and at every source of the head (Z48x), seed 1, in wt/probeR; v48 put back after
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
cp proto/attr43/x48.sv wt/probeR/rtl/cpu/cf_ipipe.sv; tools/prb.sh probeR probeZ48x 1 3
echo "ALM $(grep -m1 'ipipe:u_ip| ' fits/probeZ48x_s1/output_files/Model3.fit.rpt | tr ';' '\n' | sed -n 3,9p | tr -s ' ' | paste -sd'|')"
cp proto/ipipe48/ipipe.sv wt/probeR/rtl/cpu/cf_ipipe.sv
