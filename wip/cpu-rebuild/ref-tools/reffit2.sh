#!/bin/bash
# reffit2.sh NAME SEED KIND [SRC] (env XQSF): the reference row (the round of 2026-12-03, step 1). A copy of cpu-func/tools/cfit.sh
# with two differences: the CPU's synthesis bar is taken out of the fit's own Model3.sdc (not by the environment), and
# the CPU's files come from a frozen folder, not from cpu-func/rtl.
#   KIND T: today's CPU (m3_system's CPU_NEW = 0: no M3_CPU_NEW, no CF_FP; the new files are in the project, unused).
#   KIND N: the new CPU (M3_CPU_NEW, CF_FP) with its files from SRC (default cpu-ref/src/b1, the sources of cB1).
# Tree sm3-builds/cpu-func-brd/tree135 (135 MHz, the double unit's multi-clock lines), nothing relaxed, dual SDRAM,
# M3_RELEASE. Fit in cpu-func-brd/fits/NAME_sSEED. After the flow: sys140's wp.tcl and fitsum.py (result.txt),
# cpu-func's cpurep.tcl (cpu.txt, cpu_worst.txt), cpu-rebuild's chipfail.tcl. KEEPDB=1 keeps the database.
# Refuses to start if three Quartus jobs already run; it does not wait. No RBF is kept.
B=/home/ben/source/Mister_Cores/SegaModel3_MiSTer
Q=/home/ben/intelFPGA_lite/17.0/quartus/bin
A=$B/sm3-builds/sys140; F=$B/sm3-builds/cpu-func; T=$B/sm3-builds/cpu-func-brd/tree135
N=$1; SEED=$2; K=$3; SRC=${4:-$B/sm3-builds/cpu-ref/src/b1}
D=$B/sm3-builds/cpu-func-brd/fits/${N}_s${SEED}
[ -e $D ] && { echo "$D exists"; exit 1; }
case $K in T|N) ;; *) echo "KIND T or N"; exit 1;; esac
mkdir -p $D
rsync -a --exclude "obj_*" --exclude .git $T/ $D/
rm -rf $D/output_files $D/db $D/incremental_db
# the new CPU's files go in for both kinds: m3_system names cf_cpu in its CPU_NEW branch, so Quartus needs the module
# declaration even when CPU_NEW = 0 (refT_s1..3 first try: error 10932)
if true; then
  mkdir -p $D/rtl/cpu/new
  for f in ipipe.sv cf_cpu.sv cf_fpx.sv cf_fpu_units.sv cf_fpu_fma.sv cf_fpu_sfn5.sv cf_fpu_pre.sv; do cp $SRC/$f $D/rtl/cpu/new/$f || exit 1; done
  grep -q "rtl/cpu/new/ipipe.sv" $D/files.qip || for f in ipipe.sv cf_cpu.sv cf_fpx.sv cf_fpu_units.sv cf_fpu_fma.sv cf_fpu_sfn5.sv cf_fpu_pre.sv; do
    echo "set_global_assignment -name SYSTEMVERILOG_FILE rtl/cpu/new/$f" >> $D/files.qip; done
fi
grep -q 'output_clock_frequency1("135.000000 MHz")' $D/rtl/pll/pll_0002.v && grep -q "SYS_HZ = 135_000_000" $D/Model3.sv || { echo "tree: clk_sys not 135 MHz"; exit 1; }
sed -i 's|^#source sys/sys_dual_sdram.tcl|source sys/sys_dual_sdram.tcl|; s|^source sys/sys_analog.tcl|#source sys/sys_analog.tcl|' $D/Model3.qsf
grep -q '^source sys/sys_dual_sdram.tcl' $D/Model3.qsf || { echo "qsf: dual not set"; exit 1; }
sed -i "s/^set_global_assignment -name SEED .*/set_global_assignment -name SEED $SEED/" $D/Model3.qsf
# reffit2: XQSF, a file of extra assignments (placement anchors) appended to the fit's qsf
[ -n "$XQSF" ] && { cat $XQSF >> $D/Model3.qsf; cp $XQSF $D/xqsf.txt; }
M="M3_RELEASE"; [ $K = N ] && M="M3_RELEASE M3_CPU_NEW CF_FP"
for m in $M; do echo "set_global_assignment -name VERILOG_MACRO \"$m=1\"" >> $D/Model3.qsf; done
# the bar off: the one condition in the SDC that turns it on is made false
grep -c '!\[info exists ::env(M3_NOBAR)\]' $D/Model3.sdc | grep -qx 1 || { echo "sdc: bar line not found once"; exit 1; }
sed -i 's/ && !\[info exists ::env(M3_NOBAR)\]/ \&\& 0/' $D/Model3.sdc
grep -q "m3_cpub\] > 0 && 0} {" $D/Model3.sdc || { echo "sdc: bar not off"; exit 1; }
sed -i 's/the bar of 6.667 ns is \[expr .*$/the bar of 6.667 ns is off (cpu-ref reffit.sh)"/' $D/Model3.sdc
(cd $D && find rtl sys -name "*.sv" -o -name "*.v" | sort | xargs md5sum) > $D/rtl.md5
echo "fit $N seed $SEED kind $K, 135 MHz, dual, the bar off, $( [ $K = N ] && echo "CPU files from $SRC (ipipe $(md5sum $SRC/ipipe.sv | cut -c1-8), cf_fpx $(md5sum $SRC/cf_fpx.sv | cut -c1-8))" || echo "today's CPU" ), macros: $(grep -o '^set_global_assignment -name VERILOG_MACRO "[A-Z0-9_]*=1"' $D/Model3.qsf | cut -d'"' -f2 | tr '\n' ' ')" > $D/build.txt
n() { ps -eo pid,ppid,stat,comm | awk '$3 !~ /Z/ {c[$1]=$4; p[$1]=$2} END {k=0; for (i in c) if (c[i] ~ /^quartus_(fit|map|sta|asm|sh|cdb)$/ && c[p[i]] !~ /^quartus_/) k++; print k}'; }
exec 9>$B/sm3-builds/quartus.lock; flock 9; [ $(n) -lt 3 ] || { echo "three Quartus jobs already running: not started"; rm -rf $D; exit 1; }
date +"%T start" > $D/times.txt
cd $D
( timeout 5h systemd-run --user --scope -q -p MemoryMax=7G $Q/quartus_sh --flow compile Model3 > flow.log 2>&1 ) 9>&- &
FP=$!; sleep 60; flock -u 9; exec 9>&-; wait $FP; echo "flow rc $?" >> times.txt
timeout 40m systemd-run --user --scope -q -p MemoryMax=7G $Q/quartus_sta -t $A/tools/wp.tcl > sta_wp.log 2>&1
python3 $A/tools/fitsum.py $D > result.txt 2>&1
timeout 60m systemd-run --user --scope -q -p MemoryMax=7G $Q/quartus_sta -t $F/tools/cpurep.tcl > sta_cpu.log 2>&1
timeout 60m systemd-run --user --scope -q -p MemoryMax=7G $Q/quartus_sta -t $F/../cpu-rebuild/tools/chipfail.tcl > sta_chip.log 2>&1
[ -n "$KEEPDB" ] || rm -rf incremental_db db; rm -f output_files/*.sof output_files/*.rbf
date +"%T done" >> times.txt; echo done > done.txt
