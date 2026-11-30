#!/bin/bash
# lat50.sh: the directed latency count of v50 (proto/ipipe50/tblat.cpp, ROTF 0): each pattern's loop iteration, median
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; O=obj/iplat50; rm -rf $O
flock ../verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 4 -O2 -Wno-fatal -GROTF="1'b0" \
  --top-module ipipe -Mdir $O proto/ipipe50/ipipe.sv tree/rtl/cpu/ppc_regfile.sv proto/ipipe50/tblat.cpp -o Vipipe > $O.build.log 2>&1 || { echo BUILD FAIL; grep -E "^%Error|error" $O.build.log | head; exit 1; }
for k in 1 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32; do timeout 10m systemd-run --user --scope -q -p MemoryMax=7G $O/Vipipe 3 100000 0 0 0 0 0 0 0 0 $k 2>&1 | grep -E "LAT|FAIL|Fatal"; done
rm -rf $O
