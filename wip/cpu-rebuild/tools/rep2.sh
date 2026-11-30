#!/bin/bash
# rep2.sh MODEL [extra]: both replay snapshots (5 frames) of obj/rep_MODEL into rep/runs/MODEL, two sims at once
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; M=$1; shift
$A/tools/run1.sh $M d2r_4302 5 $M "$@" & P1=$!
$A/tools/run1.sh $M sr2r_5620 5 $M "$@" & P2=$!
wait $P1 $P2
python3 $A/tools/repsum.py $A/rep/runs/$M
