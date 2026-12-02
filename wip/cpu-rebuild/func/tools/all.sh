#!/bin/bash
# all.sh: every bench for cf_fpu_units in turn (one sim at a time); logs/all.sum
F=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; T=$F/tools; A=$F/logs/all.sum; : > $A
$T/fpub.sh final 400000 "1 2 3";            echo "== fpub final" >> $A; cat $F/logs/fpub_final.sum >> $A
$T/miter.sh m85 1500000 "1 2 3 4" 85;       echo "== miter 85%" >> $A; cat $F/logs/miter_m85.sum >> $A
$T/miter.sh m100 1000000 "5" 100;           echo "== miter 100%" >> $A; cat $F/logs/miter_m100.sum >> $A
$T/miter.sh m40 1000000 "6" 40;             echo "== miter 40%" >> $A; cat $F/logs/miter_m40.sum >> $A
$T/miter.sh fdp0 300000 "1 2" 85 "" 0;      echo "== miter, divide test off (new unit's order only)" >> $A; cat $F/logs/miter_fdp0.sum >> $A
$T/miter.sh fdpm1 100000 "1" 85 "" -1;      echo "== miter, divide test off, both checked (today's reorders)" >> $A; cat $F/logs/miter_fdpm1.sum >> $A
for f in DOP RSQ ORD LAT; do
  $T/plant.sh fpub $f 20000 16;  echo "== plant fpub $f" >> $A; tail -1 $F/logs/plant_fpub_$f.sum >> $A
  $T/plant.sh miter $f 50000 16; echo "== plant miter $f" >> $A; tail -1 $F/logs/plant_miter_$f.sum >> $A
done
$T/fpub_ref.sh ref 400000 "1";              echo "== fpub, today's ppc_fpu_fast" >> $A; cat $F/logs/fpub_ref.sum >> $A
echo "all done" >> $A
