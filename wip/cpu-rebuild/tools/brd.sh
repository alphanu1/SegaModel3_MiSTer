#!/bin/bash
# brd.sh TAG TREE HZ [verilator args]: the board-like replay bench (rep/bench_brd) of TREE at a bench clock of HZ, both snapshots
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A; T=$1; R=$2; H=$3; shift 3
EXTRA_SV=$A/main/rtl/mem/m3_sdr_opipe.sv tools/rbuild_brd.sh $T $R -GCLK_HZ=$H "$@" || exit 1
tools/run1.sh $T d2r_4302 5 $T & P1=$!; tools/run1.sh $T sr2r_5620 5 $T & P2=$!; wait $P1 $P2
python3 tools/repsum.py rep/runs/$T; grep -h "^lat " rep/runs/$T/d2r_4302.txt | cut -c1-260
rm -rf obj/rep_$T
