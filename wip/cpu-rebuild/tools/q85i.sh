#!/bin/bash
# q85i.sh: the v85 island fits at 135 (the islands as mkisl.py places them, the single unit sfn5), H3 on and off, seeds 1-3
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
for t in "pZ85g5 probeG85i" "pZ85ng5 probeG85ni"; do set -- $t
  for sd in 1 2 3; do [ -e fits/$2_s$sd ] && { echo "fits/$2_s$sd exists"; continue; }
    MHZ=135 KEEPDB=1 systemd-run --user --scope -q -p MemoryMax=7G tools/prbm.sh $1 $2 $sd 20 > logs/$2_s$sd.out 2>&1 &
    sleep 5; done; done
wait; echo "Q85I DONE $(date +%T)"
