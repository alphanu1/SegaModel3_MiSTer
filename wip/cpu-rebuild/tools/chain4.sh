#!/bin/bash
# chain4.sh PID: after chain3, two more seeds of the third prototype (rotate a cycle later) at 150 MHz
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
t=0; while kill -0 $1 2>/dev/null && [ $t -lt 3600 ]; do sleep 10; t=$((t+10)); done
F3="$A/proto/ipipe3/ipipe.sv $A/tree/rtl/cpu/ppc_regfile.sv"
SEED=2 tools/pfit.sh ip3_0_150_s2 ipipe 150 "$F3" 'ROTF=0'
SEED=3 tools/pfit.sh ip3_0_150_s3 ipipe 150 "$F3" 'ROTF=0'
