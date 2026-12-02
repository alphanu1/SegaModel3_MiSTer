#!/bin/bash
# full89b.sh: v89b's whole bench (full85.sh with v89's planted faults and the carried ones), then the latency loops against v85's
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
tools/lat75.sh 89b > logs/lat75_v89b.txt 2>&1; diff logs/lat75_v85.txt logs/lat75_v89b.txt > logs/lat89b_diff.txt; echo "latency diff lines: $(wc -l < logs/lat89b_diff.txt)"
FL="SWL_BREAK SWO_BREAK SWD_BREAK TGR_BREAK SWB_BREAK M2X_BREAK WBX_BREAK YGR_BREAK RFW_BREAK FMS_BREAK FBS_BREAK RAW_BREAK RSC_BREAK RST_BREAK ISB_BREAK IC2_BREAK MDC_BREAK IMF_BREAK MKU_BREAK" tools/full85.sh 89b
