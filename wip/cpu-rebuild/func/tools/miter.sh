#!/bin/bash
# miter.sh TAG [RESULTS] [SEEDS] [ISSUE_PCT] [VDEFS] [FDP]: cf_fpu_units against today's ppc_fpu_fast (fpu/miter_top.sv,
# fpu/miter.cpp); logs/miter_TAG.sum. One sim at a time.
C=/home/ben/source/Mister_Cores/SegaModel3_MiSTer; F=$C/sm3-builds/cpu-func; t=$1; N=${2:-1000000}; SEEDS=${3:-"1"}; IP=${4:-85}; VD=$5; FDP=${6:-6}
R="$C/rtl/cpu/ppc_pkg.sv $C/rtl/cpu/ppc_fpu_pkg.sv $C/rtl/cpu/ppc_fpu_lzc.sv $C/rtl/cpu/ppc_fpu_div.sv $C/rtl/cpu/ppc_fpu_rsqe.sv
   $C/rtl/cpu/ppc_fpu_fma.sv $C/rtl/cpu/ppc_fpu_sfma.sv $C/rtl/cpu/ppc_fpu_fast.sv
   $F/rtl/cf_fpu_pre.sv $F/rtl/cf_fpu_fma.sv $F/rtl/cf_fpu_sfn5.sv $F/rtl/cf_fpu_units.sv"
S=$F/logs/miter_$t.sum; : > $S; O=$F/obj/miter_$t; rm -rf $O; mkdir -p $O
cd $F/fpu
flock $C/sm3-builds/verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 6 -O3 -Wno-fatal -Wno-UNUSEDSIGNAL -Wno-DECLFILENAME \
  $VD --top-module miter_top -CFLAGS "-O2 -std=c++17" \
  --Mdir $O $R $F/fpu/miter_top.sv $F/fpu/miter.cpp > $O.build.log 2>&1 || { echo "BUILD FAIL" >> $S; tail -5 $O.build.log >> $S; exit 1; }
for s in $SEEDS; do
  L=$F/logs/miter_${t}_s$s.log
  timeout 60m systemd-run --user --scope -q -p MemoryMax=7G nice $O/Vmiter_top $N $s $IP $FDP $XARG > $L 2>&1
  echo "s$s rc $?: $(grep -E "^miter|issued|MISMATCH|ORDER|FAIL|Fatal|fatal|Error" $L | head -6 | tr "\n" " " | cut -c1-600)" >> $S
done
rm -rf $O; echo "miter done" >> $S
