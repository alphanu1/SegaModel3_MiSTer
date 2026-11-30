#!/bin/bash
# dmq4.sh MHZ "SEEDS": ppc_fpu_fma MC + PRE, 12 clocks, at MHZ (proto/fits/dmp12_MHZ_sSEED)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; M=$A/wt/dmc/rtl/cpu
F="$M/ppc_fpu_pkg.sv $M/ppc_fpu_lzc.sv $M/ppc_fpu_pre.sv $M/ppc_fpu_fma.sv $A/proto/dfit/dfmc_top.sv"
for s in $2; do SEED=$s XSDC=$A/proto/dfit/mc12.sdc tools/pfitx.sh dmp12_$1_s$s dfmc_top $1 "$F" "P7=1 PRE=1"; done
