#!/bin/bash
# simx.sh TB TAG NSEEDS "ARGS" [XG] [RTL]: one build (ROTF 0) of bench/TB.cpp on rtl/ipipe.sv, seeds 1..NSEEDS, every run with the
# injection arguments ARGS (cpu-rebuild's simx.sh on my files)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; F=$A/../cpu-rebuild; cd $A; TB=$1; T=$2; N=$3; AR=$4; XG=$5; RL=${6:-rtl/ipipe.sv}
: > logs/sim_$T.txt; O=obj/ip${T}; rm -rf $O
flock ../verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 4 -O2 -Wno-fatal -GROTF="1'b0" $XG \
  --top-module ipipe -Mdir $O $F/tree/rtl/cpu/ppc_fpu_pkg.sv $RL $F/tree/rtl/cpu/ppc_regfile.sv bench/$TB.cpp -o Vipipe > $O.build.log 2>&1 || { echo "BUILD FAIL" >> logs/sim_$T.txt; exit 1; }
for s in $(seq 1 $N); do timeout 20m systemd-run --user --scope -q -p MemoryMax=7G $O/Vipipe $s 400000 $AR 2>&1 | grep -E "PASS|FAIL|Fatal|fatal|rror" | head -2 >> logs/sim_$T.txt; done
rm -rf $O; echo "$T: PASS $(grep -c PASS logs/sim_$T.txt) of $N; not PASS: $(grep -vc PASS logs/sim_$T.txt)"
