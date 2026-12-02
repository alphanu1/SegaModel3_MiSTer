#!/bin/bash
# q89d.sh "SEEDS": v89d (+ the single unit PC / TR, the double unit in_bn) with the FP islands at 135 (tree wt/pZ89d), one batch of at most three seeds (each waits for a slot in fit140.sh's gate)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
for sd in $1; do [ -e fits/probeG89d_s$sd ] && { echo "fits/probeG89d_s$sd exists"; continue; }
  MHZ=135 KEEPDB=1 systemd-run --user --scope -q -p MemoryMax=7G tools/prbm.sh pZ89d probeG89d $sd 20 > logs/probeG89d_s$sd.out 2>&1 &
  sleep 5; done
wait; echo "Q89D DONE $1 $(date +%T)"
