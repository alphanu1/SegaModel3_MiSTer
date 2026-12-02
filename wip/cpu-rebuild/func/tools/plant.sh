#!/bin/bash
# plant.sh BENCH FAULT [OPS] [RUNS]: one planted fault (CF_<FAULT>_BREAK, with CF_NOCHK so that cf_fpu_units' own
# schedule check is out) through the unit bench (BENCH = fpub) or the miter (BENCH = miter), seeds 1 ... RUNS;
# logs/plant_BENCH_FAULT[_TAG].sum: one line a run and the count of runs that failed. NOSTOP=1: the units' own $error
# checks (cf_fpu_fma's result port clash) do not stop the run (+verilator+error+limit), so only the benches' checks count.
F=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; b=$1; f=$2; N=${3:-20000}; K=${4:-16}
S=$(seq -s " " 1 $K); VD="+define+CF_${f}_BREAK +define+CF_NOCHK"; X=""
[ "$NOSTOP" = 1 ] && { export XARG="+verilator+error+limit+100000000"; X=_ns; }
if [ "$b" = fpub ]; then $F/tools/fpub.sh p_$f$X $N "$S" "$VD"; T=$F/logs/fpub_p_$f$X.sum
else $F/tools/miter.sh p_$f$X $N "$S" 85 "$VD"; T=$F/logs/miter_p_$f$X.sum; fi
O=$F/logs/plant_${b}_$f$X.sum; cp $T $O
echo "caught: $(grep -c "^s[0-9]* rc [^0]" $O) of $K runs" >> $O
