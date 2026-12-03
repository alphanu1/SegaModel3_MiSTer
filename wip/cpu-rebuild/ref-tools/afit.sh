#!/bin/bash
# afit.sh NAME SRC [fit]: the new CPU (cf_cpu, CF_FP) synthesised on its own with the chip's synthesis settings, from the
# frozen sources in SRC (a cpu-ref/src folder), in cpu-ref/alone/NAME (cpu-func/area/amap.sh's project, every pin virtual,
# the clock at 7.407 ns, no bar). With "fit" the fitter and TimeQuest run too: alone.txt has the worst setup and hold a
# corner and the failing endpoints (tools/alone.tcl). XMACRO adds macros. A record, not the gate.
B=/home/ben/source/Mister_Cores/SegaModel3_MiSTer
Q=/home/ben/intelFPGA_lite/17.0/quartus/bin
T=$B/sm3-builds/cpu-func-brd/tree135; R=$B/sm3-builds/cpu-ref
N=$1; S=$2; D=$R/alone/$N
[ -e $D ] && { echo "$D exists"; exit 1; }
mkdir -p $D/new; cp $S/*.sv $D/new/
{
cat <<Q2
set_global_assignment -name FAMILY "Cyclone V"
set_global_assignment -name DEVICE 5CSEBA6U23I7
set_global_assignment -name TOP_LEVEL_ENTITY cf_cpu
set_global_assignment -name NUM_PARALLEL_PROCESSORS 4
set_global_assignment -name OPTIMIZATION_MODE "HIGH PERFORMANCE EFFORT"
set_global_assignment -name ALLOW_POWER_UP_DONT_CARE ON
set_global_assignment -name OPTIMIZATION_TECHNIQUE SPEED
set_global_assignment -name MUX_RESTRUCTURE ON
set_global_assignment -name REMOVE_REDUNDANT_LOGIC_CELLS ON
set_global_assignment -name ADV_NETLIST_OPT_SYNTH_WYSIWYG_REMAP ON
set_global_assignment -name SYNTH_GATED_CLOCK_CONVERSION ON
set_global_assignment -name PRE_MAPPING_RESYNTHESIS ON
set_global_assignment -name QII_AUTO_PACKED_REGISTERS NORMAL
set_global_assignment -name ALM_REGISTER_PACKING_EFFORT MEDIUM
set_global_assignment -name SEED 1
set_global_assignment -name VERILOG_MACRO "CF_FP=1"
set_instance_assignment -name VIRTUAL_PIN ON -to *
set_global_assignment -name SDC_FILE cpu.sdc
Q2
for m in $XMACRO; do echo "set_global_assignment -name VERILOG_MACRO \"$m=1\""; done
for f in ppc_cache_pkg ppc_fpu_pkg ppc_fpregfile ppc_fpu_misc ppc_fpu_fpscr ppc_fpu_ldst ppc_fpu_div ppc_fpu_rsqe ppc_fpu_lzc; do
  echo "set_global_assignment -name SYSTEMVERILOG_FILE $T/rtl/cpu/$f.sv"; done
for f in cf_cpu cf_fpu_fma cf_fpu_pre cf_fpu_sfn5 cf_fpu_units cf_fpx ipipe; do echo "set_global_assignment -name SYSTEMVERILOG_FILE new/$f.sv"; done
} > $D/cpu.qsf
{ echo 'create_clock -name clk -period 7.407 [get_ports clk]'; sed -n '/^# The double FP unit.s multi-clock paths/,/^post_message -type info "Model3.sdc: the double FP/p' $T/Model3.sdc; } > $D/cpu.sdc
n() { ps -eo pid,ppid,stat,comm | awk '$3 !~ /Z/ {c[$1]=$4; p[$1]=$2} END {k=0; for (i in c) if (c[i] ~ /^quartus_(fit|map|sta|asm|sh|cdb)$/ && c[p[i]] !~ /^quartus_/) k++; print k}'; }
exec 9>$B/sm3-builds/quartus.lock; flock 9; [ $(n) -lt 3 ] || { echo "three Quartus jobs already running: not started"; rm -rf $D; exit 1; }
cd $D
( systemd-run --user --scope -q -p MemoryMax=7G $Q/quartus_map cpu > map.log 2>&1 ) 9>&- &
P=$!; sleep 30; flock -u 9; exec 9>&-; wait $P; echo "map rc $?" > times.txt
grep -E "Total registers|block memory|DSP|Logic utilization|ALMs" cpu.map.summary >> times.txt
if [ "$3" = fit ]; then
  systemd-run --user --scope -q -p MemoryMax=7G $Q/quartus_fit cpu > fit.log 2>&1; echo "fit rc $?" >> times.txt
  systemd-run --user --scope -q -p MemoryMax=7G $Q/quartus_sta -t $R/tools/alone.tcl > sta.log 2>&1; echo "sta rc $?" >> times.txt
fi
rm -rf db incremental_db; echo done > done.txt
