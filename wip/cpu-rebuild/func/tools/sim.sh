#!/bin/bash
# sim.sh TB TAG NSEEDS [XG] [REAL] [RTL]: the prototype's bench (bench/TB.cpp: tb75 or tb75k) on rtl/ipipe.sv (or RTL), ROTF 0 and
# 1, seeds 1..NSEEDS with four injection sets in turn, as cpu-rebuild's sim75.sh; logs/sim_TAG.txt. One sim at a time.
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; F=$A/../cpu-rebuild; cd $A; TB=$1; T=$2; N=${3:-26}; XG=$4; RL=${6:-rtl/ipipe.sv}
SETS=("20 400 30 40 200 3000 3000" "8 300 10 15 60 800 900" "0 0 0 0 0 0 0" "50 600 100 200 1000 20000 15000")
: > logs/sim_$T.txt; : > logs/cov_$T.txt
for R in 0 1; do
  O=obj/ip${T}_$R; rm -rf $O
  flock ../verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 4 -O2 -Wno-fatal -GROTF="1'b$R" -CFLAGS -DTB74R $XG \
    --top-module ipipe -Mdir $O $F/tree/rtl/cpu/ppc_fpu_pkg.sv $RL $F/tree/rtl/cpu/ppc_regfile.sv bench/$TB.cpp -o Vipipe > $O.build.log 2>&1 || { echo "BUILD FAIL R$R" >> logs/sim_$T.txt; grep -E "^%Error" -A3 $O.build.log | head -12 >> logs/sim_$T.txt; continue; }
  for s in $(seq 1 $N); do
    timeout 20m systemd-run --user --scope -q -p MemoryMax=7G $O/Vipipe $s 400000 ${SETS[$((s % 4))]} ${5:-0} > $O.run.txt 2>&1; RC=$?; grep -E "PASS|FAIL|Fatal|fatal|rror" $O.run.txt | head -2 | sed "s/^/R$R set$((s % 4)) /" >> logs/sim_$T.txt; grep "COV2\?" $O.run.txt >> logs/cov_$T.txt
    [ $RC = 124 ] && echo "R$R set$((s % 4)) seed $s TIMEOUT" >> logs/sim_$T.txt
  done
  rm -rf $O $O.run.txt
done
echo "PASS $(grep -c PASS logs/sim_$T.txt) of $((2 * N)); not PASS: $(grep -vc PASS logs/sim_$T.txt)"
