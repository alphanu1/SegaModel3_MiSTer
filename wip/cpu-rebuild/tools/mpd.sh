#!/bin/bash
# mpd.sh [DEFINE]: build the decoded-op miter (proto/fpd), optionally with a planted fault, and run seeds 1..6, 4,000,000 cycles each
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; D=$1; O=$A/obj/mpd_${D:-plain}; rm -rf $O
flock $A/../verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 4 -O2 -Wno-fatal ${D:++define+$D} --top-module miter_pd -Mdir $O \
  $A/wt/dmc/rtl/cpu/ppc_fpu_pkg.sv $A/wt/dmc/rtl/cpu/ppc_fpu_lzc.sv $A/proto/fpisl/ppc_fpu_sfn2.sv $A/proto/fpisl/sfn2_top.sv $A/proto/fpd/ppc_fpu_sfn4.sv $A/proto/fpd/sfn4_top.sv $A/proto/fpd/miter_pd.sv $A/proto/fpd/main_pd.cpp -o Vmpd > $O.build.log 2>&1 || { echo "BUILD FAIL"; grep -E "^%Error" -A3 $O.build.log | head -8; exit 1; }
for s in 1 2 3 4 5 6; do echo "${D:-plain} seed $s: $($O/Vmpd 4000000 $s 2>&1 | grep -E "PASS|FAIL|Fatal" | head -1 | cut -c1-120)"; done
rm -rf $O
