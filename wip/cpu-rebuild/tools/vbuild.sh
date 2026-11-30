#!/bin/bash
# vbuild.sh [ROTF]: Verilator build of the ipipe prototype's bench into obj/ipipe$ROTF (under verilator.lock, 7G cap)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; R=${1:-1}
cd $A && flock ../verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 4 -O2 -Wno-fatal -GROTF="1'b$R" \
  --top-module ipipe -Mdir obj/ipipe$R proto/ipipe/ipipe.sv tree/rtl/cpu/ppc_regfile.sv proto/ipipe/tb/tb.cpp -o Vipipe 2>&1 | grep -E "^%Error|error:" -A4
ls -la obj/ipipe$R/Vipipe
