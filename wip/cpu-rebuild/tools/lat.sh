#!/bin/bash
# lat.sh: the fill latency probe on main at bench clocks of 130 and 140 MHz, Daytona 2's race (4 frames)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; cd $A
tools/rbuild_lat.sh lat130 main && tools/rbuild_lat.sh lat140 main -GCLK_HZ=140000000 || exit 1
tools/run1.sh lat130 d2r_4302 4 lat130 & P1=$!; tools/run1.sh lat140 d2r_4302 4 lat140 & P2=$!; wait $P1 $P2
grep -h -A1 "^lat \|^frame 2\|^frame 3" rep/runs/lat130/d2r_4302.txt rep/runs/lat140/d2r_4302.txt | cut -c1-330
