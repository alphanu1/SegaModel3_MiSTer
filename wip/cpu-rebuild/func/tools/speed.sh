#!/bin/bash
# speed.sh TAG RTL [FX]: the replay part of proof.sh alone: the pipeline file RTL built with the profile counters at 200
# and 135 MHz, Daytona 2 (4 frames) and Sega Rally 2 (6) on each, the accounting against today's core at 200 (runs/h_rr200)
# and at 140 (runs/rr140), each frame's Real3D hash against today's; logs/speed_TAG.txt
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; cd $A; T=$1; export IP=$A/$2; [ -n "$3" ] && export FX=$A/$3
P=logs/speed_$T.txt; echo "speed of $T: $2 $(md5sum $2 | cut -c1-8) ${FX:+fpx $3 }$(date +%F\ %T)" > $P
tools/rbuild.sh new $T 200000000 +define+PROF -CFLAGS -DCPUREP_PROF >> $P 2>&1; tools/rbuild.sh new ${T}_135 135000000 +define+PROF -CFLAGS -DCPUREP_PROF >> $P 2>&1
TMO=9000 tools/run1.sh $T d2r_4302 4 $T & TMO=9000 tools/run1.sh $T sr2r_5620 6 $T & TMO=9000 tools/run1.sh ${T}_135 d2r_4302 4 ${T}_135 & TMO=9000 tools/run1.sh ${T}_135 sr2r_5620 6 ${T}_135 & wait
for g in d2r_4302 sr2r_5620; do
  python3 tools/acct.py runs/$T/$g.txt runs/h_rr200/$g.txt > logs/acct_${T}_$g.txt 2>&1; python3 tools/acct.py runs/${T}_135/$g.txt runs/rr140/$g.txt > logs/acct_${T}_135_$g.txt 2>&1
  echo "$g at 200: $(head -1 logs/acct_${T}_$g.txt)" >> $P; echo "$g new at 135 against today's at 140: $(head -1 logs/acct_${T}_135_$g.txt)" >> $P
  for r in "$T h_rr200" "${T}_135 rr140"; do set -- $r
    echo "$g $1 Real3D hashes against $2: $(paste -d' ' <(grep '^frame [0-9]' runs/$1/$g.txt | awk '{print $17}') <(grep '^frame [0-9]' runs/$2/$g.txt | awk '{print $17}') | awk 'NF == 2 {n++; if ($1 == $2) s++} END {print s + 0 " of " n " frames identical"}')" >> $P
  done
  grep -E "Fatal|\\\$fatal|Assertion" runs/$T/$g.txt runs/${T}_135/$g.txt | head -3 >> $P
done
echo "speed done $(date +%T)" >> $P
