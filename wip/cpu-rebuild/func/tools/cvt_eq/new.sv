module cvt_new
  import ppc_fpu_pkg::*;
#(
  parameter int TAGW = 6
) (
  input  logic            clk,
  input  logic            rst,
  input  logic            in_valid,
  input  fma_op_t         in_op,      // FMA_RSP, FMA_CTIW, FMA_CTIWZ
  input  logic [7:0]      in_ctl,     // FPSCR[24:31]: VE OE UE ZE XE NI RN
  input  logic [63:0]     in_b,
  input  logic [TAGW-1:0] in_tag,
  output logic            o_valid,
  output logic [TAGW-1:0] o_tag,
  output logic [63:0]     o_res,
  output fpu_flags_t      o_flags,
  output logic            o_sv        // (c1) o_res is a single value
);
  // ------------------------------------------------------------------ S1
  wire        s1  = in_b[63];
  wire [10:0] e1v = in_b[62:52];
  wire [51:0] f1v = in_b[51:0];
  wire        e0  = e1v == 11'd0;
  wire        eo  = e1v == 11'h7FF;
  wire        fz  = f1v == 52'd0;
  wire        rsp = in_op == FMA_RSP;
  // fctiw: x = m * 2^(e - 1075); the integer is m >> (1075 - e). e < 1012 (or a denormal): shift 63, everything sticky
  wire [11:0] rsw = 12'd1075 - {1'b0, e1v};
  wire [5:0]  rs1 = (e1v < 11'd1012) ? 6'd63 : rsw[5:0];
  wire        big1 = e1v >= 11'd1055;                  // |x| >= 2^32 (finite): out of range whatever the rounding
  // frsp: E = e - 1023 < -126 is tiny; its LSB moves up from bit 29 by -126 - E: P = 926 - e
  wire        tny1 = e1v < 11'd897;                    // (a denormal too)
  wire [11:0] plw  = 12'd926 - {1'b0, e1v};
  wire [5:0]  p1   = !tny1 ? 6'd29 : (e1v <= 11'd872) ? 6'd54 : plw[5:0];
  typedef struct packed {
    logic            v, rsp, cvz, s, nan, snan, inf, zero, tny, big, ve, oe, ni;
    logic [1:0]      rn;
    logic [10:0]     e;
    logic [52:0]     m;
    logic [5:0]      rs, p;
    logic [TAGW-1:0] tag;
  } c1_t;
  c1_t c1;
  always_ff @(posedge clk) begin
    c1.v    <= !rst && in_valid;
    c1.rsp  <= rsp;
    c1.cvz  <= in_op == FMA_CTIWZ;
    c1.s    <= s1;
    c1.nan  <= eo && !fz;
    c1.snan <= eo && !fz && !f1v[51];
    c1.inf  <= eo && fz;
    c1.zero <= e0 && fz;
    c1.tny  <= tny1;
    c1.big  <= big1;
    c1.ve   <= in_ctl[7];
    c1.oe   <= in_ctl[6];
    c1.ni   <= in_ctl[2];
    c1.rn   <= (in_op == FMA_CTIWZ) ? 2'b01 : in_ctl[1:0];
    c1.e    <= e1v;
    c1.m    <= {!e0, f1v};
    c1.rs   <= rs1;
    c1.p    <= rsp ? p1 : rs1;                         // (k1s) one rounding place for both: fctiw's is its shift
    c1.tag  <= in_tag;
  end
  // ------------------------------------------------------------------ S2
  // fctiw: the integer (at most 33 bits matter: rs >= 21 wherever the value is in range), the guard m[rs - 1], the
  // sticky m[rs - 2 : 0]
  wire [52:0] ish = c1.m >> c1.rs;
  // (k1s) the rounding place P is frsp's place or fctiw's shift (the integer's LSB sits at m[rs]): one thermometer
  // (keep: j >= P) and one one-hot (ph: j == P) give the LSB, the guard (ph one up) and the sticky (keep one up, not)
  logic [53:0] keep_r, ph_r;
  always_comb
    for (int j = 0; j < 54; j++) begin
      keep_r[j] = 7'(j) >= {1'b0, c1.p};
      ph_r[j]   = 7'(j) == {1'b0, c1.p};
    end
  wire        g2   = |(c1.m & ph_r[53:1]);              // m[P - 1]
  wire        st2  = |(c1.m & ~keep_r[53:1]);           // m[P - 2 : 0]
  wire        lsb2 = |(c1.m & ph_r[52:0]);              // m[P]
  logic       up2;
  always_comb
    case (c1.rn)
      2'b00:   up2 = g2 & (st2 | lsb2);
      2'b01:   up2 = 1'b0;
      2'b10:   up2 = !c1.s & (g2 | st2);
      default: up2 = c1.s & (g2 | st2);
    endcase
  typedef struct packed {
    logic            v, rsp, s, nan, snan, inf, zero, tny, big, ve, oe, ni, up, ix, pz;
    logic [1:0]      rn;
    logic [10:0]     e;
    logic [52:0]     kv, inc;                           // frsp: the kept bits and the increment at P
    logic [32:0]     iv;                                // fctiw: the integer
    logic [51:0]     f;                                 // frB's fraction (a NaN's payload)
    logic [TAGW-1:0] tag;
  } c2_t;
  c2_t c2;
  always_ff @(posedge clk) begin
    c2.v    <= !rst && c1.v;
    c2.rsp  <= c1.rsp;  c2.s <= c1.s;  c2.nan <= c1.nan;  c2.snan <= c1.snan;  c2.inf <= c1.inf;
    c2.zero <= c1.zero; c2.tny <= c1.tny; c2.big <= c1.big;
    c2.ve   <= c1.ve;   c2.oe <= c1.oe;  c2.ni <= c1.ni;   c2.rn <= c1.rn;    c2.e <= c1.e;
    c2.up   <= up2;
    c2.ix   <= g2 | st2;
    c2.pz   <= c1.p >= 6'd53;                          // frsp: nothing kept (the result is 0 or 2^-149)
    c2.kv   <= c1.m & keep_r[52:0];
    c2.inc  <= ph_r[52:0];
    c2.iv   <= ish[32:0];
    c2.f    <= c1.m[51:0];
    c2.tag  <= c1.tag;
  end
  // ------------------------------------------------------------------ S3
  wire [53:0] rr3 = {1'b0, c2.kv} + {1'b0, c2.up ? c2.inc : 53'd0};
  wire [33:0] ir3 = {1'b0, c2.iv} + {33'd0, c2.up};
  typedef struct packed {
    logic            v, rsp, s, nan, snan, inf, zero, tny, ovr, ve, oe, ni, up, ix, pz, c;
    logic [1:0]      rn;
    logic [10:0]     e;
    logic [11:0]     eb;                                // (c14) S4's exponent, made here
    logic            ovf, ebl;                          // (c14) ... its overflow and "still denormal in single"
    logic [51:0]     r;                                 // frsp: the rounded fraction (0 on a carry)
    logic [31:0]     ia;                                // fctiw: the magnitude
    logic [51:0]     f;
    logic [TAGW-1:0] tag;
  } c3_t;
  c3_t c3;
  always_ff @(posedge clk) begin
    c3.v   <= !rst && c2.v;
    c3.rsp <= c2.rsp;  c3.s <= c2.s;  c3.nan <= c2.nan;  c3.snan <= c2.snan;  c3.inf <= c2.inf;  c3.zero <= c2.zero;
    c3.tny <= c2.tny;  c3.ve <= c2.ve;  c3.oe <= c2.oe;  c3.ni <= c2.ni;  c3.rn <= c2.rn;
    c3.up  <= c2.up;   c3.ix <= c2.ix;  c3.pz <= c2.pz;  c3.e <= c2.e;  c3.f <= c2.f;  c3.tag <= c2.tag;
    // frsp: a carry out of the significand (bit 53) is the exponent's step, the fraction then 0
    c3.c   <= rr3[53];
    c3.r   <= rr3[53] ? 52'd0 : rr3[51:0];
    // fctiw: out of range after rounding (D.4.2): above 2^31 - 1, or below -2^31
    c3.ovr <= c2.big || (c2.s ? ir3 > 34'h080000000 : ir3 > 34'h07FFFFFFF);
    c3.ia  <= ir3[31:0];
    // (c14) the rounded exponent and its two tests a stage early (rc12_s1: Add4 (eb) -> LessThan62 (ovf) -> the result's
    // choice -> fprf_of -> out_flags.fprf, 14 levels, -2.60): e and e + 1 side by side, the add's carry choosing last
`ifdef CEX_BREAK
    c3.eb  <= {1'b0, c2.e};      // (planted: the rounding's carry into the exponent lost)
`else
    c3.eb  <= rr3[53] ? {1'b0, c2.e} + 12'd1 : {1'b0, c2.e};
`endif
    c3.ovf <= !c2.tny && (rr3[53] ? {1'b0, c2.e} + 12'd1 : {1'b0, c2.e}) > 12'd1150;
    c3.ebl <= (rr3[53] ? {1'b0, c2.e} + 12'd1 : {1'b0, c2.e}) < 12'd897;
  end
  // ------------------------------------------------------------------ S4
  wire [11:0] eb   = c3.eb;                            // frsp: the rounded result's biased double exponent (c14: S3's)
  wire        ovf  = c3.ovf;                           // E > 127 after rounding
  wire        toinf = (c3.rn == 2'b00) || (c3.rn == 2'b10 && !c3.s) || (c3.rn == 2'b11 && c3.s);
  wire        fin  = !c3.nan && !c3.inf && !c3.zero;
  logic [63:0] rs_r;                                   // frsp's result
  logic        rs_fr, rs_fi, rs_ox, rs_ux;
  always_comb begin
    rs_fr = 1'b0; rs_fi = 1'b0; rs_ox = 1'b0; rs_ux = 1'b0;
    if (c3.nan)       rs_r = {c3.s, 11'h7FF, 1'b1, c3.f[50:29], 29'd0};   // quiet(frB) & ~0x1FFFFFFF
    else if (!fin)    rs_r = {c3.s, c3.e, c3.f};                          // infinity, zero: frB
    else begin
      rs_fr = c3.up; rs_fi = c3.ix;
      if (ovf) begin
        rs_ox = 1'b1;
        if (c3.oe) rs_r = {c3.s, 11'(eb - 12'd192), c3.r};
        else begin
          rs_r  = toinf ? {c3.s, 11'h7FF, 52'd0} : {c3.s, 63'h47EF_FFFF_E000_0000};
          rs_fr = 1'b0; rs_fi = 1'b1;
        end
      end else if (c3.tny) begin
        rs_ux = c3.ix;
        if (c3.pz)                                    // n = up: 0 or 2^-149, which NI flushes
          rs_r = (c3.up && !c3.ni) ? {c3.s, 11'd874, 52'd0} : {c3.s, 63'd0};
        else if (c3.ni && c3.ebl)                     // still denormal in single: delivered as zero
          rs_r = {c3.s, 63'd0};
        else
          rs_r = {c3.s, eb[10:0], c3.r};
      end else
        rs_r = {c3.s, eb[10:0], c3.r};
    end
  end
  // (c14) frsp's FPRF from the result's case, not from the result (fprf_of(rs_r, 1) reads its exponent and the 52-bit
  // fraction's zero test after the result's choice). The cases, as rs_r above: a NaN, QNaN; infinity or zero, frB's
  // class; overflow, infinity (OE = 0, rounding toward it) or a normal (the largest single, or OE = 1's scaled value);
  // tiny with nothing kept, 2^-149 (a single denormal) or zero; tiny, NI and still denormal, zero; tiny otherwise, a
  // single denormal below 897, a normal from 897 (its exponent is 873 or more, so never zero, never 7FF); else a normal.
  function automatic logic [4:0] fprf_c(input logic nan, inf, zero, s, ovf, oe, toinf, tny, pz, up, ni, ebl);
    if (nan)                       fprf_c = FPRF_QNAN;
    else if (inf)                  fprf_c = s ? FPRF_NINF : FPRF_PINF;
    else if (zero)                 fprf_c = s ? FPRF_NZERO : FPRF_PZERO;
    else if (ovf)                  fprf_c = (!oe && toinf) ? (s ? FPRF_NINF : FPRF_PINF) : (s ? FPRF_NNORM : FPRF_PNORM);
    else if (tny && pz)            fprf_c = (up && !ni) ? (s ? FPRF_NDEN : FPRF_PDEN) : (s ? FPRF_NZERO : FPRF_PZERO);
    else if (tny && ni && ebl)     fprf_c = s ? FPRF_NZERO : FPRF_PZERO;
    else if (tny && ebl)           fprf_c = s ? FPRF_NDEN : FPRF_PDEN;
`ifdef CFN_BREAK
    else                           fprf_c = FPRF_PNORM;      // (planted: a normal's sign not looked at)
`else
    else                           fprf_c = s ? FPRF_NNORM : FPRF_PNORM;
`endif
  endfunction
`ifdef VERILATOR
`ifndef CFP_BREAK
`ifndef CFN_BREAK
`ifndef CEX_BREAK
  always_ff @(posedge clk) if (!rst && c3.v && c3.rsp && (fprf_c(c3.nan, c3.inf, c3.zero, c3.s, ovf, c3.oe, toinf, c3.tny, c3.pz, c3.up, c3.ni, c3.ebl) != fprf_of(rs_r, 1'b1)
                                                           || c3.eb != {1'b0, c3.e} + {11'd0, c3.c}))
    $fatal(1, "cf_fpu_cvt c14: frsp's FPRF from the case or S3's exponent differs");
`endif
`endif
`endif
`endif
  // fctiw
  wire        iv_inv = c3.nan || c3.inf || (fin && c3.ovr);
  wire        bigp   = c3.inf ? !c3.s : !c3.nan && !c3.s;
  wire [31:0] ilo    = iv_inv ? (bigp ? 32'h7FFF_FFFF : 32'h8000_0000) : (c3.s ? 32'd0 - c3.ia : c3.ia);
  wire [63:0] ir_r   = {(iv_inv && ilo[31]) ? 32'hFFFF_FFFF : 32'd0, ilo};
  // the flags (ppc_fpu_ref.h: frsp as an arithmetic op on single, fctiw as D.4.2)
  wire        inv    = c3.rsp ? c3.snan : iv_inv;
  wire        wr     = !(inv && c3.ve);
  fpu_flags_t fl;
  always_comb begin
    fl = '0;
    fl.wr      = wr;
    fl.frfi_we = 1'b1;
    if (c3.rsp) begin
      fl.fr = wr && rs_fr;  fl.fi = wr && rs_fi;
      fl.fprf_we = wr;
`ifdef CFP_BREAK
      fl.fprf    = fprf_c(c3.nan, c3.inf, c3.zero, c3.s, ovf, c3.oe, toinf, c3.tny, c3.pz, c3.up, 1'b0, c3.ebl);      // (planted: NI's flush not looked at)
`else
      fl.fprf    = fprf_c(c3.nan, c3.inf, c3.zero, c3.s, ovf, c3.oe, toinf, c3.tny, c3.pz, c3.up, c3.ni, c3.ebl);
`endif
      fl.exc.ox  = rs_ox;  fl.exc.ux = rs_ux;  fl.exc.xx = wr && rs_fi;
      fl.exc.vxsnan = c3.snan;
    end else begin
      fl.fr = !iv_inv && c3.up;  fl.fi = !iv_inv && c3.ix;
      fl.exc.xx  = !iv_inv && c3.ix;
      fl.exc.vxsnan = c3.snan;
      fl.exc.vxcvi  = iv_inv;
    end
  end
  assign o_valid = c3.v;
  assign o_tag   = c3.tag;
  assign o_res   = c3.rsp ? rs_r : ir_r;
  assign o_flags = fl;
  // (c1) frsp's result is always a single value; fctiw's {hi, lo}: hi = 0 gives a single value only for lo = 0 (+0.0),
  // hi = FFFFFFFF only with lo = 80000000 (the negative saturation: low 29 bits zero, exponent 7FF)
  assign o_sv = c3.rsp ? 1'b1 : iv_inv ? !bigp : (c3.ia == 32'd0);
endmodule
