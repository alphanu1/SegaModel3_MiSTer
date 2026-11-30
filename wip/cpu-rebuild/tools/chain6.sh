#!/bin/bash
# chain6.sh PID: after chain5, main a7ff0b1 itself through the same full-chip fit (seed 1, dual), the table's base
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
t=0; while kill -0 $1 2>/dev/null && [ $t -lt 14400 ]; do sleep 20; t=$((t+20)); done
TREE=$A/main tools/fit140.sh mainb 1 --dual
