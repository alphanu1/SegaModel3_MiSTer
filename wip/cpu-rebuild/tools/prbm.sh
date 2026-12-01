#!/bin/bash
# prbm.sh TREE NAME SEED (MHZ=135 in the environment for a tree at another clock): a probe tree through the full-chip fit (dual, release, database kept for probe.tcl, then deleted)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
TREE=$A/wt/$1 tools/fit140.sh $2 $3 --dual --keepdb --mhz ${MHZ:-140} > logs/$2_s$3.log 2>&1
cd fits/$2_s$3 && flock $A/../quartus.lock /home/ben/intelFPGA_lite/17.0/quartus/bin/quartus_sta -t $A/tools/probe.tcl > probe_sta.log 2>&1
echo "== $2 seed $3"; cat probe.txt; head -2 result.txt | cut -c1-200; grep -i "logiclock\|LL_" flow.log | grep -i "error\|warn" | head -3 | cut -c1-200; python3 $A/tools/fam.py probe_worst.txt 25 2>&1 | head -${4:-16}; [ -n "$KEEPDB" ] || rm -r db
