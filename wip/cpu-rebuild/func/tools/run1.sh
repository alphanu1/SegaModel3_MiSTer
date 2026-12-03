#!/bin/bash
# run1.sh TAG SNAP FRAMES OUTDIR [extra]: one replay run of obj/rep_TAG on SNAP (cpu-rebuild's or cpu140's snapshots, read in
# place: ROM-derived, they stay there) into runs/OUTDIR/SNAP.txt
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; B=$A/..; M=$1; b=$2; F=$3; O=$4; shift 4
mkdir -p $A/runs/$O; cd $A/runs; D=$B/dt2; S=$B/srally2/img
P=$B/cpu140; [ -f $B/cpu-rebuild/snap_rep/$b.snap ] && P=$B/cpu-rebuild
SN=$P/snap_rep/$b.snap; IO=$P/snap_rep; KN=$P/sm
if [[ $b == d2h* ]]; then G="--img $D/dt2_sdram.bin --fix8 $D/dt2_sdram.i3.bin --cfg $D/dt2_sdram.i4.bin --io $IO/d2h_io.txt --game dt2 --known $KN/d2h_dis.txt"
elif [[ $b == d2* ]]; then G="--img $D/dt2_sdram.bin --fix8 $D/dt2_sdram.i3.bin --cfg $D/dt2_sdram.i4.bin --io $IO/d2_io.txt --game dt2 --known $KN/d2r_dis.txt"
else G="--img $S/sr2_sdram.bin --fix8 $S/sr2_sdram.i3.bin --cfg $S/sr2_sdram.i4.bin --io $IO/sr2_io.txt --game sr2 --known $KN/sr2r_dis.txt"; fi
timeout ${TMO:-5400} systemd-run --user --scope -q -p MemoryMax=7G nice $A/obj/rep_$M/Vcpurep_tb $G --snap $SN --frames $F --max-cycles $((2500000 + F * 4000000)) "$@" > $A/runs/$O/$b.txt 2>&1
