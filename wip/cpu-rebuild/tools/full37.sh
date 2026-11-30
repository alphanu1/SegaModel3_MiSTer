#!/bin/bash
# full37.sh: v37's whole bench in one queue (one sim at a time): 52, wrong BTB targets, real mode, eviction stress, planted faults
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
tools/sim37.sh 37 v37 26
tools/sim37.sh 37 v37bt 6 "-GBTINJ=1'b1"
tools/sim37.sh 37 v37real 6 "" 1
tools/simx.sh 37 proto/ipipe37/tb37.cpp v37ev 16 "0 0 0 0 0 0 10 0"
for f in SRQ_BREAK IRQ_BREAK TW_BREAK SV_BREAK PF_BREAK CTX_BREAK_D WAY_BREAK TG_BREAK MMW_BREAK; do tools/sim37.sh 37 v37_$f 8 "+define+$f"; done
tools/simx.sh 37 proto/ipipe37/tb37.cpp v37ev_CWGO 16 "0 0 0 0 0 0 10 0" "+define+CWGO_BREAK"
