#!/bin/bash
# chain3.sh PID: wait for an earlier queue of mine (kill -0, one hour at most), then fit the third prototype
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
t=0; while kill -0 $1 2>/dev/null && [ $t -lt 3600 ]; do sleep 10; t=$((t+10)); done
F3="$A/proto/ipipe3/ipipe.sv $A/tree/rtl/cpu/ppc_regfile.sv"
tools/pfit.sh ip3_0_150 ipipe 150 "$F3" 'ROTF=0'
tools/pfit.sh ip3_1_150 ipipe 150 "$F3" 'ROTF=1'
KEEPDB=1 tools/pfit.sh ip3_0_165 ipipe 165 "$F3" 'ROTF=0'
