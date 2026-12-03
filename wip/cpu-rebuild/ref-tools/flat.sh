#!/bin/bash
# flat.sh TAG...: diff/lat.py's loops on obj/dtb_TAG (cycles for 8 ops a loop, from 200 and 400 loops)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; R=$A/runs/flat; mkdir -p $R
for t in "$@"; do o="$t:"
  for k in fadds fadd fmuls fmadds lfs_use fadds_stfs fadds_stfd indep ld_use mul_use; do
    for n in 200 400; do python3 $A/diff/lat.py $R/$k$n.img $k $n; c[$n]=$($A/obj/dtb_$t/Vdtb_top $R/$k$n.img $R/$k$n.$t 1 20000000 0 0 0 | grep "instructions," | sed "s/.*instructions, \([0-9]*\) cycles.*/\1/"); done
    o="$o $k $(( (${c[400]} - ${c[200]}) / 200 ))"
  done; echo "$o"; done
