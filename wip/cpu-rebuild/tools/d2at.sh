#!/bin/bash
# d2at.sh HZ: Daytona 2's race snapshot on main and on the direction table at a bench clock of HZ (both builds, then both runs)
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild; H=$1; M=$((H/1000000)); cd $A
tools/rbuild.sh base$M main -GCLK_HZ=$H; tools/rbuild.sh dir$M wt/dir +define+M3_DIRN=1024 -GCLK_HZ=$H
tools/run1.sh base$M d2r_4302 5 base$M & P1=$!; tools/run1.sh dir$M d2r_4302 5 dir$M & P2=$!; wait $P1 $P2
python3 tools/repsum.py rep/runs/dir$M rep/runs/base$M
