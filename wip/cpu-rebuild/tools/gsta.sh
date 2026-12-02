#!/bin/bash
# gsta.sh FIT SCRIPT: run a quartus_sta script in a kept fit's folder while holding quartus.lock, started only with fewer than
# three Quartus jobs running (so the count never passes three, and no fit starts while it runs)
B=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds; A=$B/cpu-rebuild; Q=/home/ben/intelFPGA_lite/17.0/quartus/bin
n() { ps -eo pid,ppid,stat,comm | awk '$3 !~ /Z/ {c[$1]=$4; p[$1]=$2} END {k=0; for (i in c) if (c[i] ~ /^quartus_(fit|map|sta|asm|sh)$/ && c[p[i]] !~ /^quartus_/) k++; print k}'; }
exec 9>$B/quartus.lock; while :; do flock 9; [ $(n) -lt 3 ] && break; flock -u 9; sleep 20; done
cd $A/fits/$1 && systemd-run --user --scope -q -p MemoryMax=7G $Q/quartus_sta -t $A/tools/$2 > ${2%.tcl}.log 2>&1
flock -u 9
