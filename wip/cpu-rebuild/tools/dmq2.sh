#!/bin/bash
# dmq2.sh "LAT:MHZ ...": ppc_fpu_fma MC (wt/dmc) alone, latency 12 or 11 (P7 = 0), proto/dfit/mcLAT.sdc
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; M=$A/wt/dmc/rtl/cpu
F="$M/ppc_fpu_pkg.sv $M/ppc_fpu_lzc.sv $M/ppc_fpu_fma.sv $A/proto/dfit/dfmc_top.sv"
for j in $1; do IFS=: read l m <<< "$j"; p7=1; [ $l = 11 ] && p7=0
  XSDC=$A/proto/dfit/mc$l.sdc tools/pfitx.sh dmc${l}_$m dfmc_top $m "$F" "P7=$p7"; done
