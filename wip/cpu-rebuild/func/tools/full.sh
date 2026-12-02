#!/bin/bash
# full.sh TAG: the integer pipeline's whole round as cpu-rebuild's full85.sh (no planted faults) with BUS = 0, each set's cycle
# counts compared with v89c's logs (cpu-rebuild/logs/sim_v89c*); then the memory-port bench (BUS = 1, TBBUS) with snoops
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; F=$A/../cpu-rebuild; cd $A; T=$1; RL=${2:-rtl/ipipe.sv}
tools/sim.sh ${TBV:-tb75} "${T}_t59" 26 '' 0 $RL
tools/sim.sh tb75k "${T}_t59k" 26 '-CFLAGS -DTBK_UK -CFLAGS -DTBK_ISI' 0 $RL
tools/sim.sh ${TBV:-tb75} "${T}bt" 6 '-GBTINJ=1'"'"'b1' 0 $RL
tools/sim.sh ${TBV:-tb75} "${T}real" 6 '' 1 $RL
tools/sim.sh ${TBV:-tb75} "${T}hin" 6 '-CFLAGS -DTB59H' 1 $RL
tools/sim.sh tb75k "${T}_t59k_real" 8 '-CFLAGS -DTBK_UK -CFLAGS -DTBK_ISI' 1 $RL
tools/simx.sh ${TBV:-tb75} "${T}ev" 16 '0 0 0 0 0 0 10 0' '-CFLAGS -DTB74R' $RL
tools/simx.sh ${TBV:-tb75} "${T}iev" 16 '20 400 0 0 0 10 0 0' '-CFLAGS -DTB74R' $RL
tools/simx.sh ${TBV:-tb75} "${T}ist" 16 '20 400 30 40 4 0 0' '-CFLAGS -DTB74R -GBTINJ=1'"'"'b1' $RL
for k in _t59 _t59k bt real hin _t59k_real ev iev ist; do
  r=$F/logs/sim_v89c$k.txt; m=logs/sim_$T$k.txt
  echo "$k: PASS $(grep -c PASS $m), not $(grep -vc PASS $m); cycles against v89c: $(diff <(grep -o 'retired in [0-9]* cycles' $r) <(grep -o 'retired in [0-9]* cycles' $m) > /dev/null && echo equal || echo DIFFERENT)"
done
tools/sim.sh ${TBV:-tb75} "${T}_bus" 26 '-GBUS=1'"'"'b1 -CFLAGS -DTBBUS' 0 $RL
TBBUS_LAT=40 TBBUS_GAP=8 tools/sim.sh ${TBV:-tb75} "${T}_busl" 8 '-GBUS=1'"'"'b1 -CFLAGS -DTBBUS' 0 $RL
TBBUS_SNP=20 tools/simx.sh ${TBV:-tb75} "${T}_busev" 16 '0 0 0 0 0 0 10 0' '-CFLAGS -DTB74R -GBUS=1'"'"'b1 -CFLAGS -DTBBUS' $RL
for k in _bus _busl _busev; do echo "$k: PASS $(grep -c PASS logs/sim_$T$k.txt), not $(grep -vc PASS logs/sim_$T$k.txt)"; done
