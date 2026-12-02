#!/bin/bash
# fpub.sh TAG [OPS] [SEEDS] [VDEFS]: the FPU unit bench (tb_fpu.cpp, against the reference model and MPFR) on
# cf_fpu_units in the core's form (FAST 1, CV 4, DS 3); bench copies in fpu/, logs/fpub_TAG.sum. One sim at a time.
# VDEFS: extra Verilator flags (+define+CF_DOP_BREAK ...). From cpu-rebuild/tools/fpub.sh.
C=/home/ben/source/Mister_Cores/SegaModel3_MiSTer; F=$C/sm3-builds/cpu-func; t=$1; N=${2:-400000}; SEEDS=${3:-"1 2 3"}; VD=$4
R="$C/rtl/cpu/ppc_pkg.sv $C/rtl/cpu/ppc_fpu_pkg.sv $C/rtl/cpu/ppc_fpu_lzc.sv $C/rtl/cpu/ppc_fpu_div.sv $C/rtl/cpu/ppc_fpu_misc.sv
   $C/rtl/cpu/ppc_fpu_ldst.sv $C/rtl/cpu/ppc_fpu_fpscr.sv $C/rtl/cpu/ppc_fpu_rsqe.sv
   $F/rtl/cf_fpu_pre.sv $F/rtl/cf_fpu_fma.sv $F/rtl/cf_fpu_sfn5.sv $F/rtl/cf_fpu_units.sv"
S=$F/logs/fpub_$t.sum; : > $S; O=$F/obj/fpu_$t; rm -rf $O; mkdir -p $O
cd $F/fpu
flock $C/sm3-builds/verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 6 -O3 -Wno-fatal -Wno-UNUSEDSIGNAL -Wno-DECLFILENAME \
  -GFAST=1 -GCV=4 -GDS=3 $VD --top-module fpu_tb_top -CFLAGS "-O2 -std=c++17 -DFPU_FAST -DPPC_FPU_RSQRTE_EST -DFPU_CVT -DFPU_DS -I$F/fpu" -LDFLAGS "-lmpfr -lgmp" \
  --Mdir $O $R $F/fpu/fpu_tb_top.sv $F/fpu/tb_fpu.cpp > $O.build.log 2>&1 || { echo "BUILD FAIL" >> $S; tail -5 $O.build.log >> $S; exit 1; }
for s in $SEEDS; do
  L=$F/logs/fpub_${t}_s$s.log
  timeout 30m systemd-run --user --scope -q -p MemoryMax=7G nice $O/Vfpu_tb_top $N $N $s $XARG > $L 2>&1
  echo "s$s rc $?: $(grep -E "^directed|^checked|latency|miter|FAIL|Fatal|fatal|Error|fast port:" $L | head -8 | tr "\n" " " | cut -c1-500)" >> $S
done
rm -rf $O; echo "fpub done" >> $S
