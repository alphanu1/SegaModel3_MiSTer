#!/bin/bash
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; cd $A
FX=$A/rtl/frz/cf_fpx_b1.sv UN=$A/../cpu-ref/tmpu/cf_fpu_units.sv FM=$A/../cpu-ref/tmpu/cf_fpu_fma.sv diff/build2.sh new b1u || exit 1
for m in fpchk all; do for s in $(seq 16101 16112); do TO=600 NT=b1u DD=chku_$m diff/run.sh $s 3000 $m; done; done
echo done
