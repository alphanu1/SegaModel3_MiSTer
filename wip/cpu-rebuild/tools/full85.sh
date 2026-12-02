#!/bin/bash
# full85.sh VER (full75.sh with FL from the environment and a letter after the number allowed): full64.sh VER: the whole bench in one queue (one sim at a time): tb59 52, tb59k (TBK_UK, TBK_ISI) 52, wrong BTB targets,
# real mode (and TB59H hashes, tb59k), D- and I-eviction stress, v65's planted fault (MDC) and two of v64's (8 seeds each)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; V=${1:-59}; TB=proto/ipipe75/tb75.cpp
tools/sim75.sh $V v${V}_t59 26
tools/sim75k.sh $V v${V}_t59k 26 "-CFLAGS -DTBK_UK -CFLAGS -DTBK_ISI"
[ "${V%%[a-z]*}" -ge 74 ] || { tools/sim75.sh $V v${V}bt 6 "-GBTINJ=1'b1"; tools/sim75.sh $V v${V}real 6 "" 1; tools/sim75.sh $V v${V}hin 6 "-CFLAGS -DTB59H" 1; tools/sim75k.sh $V v${V}_t59k_real 8 "-CFLAGS -DTBK_UK -CFLAGS -DTBK_ISI" 1; exit 0; }
FL=${FL:-"FMS_BREAK FBS_BREAK RAW_BREAK RSC_BREAK RST_BREAK ISB_BREAK IC2_BREAK MDC_BREAK IMF_BREAK MKU_BREAK"}
tools/sim75.sh $V v${V}bt 6 "-GBTINJ=1'b1"
tools/sim75.sh $V v${V}real 6 "" 1
tools/sim75.sh $V v${V}hin 6 "-CFLAGS -DTB59H" 1
tools/sim75k.sh $V v${V}_t59k_real 8 "-CFLAGS -DTBK_UK -CFLAGS -DTBK_ISI" 1
tools/simx.sh $V $TB v${V}ev 16 "0 0 0 0 0 0 10 0" "-CFLAGS -DTB74R"
tools/simx.sh $V $TB v${V}iev 16 "20 400 0 0 0 10 0 0" "-CFLAGS -DTB74R"
tools/simx.sh $V $TB v${V}ist 16 "20 400 30 40 4 0 0" "-CFLAGS -DTB74R -GBTINJ=1'b1"      # (NOTES 191) an injected I-miss in one fetch in four with wrong BTB targets
for f in $FL; do tools/sim75.sh $V v${V}_$f 8 "+define+$f"; done
for t in v${V}_t59 v${V}_t59k v${V}bt v${V}real v${V}hin v${V}_t59k_real v${V}ev v${V}iev v${V}ist; do echo "$t: PASS $(grep -c PASS logs/sim_$t.txt), not $(grep -vc PASS logs/sim_$t.txt)"; done
for f in $FL; do echo "$f: runs failing $(grep -c 'FAIL\|Fatal' logs/sim_v${V}_$f.txt) of 16"; done
