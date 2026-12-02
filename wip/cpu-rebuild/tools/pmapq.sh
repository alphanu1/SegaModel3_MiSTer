#!/bin/bash
# pmapq.sh FILE NAME [DEFINES]: pmap.sh under the three-job gate of fit140.sh (the lock held, fewer than three Quartus jobs
# machine-wide, then the map run while the lock is held); the report stays in obj/pm_NAME/el.map.rpt
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; D=$A/obj/pm_$2; rm -rf $D; mkdir -p $D; cd $D
printf 'set_global_assignment -name FAMILY "Cyclone V"\nset_global_assignment -name DEVICE 5CSEBA6U23I7\nset_global_assignment -name TOP_LEVEL_ENTITY ipipe\nset_global_assignment -name OPTIMIZATION_MODE "HIGH PERFORMANCE EFFORT"\nset_global_assignment -name SYSTEMVERILOG_FILE %s\nset_global_assignment -name SYSTEMVERILOG_FILE %s/tree/rtl/cpu/ppc_regfile.sv\n' $1 $A > el.qsf
for d in $3; do echo "set_global_assignment -name VERILOG_MACRO \"$d=1\"" >> el.qsf; done
echo 'PROJECT_REVISION = "el"' > el.qpf
n() { ps -eo pid,ppid,stat,comm | awk '$3 !~ /Z/ {c[$1]=$4; p[$1]=$2} END {k=0; for (i in c) if (c[i] ~ /^quartus_(fit|map|sta|asm|sh)$/ && c[p[i]] !~ /^quartus_/) k++; print k}'; }
exec 9>$A/../quartus.lock; while :; do flock 9; [ $(n) -lt 3 ] && break; flock -u 9; sleep 20; done
systemd-run --user --scope -q -p MemoryMax=8G /home/ben/intelFPGA_lite/17.0/quartus/bin/quartus_map el > map.log 2>&1
flock -u 9
echo "$2: $(grep -E "^Error" map.log | head -2) $(grep -E "Estimate of Logic utilization|Combinational ALUT usage for logic|Dedicated logic registers" el.map.rpt | head -3 | tr -s ' ' | tr '\n' ' ')"
rm -rf db incremental_db
