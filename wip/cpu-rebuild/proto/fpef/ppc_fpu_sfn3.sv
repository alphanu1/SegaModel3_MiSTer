// SPDX-License-Identifier: GPL-3.0-or-later
//
// Sega Model 3 core for MiSTer FPGA
// Copyright (C) 2026 alphanu1
//
// This program is free software: you can redistribute it and/or modify it
// under the terms of the GNU General Public License as published by the Free
// Software Foundation, either version 3 of the License, or (at your option)
// any later version. See LICENSE for the full text.
//
// ---------------------------------------------------------------------------
//
// PowerPC 603e single-precision multiply-add path rebuilt for 140 MHz (study R202): the ops and results of
// ppc_fpu_sfma (fadds, fsubs, fmuls, fmadds, fmsubs, fnmadds, fnmsubs with every operand held exactly in
// single), bit for bit, in 8 stages (7 with Q0 = 0) with the double unit's output register the last. The same
// construction as ppc_fpu_sfma (the exact product and the aligned addend added in the 75-bit window, the
// leading-zero count, the normalise, one rounding [PEM 3.3.5, D.2]; see its header for the window, the
// anchors and the tiny / overflow cases); what differs is where the work sits:
//  - S1 makes the alignment's first mux levels (PL = 2: two, by the amount's low four bits; PL = 1: one, by its
//    low two, as plain logic) beside the exponent sums, which are a 3:2 compression of ea, ec' and ~eb and one add
//    with the constant folded (ec' is 1.0's exponent for fadds / fsubs); S2 makes the rest (two or three levels);
//    S1 registers each operand's class bits, S2 forms the special cases, the clamps and the signs from them;
//  - the addend's sticky is a compare of frB's trailing-zero count (S1) against the amount (S2), not a mask;
//  - a special result (a NaN operand's payload quieted, an infinity, the default QNaN) does not ride the
//    datapath: S2 forms its sign and fraction and they travel to S7, which chooses them first;
//  - S3's adds by carry select (the product spans V[48:1]); S4's counts on T1 and T2 apart, chosen last;
//  - the normalise is two stages: S5 the shift by the count's 16s and the range tests and exponent candidates,
//    S6 the rest of the shift, the rounding place's masks (from S5's registered d), the guard, sticky and LSB,
//    the kept bits masked and the rounding carry's lookahead, which S7's selects take instead of the add's top;
//  - no early forward (the consumer of a single result takes it from the output register: R202).
// Stages (LS = 7 + Q0; R1 ... R6 and the output register):
//   S0  (Q0) the operands registered
//   S1  operand classes, exponent sums, the alignment's first levels, frB's trailing zeros, DSP inputs -> R1
//   S2  24 x 24 product (DSP); special cases, clamps, the rest of the alignment and its sticky; E0, signs,
//       the special value                                                                    -> R2
//   S3  P +- addend and addend - P                                                         -> R3
//   S4  select; leading / trailing zeros; a tiny result's guard and LSB; the anchors' constants -> R4
//   S5  shift by the count's 16s; range tests, d, exponent candidates, sticky tests        -> R5
//   S6  shift by the count's low four bits; masks; guard, sticky, LSB; kept bits; carry lookahead -> R6
//   S7  round, exponent, overflow, defaults, NaN / inf / zero, flags                        -> output register

(* altera_attribute = "-name AUTO_SHIFT_REGISTER_RECOGNITION OFF" *)
module ppc_fpu_sfn3
  import ppc_fpu_pkg::*;
