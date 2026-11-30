#!/bin/bash
# dq.sh "IT:MHZ ...": the double unit alone (proto/dfit/dfma_top.sv, mainc's ppc_fpu_fma), one fit after another
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; M=$A/mainc/rtl/cpu
F="$M/ppc_fpu_pkg.sv $M/ppc_fpu_lzc.sv $M/ppc_fpu_fma.sv $A/proto/dfit/dfma_top.sv"
for j in $1; do IFS=: read it m <<< "$j"; tools/pfit.sh dfma_it${it}_$m dfma_top $m "$F" "IT=$it"; done
