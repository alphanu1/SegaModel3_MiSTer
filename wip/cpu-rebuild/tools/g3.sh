#!/bin/bash
# g3.sh FIT [SDC [TAG]]: the gate's reading of a kept database (tools/probe2.tcl), one TimeQuest run under the Quartus lock.
# With SDC, the fit folder's Model3.sdc is replaced by it for the run and put back after (the fit's own stays as
# Model3.sdc.fit while the run lasts); the project's other SDC files are read as always.
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild
cd $A/fits/$1 || exit 1
[ -d db ] || { echo "$1: no database"; exit 1; }
T=${3:-g3}
if [ -n "$2" ]; then [ -e Model3.sdc.fit ] && { echo "$1: Model3.sdc.fit exists"; exit 1; }; cp -p Model3.sdc Model3.sdc.fit; cp $2 Model3.sdc; fi
flock $A/../quartus.lock /home/ben/intelFPGA_lite/17.0/quartus/bin/quartus_sta -t $A/tools/probe2.tcl - $T > ${T}_sta.log 2>&1
if [ -n "$2" ]; then cp -p Model3.sdc.fit Model3.sdc && rm Model3.sdc.fit; md5sum -c --quiet <(grep Model3.sdc settings.md5) || echo "$1: Model3.sdc not as fitted"; fi
echo "== $1 ($T; sdc ${2:-as fitted})"; cat $T.txt
