#!/bin/bash
# dmq.sh "MHZ ...": the double unit as five multi-cycle groups (proto/dfit/mc.sdc), one fit after another
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; M=$A/mainc/rtl/cpu
F="$M/ppc_fpu_pkg.sv $M/ppc_fpu_lzc.sv $M/ppc_fpu_fma.sv $A/proto/dfit/dfma_top.sv"
for m in $1; do XSDC=$A/proto/dfit/mc.sdc tools/pfitx.sh dfmc_$m dfma_top $m "$F" "IT=0 P1A=0 P2=0 P3=1 P4A=0 P5A=0 P5=0 P6A=1 P6=0 P7=0"; done
