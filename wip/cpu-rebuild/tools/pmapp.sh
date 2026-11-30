#!/bin/bash
# pmapp.sh FILE NAME "DEFINES" "PARAMS": pmap.sh with top-level parameters (NAME=VALUE, e.g. ROTF=0, as the probe sets it); Quartus 17 analysis and synthesis of a prototype file alone (top ipipe), under the lock;
# prints the map's ALM estimate, ALUTs and registers; the report stays in obj/pm_NAME/el.map.rpt, the database is deleted
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; D=$A/obj/pm_$2; rm -rf $D; mkdir -p $D; cd $D
printf 'set_global_assignment -name FAMILY "Cyclone V"\nset_global_assignment -name DEVICE 5CSEBA6U23I7\nset_global_assignment -name TOP_LEVEL_ENTITY ipipe\nset_global_assignment -name OPTIMIZATION_MODE "HIGH PERFORMANCE EFFORT"\nset_global_assignment -name SYSTEMVERILOG_FILE %s\nset_global_assignment -name SYSTEMVERILOG_FILE %s/tree/rtl/cpu/ppc_regfile.sv\n' $1 $A > el.qsf
for p in $4; do echo "set_parameter -name ${p%%=*} ${p#*=}" >> el.qsf; done
for d in $3; do echo "set_global_assignment -name VERILOG_MACRO \"$d=1\"" >> el.qsf; done
echo 'PROJECT_REVISION = "el"' > el.qpf
flock $A/../quartus.lock systemd-run --user --scope -q -p MemoryMax=8G /home/ben/intelFPGA_lite/17.0/quartus/bin/quartus_map el > map.log 2>&1
echo "$2: $(grep -E "^Error" map.log | head -2) $(grep -E "Estimate of Logic utilization|Combinational ALUT usage for logic|Dedicated logic registers" el.map.rpt | head -3 | tr -s ' ' | tr '\n' ' ')"
rm -rf db incremental_db
