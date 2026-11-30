#!/bin/bash
# chain5.sh PID: after my full-chip fit, the fourth prototype alone (rotate a cycle later) at 165 and 150, and in the loop at 165
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
t=0; while kill -0 $1 2>/dev/null && [ $t -lt 14400 ]; do sleep 20; t=$((t+20)); done
F="$A/proto/ipipe4/ipipe.sv $A/tree/rtl/cpu/ppc_regfile.sv"
tools/pfit.sh ip4_0_165 ipipe 165 "$F" 'ROTF=0'
tools/pfit.sh ip4_0_150 ipipe 150 "$F" 'ROTF=0'
tools/pfit.sh ip4_1_165 ipipe 165 "$F" 'ROTF=1'
