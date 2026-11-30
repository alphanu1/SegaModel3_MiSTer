#!/bin/bash
# run1.sh MODEL SNAP FRAMES OUTDIR [extra]: one replay run of obj/rep_MODEL on SNAP into rep/runs/OUTDIR/SNAP.txt. SNAP:
# cpu140/snap_rep/SNAP.snap (mine: d2r_*, sr2r_*, the play scripts' own loop counters) with my I/O log and census, or
# cpu79/snap/SNAP.snap (d2_*, sr2_*) with cpu79's. cwd rep/ so nothing is written elsewhere
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; B=$A/..; C=$B/cpu79; M=$1; b=$2; F=$3; O=$4; shift 4
mkdir -p $A/rep/runs/$O; cd $A/rep; D=$B/dt2; S=$B/srally2/img
P=$B/cpu140; [ -f $A/snap_rep/$b.snap ] && P=$A; if [ -f $P/snap_rep/$b.snap ]; then SN=$P/snap_rep/$b.snap; IO=$P/snap_rep; KN=$P/sm; else SN=$C/snap/$b.snap; IO=$C/snap; KN=$C/sm; fi
if [[ $b == d2* ]]; then G="--img $D/dt2_sdram.bin --fix8 $D/dt2_sdram.i3.bin --cfg $D/dt2_sdram.i4.bin --io $IO/d2_io.txt --game dt2 --known $KN/d2r_dis.txt"
else G="--img $S/sr2_sdram.bin --fix8 $S/sr2_sdram.i3.bin --cfg $S/sr2_sdram.i4.bin --io $IO/sr2_io.txt --game sr2 --known $KN/sr2r_dis.txt"; fi
source $A/tools/simgate.sh
TMO=5400 runsim $A/rep/runs/$O/$b.txt $A/obj/rep_$M/Vcpurep_tb $G --snap $SN --frames $F --max-cycles $((2500000 + F * 4000000)) "$@"
