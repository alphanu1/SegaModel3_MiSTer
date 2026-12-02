#!/bin/bash
# fpbn.sh: tb_fpu (MC + PRE) on wt/dmcbn (the double unit with frB's normalise bit made ahead, NOTES 199), seeds 1-3, then the
# planted BN (ctl[5] left out of the bit) on seed 1; then the same seeds on wt/dmc for the counts
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
tools/fpub.sh $A/wt/dmcbn bn "-GMC=1 -GPRE=1"
tools/fpub.sh $A/wt/dmcbn bnb "-GMC=1 -GPRE=1" 400000 "1 2" "+define+BN_BREAK"
tools/fpub.sh $A/wt/dmc bnref "-GMC=1 -GPRE=1"
