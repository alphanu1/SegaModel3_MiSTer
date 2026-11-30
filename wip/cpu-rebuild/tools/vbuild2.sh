#!/bin/bash
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; R=${1:-1}
cd $A && flock ../verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 4 -O2 -Wno-fatal -GROTF="1'b$R" \
  --top-module ipipe -Mdir obj/ip2_$R proto/ipipe2/ipipe.sv tree/rtl/cpu/ppc_regfile.sv proto/ipipe/tb/tb.cpp -o Vipipe 2>&1 | grep -E "^%Error|error:" -A4
ls -la obj/ip2_$R/Vipipe | cut -c1-60
