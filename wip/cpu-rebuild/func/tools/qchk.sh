#!/bin/bash
# qchk.sh TAG BASE [MIXES] [FROM] [N]: the quick check of a zero-cycle step: N programs (default 4) of each mix from FROM
# (default 17001) on obj/dtb_TAG, compared with today's core and, cycle for cycle, with BASE's run of the same program in
# runs/big_BASE_<mix> (the proof round's). Prints one line a program and a total; logs/qchk_TAG.txt.
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; T=$1; B=$2; MX=${3:-"fpchk all sys int"}; F=${4:-17001}; N=${5:-4}
L=$A/logs/qchk_$T.txt; : > $L
one() { m=$1; for s in $(seq $F $((F + N - 1))); do
  r=$(TO=600 NT=$T DD=q_${T}_$m $A/diff/run.sh $s 3000 $m 2>&1 | tail -1)
  c=$(grep -o '\.new: [0-9]* instructions, [0-9]* cycles' $A/runs/q_${T}_$m/s$s.out | awk '{print $4}')
  b=$(grep -o '\.new: [0-9]* instructions, [0-9]* cycles' $A/runs/big_${B}_$m/s$s.out 2>/dev/null | awk '{print $4}')
  echo "$m $s: ${r#seed $s: } | cycles $c, $B $b $( [ "$c" = "$b" ] && echo equal || echo DIFFER)" >> $L; done; }
for m in $MX; do one $m & done; wait
echo "$(grep -c 'SAME.*equal$' $L) of $(wc -l < $L) SAME and equal to $B to the cycle" >> $L; cat $L
