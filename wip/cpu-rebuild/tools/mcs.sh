#!/bin/bash
# mcs.sh (proto/fpcs, NOTES 203) [DEFINE]: build the amount-by-two-adds miter (proto/fpas), optionally with a planted fault, and run seeds 1..6, 4,000,000 cycles each
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; D=$1; O=$A/obj/mcs_${D:-plain}; rm -rf $O
flock $A/../verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 4 -O2 -Wno-fatal ${D:++define+$D} --top-module miter_as -Mdir $O \
  $A/wt/dmc/rtl/cpu/ppc_fpu_pkg.sv $A/wt/dmc/rtl/cpu/ppc_fpu_lzc.sv $A/proto/fpisl/ppc_fpu_sfn2.sv $A/proto/fpisl/sfn2_top.sv $A/proto/fpcs/ppc_fpu_sfn5.sv $A/proto/fpcs/sfn5_top.sv $A/proto/fpcs/miter_as.sv $A/proto/fpcs/main_as.cpp -o Vmas > $O.build.log 2>&1 || { echo "BUILD FAIL"; grep -E "^%Error" -A3 $O.build.log | head -8; exit 1; }
for s in $(seq 1 ${NS:-6}); do echo "${D:-plain} seed $s: $($O/Vmas 4000000 $s 2>&1 | grep -E "PASS|FAIL|Fatal" | head -1 | cut -c1-120)"; done
rm -rf $O
