#!/bin/bash
# dbg56.sh SEED "ARGS" [XG]: one build of v56 (ROTF 0, kept in obj/ipdbg56 until the next call), one run, its whole output
# in logs/dbg56.txt. ARGS: the injection arguments (pm pe pwn ipn imn evn edn real), default set 1's.
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; O=obj/ipdbg56; S=$1; AR=${2:-"8 300 10 15 60 800 900"}; XG=$3
if [ ! -x $O/Vipipe ] || [ proto/ipipe56/ipipe.sv -nt $O/Vipipe ] || [ proto/ipipe56/tb56.cpp -nt $O/Vipipe ] || [ -n "$XG" ]; then
  rm -rf $O; flock ../verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 4 -O2 -Wno-fatal -GROTF="1'b0" $XG \
    --top-module ipipe -Mdir $O proto/ipipe56/ipipe.sv tree/rtl/cpu/ppc_regfile.sv proto/ipipe56/tb56.cpp -o Vipipe > $O.build.log 2>&1 || { echo BUILD FAIL; grep -E "%Error|error:" -A3 $O.build.log | head -20; exit 1; }
fi
timeout 20m systemd-run --user --scope -q -p MemoryMax=7G $O/Vipipe $S 400000 $AR > logs/dbg56.txt 2>&1; grep -E "PASS|FAIL|Fatal|fatal" logs/dbg56.txt | head -3
