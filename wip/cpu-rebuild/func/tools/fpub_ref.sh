#!/bin/bash
# fpub_ref.sh TAG [OPS] [SEEDS]: the same unit bench on today's ppc_fpu_fast (rtl/cpu, sim/fpu read-only), for its
# latencies and the divider's times beside cf_fpu_units'; logs/fpub_TAG.sum.
C=/home/ben/source/Mister_Cores/SegaModel3_MiSTer; F=$C/sm3-builds/cpu-func; t=$1; N=${2:-400000}; SEEDS=${3:-"1"}
R="$C/rtl/cpu/ppc_pkg.sv $C/rtl/cpu/ppc_fpu_pkg.sv $C/rtl/cpu/ppc_fpu_lzc.sv $C/rtl/cpu/ppc_fpu_fma.sv $C/rtl/cpu/ppc_fpu_div.sv
   $C/rtl/cpu/ppc_fpu_misc.sv $C/rtl/cpu/ppc_fpu_ldst.sv $C/rtl/cpu/ppc_fpu_fpscr.sv $C/rtl/cpu/ppc_fpu.sv $C/rtl/cpu/ppc_fpu_sfma.sv
   $C/rtl/cpu/ppc_fpu_rsqe.sv $C/rtl/cpu/ppc_fpu_fast.sv"
S=$F/logs/fpub_$t.sum; : > $S; O=$F/obj/fpu_$t; rm -rf $O; mkdir -p $O
cd $F/fpu
flock $C/sm3-builds/verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 6 -O3 -Wno-fatal -Wno-UNUSEDSIGNAL -Wno-DECLFILENAME \
  -GFAST=1 -GCV=4 -GDS=3 --top-module fpu_tb_top -CFLAGS "-O2 -std=c++17 -DFPU_FAST -DPPC_FPU_RSQRTE_EST -DFPU_CVT -DFPU_DS -I$C/sim/fpu" -LDFLAGS "-lmpfr -lgmp" \
  --Mdir $O $R $C/sim/fpu/fpu_tb_top.sv $C/sim/fpu/tb_fpu.cpp > $O.build.log 2>&1 || { echo "BUILD FAIL" >> $S; tail -5 $O.build.log >> $S; exit 1; }
for s in $SEEDS; do
  L=$F/logs/fpub_${t}_s$s.log
  timeout 30m systemd-run --user --scope -q -p MemoryMax=7G nice $O/Vfpu_tb_top $N $N $s > $L 2>&1
  echo "s$s rc $?: $(grep -E "^directed|^checked|latency|FAIL|Fatal|fatal|Error|fast port:" $L | head -8 | tr "\n" " " | cut -c1-500)" >> $S
done
rm -rf $O; echo "fpub done" >> $S
