#!/bin/bash
# pxrun.sh: map-only pricing runs, one after another (stubbed copies of cf_fpx: never simulated; a5: SPRG0-3 as a memory)
cd /home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func/area
for n in nohold nofwd norr; do ./amap.sh px_$n rtl/frz/ipipe_f27.sv area/px/cf_fpx_$n.sv rtl/cf_fpu_units.sv > px_$n.log 2>&1; done
./amap.sh a5 rtl/frz/ipipe_a5.sv rtl/frz/cf_fpx_a1.sv rtl/cf_fpu_units.sv > a5.log 2>&1
for n in a1 px_nohold px_nofwd px_norr a5; do echo "$n: $(grep -c '^cyclonev_lcell_comb' $n/cpu.vqm) LUT cells, $(grep -c '^dffeas' $n/cpu.vqm) registers, $(grep -c '^cyclonev_mlab_cell' $n/cpu.vqm) MLAB cells"; done