#(
  parameter int TAGW = 6,
  parameter bit Q0   = 1'b1,          // the input register stage (LS 8; 0: LS 7, which does not close 140 alone)
  parameter int PL   = 1,             // the alignment's mux levels made in S1 (1 or 2: 2 is slower)
  // (cpu-rebuild, sfn3) EF = 1, with Q0 = 0 and PL = 1 only: an operand may be the result of the op in S7 now (in_sel, one bit
  // an operand: A, B, C), a cycle before it is in the output register; its consumer issues LS - 1 = 6 cycles behind it.
  // Valid for a producer issued with OE = UE = 0, as ppc_fpu_sfma's EF. S6 keeps in R6 the result's sign, its exponent
  // field for both outcomes of the rounding carry and the two fraction facts a class needs; S1 runs for both; the carry
  // (S7's c1 or c2, three levels from R6) chooses R1; the fraction itself is S7's result into R1's registers.
  parameter bit EF   = 1'b0
) (
  input  logic            clk,
  input  logic            rst,

  input  logic            in_valid,
  input  fma_op_t         in_op,      // FMA_ADD ... FMA_NMSUB, single form
  input  logic [7:0]      in_ctl,     // FPSCR[24:31]: VE OE UE ZE XE NI RN
  input  logic [63:0]     in_a,
  input  logic [63:0]     in_b,
  input  logic [63:0]     in_c,
  input  logic [TAGW-1:0] in_tag,
  input  logic [2:0]      in_sel,     // EF: {C, B, A} is the result S7 forms now

  // the finished result, combinational from R6: into the output register
  output logic            o_valid,
  output logic [TAGW-1:0] o_tag,
  output logic [63:0]     o_res,
  output fpu_flags_t      o_flags
);

  localparam int EW = 13;
  typedef logic signed [EW-1:0] exp_t;
  localparam int BQW = (PL == 2) ? 39 : 27;          // the pre-shifted addend's width

  typedef struct packed {
    logic [TAGW-1:0] tag;
    logic            negr, special, sp_isnan;
    logic [1:0]      rmode;
    logic            ve, oe, ue, ni;
    logic            invalid;
    logic            vxsnan, vximz, vxisi;
  } side_t;

  // the special result from S2 on: its sign and fraction
  typedef struct packed {
    logic        s;
    logic [22:0] f;
  } spr_t;

  // ================================================================== S0
  // per operand: exponent 0, exponent all ones, fraction 0, fraction bit 22 (quiet), sign
  typedef struct packed {
    logic e0, e1, fz, q, s;
  } cls_t;
  // what S1 starts from: with Q0 a register (the operands' fields, the op's decode, the class bits, frB's trailing
  // zeros and the amount's 3:2 compression formed in front of it), else the same, combinational
  typedef struct packed {
    logic [10:0]     ae, be, xc;          // ea, eb, ec' (1.0's exponent 3FF for fadds / fsubs)
    logic [22:0]     fa, fb, fc;
    cls_t            ca, cb, cc;
    logic            sp, nl, bz;          // special; no live product (a zero factor, when not special); frB an addend
    logic            has_b, has_c, subb, negr;
    logic [12:0]     s3, c3;              // ea + ec' + ~eb as a sum and a carry vector
    logic [4:0]      tzb;                 // frB's trailing zeros
    logic [7:0]      ctl;
    logic [TAGW-1:0] tag;
  } s0_t;
  s0_t  s0_d, i_s;
  logic [1:0] slo_n;      // (sfn3) the pre-shift's two select bits, out of S1 for the EF form
  logic i_v;
  // frB's trailing zeros (S2's sticky), a balanced tree on {1, fraction} reversed (a zero frB's is not read)
  logic [23:0] brv0;
  logic [4:0]  tzb0;
  always_comb for (int j = 0; j < 24; j++) brv0[j] = (j == 0) ? 1'b1 : in_b[52 - j];
  ppc_fpu_lzc #(.W(24)) u_tzb (.clk (clk), .x (brv0), .n (tzb0));
  function automatic s0_t s0f(input fma_op_t op, input logic [7:0] ctl, input logic [63:0] a, b, c,
                              input logic [TAGW-1:0] tag, input logic [4:0] tzb);
    s0_t s0_d;
    logic has_b, has_c, subb, negr;
    logic [10:0] a_e, b_e, c_e;
    logic [12:0] xa, xc, xb;
    has_b = 1'b1; has_c = 1'b1; subb = 1'b0; negr = 1'b0;
    case (op)
      FMA_ADD:   has_c = 1'b0;
      FMA_SUB:   begin has_c = 1'b0; subb = 1'b1; end
      FMA_MUL:   has_b = 1'b0;
      FMA_MSUB:  subb = 1'b1;
      FMA_NMADD: negr = 1'b1;
      FMA_NMSUB: begin negr = 1'b1; subb = 1'b1; end
      default:   ;
    endcase
    a_e = a[62:52]; b_e = b[62:52]; c_e = c[62:52];
    s0_d.ae = a_e;  s0_d.be = b_e;  s0_d.xc = has_c ? c_e : 11'h3FF;
    s0_d.fa = a[51:29];  s0_d.fb = b[51:29];  s0_d.fc = c[51:29];
    s0_d.ca.e0 = (a_e == 11'd0);  s0_d.ca.e1 = (a_e == 11'h7FF);  s0_d.ca.fz = (a[51:29] == 23'd0);
    s0_d.ca.q = a[51];  s0_d.ca.s = a[63];
    s0_d.cb.e0 = (b_e == 11'd0);  s0_d.cb.e1 = (b_e == 11'h7FF);  s0_d.cb.fz = (b[51:29] == 23'd0);
    s0_d.cb.q = b[51];  s0_d.cb.s = b[63];
    s0_d.cc.e0 = (c_e == 11'd0);  s0_d.cc.e1 = (c_e == 11'h7FF);  s0_d.cc.fz = (c[51:29] == 23'd0);
    s0_d.cc.q = c[51];  s0_d.cc.s = c[63];
    s0_d.sp = (a_e == 11'h7FF) | (has_c & (c_e == 11'h7FF)) | (has_b & (b_e == 11'h7FF));
    s0_d.nl = (a_e == 11'd0) | (has_c & (c_e == 11'd0));
    s0_d.bz = has_b & (b_e != 11'd0);
    s0_d.has_b = has_b;  s0_d.has_c = has_c;  s0_d.subb = subb;  s0_d.negr = negr;
    // ea + ec' - eb - 996 (= the amount sh, ea + ec - eb + 27 unbiased) is S1's one add of this 3:2 compression
    // of ea, ec' and ~eb with the constant (+1 for -eb folded)
    xa = {2'b00, a_e};  xc = {2'b00, has_c ? c_e : 11'h3FF};  xb = ~{2'b00, b_e};
    s0_d.s3 = xa ^ xc ^ xb;
    s0_d.c3 = {(xa[11:0] & xc[11:0]) | (xa[11:0] & xb[11:0]) | (xc[11:0] & xb[11:0]), 1'b0};
    s0_d.tzb = tzb;
    s0_d.ctl = ctl;  s0_d.tag = tag;
    return s0_d;
  endfunction
  generate if (Q0) begin : g_r0
    always_ff @(posedge clk) begin
      if (rst) i_v <= 1'b0;
      else     i_v <= in_valid;
      i_s <= s0_d;
    end
  end else begin : g_c0
    assign i_v = in_valid;
    assign i_s = s0_d;
  end endgenerate

  // ================================================================== S1
  typedef struct packed {
    logic [23:0]    ma, mc;               // the multiplier's inputs (DSP input registers: not preserved)
  } r1m_t;
  typedef struct packed {
    logic [23:0]    b;                    // frB as the addend (0 for fmuls or a zero), for S2's unshifted case
    logic [BQW-1:0] bq;                   // {1, frB's fraction} moved down by the amount's low 2 x PL bits
    logic [6:0]     sh;                   // the amount's bits 6:0 (bits below 2 x PL are in bq)
    logic [5:0]     shh;                  // its bits 12:7 (S2: below 0, above 127)
    logic [4:0]     tzb;                  // frB's trailing zeros
    exp_t           e0p, e0b;
    cls_t           ca, cb, cc;
    logic           sp, nl, bz;
    logic           has_b, has_c, subb;
    logic [22:0]    fa, fc;               // frA's and frC's fractions (a NaN's payload)
    side_t          sd;                   // (special ... vxisi: formed in S2)
  } r1_t;

  typedef struct packed { r1_t d; r1m_t m; logic [1:0] slo; } s1o_t;
  function automatic s1o_t s1f(input s0_t i_s);
    s1o_t o; r1_t s1_d; r1m_t s1_m;
    logic [12:0] shr, ep0, e0b;
    logic [3:0] slo;
    logic [23:0] bu;
    shr = i_s.s3 + i_s.c3 + 13'd7197;             // - 996 + 1
    ep0 = {2'b00, i_s.ae} + {2'b00, i_s.xc} + 13'd6100;   // ea + ec' - 2092 = E0 for a product anchor (ea + ec - 46)
    e0b = {2'b00, i_s.be} + 13'd7096;             // eb - 1096 (eb - 73)
    // shr's low bits on their own: bit 0 ~s3[0], bit 1 s3[1] ^ c3[1] ^ s3[0] (no carry chain), bits 3:2 a short add
    slo = i_s.s3[3:0] + i_s.c3[3:0] + 4'd13;
    slo[1:0] = {i_s.s3[1] ^ i_s.c3[1] ^ i_s.s3[0], ~i_s.s3[0]};
    // the pre-shift takes {1, fraction} whatever frB is: S2 discards it for a zero frB or none (zero2, raw2)
    bu = {1'b1, i_s.fb};
    if (PL == 2) s1_d.bq = BQW'({bu, 15'd0} >> slo);
    else         s1_d.bq = BQW'({bu, 3'd0} >> slo[1:0]);
    s1_d.b   = {24{i_s.bz}} & bu;
    s1_d.sh  = shr[6:0];
    s1_d.shh = shr[12:7];
    s1_d.tzb = i_s.tzb;
    s1_d.e0p = exp_t'(ep0);
    s1_d.e0b = exp_t'(e0b);
    s1_d.ca = i_s.ca;  s1_d.cb = i_s.cb;  s1_d.cc = i_s.cc;
    s1_d.sp = i_s.sp;  s1_d.nl = i_s.nl;  s1_d.bz = i_s.bz;
    s1_d.has_b = i_s.has_b;  s1_d.has_c = i_s.has_c;  s1_d.subb = i_s.subb;
    s1_d.fa = i_s.fa;  s1_d.fc = i_s.fc;
    // the multiplier's inputs ungated: S3 takes the product only where it is live (pon)
    s1_m.ma = {1'b1, i_s.fa};
    s1_m.mc = i_s.has_c ? {1'b1, i_s.fc} : 24'h80_0000;
    s1_d.sd.tag      = i_s.tag;
    s1_d.sd.negr     = i_s.negr;
    s1_d.sd.rmode    = i_s.ctl[1:0];
    s1_d.sd.ve       = i_s.ctl[7];
    s1_d.sd.oe       = i_s.ctl[6];
    s1_d.sd.ue       = i_s.ctl[5];
    s1_d.sd.ni       = i_s.ctl[2];
    {s1_d.sd.special, s1_d.sd.sp_isnan, s1_d.sd.invalid, s1_d.sd.vxsnan, s1_d.sd.vximz, s1_d.sd.vxisi} = '0;
    o.d = s1_d; o.m = s1_m; o.slo = slo[1:0]; return o;
  endfunction
  typedef struct packed {
    logic [23:0]    b;
    logic [BQW-1:0] bq;
    logic [6:0]     sh;
    logic [5:0]     shh;
    exp_t           e0p, e0b;
    logic [1:0]     ea, eb, ec;           // each operand's {exponent 0, exponent all ones}
    logic           sp, nl, bz;
  } r1k_t;
  function automatic r1k_t r1k_of(input r1_t d);
    r1k_of = '{b: d.b, bq: d.bq, sh: d.sh, shh: d.shh, e0p: d.e0p, e0b: d.e0b, ea: {d.ca.e0, d.ca.e1}, eb: {d.cb.e0, d.cb.e1},
               ec: {d.cc.e0, d.cc.e1}, sp: d.sp, nl: d.nl, bz: d.bz};
  endfunction
  function automatic r1_t r1_with(input r1_t d, input r1k_t k);
    r1_with = d;
    r1_with.b = k.b; r1_with.bq = k.bq; r1_with.sh = k.sh; r1_with.shh = k.shh; r1_with.e0p = k.e0p; r1_with.e0b = k.e0b;
    {r1_with.ca.e0, r1_with.ca.e1} = k.ea; {r1_with.cb.e0, r1_with.cb.e1} = k.eb; {r1_with.cc.e0, r1_with.cc.e1} = k.ec;
    r1_with.sp = k.sp; r1_with.nl = k.nl; r1_with.bz = k.bz;
  endfunction
  r1_t  s1_d, r1e;
  r1k_t r1x_q;
  r1m_t s1_m;
  logic r1_k;
  // EF's inputs from S6 / S7 (made below)
  logic        ef_kc;                     // S7: the rounding carry (c1 or c2)
  logic [22:0] ef_f;                      // S7: the result's fraction (o_res[51:29])
  logic [4:0]  ef_tz;                     // S7: its trailing zeros (where an addend's sticky reads them)
  logic        ef_s, ef_q, ef_nz;         // R6: sign; fraction bit 22 and "fraction not zero" for an exponent of all ones
  logic [10:0] ef_e0, ef_e1;              // R6: the exponent field for carry 0 / 1
  generate if (!EF) begin : g_s1
    assign r1x_q = '0; assign r1_k = 1'b0;
    assign s0_d = s0f(in_op, in_ctl, in_a, in_b, in_c, in_tag, tzb0);
    s1o_t so; assign so = s1f(i_s); assign s1_d = so.d; assign s1_m = so.m;
  end else begin : g_s1ef
    // S1 for carry 0 and carry 1: an EF operand is {sign, that carry's exponent, the two fraction facts}; then the
    // fraction's own places take S7's result (the multiplier's inputs, a NaN's payload, the addend and its pre-shift
    // by that version's amount), and the carry chooses
    logic [63:0] xo [2], opk [2][3];
    s1o_t v [2];
    always_comb for (int k = 0; k < 2; k++) begin
      xo[k] = {ef_s, (k == 1) ? ef_e1 : ef_e0, ef_q, 21'd0, ef_nz, 29'd0};
      opk[k][0] = in_sel[0] ? xo[k] : in_a;  opk[k][1] = in_sel[1] ? xo[k] : in_b;  opk[k][2] = in_sel[2] ? xo[k] : in_c;
      v[k] = s1f(s0f(in_op, in_ctl, opk[k][0], opk[k][1], opk[k][2], in_tag, in_sel[1] ? ef_tz : tzb0));
      if (in_sel[0]) begin v[k].d.fa = ef_f; v[k].m.ma = {1'b1, ef_f}; end
      if (in_sel[2]) begin v[k].d.fc = ef_f; if (v[k].d.has_c) v[k].m.mc = {1'b1, ef_f}; end
      if (in_sel[1]) begin v[k].d.b = {24{v[k].d.bz}} & {1'b1, ef_f}; v[k].d.bq = BQW'({1'b1, ef_f, 3'd0} >> v[k].slo); end
    end
`ifdef EFK_BREAK
    wire kq = 1'b0;      // (planted: the carry's version never chosen)
`else
    wire kq = ef_kc & (|in_sel);
`endif
    // (third form) R1 keeps both versions and S2 reads the one the carry, as registered, names (as ppc_fpu_sfma's
    // r1x_q / r1_k): the choice at the end of S1 put the carry's tree in front of every field of R1 (alone at 135:
    // -0.21 to -0.66 with the choice in S1; -0.42 to -0.86 with only the amount's top bits moved to S2). The fields
    // that do not depend on the carry are the same register twice and merge. The multiplier's inputs do not depend on it.
    assign s1_d = v[0].d;
    assign s1_m = v[0].m;
    // (fourth form) only the fields the carry can change are kept twice (the amount, the two anchors, the addend and
    // its pre-shift, each operand's exponent tests and what is made of them); the third form kept all of R1 twice
    // (1,600 ALM alone)
    always_ff @(posedge clk) begin r1x_q <= r1k_of(v[1].d); r1_k <= kq; end
    assign s0_d = '0;
`ifdef VERILATOR
    initial if (Q0 || PL != 1) $fatal(1, "sfn3: EF needs Q0 = 0 and PL = 1");
`endif
  end endgenerate
  // R1 kept where it is (preserve): as ppc_fpu_sfma's, Quartus would merge it with the double unit's operand
  // register; the multiplier's inputs apart, so they can be the DSP's own registers
  (* preserve *) r1_t r1_q;
  logic r1_v;
  always_ff @(posedge clk) begin
    if (rst) r1_v <= 1'b0;
    else     r1_v <= i_v;
    r1_q  <= s1_d;
  end
  assign r1e = (EF && r1_k) ? r1_with(r1_q, r1x_q) : r1_q;

  // ================================================================== S2
  // the product, at R2 either way: Q0 = 0, the DSP's input registers are R1's and its output register R2; Q0 = 1,
  // the DSP takes the operands as S0 registers them (its input registers), its output register is at R1 and R2
  // a register of the fabric's, so S3's add does not start with the route out of the DSP
  logic [47:0] p2_q;
  generate if (!Q0) begin : g_m1
    r1m_t r1m_q;
    (* multstyle = "dsp" *) logic [47:0] pm;
    always_ff @(posedge clk) begin
      r1m_q <= s1_m;
      pm    <= r1m_q.ma * r1m_q.mc;
    end
    assign p2_q = pm;
  end else begin : g_m0
    logic [23:0] dma, dmc;
    (* multstyle = "dsp" *) logic [47:0] pm;
    (* preserve *) logic [47:0] pf;
    always_ff @(posedge clk) begin
      dma <= {1'b1, in_a[51:29]};
      dmc <= (in_op == FMA_ADD || in_op == FMA_SUB) ? 24'h80_0000 : {1'b1, in_c[51:29]};
      pm  <= dma * dmc;
      pf  <= pm;
    end
    assign p2_q = pf;
  end endgenerate

  // the classes, special operands [PEM 3.3.1.7, D-4], as ppc_fpu_sfma's S1 (from S1's per-operand bits)
  wire hb2 = r1e.has_b, hc2 = r1e.has_c;
  wire a_inf = r1e.ca.e1 & r1e.ca.fz, a_nan = r1e.ca.e1 & ~r1e.ca.fz, a_snan = a_nan & ~r1e.ca.q;
  wire b_inf = r1e.cb.e1 & r1e.cb.fz, b_nan = r1e.cb.e1 & ~r1e.cb.fz, b_snan = b_nan & ~r1e.cb.q;
  wire c_zero = hc2 & r1e.cc.e0, c_inf = hc2 & r1e.cc.e1 & r1e.cc.fz, c_nan = hc2 & r1e.cc.e1 & ~r1e.cc.fz;
  wire c_snan = c_nan & ~r1e.cc.q;
  wire a_zero = r1e.ca.e0, b_zero = r1e.cb.e0;
  wire a_s = r1e.ca.s, b_s = r1e.cb.s, c_s = hc2 & r1e.cc.s;
  wire pb_nan  = hb2 & b_nan;
  wire nan_any = a_nan | pb_nan | c_nan;
  wire vxsnan  = a_snan | (hb2 & b_snan) | c_snan;
  wire sp_     = a_s ^ c_s;
  wire sbe     = b_s ^ r1e.subb;
  wire imz     = hc2 & ~a_nan & ~c_nan & ((a_inf & c_zero) | (a_zero & c_inf));
  wire pinf    = (a_inf | c_inf) & ~a_nan & ~c_nan & ~imz;
  wire isi     = hb2 & pinf & b_inf & (sp_ != sbe);
  wire special = r1e.ca.e1 | (hc2 & r1e.cc.e1) | (hb2 & r1e.cb.e1);
  wire sp_isnan = nan_any | imz | isi;
  wire prod_live = ~r1e.sp & ~r1e.nl;
  wire add_on    = r1e.sp | r1e.bz;

  // the clamps from the amount's high bits: below 0 (raw: the addend unshifted, E0 from it), above 127 (none in the
  // window); a special result, or no live product, takes the raw case as ppc_fpu_sfma's sh = 0
  wire neg2  = r1e.shh[5];
  wire big2  = ~neg2 & (|r1e.shh[4:0]);
  wire raw2  = r1e.sp | r1e.nl | (r1e.bz & neg2);
  wire zero2 = ~r1e.sp & ~r1e.nl & ~(r1e.bz & neg2) & (~r1e.bz | big2);
  // the rest of the alignment: V[74:1] = {b, 50'd0} >> sh, from bq = {b, 15'd0} >> sh[3:0] (PL = 2) or
  // {b, 3'd0} >> sh[1:0] (PL = 1); the bits shifted out below V[1] are the sticky's
  logic [73:0] w2, al2;
  always_comb begin
    logic [73:0] w0, w1;
    w0 = (PL == 2) ? {r1e.bq, 35'd0} : {r1e.bq, 47'd0};
    if (PL == 1)
      w0 = r1e.sh[3:2] == 2'd0 ? w0 : r1e.sh[3:2] == 2'd1 ? w0 >> 4 : r1e.sh[3:2] == 2'd2 ? w0 >> 8 : w0 >> 12;
    w1 = r1e.sh[5:4] == 2'd0 ? w0 : r1e.sh[5:4] == 2'd1 ? w0 >> 16 : r1e.sh[5:4] == 2'd2 ? w0 >> 32 : w0 >> 48;
    w2 = r1e.sh[6] ? w1 >> 64 : w1;
    al2 = raw2 ? {r1e.b, 50'd0} : zero2 ? 74'd0 : w2;
  end
  // sticky: a one of frB at a place j <= sh - 51, i.e. its lowest one there (sh is 0 ... 127 where it is read:
  // sh - tzb - 51 is -74 ... 127)
  wire [7:0] stc2 = {1'b0, r1e.sh} - {3'b000, r1e.tzb} - 8'd51;
  wire st2 = ~raw2 & r1e.bz & (zero2 | ~stc2[7]);

  // the special result (S7 chooses it first): a NaN operand's payload quieted (frA's, frB's, frC's in that
  // order), else infinity (fraction 0) or the default QNaN (its quiet bit)
  wire [22:0] nf2 = a_nan ? r1e.fa : pb_nan ? r1e.b[22:0] : r1e.fc;
  logic sp_sign2;
  always_comb begin
    if (a_nan)              sp_sign2 = a_s;
    else if (pb_nan)        sp_sign2 = b_s;
    else if (c_nan)         sp_sign2 = c_s;
    else if (imz | isi)     sp_sign2 = 1'b0;
    else if (pinf)          sp_sign2 = sp_;
    else                    sp_sign2 = sbe;
  end
  // the product's and the addend's signs and the effective operation (a special op's are not read)
  wire r_sb2 = hb2 ? sbe : sp_;
  wire effs2 = ~special & hb2 & (sp_ ^ sbe);

  typedef struct packed {
    logic [74:0] al;
    exp_t        e0;
    logic        pon, sp, sb, effsub;
    spr_t        spr;
    side_t       sd;
  } r2_t;
  r2_t  r2_q;
  logic r2_v;
  always_ff @(posedge clk) begin
    if (rst) r2_v <= 1'b0;
    else     r2_v <= r1_v;
    r2_q.al     <= {al2, st2};
    r2_q.e0     <= raw2 ? r1e.e0b : r1e.e0p;      // E0 = eb - 73 for a special, no live product, the addend above
    r2_q.pon    <= prod_live;
    r2_q.sp     <= sp_;
    r2_q.sb     <= r_sb2;
    r2_q.effsub <= effs2;
    r2_q.spr.s  <= sp_sign2;
    r2_q.spr.f  <= nan_any ? (nf2 | (23'd1 << 22)) : {sp_isnan, 22'd0};
    r2_q.sd     <= r1e.sd;
    r2_q.sd.special  <= special;
    r2_q.sd.sp_isnan <= sp_isnan;
    r2_q.sd.invalid  <= vxsnan | imz | isi;
    r2_q.sd.vxsnan   <= vxsnan;
    r2_q.sd.vximz    <= imz;
    r2_q.sd.vxisi    <= isi;
  end

  // ================================================================== S3
  // T1 = P +- addend, T2 = addend - P (used when T1 < 0), as ppc_fpu_sfma's, by carry select: the product spans
  // V[48:1], so bits 75:49 are the addend's alone plus the carry out of bit 48 (T1: +0 / +1; T2: -1 / +0)
  wire [48:0] pl3 = {r2_q.pon ? p2_q : 48'd0, 1'b0};
  wire [75:0] aw  = {1'b0, r2_q.al};
  wire [75:0] ax  = r2_q.effsub ? ~aw : aw;
  // (the carry-in through a low bit of its own: one chain each, not a second add behind the first)
  wire [50:0] t1w = {1'b0, pl3, r2_q.effsub} + {1'b0, ax[48:0], r2_q.effsub};
  wire [50:0] t2w = {1'b0, aw[48:0], 1'b1} + {1'b0, ~pl3, 1'b1};
  wire [49:0] t1l = t1w[50:1], t2l = t2w[50:1];
  wire [26:0] t1h0 = ax[75:49], t1h1 = ax[75:49] + 27'd1;
  wire [26:0] t2h0 = aw[75:49] - 27'd1, t2h1 = aw[75:49];
  wire [75:0] t1  = {t1l[49] ? t1h1 : t1h0, t1l[48:0]};
  wire [75:0] t2  = {t2l[49] ? t2h1 : t2h0, t2l[48:0]};
  wire        neg3 = r2_q.effsub & t1[75];
  exp_t pd3;
  assign pd3 = exp_t'(-149) - r2_q.e0;

  typedef struct packed {
    logic [74:0] t1, t2;
    logic        neg;
    exp_t        e0, pd;
    logic        sign, effsub;
    spr_t        spr;
    side_t       sd;
  } r3_t;
  r3_t  r3_q;
  logic r3_v;
  (* preserve *) logic n3a, n3b;
  always_ff @(posedge clk) begin
    if (rst) r3_v <= 1'b0;
    else     r3_v <= r2_v;
    r3_q.t1 <= t1[74:0];  r3_q.t2 <= t2[74:0];  r3_q.neg <= neg3;  r3_q.e0 <= r2_q.e0;  r3_q.pd <= pd3;
    r3_q.sign <= neg3 ? r2_q.sb : r2_q.sp;  r3_q.effsub <= r2_q.effsub;  r3_q.spr <= r2_q.spr;  r3_q.sd <= r2_q.sd;
    n3a <= neg3;  n3b <= neg3;
  end

  // ================================================================== S4
  // the sum's magnitude s4 = neg ? T2 : T1. The leading-zero count in two halves: here each 16-bit group's count
  // and has-a-one on T1 and T2, chosen per group, and the first group with a one (the last is T[10:0] padded with
  // ones, as ppc_fpu_lzc pads, so an all-zero sum counts 75); S5 assembles lz. T2 = -T1 where neg can be 1 (an
  // effective subtraction), so the trailing zeros and the zero test are T1's; the trailing-zero tree has a
  // register inside it (its count comes in S5)
  wire [74:0] s4 = r3_q.neg ? r3_q.t2 : r3_q.t1;
  logic [15:0] g1 [5], g2 [5];
  logic [4:0]  c1g [5], c2g [5];
  always_comb
    for (int g = 0; g < 4; g++) begin
      g1[g] = r3_q.t1[74 - 16*g -: 16];
      g2[g] = r3_q.t2[74 - 16*g -: 16];
    end
  assign g1[4] = {r3_q.t1[10:0], 5'h1F};
  assign g2[4] = {r3_q.t2[10:0], 5'h1F};
  genvar gi;
  generate for (gi = 0; gi < 5; gi++) begin : g_lz16
    ppc_fpu_lzc #(.W(16)) u_l1 (.clk (clk), .x (g1[gi]), .n (c1g[gi]));
    ppc_fpu_lzc #(.W(16)) u_l2 (.clk (clk), .x (g2[gi]), .n (c2g[gi]));
  end endgenerate
  logic [4:0]      v4;
  logic [4:0][3:0] c4;
  always_comb
    for (int g = 0; g < 5; g++) begin
      v4[g] = n3a ? (g2[g] != 16'd0) : (g1[g] != 16'd0);
      c4[g] = n3a ? c2g[g][3:0] : c1g[g][3:0];
    end
  wire [2:0] grp4 = v4[0] ? 3'd0 : v4[1] ? 3'd1 : v4[2] ? 3'd2 : v4[3] ? 3'd3 : 3'd4;
  logic [74:0] t1rev;
  logic [6:0]  tz5;
  always_comb for (int i = 0; i < 75; i++) t1rev[i] = r3_q.t1[74 - i];
  ppc_fpu_lzc #(.W(75), .REG(1'b1), .CUT(4)) u_tz (.clk (clk), .x (t1rev), .n (tz5));
  wire zero4 = ~r3_q.neg & (r3_q.t1 == 75'd0);
  // the anchors' constants, as ppc_fpu_sfma's S4 (E = E0 + 73 - lz)
  exp_t k199;
  assign k199 = r3_q.e0 + exp_t'(199);
  typedef struct packed {
    logic [74:0]     s;
    logic [2:0]      grp;
    logic [4:0][3:0] c;
    logic            zero;
    exp_t            pd, k200, k54, kb;
    logic [7:0]      kc;
    logic            sign, effsub;
    spr_t            spr;
    side_t           sd;
  } r4_t;
  (* preserve *) r4_t r4_q;
  logic r4_v;
  always_ff @(posedge clk) begin
    if (rst) r4_v <= 1'b0;
    else     r4_v <= r3_v;
    r4_q.s <= s4;  r4_q.grp <= grp4;  r4_q.c <= c4;  r4_q.zero <= zero4;  r4_q.pd <= r3_q.pd;
    r4_q.k200 <= r3_q.e0 + exp_t'(200);
    r4_q.k54  <= r3_q.e0 - exp_t'(54);
    r4_q.kc   <= (k199 < exp_t'(-26)) ? 8'hE6 : (k199 > exp_t'(75)) ? 8'd75 : k199[7:0];
    r4_q.kb   <= r3_q.e0 + exp_t'(1096);
    r4_q.sign <= r3_q.sign;  r4_q.effsub <= r3_q.effsub;  r4_q.spr <= r3_q.spr;  r4_q.sd <= r3_q.sd;
  end

  // ================================================================== S5
  // lz = 16 x the first group with a one + that group's count; the shift by its 16s; dd = lz - kc (-126 - E),
  // ({grp, 0000} - kc beside the group's count, then one add); a tiny result's guard V[pd] and LSB V[pd + 1]
  wire [3:0]  lzl5 = r4_q.c[r4_q.grp];
  wire [6:0]  lz5  = {r4_q.grp, lzl5};
  wire [74:0] m5 = r4_q.grp == 3'd0 ? r4_q.s : r4_q.grp == 3'd1 ? (r4_q.s << 16) : r4_q.grp == 3'd2 ? (r4_q.s << 32) :
                   r4_q.grp == 3'd3 ? (r4_q.s << 48) : (r4_q.s << 64);
  exp_t a5, dd5;
  assign a5  = exp_t'({6'd0, r4_q.grp, 4'd0}) - exp_t'({{5{r4_q.kc[7]}}, r4_q.kc});
  assign dd5 = a5 + exp_t'({9'd0, lzl5});
  // dd > 0 and dd > 25 as the sign bits of adds of their own beside dd's (S6's tests start from them)
  exp_t dm1, dm26;
  assign dm1  = a5 + exp_t'({9'd0, lzl5}) - exp_t'(1);
  assign dm26 = a5 + exp_t'({9'd0, lzl5}) - exp_t'(26);
  wire pd_in = (r4_q.pd >= 0) && (r4_q.pd <= exp_t'(74));
  wire pl_in = (r4_q.pd >= exp_t'(-1)) && (r4_q.pd <= exp_t'(73));
  wire [6:0] pdi = r4_q.pd[6:0];
  wire [6:0] pli = pdi + 7'd1;
  wire g_den5 = pd_in & r4_q.s[pdi];
  wire l_den5 = pl_in & r4_q.s[pli];
  typedef struct packed {
    logic [74:0] m;
    logic [6:0]  lz, tz;
    exp_t        dd;
    logic        gt0, gt25;               // dd > 0, dd > 25
    logic        zero, g_den, l_den;
    exp_t        pd, k200, k54, kb;
    logic        sign, effsub;
    spr_t        spr;
    side_t       sd;
  } r5_t;
  r5_t  r5_q;
  logic r5_v;
  always_ff @(posedge clk) begin
    if (rst) r5_v <= 1'b0;
    else     r5_v <= r4_v;
    r5_q.m <= m5;  r5_q.lz <= lz5;  r5_q.tz <= tz5;  r5_q.dd <= dd5;  r5_q.zero <= r4_q.zero;
    r5_q.gt0 <= ~dm1[EW-1];  r5_q.gt25 <= ~dm26[EW-1];
    r5_q.g_den <= g_den5;  r5_q.l_den <= l_den5;
    r5_q.pd <= r4_q.pd;  r5_q.k200 <= r4_q.k200;  r5_q.k54 <= r4_q.k54;  r5_q.kb <= r4_q.kb;
    r5_q.sign <= r4_q.sign;  r5_q.effsub <= r4_q.effsub;  r5_q.spr <= r4_q.spr;  r5_q.sd <= r4_q.sd;
  end

  // ================================================================== S6
  // the tests on lz and the rounding place d, as ppc_fpu_sfma's S5 (from the registered dd and lz); the rest
  // of the normalise (only n[74:48] is kept); the masks; guard, sticky, LSB; the exponent candidates raw
  exp_t lz6;
  assign lz6 = exp_t'({6'd0, r5_q.lz});
  wire force6 = r5_q.sd.special;
  wire lt126  = r5_q.gt0;
  wire lt151  = r5_q.gt25;
  wire tiny6  = ~force6 & ~r5_q.zero & lt126;
  wire sden6  = ~r5_q.sd.ue & tiny6;
  wire far6   = sden6 & lt151;
  wire [4:0] d6 = !sden6 ? 5'd0 : far6 ? 5'd25 : r5_q.dd[4:0];
  wire [7:0] tzlz = {1'b0, r5_q.tz} + {1'b0, r5_q.lz};
  wire st_n  = ~r5_q.zero & (tzlz < 8'd48);
  wire x_den = ~r5_q.zero & (exp_t'({6'd0, r5_q.tz}) < r5_q.pd);
  wire [74:0] n6a = r5_q.lz[1:0] == 2'd0 ? r5_q.m : r5_q.lz[1:0] == 2'd1 ? r5_q.m << 1 :
                    r5_q.lz[1:0] == 2'd2 ? r5_q.m << 2 : r5_q.m << 3;
  wire [74:0] n6  = r5_q.lz[3:2] == 2'd0 ? n6a : r5_q.lz[3:2] == 2'd1 ? n6a << 4 :
                    r5_q.lz[3:2] == 2'd2 ? n6a << 8 : n6a << 12;
  // the rounding place in z = {00, n[74:48]}: LSB at bit 3 + d
  wire [28:0] z6 = {2'b00, n6[74:48]};
  logic [28:0] keep6, one6;
  always_comb
    for (int i = 0; i < 29; i++) begin
      keep6[i] = (6'(i) >= 6'd3 + {1'b0, d6});
      one6[i]  = (6'(i) == 6'd3 + {1'b0, d6});
    end
  wire lsb6 = sden6 ? r5_q.l_den : n6[51];
  wire g6   = sden6 ? r5_q.g_den : n6[50];
  wire x6   = sden6 ? x_den : (n6[49] | n6[48] | st_n);
  typedef struct packed {
    logic [10:0] v;
  } bexp_t;
  function automatic bexp_t bx_of(input exp_t v);
    bx_of.v = v[10:0];
  endfunction
  exp_t bo6, bn6 [0:2], bu6 [0:2];
  assign bo6 = r5_q.kb - exp_t'(192) - lz6;
  always_comb
    for (int j = 0; j < 3; j++) begin
      bn6[j] = r5_q.kb + exp_t'(j) - lz6;
      bu6[j] = r5_q.kb + exp_t'(192 + j) - lz6;
    end

  // (sfn3) EF: S7's result exponent for both outcomes of its rounding carry kc (c1 or c2), with OE = UE = 0 (the
  // producers EF is used for), in S7's own order of cases. With the place at or above bit 27 (d >= 24) no carry is
  // "not rounded up", so carry 0 there is the zero result; with d = 25 the carry is c2 and takes the third candidate.
  logic        xs6, xq6, xnz6;
  logic [10:0] xe0_6, xe1_6;
  generate if (EF) begin : g_xf
    wire        ovf0_6 = ~far6 & (lz6 < r5_q.k54), ovfa_6 = ~far6 & (lz6 == r5_q.k54), dena_6 = ~far6 & (lz6 == r5_q.k200);
    wire        rtz_6 = (d6 >= 5'd24), d25_6 = (d6 == 5'd25);
    wire        toinf6 = (r5_q.sd.rmode == 2'b00) || (r5_q.sd.rmode == 2'b10 && !r5_q.sign) || (r5_q.sd.rmode == 2'b11 && r5_q.sign);
    wire [10:0] ovfe6 = toinf6 ? 11'h7FF : 11'h47E;
    wire [10:0] b0 = far6 ? 11'd872 : bn6[0][10:0], b1 = far6 ? 11'd873 : bn6[1][10:0], b2 = far6 ? 11'd874 : bn6[2][10:0];
    wire        fl6 = r5_q.sd.ni & tiny6;      // (UE = 0)
    wire        zs6 = r5_q.effsub ? (r5_q.sd.rmode == 2'b11) : r5_q.sign;
    assign xe0_6 = force6 ? 11'h7FF : r5_q.zero ? 11'd0 : (~tiny6 & ovf0_6) ? ovfe6 : (rtz_6 | fl6) ? 11'd0 : b0;
    assign xe1_6 = force6 ? 11'h7FF : r5_q.zero ? 11'd0 : (~tiny6 & (ovf0_6 | ovfa_6)) ? ovfe6 :
                   (fl6 & ~(dena_6 & ~d25_6)) ? 11'd0 : d25_6 ? b2 : b1;
    assign xs6  = (force6 ? r5_q.spr.s : r5_q.zero ? zs6 : r5_q.sign) ^ (r5_q.sd.negr & ~(force6 & r5_q.sd.sp_isnan));
    assign xq6  = force6 & r5_q.spr.f[22];
    assign xnz6 = force6 & (|r5_q.spr.f);
  end else begin : g_nxf
    assign {xs6, xq6, xnz6, xe0_6, xe1_6} = '0;
  end endgenerate
  typedef struct packed {
    logic [28:0] z, keep, one;
    logic        lsb, g, x, rtz, d25, far, bu;
    logic        tiny, zero, ovf0, ovf_at, den_at;
    bexp_t       bn0, bn1, bn2, bu0, bu1, bu2, bo0, bo1;
    logic        sign, effsub;
    spr_t        spr;
    side_t       sd;
    logic        xs, xq, xnz;             // (sfn3) EF: the result as its consumer's S1 reads it
    logic [10:0] xe0, xe1;
  } r6_t;
  r6_t  r6_q;
  logic r6_v;
  always_ff @(posedge clk) begin
    if (rst) r6_v <= 1'b0;
    else     r6_v <= r5_v;
    r6_q.z <= z6;  r6_q.keep <= keep6;  r6_q.one <= one6;
    r6_q.lsb <= lsb6;  r6_q.g <= g6;  r6_q.x <= x6 | far6;
    r6_q.rtz <= (d6 >= 5'd24);  r6_q.d25 <= (d6 == 5'd25);  r6_q.far <= far6;  r6_q.bu <= tiny6 & r5_q.sd.ue;
    r6_q.tiny <= tiny6;  r6_q.zero <= r5_q.zero;
    r6_q.ovf0   <= ~far6 & (lz6 < r5_q.k54);
    r6_q.ovf_at <= ~far6 & (lz6 == r5_q.k54);
    r6_q.den_at <= ~far6 & (lz6 == r5_q.k200);
    r6_q.bn0 <= bx_of(bn6[0]);  r6_q.bn1 <= bx_of(bn6[1]);  r6_q.bn2 <= bx_of(bn6[2]);
    r6_q.bu0 <= bx_of(bu6[0]);  r6_q.bu1 <= bx_of(bu6[1]);  r6_q.bu2 <= bx_of(bu6[2]);
    r6_q.bo0 <= bx_of(bo6);
    r6_q.bo1 <= bx_of(bo6 + exp_t'(1));
    r6_q.sign <= r5_q.sign;  r6_q.effsub <= r5_q.effsub;  r6_q.spr <= r5_q.spr;  r6_q.sd <= r5_q.sd;
    r6_q.xs <= xs6;  r6_q.xq <= xq6;  r6_q.xnz <= xnz6;  r6_q.xe0 <= xe0_6;  r6_q.xe1 <= xe1_6;
  end
  assign ef_s = r6_q.xs;  assign ef_q = r6_q.xq;  assign ef_nz = r6_q.xnz;  assign ef_e0 = r6_q.xe0;  assign ef_e1 = r6_q.xe1;

  // ================================================================== S7
  // as ppc_fpu_sfma's S6, the special result from the side band
  side_t sd7;
  assign sd7 = r6_q.sd;
  wire spc7 = sd7.special;
  wire g7 = r6_q.g, x7 = r6_q.x, lsb7 = r6_q.lsb;
  logic inc7;
  always_comb begin
    case (sd7.rmode)
      2'b00:   inc7 = g7 & (x7 | lsb7);
      2'b01:   inc7 = 1'b0;
      2'b10:   inc7 = ~r6_q.sign & (g7 | x7);
      default: inc7 = r6_q.sign & (g7 | x7);
    endcase
    if (spc7) inc7 = 1'b0;
  end
  wire inexact7 = ~spc7 & (g7 | x7);
  wire rzero7   = ~inc7 & r6_q.rtz;
  // the kept bits masked at the adder's inputs; the carries by lookahead (every kept bit from the rounding place
  // up is one; with d = 25 the place is above z: rr = one at bit 28), not the add's top (checked below)
  wire [28:0] rr7 = (r6_q.z & r6_q.keep) + (inc7 ? r6_q.one : 29'd0);
  // (cpu-rebuild, sfn2) S7 as it was drawn, held in that shape: the rounding carry chooses between two finished results at
  // the last LUT. In the fits Quartus had folded the carry into the overflow, the class and the result's priority
  // (r6_q.z -> c1 in four LUTs -> the overflow flag -> the class -> the result: ten LUTs, -0.7 to -2.0 ns at 140 in the
  // chip, NOTES 162-163). Here: "every kept bit is one" as a tree of three levels with the carry (ok7 in threes, in
  // fours, then the carry with inc7 and d25), each finished result and each finished flag set kept, and one 2:1 by the
  // carry into the output register. Same stage, same values (the miter in proto/fpisl/tb_sfn2).
  wire [23:0] ok7 = r6_q.z[26:3] | ~r6_q.keep[26:3];
  (* keep = 1 *) wire [7:0] on1 = {&ok7[23:21], &ok7[20:18], &ok7[17:15], &ok7[14:12], &ok7[11:9], &ok7[8:6], &ok7[5:3], &ok7[2:0]};
`ifdef SFN2_BREAK
  (* keep = 1 *) wire [1:0] on2 = {&on1[7:4], &on1[3:1]};      // (planted: the lowest three kept bits left out of the carry)
`else
  (* keep = 1 *) wire [1:0] on2 = {&on1[7:4], &on1[3:0]};
`endif
  (* keep = 1 *) wire       c1  = inc7 & on2[1] & on2[0] & ~r6_q.d25;
  wire        ones7 = on2[1] & on2[0];
  wire        c2  = inc7 & r6_q.d25;
  // the delivered exponent's candidates (ppc_fpu_sfma's bnu0 / 1 / 2): +192 when tiny with UE = 1, 872 + j
  // wholly below the guard
  wire [10:0] bnu0 = r6_q.bu ? r6_q.bu0.v : r6_q.far ? 11'd872 : r6_q.bn0.v;
  wire [10:0] bnu1 = r6_q.bu ? r6_q.bu1.v : r6_q.far ? 11'd873 : r6_q.bn1.v;
  wire [10:0] bnu2 = r6_q.bu ? r6_q.bu2.v : r6_q.far ? 11'd874 : r6_q.bn2.v;
  wire [22:0] frac7 = rr7[25:3];

  wire to_inf = (sd7.rmode == 2'b00) || (sd7.rmode == 2'b10 && !r6_q.sign) ||
                (sd7.rmode == 2'b11 && r6_q.sign);
  wire [62:0] ovf_mag = to_inf ? {11'h7FF, 52'd0} : 63'h47EF_FFFF_E000_0000;
  wire zsign = r6_q.effsub ? (sd7.rmode == 2'b11) : r6_q.sign;
  wire flip  = sd7.negr & ~(spc7 & sd7.sp_isnan);

  logic [63:0] res_k [2];
  logic [4:0]  cls_k [2], fprf_k [2];
  logic        ovf_k [2], ovfd_k [2], fr_k [2], fi_k [2];
  genvar k;
  generate for (k = 0; k < 2; k++) begin : g_fin
    wire   ovf     = ~spc7 & ~r6_q.zero & ~r6_q.tiny & (r6_q.ovf0 | (r6_q.ovf_at & (k == 1)));
    wire   ovf_dis = ovf & ~sd7.oe;
    bexp_t bsel;
    assign bsel.v  = (ovf & sd7.oe) ? ((k == 1) ? r6_q.bo1.v : r6_q.bo0.v)
                                    : (c2 ? bnu2 : (k == 1) ? bnu1 : bnu0);
    wire   res_den = r6_q.tiny & ~sd7.ue & ~rzero7 & ~(r6_q.den_at & (k == 1));
    wire   flush   = sd7.ni & res_den;
    wire   den_c   = r6_q.tiny & ~sd7.ue & ~(r6_q.den_at & (k == 1)) & ~(ovf & sd7.oe);
    logic [63:0] r;
    logic [4:0]  c;
    always_comb begin
      if (spc7)                 begin r = {r6_q.spr.s, 11'h7FF, r6_q.spr.f, 29'd0};
                                      c = sd7.sp_isnan ? FPRF_QNAN : FPRF_PINF; end
      else if (r6_q.zero)       begin r = {zsign, 63'd0};  c = FPRF_PZERO; end
      else if (ovf_dis)         begin r = {r6_q.sign, ovf_mag};  c = to_inf ? FPRF_PINF : FPRF_PNORM; end
      else if (rzero7 || flush) begin r = {r6_q.sign, 63'd0};  c = FPRF_PZERO; end
      else                      begin r = {r6_q.sign, bsel.v, frac7, 29'd0};
                                      c = den_c ? FPRF_PDEN : FPRF_PNORM; end
      if (flip) r[63] = ~r[63];
    end
    // (sfn2) this side finished and kept: the result, its FPRF, the overflow flag, FR and FI
    (* keep = 1 *) wire [63:0] rk = r;
    (* keep = 1 *) wire [4:0]  fk = (c == FPRF_QNAN || !r[63]) ? c :
                                    (c == FPRF_PINF)  ? FPRF_NINF  :
                                    (c == FPRF_PZERO) ? FPRF_NZERO :
                                    (c == FPRF_PDEN)  ? FPRF_NDEN  : FPRF_NNORM;
    (* keep = 1 *) wire        ok = ovf;
    (* keep = 1 *) wire        rf = ~sd7.invalid & inc7 & ~ovf_dis;
    (* keep = 1 *) wire        xf = ~sd7.invalid & (inexact7 | ovf_dis);
    assign res_k[k]  = rk;
    assign cls_k[k]  = c;
    assign fprf_k[k] = fk;
    assign ovf_k[k]  = ok;
    assign ovfd_k[k] = ovf_dis;
    assign fr_k[k]   = rf;
    assign fi_k[k]   = xf;
  end endgenerate

  wire [63:0] res7 = c1 ? res_k[1] : res_k[0];
  wire [4:0]  cls7 = c1 ? cls_k[1] : cls_k[0];
  wire        ovf7 = c1 ? ovf_k[1] : ovf_k[0];
  wire        ovd7 = c1 ? ovfd_k[1] : ovfd_k[0];
  wire [4:0]  fprf7 = c1 ? fprf_k[1] : fprf_k[0];      // (sfn2) each side's FPRF finished, chosen by the carry

  wire wr7 = ~(sd7.invalid & sd7.ve);
  wire fr7 = c1 ? fr_k[1] : fr_k[0];      // (sfn2)
  wire fi7 = c1 ? fi_k[1] : fi_k[0];

  // (sfn3) EF: the carry, the fraction, and the fraction's trailing zeros without waiting for the rounding add: rounded
  // up, the kept ones from the rounding place (below it the masked bits count too); else the kept bits' own zeros; an
  // overflow to the largest number has none. (A zero, an infinity or a NaN as the addend does not read the count.)
  generate if (EF) begin : g_ef7
    logic [23:0] tu, tn;
    logic [4:0]  ntu, ntn;
    always_comb for (int j = 0; j < 24; j++) begin
      tu[j] = (j == 0) ? 1'b1 : ~ok7[23 - j];
      tn[j] = (j == 0) ? 1'b1 : (r6_q.z[26 - j] & r6_q.keep[26 - j]);
    end
    ppc_fpu_lzc #(.W(24)) u_tu (.clk (clk), .x (tu), .n (ntu));
    ppc_fpu_lzc #(.W(24)) u_tn (.clk (clk), .x (tn), .n (ntn));
    wire omax = ~spc7 & ~r6_q.zero & ~r6_q.tiny & (r6_q.ovf0 | (r6_q.ovf_at & c1)) & ~sd7.oe & ~to_inf;
    assign ef_kc = c1 | c2;
    assign ef_f  = res7[51:29];
`ifdef EFT_BREAK
    assign ef_tz = omax ? 5'd0 : ntn;      // (planted: the rounded-up count not taken)
`else
    assign ef_tz = omax ? 5'd0 : inc7 ? ntu : ntn;
`endif
  end else begin : g_nef7
    assign ef_kc = 1'b0;  assign ef_f = '0;  assign ef_tz = '0;
  end endgenerate
`ifdef VERILATOR
  generate if (EF) begin : g_efchk
    logic [23:0] tr; logic [4:0] ntr;
    always_comb for (int j = 0; j < 24; j++) tr[j] = (j == 0) ? 1'b1 : res7[52 - j];
    ppc_fpu_lzc #(.W(24)) u_tr (.clk (clk), .x (tr), .n (ntr));
    always_ff @(posedge clk) if (!rst && r6_v && !sd7.oe && !sd7.ue) begin
      if ({r6_q.xs, ef_kc ? r6_q.xe1 : r6_q.xe0} != res7[63:52]) $fatal(1, "sfn3 EF: sign / exponent %h kept for carry %b against the result %h", {r6_q.xs, ef_kc ? r6_q.xe1 : r6_q.xe0}, ef_kc, res7);
      if (res7[62:52] == 11'h7FF && (r6_q.xq != res7[51] || r6_q.xnz != (|res7[51:29]))) $fatal(1, "sfn3 EF: the fraction facts differ from the result %h", res7);
      if (res7[62:52] != 11'h7FF && res7[62:52] != 11'd0 && ef_tz != ntr) $fatal(1, "sfn3 EF: trailing zeros %0d against the result %h (%0d)", ef_tz, res7, ntr);
    end
    always_ff @(posedge clk) if (!rst && in_valid && (|in_sel) && (!r6_v || sd7.oe || sd7.ue)) $fatal(1, "sfn3 EF: an S7 operand with S7 empty, or its producer has OE or UE set");
  end endgenerate
`endif
  assign o_valid = r6_v;
  assign o_tag   = sd7.tag;
  assign o_res   = res7;
  always_comb begin
    o_flags            = '0;
    o_flags.wr         = wr7;
    o_flags.frfi_we    = 1'b1;
    o_flags.fr         = fr7;
    o_flags.fi         = fi7;
    o_flags.fprf_we    = wr7;
    o_flags.fpcc_we    = 1'b0;
    o_flags.fprf       = fprf7;
    o_flags.exc.vxsnan = sd7.vxsnan;
    o_flags.exc.vximz  = sd7.vximz;
    o_flags.exc.vxisi  = sd7.vxisi;
    o_flags.exc.ox     = ovf7;
    o_flags.exc.ux     = r6_q.tiny & (sd7.ue | inexact7);
    o_flags.exc.xx     = fi7;
  end

`ifdef VERILATOR
  // the sticky by the trailing-zero compare against ppc_fpu_sfma's per-bit form, and the alignment against the
  // one-shifter form (sh clamped as there)
  logic [6:0] shc1;
  logic [23:0] lost1;
  always_comb begin
    shc1 = raw2 ? 7'd0 : zero2 ? 7'd127 : r1e.sh;
    for (int j = 0; j < 24; j++) lost1[j] = (8'(j) + 8'd51 <= {1'b0, shc1});
  end
  always_ff @(posedge clk)
    if (!rst && r1_v && !special) begin
      if (st2 != |(r1e.b & lost1))
        $fatal(1, "sfn: S2 sticky %b against the mask's (sh %0d, tzb %0d, b %h)", st2, shc1, r1e.tzb, r1e.b);
      if (al2 != ({r1e.b, 50'd0} >> shc1)) $fatal(1, "sfn: S2 alignment differs (sh %0d)", shc1);
    end
  // S3's carry select against the one-add form; S5's assembled count against the count of the magnitude
  wire [75:0] t1x = {27'd0, r2_q.pon ? p2_q : 48'd0, 1'b0} + ax + {75'd0, r2_q.effsub};
  wire [75:0] t2x = aw + ~{27'd0, r2_q.pon ? p2_q : 48'd0, 1'b0} + 76'd1;
  logic [6:0] lzx, tzx;
  logic [74:0] s5rev;
  always_comb for (int i = 0; i < 75; i++) s5rev[i] = r4_q.s[74 - i];
  ppc_fpu_lzc #(.W(75)) u_lzx (.clk (clk), .x (r4_q.s), .n (lzx));
  ppc_fpu_lzc #(.W(75)) u_tzx (.clk (clk), .x (s5rev), .n (tzx));
  always_ff @(posedge clk) begin
    if (!rst && r2_v && (t1 != t1x || (r2_q.effsub && t2 != t2x))) $fatal(1, "sfn: S3 carry select differs");
    if (!rst && r4_v && !r4_q.sd.special && (lz5 != lzx || (r4_q.s != 75'd0 && tz5 != tzx) || r4_q.zero != (r4_q.s == 75'd0)))
      $fatal(1, "sfn: S5 counts lz %0d / %0d tz %0d / %0d", lz5, lzx, tz5, tzx);
    // S5's two sign bits against dd's compares
    if (!rst && r5_v && (r5_q.gt0 != (r5_q.dd > 0) || r5_q.gt25 != (r5_q.dd > exp_t'(25))))
      $fatal(1, "sfn: S5 dd tests (dd %0d)", r5_q.dd);
    // S7's carries against the add's
    if (!rst && r6_v && !spc7 && (c1 != rr7[27] || c2 != rr7[28]))
      $fatal(1, "sfn: S7 lookahead c1 %b c2 %b against the add's %b %b (d25 %b)", c1, c2, rr7[27], rr7[28], r6_q.d25);
  end
`endif

endmodule
