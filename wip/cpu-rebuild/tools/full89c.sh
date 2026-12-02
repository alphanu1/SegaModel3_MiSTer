#!/bin/bash
# full89c.sh: v89c's whole bench (full85.sh with v89c's planted faults, v89's and the carried ones), then the latency loops against v85's
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
tools/lat75.sh 89c > logs/lat75_v89c.txt 2>&1; diff logs/lat75_v85.txt logs/lat75_v89c.txt > logs/lat89c_diff.txt; echo "latency diff lines: $(wc -l < logs/lat89c_diff.txt)"
FL="EXM_BREAK FLC_BREAK OMY_BREAK HSP_BREAK SWL_BREAK SWO_BREAK SWD_BREAK TGR_BREAK M2X_BREAK WBX_BREAK YGR_BREAK RFW_BREAK FMS_BREAK FBS_BREAK RAW_BREAK RSC_BREAK RST_BREAK ISB_BREAK IC2_BREAK MDC_BREAK IMF_BREAK MKU_BREAK" tools/full85.sh 89c
