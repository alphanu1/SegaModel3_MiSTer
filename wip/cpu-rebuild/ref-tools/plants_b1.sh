#!/bin/bash
# the three plants without a catch on b1 (FSW, BWP, FKL), on gen.py's new blocks (seeds 16001 on), then FKL's measurement
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; cd $A
export FX=$A/rtl/frz/cf_fpx_b1.sv
diff/plant2.sh "FSW_BREAK BWP_BREAK FKL_BREAK" 16001 16 fpchk
diff/plant2.sh "FSW_BREAK BWP_BREAK FKL_BREAK" 16001 16 all
export FX=$A/../cpu-ref/meas/cf_fpx_b1_fkl.sv
diff/build.sh new fklm +define+FKL_BREAK > /dev/null
for m in sys tlbs all; do for s in $(seq 16001 16010); do TO=300 NT=fklm DD=fklm_$m diff/run.sh $s 3000 $m > /dev/null 2>&1; grep -h FKLM runs/fklm_$m/s$s.out | tail -1 | sed "s/^/$m $s: /"; done; done > ../cpu-ref/logs/fklm.txt
echo done >> ../cpu-ref/logs/fklm.txt
