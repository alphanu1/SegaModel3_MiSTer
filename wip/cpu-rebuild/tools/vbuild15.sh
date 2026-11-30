#!/bin/bash
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; R=${1:-0}; V=${2:-15}
cd $A && flock ../verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 4 -O2 -Wno-fatal -GROTF="1'b$R" $XG \
  --top-module ipipe -Mdir obj/ip${V}_$R proto/ipipe$V/ipipe.sv tree/rtl/cpu/ppc_regfile.sv proto/ipipe15/tb15.cpp -o Vipipe 2>&1 | grep -E "^%Error|error:" -A4
ls -la obj/ip${V}_$R/Vipipe | cut -c1-60
