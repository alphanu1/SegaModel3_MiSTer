#!/bin/bash
# q86.sh TREE NAME [TREE NAME ...]: gate fits at 135 of each tree on seeds 1-3 (each waits for a slot in fit140.sh)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
while [ $# -ge 2 ]; do T=$1; N=$2; shift 2
  for sd in 1 2 3; do [ -e fits/${N}_s$sd ] && { echo "fits/${N}_s$sd exists"; continue; }
    MHZ=135 KEEPDB=1 systemd-run --user --scope -q -p MemoryMax=7G tools/prbm.sh $T $N $sd 20 > logs/${N}_s$sd.out 2>&1 &
    sleep 5; done; done
wait; echo "Q DONE $(date +%T)"
