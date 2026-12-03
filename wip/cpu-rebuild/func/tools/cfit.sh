#!/bin/bash
# cfit.sh NAME SEED [IPIPE] [FPX]: the timing gate (decided 2026-12-03): the complete new CPU (cf_cpu, CF_FP) in the real
# core, the whole chip at 135 MHz with every path at its real constraint. Tree sm3-builds/cpu-func-brd/tree135 (the board
# tree with the 810 MHz VCO, SYS_HZ 135 and the SDC's capture band, the double unit's multi-clock lines and the CPU's
# 6.667 ns bar in synthesis and the fitter only); the CPU's files from cpu-func/rtl (IPIPE: the pipeline's file, default
# rtl/ipipe.sv; FPX: cf_fpx's) are copied into the fit's folder, not into the tree. Quartus 17.0, dual SDRAM, M3_RELEASE,
# M3_CPU_NEW, CF_FP. Fit in cpu-func-brd/fits/NAME_sSEED. After the flow: sys140's wp.tcl and fitsum.py (result.txt),
# tools/cpurep.tcl (cpu.txt, cpu_worst.txt), cpu-rebuild's chipfail.tcl (chipfail.txt); tools/csum.py reads them.
# Not a build to load (outclk_0 is 20.25 MHz): no RBF is kept.
B=/home/ben/source/Mister_Cores/SegaModel3_MiSTer
Q=/home/ben/intelFPGA_lite/17.0/quartus/bin
A=$B/sm3-builds/sys140; F=$B/sm3-builds/cpu-func; T=$B/sm3-builds/cpu-func-brd/tree135
N=$1; SEED=$2; IPF=${3:-rtl/ipipe.sv}; FXF=${4:-rtl/cf_fpx.sv}
D=$B/sm3-builds/cpu-func-brd/fits/${N}_s${SEED}
[ -e $D ] && { echo "$D exists"; exit 1; }
mkdir -p $D
rsync -a --exclude "obj_*" --exclude .git $T/ $D/
rm -rf $D/output_files $D/db $D/incremental_db; mkdir -p $D/rtl/cpu/new
cp $F/$IPF $D/rtl/cpu/new/ipipe.sv; cp $F/$FXF $D/rtl/cpu/new/cf_fpx.sv
for f in cf_cpu.sv cf_fpu_units.sv cf_fpu_fma.sv cf_fpu_sfn5.sv cf_fpu_pre.sv; do cp $F/rtl/$f $D/rtl/cpu/new/$f; done
grep -q "rtl/cpu/new/ipipe.sv" $D/files.qip || for f in ipipe.sv cf_cpu.sv cf_fpx.sv cf_fpu_units.sv cf_fpu_fma.sv cf_fpu_sfn5.sv cf_fpu_pre.sv; do
  echo "set_global_assignment -name SYSTEMVERILOG_FILE rtl/cpu/new/$f" >> $D/files.qip; done
grep -q 'output_clock_frequency1("135.000000 MHz")' $D/rtl/pll/pll_0002.v && grep -q "SYS_HZ = 135_000_000" $D/Model3.sv || { echo "tree: clk_sys not 135 MHz"; exit 1; }
sed -i 's|^#source sys/sys_dual_sdram.tcl|source sys/sys_dual_sdram.tcl|; s|^source sys/sys_analog.tcl|#source sys/sys_analog.tcl|' $D/Model3.qsf
grep -q '^source sys/sys_dual_sdram.tcl' $D/Model3.qsf || { echo "qsf: dual not set"; exit 1; }
sed -i "s/^set_global_assignment -name SEED .*/set_global_assignment -name SEED $SEED/" $D/Model3.qsf
for m in M3_RELEASE M3_CPU_NEW CF_FP $XMACRO; do echo "set_global_assignment -name VERILOG_MACRO \"$m=1\"" >> $D/Model3.qsf; done
(cd $D && find rtl sys -name "*.sv" -o -name "*.v" | sort | xargs md5sum) > $D/rtl.md5
echo "fit $N seed $SEED dual, 135 MHz, pipeline $IPF $(md5sum $F/$IPF | cut -c1-8), macros: $(grep -o '^set_global_assignment -name VERILOG_MACRO "[A-Z0-9_]*=1"' $D/Model3.qsf | cut -d'"' -f2 | tr '\n' ' ')" > $D/build.txt
n() { ps -eo pid,ppid,stat,comm | awk '$3 !~ /Z/ {c[$1]=$4; p[$1]=$2} END {k=0; for (i in c) if (c[i] ~ /^quartus_(fit|map|sta|asm|sh)$/ && c[p[i]] !~ /^quartus_/) k++; print k}'; }
exec 9>$B/sm3-builds/quartus.lock; while :; do flock 9; [ $(n) -lt 3 ] && break; flock -u 9; sleep 20; done; date +"%T start"
cd $D
( timeout 5h systemd-run --user --scope -q -p MemoryMax=7G $Q/quartus_sh --flow compile Model3 > flow.log 2>&1 ) 9>&- &
FP=$!; sleep 90; flock -u 9; wait $FP; echo "flow rc $?"
timeout 40m systemd-run --user --scope -q -p MemoryMax=7G $Q/quartus_sta -t $A/tools/wp.tcl > sta_wp.log 2>&1
python3 $A/tools/fitsum.py $D > result.txt 2>&1
timeout 60m systemd-run --user --scope -q -p MemoryMax=7G $Q/quartus_sta -t $F/tools/cpurep.tcl > sta_cpu.log 2>&1
timeout 60m systemd-run --user --scope -q -p MemoryMax=7G $Q/quartus_sta -t $F/../cpu-rebuild/tools/chipfail.tcl > sta_chip.log 2>&1
[ -n "$KEEPDB" ] || rm -rf incremental_db db; rm -f output_files/*.sof output_files/*.rbf      # KEEPDB=1 keeps the database (per-entity tables, more reports)
date +"%T done"; echo done > done.txt
