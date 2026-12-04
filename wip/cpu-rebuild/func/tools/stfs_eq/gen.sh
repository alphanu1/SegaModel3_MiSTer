#!/bin/bash
# gen.sh [FX] [DEFINES]: stfs_f out of cf_fpx (FX, default rtl/cf_fpx_c.sv) against ppc_fpu_ldst's stfs: every exponent with
# 2,000 random fractions and signs, plus the fraction's ends (0, 1, all ones), on Verilator. Prints the mismatches' count.
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; FX=${1:-$A/rtl/cf_fpx_c.sv}; D=$A/tools/stfs_eq
{ echo 'module stfs_tb;'
  sed -n '/function automatic logic \[31:0\] stfs_f/,/endfunction/p' $FX
  cat <<'V'
  logic [63:0] d; logic [31:0] w; int bad = 0, n = 0;
  ppc_fpu_ldst #(.PIPE(1'b0)) u (.clk(1'b0), .lfs_word(32'd0), .lfs_dbl(), .stfs_dbl(d), .stfs_en(1'b1), .stfs_word(w));
  initial begin
    for (int e = 0; e < 2048; e++) for (int r = 0; r < 2003; r++) begin
      d[63] = $urandom & 1; d[62:52] = 11'(e);
      d[51:0] = (r == 0) ? 52'd0 : (r == 1) ? 52'd1 : (r == 2) ? {52{1'b1}} : {20'($urandom), $urandom};
      #1; n++;
      if (stfs_f(d) != w) begin bad++; if (bad < 5) $display("MISMATCH %016x: %08x against %08x", d, stfs_f(d), w); end
    end
    $display("stfs_eq: %0d of %0d differ", bad, n); $finish;
  end
endmodule
V
} > $D/stfs_tb.sv
rm -rf $D/obj; flock $A/../verilator.lock systemd-run --user --scope -q -p MemoryMax=4G verilator --binary -Wno-fatal -Wno-lint -Wno-WIDTHEXPAND -Wno-WIDTHTRUNC $2 --top-module stfs_tb --Mdir $D/obj $D/stfs_tb.sv /home/ben/source/Mister_Cores/SegaModel3_MiSTer/rtl/cpu/ppc_fpu_lzc.sv /home/ben/source/Mister_Cores/SegaModel3_MiSTer/rtl/cpu/ppc_fpu_ldst.sv > $D/build.log 2>&1 || { tail -20 $D/build.log; exit 1; }
$D/obj/Vstfs_tb; rm -rf $D/obj
