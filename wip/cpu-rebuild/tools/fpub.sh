#!/bin/bash
# fpub.sh TREE TAG "GFLAGS" [OPS] [SEEDS] [VDEFS]: the FPU unit bench (sim/fpu/tb_fpu.cpp, against the reference model and MPFR) on
# TREE in the core's form (FAST 1, CV 4, DS 3) plus GFLAGS (-GMC=1 ...); logs/fpub_TAG.sum. One sim at a time.
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; W=$1; t=$2; G=$3; N=${4:-400000}; SEEDS=${5:-"1 2 3"}; VD=$6
cd $W
R="rtl/cpu/ppc_pkg.sv rtl/cpu/ppc_fpu_pkg.sv rtl/cpu/ppc_fpu_lzc.sv rtl/cpu/ppc_fpu_fma.sv rtl/cpu/ppc_fpu_div.sv rtl/cpu/ppc_fpu_misc.sv rtl/cpu/ppc_fpu_ldst.sv rtl/cpu/ppc_fpu_fpscr.sv rtl/cpu/ppc_fpu.sv rtl/cpu/ppc_fpu_sfma.sv rtl/cpu/ppc_fpu_rsqe.sv"
for f in rtl/cpu/ppc_fpu_cvt.sv rtl/cpu/ppc_fpu_pre.sv rtl/cpu/ppc_fpu_fast.sv sim/fpu/ppc_fpu_fma_ref.sv; do [ -f $f ] && R="$R $f"; done
S=$A/logs/fpub_$t.sum; : > $S; O=$A/obj/fpu_$t; rm -rf $O; mkdir -p $O
flock $A/../verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 6 -O3 -Wno-fatal -Wno-UNUSEDSIGNAL -Wno-DECLFILENAME \
  -GFAST=1 -GCV=4 -GDS=3 $G $VD --top-module fpu_tb_top -CFLAGS "-O2 -std=c++17 -DFPU_FAST -DPPC_FPU_RSQRTE_EST -DFPU_CVT -DFPU_DS -I$W/sim/fpu" -LDFLAGS "-lmpfr -lgmp" \
  --Mdir $O $R sim/fpu/fpu_tb_top.sv sim/fpu/tb_fpu.cpp > $O.build.log 2>&1 || { echo "BUILD FAIL" >> $S; tail -5 $O.build.log >> $S; exit 1; }
for s in $SEEDS; do
  L=$A/logs/fpub_${t}_s$s.log
  timeout 30m systemd-run --user --scope -q -p MemoryMax=7G nice $O/Vfpu_tb_top $N $N $s > $L 2>&1
  echo "s$s rc $?: $(grep -E "^directed|^checked|latency|miter|FAIL|Fatal|fatal|fast port:" $L | head -8 | tr "\n" " " | cut -c1-500)" >> $S
done
rm -rf $O; echo "fpub done" >> $S
