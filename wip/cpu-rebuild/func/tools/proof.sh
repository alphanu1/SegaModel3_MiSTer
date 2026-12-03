#!/bin/bash
# proof.sh TAG RTL FROM [FX]: the whole proof round of one pipeline file (RTL, a path under cpu-func), every part's result in
# logs/proof_TAG.txt:
#   1. the differential bench against today's core (diff/big2.sh: 1,300 programs, every mix), seeds from FROM;
#   2. tb75's memory-port sets (tools/fullbus.sh) and the BUS = 0 sets against v89c's cycle counts (tools/full.sh);
#   3. the latency loops (diff/ulat.sh, diff/lat.py's loops through it);
#   4. the replays with the profile counters at 200 MHz and 135 MHz (runs/TAG, runs/TAG_135), the accounting against
#      today's core (runs/h_rr200, runs/rr140) and each frame's Real3D hash against today's.
# FX: another cf_fpx file. Verilator builds queue on verilator.lock; the three parts run side by side.
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; cd $A; T=$1; RL=$2; FROM=$3; export IP=$A/$RL; [ -n "$4" ] && export FX=$A/$4
P=logs/proof_$T.txt; echo "proof of $T: $RL $(md5sum $RL | cut -c1-8) ${FX:+fpx $4 }$(date +%F\ %T)" > $P
diff/build.sh new $T >> $P 2>&1 || exit 1
( diff/big2.sh $T $FROM 200; echo "== differential (logs/big_$T.txt)" >> $P; cat logs/big_$T.txt >> $P
  echo "== latency loops" >> $P; diff/ulat.sh $T >> $P 2>&1 ) &
( tools/full.sh $T $RL > logs/full_$T.txt 2>&1; echo "== tb75 (logs/full_$T.txt)" >> $P; grep -E "^_|^[a-z]+: PASS" logs/full_$T.txt >> $P ) &
( tools/rbuild.sh new $T 200000000 +define+PROF -CFLAGS -DCPUREP_PROF > /dev/null 2>&1; tools/rbuild.sh new ${T}_135 135000000 +define+PROF -CFLAGS -DCPUREP_PROF > /dev/null 2>&1
  TMO=9000 tools/run1.sh $T d2r_4302 4 $T & TMO=9000 tools/run1.sh $T sr2r_5620 6 $T & TMO=9000 tools/run1.sh ${T}_135 d2r_4302 4 ${T}_135 & TMO=9000 tools/run1.sh ${T}_135 sr2r_5620 6 ${T}_135 & wait
  echo "== replays" >> $P
  for g in d2r_4302 sr2r_5620; do
    python3 tools/acct.py runs/$T/$g.txt runs/h_rr200/$g.txt > logs/acct_${T}_$g.txt 2>&1; python3 tools/acct.py runs/${T}_135/$g.txt runs/rr140/$g.txt > logs/acct_${T}_135_$g.txt 2>&1
    echo "$g at 200: $(head -1 logs/acct_${T}_$g.txt)" >> $P; echo "$g new at 135 against today's at 140: $(head -1 logs/acct_${T}_135_$g.txt)" >> $P
    for r in "$T h_rr200" "${T}_135 rr140"; do set -- $r
      echo "$g $1 Real3D hashes against $2: $(paste -d' ' <(grep '^frame [0-9]' runs/$1/$g.txt | awk '{print $17}') <(grep '^frame [0-9]' runs/$2/$g.txt | awk '{print $17}') | awk 'NF == 2 {n++; if ($1 == $2) s++} END {print s + 0 " of " n " frames identical"}')" >> $P
    done
  done ) &
wait; echo "proof done $(date +%T)" >> $P
