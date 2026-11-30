#!/bin/bash
# simx.sh VER TB TAG NSEEDS "ARGS" [XG]: one build (ROTF 0), seeds 1..NSEEDS, every run with the injection arguments ARGS
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; V=$1; TB=$2; T=$3; N=$4; AR=$5; XG=$6
: > logs/sim_$T.txt; O=obj/ip${T}; rm -rf $O
flock ../verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 4 -O2 -Wno-fatal -GROTF="1'b0" $XG \
  --top-module ipipe -Mdir $O proto/ipipe$V/ipipe.sv tree/rtl/cpu/ppc_regfile.sv $TB -o Vipipe > $O.build.log 2>&1 || { echo "BUILD FAIL" >> logs/sim_$T.txt; exit 1; }
for s in $(seq 1 $N); do timeout 20m systemd-run --user --scope -q -p MemoryMax=7G $O/Vipipe $s 400000 $AR 2>&1 | grep -E "PASS|FAIL|Fatal|fatal|rror" | head -2 >> logs/sim_$T.txt; done
rm -rf $O; echo "$T: PASS $(grep -c PASS logs/sim_$T.txt) of $N; not PASS: $(grep -vc PASS logs/sim_$T.txt)"
