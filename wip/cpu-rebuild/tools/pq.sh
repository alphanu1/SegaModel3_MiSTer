#!/bin/bash
# pq.sh VER "MHZ:ROTF[:SEED] ...": fits of proto/ipipeVER one after another (one Quartus job of mine at a time)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; V=$1
F="$A/proto/ipipe$V/ipipe.sv $A/tree/rtl/cpu/ppc_regfile.sv"
for j in $2; do IFS=: read m r sd <<< "$j"; SEED=${sd:-1} tools/pfit.sh ip${V}_${r}_${m}${sd:+_s$sd} ipipe $m "$F" "ROTF=$r"; done
