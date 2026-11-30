#!/bin/bash
# rbuild.sh TAG TREE [verilator args]: cpu79's replay bench (copied to rep/bench) of TREE into obj/rep_TAG (verilator.lock, 7 GB cap)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; B=$A/..; t=$1; R=$(realpath $2); shift 2; M=$A/obj/rep_$t
rm -rf $M; mkdir -p $M $A/logs
timeout 90m flock $B/verilator.lock systemd-run --user --scope -q -p MemoryMax=7G \
  verilator --cc --exe --build -j 6 -O3 -Wno-fatal -Wno-UNUSEDSIGNAL -Wno-DECLFILENAME -Wno-PINCONNECTEMPTY -Wno-WIDTHEXPAND -Wno-WIDTHTRUNC -Wno-TIMESCALEMOD \
  +define+M3_STEP2_BUS=1 +define+M3_STEP2_TEX=1 +define+M3_DMAFAST=1 +define+M3_R3B=1 --x-assign fast --x-initial fast --threads 1 --top-module cpurep_tb "$@" \
  -CFLAGS "-O2 -std=c++17 $CFX" --Mdir $M $A/rep/bench_brd/pub.vlt $($A/tools/files.sh $R) $A/rep/bench_brd/cpurep_tb.sv $EXTRA_SV $A/rep/bench_brd/tb_cpurep.cpp > $A/logs/rbuild_$t.log 2>&1 \
  || { echo "$t build failed"; grep -E "%Error|error:" $A/logs/rbuild_$t.log | head; exit 1; }
rm -f $M/*.o $M/*.d; echo "$t built"
