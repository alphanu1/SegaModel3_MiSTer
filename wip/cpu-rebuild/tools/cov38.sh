#!/bin/bash
# cov38.sh "SEEDS" [DEFS]: one build with COV38 (and DEFS), the seeds on set 1; prints the COV38 / FAIL lines
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; O=obj/cov38; rm -rf $O
flock ../verilator.lock systemd-run --user --scope -q -p MemoryMax=7G verilator --cc --exe --build -j 4 -O2 -Wno-fatal -GROTF="1'b0" +define+COV38 $2 --top-module ipipe -Mdir $O proto/ipipe38/ipipe.sv tree/rtl/cpu/ppc_regfile.sv proto/ipipe38/tb38.cpp -o Vipipe > $O.build.log 2>&1 || { grep -m3 "%Error" -A3 $O.build.log; exit 1; }
for s in $1; do echo "seed $s"; $O/Vipipe $s 400000 8 300 10 15 60 800 900 2>&1 | grep -E "COV38|FAIL|PASS" | cut -c1-170; done; rm -rf $O
