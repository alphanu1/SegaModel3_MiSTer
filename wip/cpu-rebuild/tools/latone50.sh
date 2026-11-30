#!/bin/bash
# latone50.sh PATTERN: tblat (v50, ROTF 0) for one pattern, the whole output in logs/latone50.txt (the build kept in obj/iplat50k)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; O=obj/iplat50k
if [ ! -x $O/Vipipe ] || [ proto/ipipe50/ipipe.sv -nt $O/Vipipe ] || [ proto/ipipe50/tblat.cpp -nt $O/Vipipe ]; then rm -rf $O
  flock ../verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 4 -O2 -Wno-fatal -GROTF="1'b0" \
    --top-module ipipe -Mdir $O proto/ipipe50/ipipe.sv tree/rtl/cpu/ppc_regfile.sv proto/ipipe50/tblat.cpp -o Vipipe > $O.build.log 2>&1 || { echo BUILD FAIL; exit 1; }; fi
timeout 10m systemd-run --user --scope -q -p MemoryMax=7G $O/Vipipe 3 100000 0 0 0 0 0 0 0 0 $1 > logs/latone50.txt 2>&1; grep -E "LAT|COV50|FAIL" logs/latone50.txt
