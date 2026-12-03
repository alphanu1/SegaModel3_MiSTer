#!/bin/bash
# pfit.sh TREE NAME SEED [MACROS]: a probe tree of cpu-func/wt through the full-chip fit at 135 MHz (dual, release, the
# database kept for cpu-rebuild's probe.tcl), as cpu-rebuild's prbm.sh; fits/NAME_sSEED, logs/NAME_sSEED.log
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; F=$A/../cpu-rebuild; cd $A
[ -e fits/$2_s$3 ] && { echo "fits/$2_s$3 exists"; exit 1; }
XMACRO="$4" TREE=$A/wt/$1 tools/fit135.sh $2 $3 --dual --keepdb --mhz 135 > logs/$2_s$3.log 2>&1
cd fits/$2_s$3 && flock $A/../quartus.lock /home/ben/intelFPGA_lite/17.0/quartus/bin/quartus_sta -t $F/tools/probe.tcl > probe_sta.log 2>&1
echo "== $2 seed $3"; cat probe.txt; head -2 result.txt | cut -c1-200; python3 $F/tools/fam.py probe_worst.txt 25 2>&1 | head -16; rm -rf db
