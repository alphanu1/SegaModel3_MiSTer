#!/bin/bash
# fullbus.sh TAG [RTL]: full.sh's memory-port part alone (BUS = 1, TBBUS: 26 seeds, 8 with a slow bus, 16 with evictions and snoops)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; cd $A; T=$1; RL=${2:-rtl/ipipe.sv}
tools/sim.sh ${TBV:-tb75} "${T}_bus" 26 '-GBUS=1'"'"'b1 -CFLAGS -DTBBUS' 0 $RL
TBBUS_LAT=40 TBBUS_GAP=8 tools/sim.sh ${TBV:-tb75} "${T}_busl" 8 '-GBUS=1'"'"'b1 -CFLAGS -DTBBUS' 0 $RL
TBBUS_SNP=20 tools/simx.sh ${TBV:-tb75} "${T}_busev" 16 '0 0 0 0 0 0 10 0' '-CFLAGS -DTB74R -GBUS=1'"'"'b1 -CFLAGS -DTBBUS' $RL
for k in _bus _busl _busev; do echo "$k: PASS $(grep -c PASS logs/sim_$T$k.txt), not $(grep -vc PASS logs/sim_$T$k.txt)"; done
