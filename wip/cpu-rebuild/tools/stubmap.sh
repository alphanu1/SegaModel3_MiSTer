#!/bin/bash
# stubmap.sh NAME DIR: Quartus 17 analysis and synthesis only of today's ppc_cpu (spk/tmpl's top) from the rtl/cpu
# copy in DIR, into stub/NAME; prints the map's ALM estimate, ALUTs and registers. For "what does today's core
# spend on a group": DIR is a scratch copy with that group's logic stubbed; the figure is base minus stub.
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; Q=/home/ben/intelFPGA_lite/17.0/quartus/bin
N=$1; S=$2; D=$A/stub/$N; rm -rf $D; mkdir -p $D; cd $D; cp $A/spk/tmpl/sub_spike_top.sv .
F="ppc_pkg ppc_fpu_pkg ppc_decode ppc_alu ppc_muldiv ppc_regfile ppc_fpregfile ppc_fetchq ppc_fpu_lzc ppc_fpu_fma ppc_fpu_div ppc_fpu_misc ppc_fpu_ldst ppc_fpu_fpscr ppc_fpu ppc_fpu_sfma ppc_fpu_rsqe ppc_fpu_fast ppc_pdec ppc_pdw ppc_btb ppc_core ppc_cache_pkg ppc_cache_ram ppc_icache ppc_dcache ppc_cpu"
{ printf 'set_global_assignment -name FAMILY "Cyclone V"\nset_global_assignment -name DEVICE 5CSEBA6U23I7\nset_global_assignment -name TOP_LEVEL_ENTITY sub_spike_top\nset_global_assignment -name OPTIMIZATION_MODE "HIGH PERFORMANCE EFFORT"\nset_global_assignment -name OPTIMIZATION_TECHNIQUE SPEED\nset_global_assignment -name NUM_PARALLEL_PROCESSORS 4\nset_global_assignment -name SYSTEMVERILOG_FILE sub_spike_top.sv\n'
  for f in $F; do echo "set_global_assignment -name SYSTEMVERILOG_FILE $S/$f.sv"; done; } > st.qsf
echo 'PROJECT_REVISION = "st"' > st.qpf
flock $A/../quartus.lock systemd-run --user --scope -q -p MemoryMax=10G $Q/quartus_map st > map.log 2>&1
echo "$N: $(grep -E "^Error" map.log | head -2) $(grep -E "Estimate of Logic utilization|Combinational ALUT usage for logic|Dedicated logic registers" st.map.rpt | head -3 | tr -s ' ' | tr '\n' ' ')"
rm -rf db incremental_db
