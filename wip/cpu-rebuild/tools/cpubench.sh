#!/bin/bash
# cpubench.sh TREE TAG [verilator -G args]: the CPU benches on TREE against the ISS: test_cpu (ppc_core, 200 seeds),
# its --loops, --fpchain and --rdy 30 profiles (100 each), test_cpu_sub (ppc_cpu with the caches, ISB 0, 200 seeds; ISB 1,
# 100). Summary in logs/cpub_TAG.sum. Two sims at a time.
T=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; R=$(realpath $1); G=$2; shift 2; O=$T/obj/${G}_cpu; mkdir -p $O; cd $R
VL=$T/../kit/tools/vl; S=$T/logs/cpub_$G.sum; : > $S
CPU_RTL=$(make -s -f - print <<<'include Makefile
print:
	@echo $(CPU_RTL)')
B="--cc --exe --build -j 8 -O3 -Wno-fatal -Wno-UNUSEDSIGNAL -Wno-DECLFILENAME $*"
$VL $B --top-module ppc_core -Isim/cpu -CFLAGS "-O2 -std=c++17 -DPPC_FPU_RSQRTE_EST -I$R/sim/cpu -I$R/sim/fpu" -LDFLAGS "-lmpfr -lgmp" --Mdir $O/core $CPU_RTL sim/cpu/tb_ppc_core.cpp > $O/core.build.log 2>&1 || echo "BUILD FAIL core" >> $S
for i in 0 1; do
$VL $B -GISB=$i --top-module ppc_cpu -CFLAGS "-O2 -std=c++17 -DPPC_CPU -DPPC_FPU_RSQRTE_EST -I$R/sim/cpu -I$R/sim/fpu -I$R/sim/cache" -LDFLAGS "-lmpfr -lgmp" --Mdir $O/sub$i $CPU_RTL sim/cpu/tb_ppc_core.cpp > $O/sub$i.build.log 2>&1 || echo "BUILD FAIL sub$i" >> $S
done
source $T/tools/simgate.sh
r() { runsim $O/$1.out "${@:2}"; echo "$1: rc $? $(grep -E 'PASS|FAIL|cycles|rror|atal' $O/$1.out | head -3 | tr '\n' ' ' | cut -c1-300)" >> $S; }
r core $O/core/Vppc_core 200 1 1500 4 &
r sub0 $O/sub0/Vppc_cpu 200 1 1500 80 &
wait
r core_loops $O/core/Vppc_core 100 1 1500 6 --loops &
r core_fpchain $O/core/Vppc_core 100 1 1500 6 --fpchain &
wait
r core_rdy30 $O/core/Vppc_core 100 1 1500 12 --rdy 30 &
r sub1 $O/sub1/Vppc_cpu 100 1 1500 80 &
wait
echo "cpubench done" >> $S
