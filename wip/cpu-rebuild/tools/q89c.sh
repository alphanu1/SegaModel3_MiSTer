#!/bin/bash
# q89c.sh: v89c (and the double unit with in_bn, the harness sources unmerged) with the FP islands (sfn5 SK + GT, H3 on as v85) at 135, seeds 1-3 (each waits for a slot in fit140.sh's gate)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
for sd in 1 2 3; do [ -e fits/probeG89c_s$sd ] && { echo "fits/probeG89c_s$sd exists"; continue; }
  MHZ=135 KEEPDB=1 systemd-run --user --scope -q -p MemoryMax=7G tools/prbm.sh pZ89c probeG89c $sd 20 > logs/probeG89c_s$sd.out 2>&1 &
  sleep 5; done
wait; echo "Q89c DONE $(date +%T)"
