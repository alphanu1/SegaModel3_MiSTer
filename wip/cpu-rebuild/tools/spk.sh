#!/bin/bash
# spk.sh NAME SNAP SEED [MHZ] [extra qsf line file]: standalone fit of ppc_cpu (spk/tmpl's top, virtual pins, 140 MHz
# default) from snap/SNAP into spk/NAME_sSEED. Quartus 17.0, under sm3-builds/quartus.lock with fewer than three
# Quartus jobs machine-wide; multicorner STA; worst-path lists by sta.tcl; summary by tools/spsum.py. db deleted.
B=/home/ben/source/Mister_Cores/SegaModel3_MiSTer; Q=/home/ben/intelFPGA_lite/17.0/quartus/bin; A=$B/sm3-builds/cpu-rebuild
N=$1; S=$2; SEED=$3; MHZ=${4:-140}; EXTRA=$5
D=$A/spk/${N}_s${SEED}; [ -e $D ] && { echo "$D exists"; exit 1; }
[ -d $A/snap/$S ] || { echo "no snap $S"; exit 1; }
mkdir -p $D; cd $D
cp $A/spk/tmpl/sub_spike_top.sv $A/spk/tmpl/sta.tcl .
PER=$(python3 -c "print('%.3f' % (1000.0/$MHZ))")
sed "s/PERIOD/$PER/" $A/spk/tmpl/sub_spike.sdc > sub_spike.sdc
F="ppc_pkg ppc_fpu_pkg ppc_decode ppc_alu ppc_muldiv ppc_regfile ppc_fpregfile ppc_fetchq ppc_fpu_lzc ppc_fpu_fma ppc_fpu_div ppc_fpu_misc ppc_fpu_ldst ppc_fpu_fpscr ppc_fpu ppc_fpu_sfma ppc_fpu_rsqe ppc_fpu_fast ppc_pdec ppc_pdw ppc_btb ppc_core ppc_cache_pkg ppc_cache_ram ppc_icache ppc_dcache ppc_cpu"
[ -f $A/snap/$S/files.txt ] && F=$(cat $A/snap/$S/files.txt)
{ cat <<EOQ
set_global_assignment -name FAMILY "Cyclone V"
set_global_assignment -name DEVICE 5CSEBA6U23I7
set_global_assignment -name TOP_LEVEL_ENTITY sub_spike_top
set_global_assignment -name LAST_QUARTUS_VERSION "17.0.0 Lite Edition"
set_global_assignment -name PROJECT_OUTPUT_DIRECTORY output_files
set_global_assignment -name SDC_FILE sub_spike.sdc
set_global_assignment -name OPTIMIZATION_MODE "HIGH PERFORMANCE EFFORT"
set_global_assignment -name FINAL_PLACEMENT_OPTIMIZATION ALWAYS
set_global_assignment -name PHYSICAL_SYNTHESIS_COMBO_LOGIC ON
set_global_assignment -name PHYSICAL_SYNTHESIS_REGISTER_DUPLICATION ON
set_global_assignment -name PHYSICAL_SYNTHESIS_REGISTER_RETIMING ON
set_global_assignment -name OPTIMIZATION_TECHNIQUE SPEED
set_global_assignment -name TIMEQUEST_MULTICORNER_ANALYSIS ON
set_global_assignment -name NUM_PARALLEL_PROCESSORS 4
set_global_assignment -name SEED $SEED
set_instance_assignment -name VIRTUAL_PIN ON -to rst
set_instance_assignment -name VIRTUAL_PIN ON -to pvr_alt
set_instance_assignment -name VIRTUAL_PIN ON -to m_*
set_instance_assignment -name VIRTUAL_PIN ON -to sn_*
set_instance_assignment -name VIRTUAL_PIN ON -to dec_*
set_instance_assignment -name VIRTUAL_PIN ON -to tb_tick
set_instance_assignment -name VIRTUAL_PIN ON -to ext_int
set_global_assignment -name SYSTEMVERILOG_FILE sub_spike_top.sv
EOQ
  for f in $F; do echo "set_global_assignment -name SYSTEMVERILOG_FILE $A/snap/$S/$f.sv"; done
  [ -n "$EXTRA" ] && cat $EXTRA; } > sub_spike.qsf
echo 'PROJECT_REVISION = "sub_spike"' > sub_spike.qpf
(cd $A/snap/$S && md5sum *.sv) > rtl.md5
n() { ps -eo pid,ppid,stat,comm | awk '$3 !~ /Z/ {c[$1]=$4; p[$1]=$2} END {k=0; for (i in c) if (c[i] ~ /^quartus_(fit|map|sta|asm|sh)$/ && c[p[i]] !~ /^quartus_/) k++; print k}'; }
exec 9>$B/sm3-builds/quartus.lock; while :; do flock 9; [ $(n) -lt 3 ] && break; flock -u 9; sleep 20; done; date +"%T start" > times.txt
( timeout 3h systemd-run --user --scope -q -p MemoryMax=10G $Q/quartus_sh --flow compile sub_spike > flow.log 2>&1 ) 9>&- &
FP=$!; sleep 60; flock -u 9; wait $FP; echo "flow rc $?" >> times.txt
timeout 40m $Q/quartus_sta -t sta.tcl > sta_wp.log 2>&1
python3 $A/tools/spsum.py $D > result.txt 2>&1
[ -n "$KEEPDB" ] || rm -rf db; rm -rf incremental_db; date +"%T done" >> times.txt; echo done > done.txt
