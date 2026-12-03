#!/bin/bash
# planted faults on c3 (rtl/ipipe_c.sv = frz/ipipe_c3.sv + MC3C's plant; rtl/cf_fpx_c.sv = frz/cf_fpx_c3.sv), three chains
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; cd $A
export IP=$A/rtl/ipipe_c.sv FX=$A/rtl/cf_fpx_c.sv
( diff/plant3.sh "CWT_BREAK CFS_BREAK FBY_BREAK APD_BREAK BWW_BREAK" 17001 16 fpchk x; diff/plant3.sh "CWT_BREAK CFS_BREAK" 17001 16 all x ) > ../cpu-ref/logs/plc3_a.log 2>&1 &
( diff/plant3.sh "SLW_BREAK SLB_BREAK SLC_BREAK" 17001 16 all y; diff/plant3.sh "FSW_BREAK BWP_BREAK" 17001 16 all y ) > ../cpu-ref/logs/plc3_b.log 2>&1 &
( diff/plant3.sh "MC3C_BREAK" 17001 16 int z; diff/plant3.sh "ASV_BREAK FCR_BREAK FST_BREAK AQS_BREAK" 17001 16 fpchk z ) > ../cpu-ref/logs/plc3_c.log 2>&1 &
wait; echo done
