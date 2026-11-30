#!/bin/bash
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
tools/run1.sh dmp d2r_4302 3 dmp & P1=$!; tools/run1.sh dmp sr2r_5620 3 dmp & P2=$!; wait $P1 $P2; tools/run1.sh dmp d2h_7288 3 dmp
for s in d2r_4302 d2h_7288 sr2r_5620; do echo "$s $(grep -h '^blk:' rep/runs/dmp/$s.txt | cut -c1-330)"; done
