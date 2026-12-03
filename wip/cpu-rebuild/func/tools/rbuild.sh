#!/bin/bash
# rbuild.sh ref|new TAG HZ [verilator args]: the board-like replay bench (rep/, cpu-rebuild's bench_brd with the CPU chosen) of
# today's ppc_cpu or cf_cpu at a bench clock of HZ, with main's system RTL (read in place), into obj/rep_TAG
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; M=$A/../..; K=$1; T=$2; H=$3; shift 3; O=$A/obj/rep_$T; C=$M/rtl/cpu
S="$M/rtl/sys/m3_bus.sv $M/rtl/io/m3_scripts.sv $M/rtl/sys/m3_sdr_port.sv $M/rtl/mem/m2_sdram.sv $M/rtl/mem/m3_sdr_cal.sv $M/rtl/sys/m3_sdr2.sv
   $M/rtl/dbg/m3_frame_busy.sv $M/rtl/video/m2_video_timing.sv $M/rtl/mem/m3_sdr_opipe.sv"
if [ $K = ref ]; then
  F="$C/ppc_pkg.sv $C/ppc_fpu_pkg.sv $C/ppc_decode.sv $C/ppc_alu.sv $C/ppc_muldiv.sv $C/ppc_regfile.sv $C/ppc_fpregfile.sv $C/ppc_fetchq.sv
     $C/ppc_fpu_lzc.sv $C/ppc_fpu_fma.sv $C/ppc_fpu_div.sv $C/ppc_fpu_misc.sv $C/ppc_fpu_ldst.sv $C/ppc_fpu_fpscr.sv $C/ppc_fpu.sv $C/ppc_fpu_sfma.sv
     $C/ppc_fpu_rsqe.sv $C/ppc_fpu_fast.sv $C/ppc_pdec.sv $C/ppc_pdw.sv $C/ppc_btb.sv $C/ppc_core.sv $C/ppc_cache_pkg.sv $C/ppc_cache_ram.sv
     $C/ppc_icache.sv $C/ppc_dcache.sv $C/ppc_cpu.sv"; D=""; V=$A/rep/pub.vlt
else
  R=$A/rtl
  F="$C/ppc_cache_pkg.sv $C/ppc_fpu_pkg.sv ${IP:-$R/ipipe.sv} $R/cf_cpu.sv ${FX:-$R/cf_fpx.sv} ${UN:-$R/cf_fpu_units.sv} ${FM:-$R/cf_fpu_fma.sv} $R/cf_fpu_sfn5.sv $R/cf_fpu_pre.sv
     $C/ppc_fpregfile.sv $C/ppc_fpu_misc.sv $C/ppc_fpu_fpscr.sv $C/ppc_fpu_ldst.sv $C/ppc_fpu_div.sv $C/ppc_fpu_rsqe.sv $C/ppc_fpu_lzc.sv
     $A/../cpu-rebuild/tree/rtl/cpu/ppc_regfile.sv"; D="+define+CPU_NEW +define+CF_FP -CFLAGS -DCPU_NEW"; V=$A/rep/pub_new.vlt
fi
rm -rf $O; mkdir -p $O
timeout 90m flock $A/../verilator.lock systemd-run --user --scope -q -p MemoryMax=7G \
  verilator --cc --exe --build -j 6 -O3 -Wno-fatal -Wno-UNUSEDSIGNAL -Wno-DECLFILENAME -Wno-PINCONNECTEMPTY -Wno-WIDTHEXPAND -Wno-WIDTHTRUNC -Wno-TIMESCALEMOD -Wno-MULTIDRIVEN \
  +define+M3_STEP2_BUS=1 +define+M3_STEP2_TEX=1 +define+M3_DMAFAST=1 +define+M3_R3B=1 $D --x-assign fast --x-initial fast --threads 1 --top-module cpurep_tb -GCLK_HZ=$H "$@" \
  -CFLAGS "-O2 -std=c++17 -DCPUREP_HZ=${H}LL" --Mdir $O $V $F $S $A/rep/cpurep_tb.sv $A/rep/tb_cpurep.cpp > $O.log 2>&1 \
  || { echo "$T build failed"; grep -E "%Error|error:" $O.log | head; exit 1; }
rm -f $O/*.o $O/*.d; echo "$T built"
