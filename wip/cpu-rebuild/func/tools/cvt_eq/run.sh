#!/bin/bash
# run.sh NEW [OLD] [DEFINES]: cf_fpu_cvt of NEW (a cf_fpu_units file) against OLD's (default rtl/frz/cf_fpu_units_c6.sv)
# for 4,000,000 random ops (frsp / fctiw / fctiwz, every FPSCR control, exponents uniform over all 2048, fractions random
# with their ends), result, flags and the single bit compared every cycle.
A=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func; D=$A/tools/cvt_eq; NEW=$1; OLD=${2:-$A/rtl/frz/cf_fpu_units_c6.sv}
sed -n '/^module cf_fpu_cvt/,/^endmodule/p' $OLD | sed 's/^module cf_fpu_cvt/module cvt_old/' > $D/old.sv
sed -n '/^module cf_fpu_cvt/,/^endmodule/p' $NEW | sed 's/^module cf_fpu_cvt/module cvt_new/' > $D/new.sv
cat > $D/tb.sv <<'V'
module cvt_tb;
  import ppc_fpu_pkg::*;
  logic clk = 0, rst = 1, v; fma_op_t op; logic [7:0] ctl; logic [63:0] b; logic [5:0] tg;
  logic vo, vn, so, sn; logic [5:0] to, tn; logic [63:0] ro, rn; fpu_flags_t fo, fn;
  cvt_old #(.TAGW(6)) uo (.clk, .rst, .in_valid(v), .in_op(op), .in_ctl(ctl), .in_b(b), .in_tag(tg), .o_valid(vo), .o_tag(to), .o_res(ro), .o_flags(fo), .o_sv(so));
  cvt_new #(.TAGW(6)) un (.clk, .rst, .in_valid(v), .in_op(op), .in_ctl(ctl), .in_b(b), .in_tag(tg), .o_valid(vn), .o_tag(tn), .o_res(rn), .o_flags(fn), .o_sv(sn));
  int bad = 0, n = 0, r;
  initial begin
    for (int i = 0; i < 4000010; i++) begin
      r = $urandom % 3; op = (r == 0) ? FMA_RSP : (r == 1) ? FMA_CTIW : FMA_CTIWZ;
      v = ($urandom % 8) != 0; ctl = 8'($urandom); tg = 6'($urandom);
      b[63] = $urandom & 1; b[62:52] = ($urandom % 4 == 0) ? 11'(860 + $urandom % 300) : 11'($urandom);
      r = $urandom % 16; b[51:0] = (r == 0) ? 52'd0 : (r == 1) ? {52{1'b1}} : (r == 2) ? {23'($urandom), 29'd0} : (r == 3) ? {23'($urandom), 29'h1FFFFFFF} : {20'($urandom), $urandom};
      if (i == 4) rst = 0;
      #1 clk = 1; #1 clk = 0;
      if (!rst) begin n++;
        if ({vo, so, to, ro, fo} != {vn, sn, tn, rn, fn}) begin bad++; if (bad < 5) $display("MISMATCH %0d: %b %016x %x against %b %016x %x", i, vn, rn, fn, vo, ro, fo); end
      end
    end
    $display("cvt_eq: %0d of %0d cycles differ", bad, n); $finish;
  end
endmodule
V
P=/home/ben/source/Mister_Cores/SegaModel3_MiSTer/rtl/cpu
rm -rf $D/obj; flock $A/../verilator.lock systemd-run --user --scope -q -p MemoryMax=4G verilator --binary -Wno-fatal -Wno-lint -Wno-WIDTHEXPAND -Wno-WIDTHTRUNC $3 --top-module cvt_tb --Mdir $D/obj $P/ppc_fpu_pkg.sv $D/old.sv $D/new.sv $D/tb.sv > $D/build.log 2>&1 || { tail -20 $D/build.log; exit 1; }
$D/obj/Vcvt_tb | grep -v '^-'; rm -rf $D/obj
