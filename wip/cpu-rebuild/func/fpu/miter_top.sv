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
// cpu-func: the miter of cf_fpu_units against today's ppc_fpu_fast as ppc_core builds it (FAST 1, CV 4, DS 3, no
// early forward), both on the same issue port (miter.cpp drives it and compares the two result streams in order).
// The r_* outputs are today's unit, n_* the new one.

module miter_top
  import ppc_fpu_pkg::*;
(
  input  logic        clk,
  input  logic        rst,

  input  logic        f_valid,
  input  logic [3:0]  f_op,
  input  logic        f_single,
  input  logic [7:0]  f_ctl,
  input  logic [63:0] f_a, f_b, f_c,
  input  logic [7:0]  f_tag,
  input  logic        f_fast,
  input  logic        f_cvt,
  output logic        f_route,

  input  logic        d_start,
  input  logic [1:0]  d_op,
  input  logic        d_single,
  input  logic [7:0]  d_ctl,
  input  logic [63:0] d_a, d_b,
  input  logic [7:0]  d_tag,

  output logic        r_fast_ok, r_cvt_ok, r_dbl_ok, r_busy, r_inj_req,
  output logic        r_valid, r_div,
  output logic [7:0]  r_tag,
  output logic [63:0] r_res,
  output logic [31:0] r_flags,

  output logic        n_fast_ok, n_cvt_ok, n_dbl_ok, n_busy, n_inj_req,
  output logic        n_valid, n_div,
  output logic [7:0]  n_tag,
  output logic [63:0] n_res,
  output logic [31:0] n_flags
);

  assign f_route = fpu_fast_route(fma_op_t'(f_op), f_single, f_a, f_b, f_c);

  fpu_flags_t rf, nf;
  assign r_flags = 32'(rf);
  assign n_flags = 32'(nf);

  ppc_fpu_fast #(.TAGW(8), .EF(1'b0), .SF(1'b1), .CV(4), .DS(3)) u_ref (
    .clk (clk), .rst (rst),
    .f_valid (f_valid), .f_op (fma_op_t'(f_op)), .f_single (f_single), .f_fast (f_fast), .f_ctl (f_ctl),
    .f_a (f_a), .f_b (f_b), .f_c (f_c), .f_ad (f_a), .f_bd (f_b), .f_cd (f_c), .f_tag (f_tag),
    .f_sel ('0), .f_aq (f_a), .f_bq (f_b), .f_cq (f_c), .f_ax (f_a), .f_bx (f_b), .f_cx (f_c),
    .f_fast_ok (r_fast_ok), .f_cvt (f_cvt), .f_cvt_ok (r_cvt_ok), .f_dbl_ok (r_dbl_ok),
    .d_start (d_start), .d_op (div_op_t'(d_op)), .d_single (d_single), .d_ctl (d_ctl),
    .d_a (d_a), .d_b (d_b), .d_tag (d_tag), .d_busy (r_busy), .d_inj_req (r_inj_req),
    .out_valid (r_valid), .out_tag (r_tag), .out_div (r_div), .out_res (r_res), .out_flags (rf)
  );

  cf_fpu_units #(.TAGW(8), .CV(4)) u_new (
    .clk (clk), .rst (rst),
    .f_valid (f_valid), .f_op (fma_op_t'(f_op)), .f_single (f_single), .f_fast (f_fast), .f_ctl (f_ctl),
    .f_a (f_a), .f_b (f_b), .f_c (f_c), .f_ad (f_a), .f_bd (f_b), .f_cd (f_c), .f_tag (f_tag),
    .f_fast_ok (n_fast_ok), .f_cvt (f_cvt), .f_cvt_ok (n_cvt_ok), .f_dbl_ok (n_dbl_ok),
    .d_start (d_start), .d_op (div_op_t'(d_op)), .d_single (d_single), .d_ctl (d_ctl),
    .d_a (d_a), .d_b (d_b), .d_tag (d_tag), .d_busy (n_busy), .d_inj_req (n_inj_req),
    .out_valid (n_valid), .out_tag (n_tag), .out_div (n_div), .out_res (n_res), .out_flags (nf)
  );

endmodule
