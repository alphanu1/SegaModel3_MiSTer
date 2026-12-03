#!/bin/bash
# the round's pieces apart on the replays at 200 MHz: c3e = c3 with NOSLOT and MC2 (the issue side alone: must be b1's to the
# cycle), c3s = c3 with MC2 (the issue side and the store slot, the multiply as b1's)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; cd $A
export IP=$A/rtl/frz/ipipe_c3.sv FX=$A/rtl/frz/cf_fpx_c3.sv
tools/rbuild.sh new c3e 200000000 +define+PROF -CFLAGS -DCPUREP_PROF +define+NOSLOT +define+MC2
tools/rbuild.sh new c3s 200000000 +define+PROF -CFLAGS -DCPUREP_PROF +define+MC2
TMO=9000 tools/run1.sh c3e d2r_4302 4 c3e & TMO=9000 tools/run1.sh c3e sr2r_5620 6 c3e & TMO=9000 tools/run1.sh c3s d2r_4302 4 c3s & TMO=9000 tools/run1.sh c3s sr2r_5620 6 c3s & wait
for t in c3e c3s; do for g in d2r_4302 sr2r_5620; do python3 tools/acct.py runs/$t/$g.txt runs/h_rr200/$g.txt > logs/acct_${t}_$g.txt 2>&1; echo "$t $g: $(head -1 logs/acct_${t}_$g.txt)"; done; done
echo done
