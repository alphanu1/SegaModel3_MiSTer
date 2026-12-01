#!/bin/bash
# mef.sh [DEFINE]: build the early-forward miter (proto/fpef), optionally with a planted fault, and run seeds 1..6, 4,000,000 cycles each
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; D=$1; O=$A/obj/mef_${D:-plain}; rm -rf $O
flock $A/../verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 4 -O2 -Wno-fatal ${D:++define+$D} --top-module miter_ef -Mdir $O \
  $A/wt/dmc/rtl/cpu/ppc_fpu_pkg.sv $A/wt/dmc/rtl/cpu/ppc_fpu_lzc.sv $A/proto/fpisl/ppc_fpu_sfn2.sv $A/proto/fpef/ppc_fpu_sfn3.sv $A/proto/fpef/miter_ef.sv $A/proto/fpef/main_ef.cpp -o Vmef > $O.build.log 2>&1 || { echo "BUILD FAIL"; exit 1; }
for s in 1 2 3 4 5 6; do echo "${D:-plain} seed $s: $($O/Vmef 4000000 $s 2>&1 | grep -E "PASS|FAIL|Fatal" | head -1 | cut -c1-160) $($O/Vmef 4000000 $s 2>&1 | grep "early-forwarded")"; done
rm -rf $O
