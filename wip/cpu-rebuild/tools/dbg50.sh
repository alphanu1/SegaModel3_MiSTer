#!/bin/bash
# dbg50.sh SEED "ARGS" [XG]: one build of v50 (ROTF 0, kept in obj/ipdbg50 until the next call), one run, its whole output
# in logs/dbg50.txt. ARGS: the injection arguments (pm pe pwn ipn imn evn edn real), default set 1's.
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; O=obj/ipdbg50; S=$1; AR=${2:-"8 300 10 15 60 800 900"}; XG=$3
if [ ! -x $O/Vipipe ] || [ proto/ipipe50/ipipe.sv -nt $O/Vipipe ] || [ proto/ipipe50/tb50.cpp -nt $O/Vipipe ] || [ -n "$XG" ]; then
  rm -rf $O; flock ../verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 4 -O2 -Wno-fatal -GROTF="1'b0" $XG \
    --top-module ipipe -Mdir $O proto/ipipe50/ipipe.sv tree/rtl/cpu/ppc_regfile.sv proto/ipipe50/tb50.cpp -o Vipipe > $O.build.log 2>&1 || { echo BUILD FAIL; grep -E "%Error|error:" -A3 $O.build.log | head -20; exit 1; }
fi
timeout 20m systemd-run --user --scope -q -p MemoryMax=7G $O/Vipipe $S 400000 $AR > logs/dbg50.txt 2>&1; grep -E "PASS|FAIL|Fatal|fatal" logs/dbg50.txt | head -3
