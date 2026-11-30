#!/bin/bash
# chain10.sh [PID]: after my chip fit (if any), the probe's own paths of seed 2, then the tenth prototype alone
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
t=0; while [ -n "$1" ] && kill -0 $1 2>/dev/null && [ $t -lt 14400 ]; do sleep 20; t=$((t+20)); done
( cd fits/probe9_s2 && flock ../../../quartus.lock /home/ben/intelFPGA_lite/17.0/quartus/bin/quartus_sta -t ../../tools/probe.tcl > probe_sta.log 2>&1 )
tools/pq.sh 10 "165:0 165:0:2 150:0"
