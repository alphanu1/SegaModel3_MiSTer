#!/bin/bash
# files.sh TREE: the replay bench's RTL list from TREE
T=$1
echo $T/rtl/cpu/ppc_pkg.sv $T/rtl/cpu/ppc_fpu_pkg.sv $T/rtl/cpu/ppc_decode.sv $T/rtl/cpu/ppc_alu.sv \
 $T/rtl/cpu/ppc_muldiv.sv $T/rtl/cpu/ppc_regfile.sv $T/rtl/cpu/ppc_fpregfile.sv $T/rtl/cpu/ppc_fetchq.sv \
 $T/rtl/cpu/ppc_fpu_lzc.sv $T/rtl/cpu/ppc_fpu_fma.sv $T/rtl/cpu/ppc_fpu_div.sv $T/rtl/cpu/ppc_fpu_misc.sv \
 $T/rtl/cpu/ppc_fpu_ldst.sv $T/rtl/cpu/ppc_fpu_fpscr.sv $T/rtl/cpu/ppc_fpu.sv $T/rtl/cpu/ppc_fpu_sfma.sv \
 $T/rtl/cpu/ppc_fpu_rsqe.sv $T/rtl/cpu/ppc_fpu_fast.sv $T/rtl/cpu/ppc_pdec.sv $T/rtl/cpu/ppc_pdw.sv $T/rtl/cpu/ppc_btb.sv $T/rtl/cpu/ppc_core.sv \
 $T/rtl/cpu/ppc_cache_pkg.sv $T/rtl/cpu/ppc_cache_ram.sv $T/rtl/cpu/ppc_icache.sv $T/rtl/cpu/ppc_dcache.sv $T/rtl/cpu/ppc_cpu.sv \
 $T/rtl/sys/m3_bus.sv $T/rtl/io/m3_scripts.sv $T/rtl/sys/m3_sdr_port.sv $T/rtl/mem/m2_sdram.sv $T/rtl/mem/m3_sdr_cal.sv $T/rtl/sys/m3_sdr2.sv \
 $T/rtl/dbg/m3_frame_busy.sv $T/rtl/video/m2_video_timing.sv
