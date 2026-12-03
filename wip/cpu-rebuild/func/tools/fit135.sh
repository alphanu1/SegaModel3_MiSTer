#!/bin/bash
# (cpu-func's copy of cpu-rebuild/tools/fit140.sh: the fit under cpu-func/fits; XMACRO adds macros) (kit copy: the fit and RBF under kit/fits; wp.tcl, sdram_io.tcl, fitsum.py read from sys140) sys140's fit.sh (tc130's, which is r3d75's): a full fit (Quartus 17.0) of $TREE in sm3-builds/sys140/fits/NAME_sSEED,
# release (M3_RELEASE), plus what the tree's qsf sets.
#   fit.sh NAME SEED [--dual] [--keepdb] [--mhz N]
# --mhz N (default 140): the tree's clk_sys must be N MHz (pll_0002.v's outclk_1, Model3.sv's SYS_HZ): checked, not set.
# --dual: sys/sys_dual_sdram.tcl in place of sys/sys_analog.tcl. Under quartus.lock with fewer than three Quartus jobs
# machine-wide. After the flow: wp.tcl, sdram_io.tcl, fitsum.py. The RBF goes to fits/NAME_sSEED_<md5 8>.rbf; db/ and
# incremental_db/ are deleted unless --keepdb.
B=/home/ben/source/Mister_Cores/SegaModel3_MiSTer
Q=/home/ben/intelFPGA_lite/17.0/quartus/bin
A=$B/sm3-builds/sys140; K=$B/sm3-builds/cpu-func; TREE=${TREE:?TREE}
N=$1; SEED=$2; shift 2; DUAL=0; KEEPDB=0; MHZ=140
while [ $# -gt 0 ]; do case $1 in --dual) DUAL=1;; --keepdb) KEEPDB=1;; --mhz) MHZ=$2; shift;; *) echo "unknown $1"; exit 1;; esac; shift; done
D=$K/fits/${N}_s${SEED}
[ -e $D ] && { echo "$D exists"; exit 1; }
mkdir -p $D
rsync -a --exclude "obj_*" --exclude .git --exclude sm3-builds $TREE/ $D/
rm -rf $D/output_files $D/db $D/incremental_db
P=$D/rtl/pll/pll_0002.v
grep -q "output_clock_frequency1(\"$MHZ.000000 MHz\")" $P && grep -q "SYS_HZ = ${MHZ}_000_000" $D/Model3.sv \
  || { echo "tree: clk_sys not $MHZ MHz"; exit 1; }
grep -q "M3_CSPLIT" $D/Model3.qsf && { echo "the split is on in the qsf"; exit 1; }
grep -q "MISTER_DISABLE_AUDIO_FILTER=1" $D/Model3.qsf && cmp -s $D/sys/audio_out.sv $B/sm3-builds/snd/tree/sys/audio_out.sv || { echo "filter patch not as snd"; exit 1; }
grep -q '^#source sys/sys_dual_sdram.tcl' $D/Model3.qsf && grep -q '^source sys/sys_analog.tcl' $D/Model3.qsf || { echo "qsf: not as in the tree"; exit 1; }
if [ $DUAL = 1 ]; then
  sed -i 's|^#source sys/sys_dual_sdram.tcl|source sys/sys_dual_sdram.tcl|; s|^source sys/sys_analog.tcl|#source sys/sys_analog.tcl|' $D/Model3.qsf
  grep -q '^source sys/sys_dual_sdram.tcl' $D/Model3.qsf && grep -q '^#source sys/sys_analog.tcl' $D/Model3.qsf || { echo "qsf --dual"; exit 1; }
fi
sed -i "s/^set_global_assignment -name SEED .*/set_global_assignment -name SEED $SEED/" $D/Model3.qsf
grep -q "^set_global_assignment -name SEED $SEED" $D/Model3.qsf || { echo "no SEED line"; exit 1; }
echo 'set_global_assignment -name VERILOG_MACRO "M3_RELEASE=1"' >> $D/Model3.qsf
for m in $XMACRO; do echo "set_global_assignment -name VERILOG_MACRO \"$m=1\"" >> $D/Model3.qsf; done      # (cpu-func) the probe's own macros
md5sum $D/Model3.qsf $D/Model3.sdc $D/Model3.sv $D/rtl/pll/pll_0002.v > $D/settings.md5
(cd $D && find rtl sys -name "*.sv" -o -name "*.v" | sort | xargs md5sum) > $D/rtl.md5
echo "fit $N seed $SEED dual $DUAL, $MHZ MHz, PLL $(grep -o 'output_clock_frequency[0-8]("[0-9.]* MHz")\|phase_shift[0-8]("[0-9]* ps")' $P | grep -v '"0 MHz"' | tr '\n' ' '); macros: $(grep -o '^set_global_assignment -name VERILOG_MACRO "[A-Z0-9_]*=1"' $D/Model3.qsf | cut -d'"' -f2 | tr '\n' ' ')" > $D/build.txt
n() { ps -eo pid,ppid,stat,comm | awk '$3 !~ /Z/ {c[$1]=$4; p[$1]=$2} END {k=0; for (i in c) if (c[i] ~ /^quartus_(fit|map|sta|asm|sh)$/ && c[p[i]] !~ /^quartus_/) k++; print k}'; }
exec 9>$B/sm3-builds/quartus.lock; while :; do flock 9; [ $(n) -lt 3 ] && break; flock -u 9; sleep 20; done; date +"%T start"
cd $D
( timeout 3h $Q/quartus_sh --flow compile Model3 > flow.log 2>&1 ) 9>&- &
FP=$!; sleep 90; flock -u 9; wait $FP; echo "flow rc $?"
timeout 40m $Q/quartus_sta -t $A/tools/wp.tcl > sta_wp.log 2>&1
timeout 60m $Q/quartus_sta -t $A/tools/sdram_io.tcl > sta_io.log 2>&1
python3 $A/tools/fitsum.py $D > result.txt 2>&1
grep -q "Full Compilation was successful" flow.log && [ -e output_files/Model3.rbf ] && cp output_files/Model3.rbf $K/fits/${N}_s${SEED}_$(md5sum output_files/Model3.rbf | cut -c1-8).rbf
rm -rf incremental_db; [ $KEEPDB = 1 ] || rm -rf db
date +"%T done"; echo done > done.txt
