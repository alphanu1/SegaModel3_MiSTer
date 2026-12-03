#!/bin/bash
# bfit.sh NAME SEED: the board-test fit of the whole core with the new CPU (M3_CPU_NEW, CF_FP), Quartus 17.0, dual SDRAM,
# M3_RELEASE with the frame-busy overlay (M3_FBUSY_BUILD), at the tree's own clock (main's 140 MHz PLL, unchanged).
# The tree is sm3-builds/cpu-func-brd/tree (main's HEAD, git archive) with rtl/sys/m3_system.sv's CPU_NEW choice; the new
# CPU's files are copied in from cpu-func/rtl at the start (their md5 in rtl.md5). The fit goes to cpu-func-brd/fits/
# NAME_sSEED; after the flow sys140's wp.tcl (the worst setup / hold at every corner), sdram_io.tcl and fitsum.py; the RBF
# is copied to NAME_sSEED_<md5 8>.rbf. Under quartus.lock with fewer than three Quartus jobs machine-wide (the lock held
# only while the flow starts), 7 GB cap. db/ is deleted after.
B=/home/ben/source/Mister_Cores/SegaModel3_MiSTer
Q=/home/ben/intelFPGA_lite/17.0/quartus/bin
A=$B/sm3-builds/sys140; F=$B/sm3-builds/cpu-func; T=$B/sm3-builds/cpu-func-brd/tree
N=$1; SEED=$2
D=$B/sm3-builds/cpu-func-brd/fits/${N}_s${SEED}
[ -e $D ] && { echo "$D exists"; exit 1; }
mkdir -p $D $T/rtl/cpu/new
for f in ipipe.sv cf_cpu.sv cf_fpx.sv cf_fpu_units.sv cf_fpu_fma.sv cf_fpu_sfn5.sv cf_fpu_pre.sv; do cp $F/rtl/$f $T/rtl/cpu/new/$f; done
grep -q "rtl/cpu/new/ipipe.sv" $T/files.qip || for f in ipipe.sv cf_cpu.sv cf_fpx.sv cf_fpu_units.sv cf_fpu_fma.sv cf_fpu_sfn5.sv cf_fpu_pre.sv; do
  echo "set_global_assignment -name SYSTEMVERILOG_FILE rtl/cpu/new/$f" >> $T/files.qip; done
rsync -a --exclude "obj_*" --exclude .git $T/ $D/
rm -rf $D/output_files $D/db $D/incremental_db
grep -q 'output_clock_frequency1("140.000000 MHz")' $D/rtl/pll/pll_0002.v || { echo "tree: clk_sys not 140 MHz"; exit 1; }
sed -i 's|^#source sys/sys_dual_sdram.tcl|source sys/sys_dual_sdram.tcl|; s|^source sys/sys_analog.tcl|#source sys/sys_analog.tcl|' $D/Model3.qsf
grep -q '^source sys/sys_dual_sdram.tcl' $D/Model3.qsf || { echo "qsf: dual not set"; exit 1; }
sed -i "s/^set_global_assignment -name SEED .*/set_global_assignment -name SEED $SEED/" $D/Model3.qsf
for m in M3_RELEASE M3_FBUSY_BUILD M3_CPU_NEW CF_FP; do echo "set_global_assignment -name VERILOG_MACRO \"$m=1\"" >> $D/Model3.qsf; done
(cd $D && find rtl sys -name "*.sv" -o -name "*.v" | sort | xargs md5sum) > $D/rtl.md5
echo "fit $N seed $SEED dual, 140 MHz, macros: $(grep -o '^set_global_assignment -name VERILOG_MACRO "[A-Z0-9_]*=1"' $D/Model3.qsf | cut -d'"' -f2 | tr '\n' ' ')" > $D/build.txt
n() { ps -eo pid,ppid,stat,comm | awk '$3 !~ /Z/ {c[$1]=$4; p[$1]=$2} END {k=0; for (i in c) if (c[i] ~ /^quartus_(fit|map|sta|asm|sh)$/ && c[p[i]] !~ /^quartus_/) k++; print k}'; }
exec 9>$B/sm3-builds/quartus.lock; while :; do flock 9; [ $(n) -lt 3 ] && break; flock -u 9; sleep 20; done; date +"%T start"
cd $D
( timeout 4h systemd-run --user --scope -q -p MemoryMax=7G $Q/quartus_sh --flow compile Model3 > flow.log 2>&1 ) 9>&- &
FP=$!; sleep 90; flock -u 9; wait $FP; echo "flow rc $?"
timeout 40m systemd-run --user --scope -q -p MemoryMax=7G $Q/quartus_sta -t $A/tools/wp.tcl > sta_wp.log 2>&1
timeout 60m systemd-run --user --scope -q -p MemoryMax=7G $Q/quartus_sta -t $A/tools/sdram_io.tcl > sta_io.log 2>&1
python3 $A/tools/fitsum.py $D > result.txt 2>&1
grep -q "Full Compilation was successful" flow.log && [ -e output_files/Model3.rbf ] && cp output_files/Model3.rbf $B/sm3-builds/cpu-func-brd/fits/${N}_s${SEED}_$(md5sum output_files/Model3.rbf | cut -c1-8).rbf
rm -rf incremental_db db
date +"%T done"; echo done > done.txt
