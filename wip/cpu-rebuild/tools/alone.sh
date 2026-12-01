#!/bin/bash
# alone.sh VER SEED: a prototype version alone at 6.25 ns (the G2 record's flow: cpu-review's alone.sh, pfit.sh's
# settings, every port a virtual pin, ROTF 0) into fits/aVER_sSEED. Starts under quartus.lock with fewer than three
# Quartus jobs running machine-wide, as fit140.sh does; 7 GB cap. Prints one line: worst-corner setup slack at 6.25 ns,
# the MHz that stands for, hold, ALMs.
B=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds; Q=/home/ben/intelFPGA_lite/17.0/quartus/bin
V=$1; S=$2; D=$B/cpu-rebuild/fits/a${V}${TAG}_s$S; [ -e $D ] && { echo "$D exists"; exit 1; }; mkdir -p $D; cd $D
printf 'create_clock -name clk -period 6.250 [get_ports clk]\nderive_clock_uncertainty\n' > p.sdc
# XSDC: more constraint lines for a measurement (appended to p.sdc); TAG: a suffix for the folder
[ -n "$XSDC" ] && printf '%s\n' "$XSDC" >> p.sdc
# XSDCF: an SDC file appended to p.sdc; XFILES: more source files, read before the prototype (packages first)
[ -n "$XSDCF" ] && cat "$XSDCF" >> p.sdc
cat > p.qsf <<EOQ
set_global_assignment -name FAMILY "Cyclone V"
set_global_assignment -name DEVICE 5CSEBA6U23I7
set_global_assignment -name TOP_LEVEL_ENTITY ipipe
set_global_assignment -name PROJECT_OUTPUT_DIRECTORY output_files
set_global_assignment -name SDC_FILE p.sdc
set_global_assignment -name OPTIMIZATION_MODE "HIGH PERFORMANCE EFFORT"
set_global_assignment -name FINAL_PLACEMENT_OPTIMIZATION ALWAYS
set_global_assignment -name PHYSICAL_SYNTHESIS_COMBO_LOGIC ON
set_global_assignment -name PHYSICAL_SYNTHESIS_REGISTER_DUPLICATION ON
set_global_assignment -name PHYSICAL_SYNTHESIS_REGISTER_RETIMING ON
set_global_assignment -name OPTIMIZATION_TECHNIQUE SPEED
set_global_assignment -name TIMEQUEST_MULTICORNER_ANALYSIS ON
set_global_assignment -name NUM_PARALLEL_PROCESSORS 4
set_global_assignment -name SEED $S
set_instance_assignment -name VIRTUAL_PIN ON -to *
$(for f in $XFILES; do echo "set_global_assignment -name SYSTEMVERILOG_FILE $f"; done)
set_global_assignment -name SYSTEMVERILOG_FILE $B/cpu-rebuild/proto/ipipe$V/ipipe.sv
set_global_assignment -name SYSTEMVERILOG_FILE $B/cpu-rebuild/tree/rtl/cpu/ppc_regfile.sv
set_parameter -name ROTF 0
EOQ
# XQSF: more qsf lines (location assignments for a measurement)
[ -n "$XQSF" ] && printf '%s\n' "$XQSF" >> p.qsf
echo 'PROJECT_REVISION = "p"' > p.qpf
n() { ps -eo pid,ppid,stat,comm | awk '$3 !~ /Z/ {c[$1]=$4; p[$1]=$2} END {k=0; for (i in c) if (c[i] ~ /^quartus_(fit|map|sta|asm|sh)$/ && c[p[i]] !~ /^quartus_/) k++; print k}'; }
exec 9>$B/quartus.lock; while :; do flock 9; [ $(n) -lt 3 ] && break; flock -u 9; sleep 20; done
( systemd-run --user --scope -q -p MemoryMax=7G timeout 2h $Q/quartus_sh --flow compile p > flow.log 2>&1 ) 9>&- &
FP=$!; sleep 60; flock -u 9; wait $FP
python3 - $V $S <<'EOP'
import re,sys
r=open('output_files/p.sta.rpt',errors='replace').read(); o={}
for c in ('Slow 1100mV 100C','Slow 1100mV -40C','Fast 1100mV 100C','Fast 1100mV -40C'):
    for k in ('Setup','Hold'):
        m=re.search(r'; '+re.escape(c)+r' Model '+k+r' Summary[^\n]*\n(?:[^\n]*\n){3}; clk\s*;\s*([-\d.]+)',r); o[(c,k)]=float(m.group(1)) if m else 99
w=min(o[('Slow 1100mV 100C','Setup')],o[('Slow 1100mV -40C','Setup')]); h=min(v for (c,k),v in o.items() if k=='Hold')
f=open('output_files/p.fit.rpt',errors='replace').read(); m=re.search(r'; ALMs needed \[=A-B\+C\] +; ([\d,]+)',f)
print('a%s%s s%s: setup slow 100 / -40 %.3f / %.3f at 6.25 ns -> %.1f MHz worst corner, at 140 %+.3f; hold %+.3f; ALMs %s'%(sys.argv[1],__import__('os').environ.get('TAG',''),sys.argv[2],o[('Slow 1100mV 100C','Setup')],o[('Slow 1100mV -40C','Setup')],1000/(6.25-w),w+0.893,h,m.group(1) if m else '?'))
EOP
# PATHS=1: the path list (tools/aworst.tcl -> aworst.txt: every path under +0.6 ns at 140, slow 100 C) before the database goes
[ -n "$PATHS" ] && $Q/quartus_sta -t $B/cpu-rebuild/tools/aworst.tcl > aworst.log 2>&1
[ -n "$KEEPDB" ] || rm -rf db incremental_db
