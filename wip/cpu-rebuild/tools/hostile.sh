#!/bin/bash
# hostile.sh: the direction prediction flipped at random (wt/dirh), ppc_core against the ISS: the table is timing only
T=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; R=$T/wt/dirh; O=$T/obj/dirh_cpu; mkdir -p $O; cd $R
CPU_RTL=$(make -s -f - print <<<'include Makefile
print:
	@echo $(CPU_RTL)')
$T/../kit/tools/vl --cc --exe --build -j 8 -O3 -Wno-fatal -Wno-UNUSEDSIGNAL -Wno-DECLFILENAME -GDIRN=1024 --top-module ppc_core -Isim/cpu -CFLAGS "-O2 -std=c++17 -DPPC_FPU_RSQRTE_EST -I$R/sim/cpu -I$R/sim/fpu" -LDFLAGS "-lmpfr -lgmp" --Mdir $O/core $CPU_RTL sim/cpu/tb_ppc_core.cpp > $O/core.build.log 2>&1 || echo "BUILD FAIL"
source $T/tools/simgate.sh
runsim $O/a.out $O/core/Vppc_core 200 1 1500 4 & runsim $O/b.out $O/core/Vppc_core 200 1 1500 6 --loops & wait
grep -hE "PASS|FAIL|atal" $O/a.out $O/b.out | cut -c1-110
