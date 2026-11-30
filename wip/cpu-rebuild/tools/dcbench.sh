#!/bin/bash
# dcbench.sh TREE TAG [verilator -G args]: the D-cache unit bench (tb_dcache against its reference), four seeds x 200,000
T=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; R=$(realpath $1); G=$2; shift 2; O=$T/obj/${G}_dc; mkdir -p $O; cd $R
$T/../kit/tools/vl --cc --exe --build -j 8 -O3 --assert -Wno-fatal -Wno-UNUSEDSIGNAL -Wno-DECLFILENAME +define+PPC_CACHE_SIM "$@" --top-module ppc_dcache -CFLAGS "-O2 -std=c++17 -I$R/sim/cache" --Mdir $O/dc rtl/cpu/ppc_cache_pkg.sv rtl/cpu/ppc_cache_ram.sv rtl/cpu/ppc_dcache.sv sim/cache/tb_dcache.cpp > $O/dc.build.log 2>&1 || echo "BUILD FAIL dc"
source $T/tools/simgate.sh
for s in 1 2 3 4; do runsim $O/dc_s$s.out $O/dc/Vppc_dcache 200000 $s; echo "dc seed $s: $(grep -E 'PASS|FAIL|rror|atal' $O/dc_s$s.out | head -2 | tr '\n' ' ' | cut -c1-200)"; done
