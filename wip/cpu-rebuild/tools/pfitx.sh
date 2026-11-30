#!/bin/bash
# pfitx.sh: pfit.sh with extra SDC lines from the file $XSDC appended. standalone fit of a prototype (all ports virtual pins but clk) into
# proto/fits/NAME; Model3.qsf's fitter settings, multicorner; quartus.lock and fewer than three Quartus jobs.
B=/home/ben/source/Mister_Cores/SegaModel3_MiSTer; Q=/home/ben/intelFPGA_lite/17.0/quartus/bin; A=$B/sm3-builds/cpu-rebuild
N=$1; TOP=$2; MHZ=$3; FILES=$4; PARS=$5
D=$A/proto/fits/$N; rm -rf $D; mkdir -p $D; cd $D
PER=$(python3 -c "print('%.3f' % (1000.0/$MHZ))")
printf 'create_clock -name clk -period %s [get_ports clk]\nderive_clock_uncertainty\n' $PER > p.sdc; [ -n "$XSDC" ] && cat $XSDC >> p.sdc
{ cat <<EOQ
set_global_assignment -name FAMILY "Cyclone V"
set_global_assignment -name DEVICE 5CSEBA6U23I7
set_global_assignment -name TOP_LEVEL_ENTITY $TOP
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
set_global_assignment -name SEED ${SEED:-1}
set_instance_assignment -name VIRTUAL_PIN ON -to *
EOQ
  for f in $FILES; do echo "set_global_assignment -name SYSTEMVERILOG_FILE $f"; done
  for p in $PARS; do echo "set_parameter -name ${p%%=*} ${p#*=}"; done; } > p.qsf
echo 'PROJECT_REVISION = "p"' > p.qpf
n() { ps -eo pid,ppid,stat,comm | awk '$3 !~ /Z/ {c[$1]=$4; p[$1]=$2} END {k=0; for (i in c) if (c[i] ~ /^quartus_(fit|map|sta|asm|sh)$/ && c[p[i]] !~ /^quartus_/) k++; print k}'; }
exec 9>$B/sm3-builds/quartus.lock; while :; do flock 9; [ $(n) -lt 3 ] && break; flock -u 9; sleep 20; done
( timeout 2h systemd-run --user --scope -q -p MemoryMax=8G $Q/quartus_sh --flow compile p > flow.log 2>&1 ) 9>&- &
FP=$!; sleep 30; flock -u 9; wait $FP
python3 - $D > result.txt <<'EOP'
import sys, re, os
d = sys.argv[1]
r = open(d + '/output_files/p.sta.rpt', errors='replace').read().split('\n')
def table(t):
    out = []
    for i, l in enumerate(r):
        if l.startswith('; ' + t + ' '): break
    else: return out
    for l in r[i+3:]:
        if l.startswith('+'):
            if out: break
            continue
        f = [x.strip() for x in l.strip(';').split(';')]
        if len(f) >= 3 and f[0] != 'Clock': out.append(f)
    return out
for k in ('Setup', 'Hold'):
    print(k, ' | '.join('%s %s' % (c, ' '.join('%s (%s)' % (f[1], f[2]) for f in table(c + ' Model ' + k + ' Summary'))) for c in ('Slow 1100mV 100C', 'Slow 1100mV -40C', 'Fast 1100mV 100C', 'Fast 1100mV -40C')))
fm = table('Slow 1100mV 100C Model Fmax Summary'); print('Fmax s100', fm[0][0] if fm else '?')
f = open(d + '/output_files/p.fit.rpt', errors='replace').read()
m = re.search(r'; ALMs needed \[=A-B\+C\] +; ([\d,]+)', f); print('ALMs', m.group(1) if m else '?')
EOP
timeout 20m $Q/quartus_sta -t $A/tools/pw.tcl > pw.log 2>&1
[ -n "$KEEPDB" ] || rm -rf db; rm -rf incremental_db; echo done > done.txt
