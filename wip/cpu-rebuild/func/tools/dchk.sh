#!/bin/bash
# dchk.sh TAG: every DIFFER of logs/big_TAG.txt explained or not: "today's" when today's core stopped on its own
# assertion (ppc_core.sv 4753) and every list's first difference is at the reference's end (identical up to there)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; T=$1
grep DIFFER $A/logs/big_$T.txt | while read m x s rest; do s=${s%:}; d=$A/runs/big_${T}_$m
  if grep -q 'ppc_core.sv:4753: Assertion failed' $d/s$s.out && ! grep 'first difference' $d/s$s.cmp | grep -vq 'ref (end)'; then echo "$m $s: today's assertion, identical to its end"
  else echo "$m $s: NOT EXPLAINED"; fi; done
