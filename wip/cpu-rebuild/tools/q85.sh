#!/bin/bash
# q85.sh: after the queue empties, Quartus 17 elaboration of v85 / v85n, then the twelve v85 gate fits at 135 (each waits for a slot in fit140.sh)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
until [ -z "$(ps -eo cmd | grep 'prbm.sh' | grep -v grep)" ]; do sleep 15; done
for v in 85 85n; do echo "elab $v: $(tools/elab.sh $v)"; done
for t in "pZ85g5 probeG85g5" "pZ85ng5 probeG85ng5" "pZ85c probeG85" "pZ85nc probeG85n"; do set -- $t
  for sd in 1 2 3; do [ -e fits/$2_s$sd ] && { echo "fits/$2_s$sd exists"; continue; }
    MHZ=135 KEEPDB=1 systemd-run --user --scope -q -p MemoryMax=7G tools/prbm.sh $1 $2 $sd 20 > logs/$2_s$sd.out 2>&1 &
    sleep 5; done; done
wait; echo "Q85 DONE $(date +%T)"
