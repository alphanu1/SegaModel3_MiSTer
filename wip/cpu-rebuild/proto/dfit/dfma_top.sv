// cpu-rebuild step 5: ppc_fpu_fma (the double unit) alone for a fit; every input from a register, the injection port
// driven from registers too (the divider's result registers in the real FPU), x_* off
module dfma_top
  import ppc_fpu_pkg::*;
#(parameter bit IT = 1'b0, parameter bit SH4 = 1'b0,
  parameter bit P1A = 1'b1, P2 = 1'b1, P3 = 1'b1, P4A = 1'b1, P5A = 1'b1, P5 = 1'b1, P6A = 1'b1, P6 = 1'b1, P7 = 1'b1) (
  input  logic        clk, rst,
  input  logic        i_v, i_single,
  input  logic [3:0]  i_op,
  input  logic [7:0]  i_ctl,
  input  logic [4:0]  i_tag,
  input  logic [63:0] i_a, i_b, i_c,
  input  logic        j_v, j_next, j_special, j_sign, j_sticky, j_cap, j_single, j_xx, j_inv, j_zd,
  input  logic [51:0] j_payload,
  input  logic [55:0] j_q,
  input  logic [13:0] j_e, j_e0c,
  input  logic [7:0]  j_sden, j_ctl,
  input  logic [4:0]  j_tag,
  input  logic [$bits(fpu_exc_t)-1:0] j_exc,
  output logic        o_v, o_div, o_rdy,
  output logic [4:0]  o_tag,
  output logic [63:0] o_res,
  output logic [31:0] o_fl
);
  logic r_rst, r_v, r_single; logic [3:0] r_op; logic [7:0] r_ctl; logic [4:0] r_tag; logic [63:0] ra, rb, rc;
  logic q_v, q_next, q_special, q_sign, q_sticky, q_cap, q_single, q_xx, q_inv, q_zd;
  logic [51:0] q_payload; logic [55:0] q_q; logic [13:0] q_e, q_e0c; logic [7:0] q_sden, q_ctl; logic [4:0] q_tag;
  logic [$bits(fpu_exc_t)-1:0] q_exc;
  always_ff @(posedge clk) begin
    r_rst <= rst; r_v <= i_v; r_single <= i_single; r_op <= i_op; r_ctl <= i_ctl; r_tag <= i_tag;
    ra <= i_a; rb <= i_b; rc <= i_c;
    q_v <= j_v; q_next <= j_next; q_special <= j_special; q_sign <= j_sign; q_sticky <= j_sticky; q_cap <= j_cap;
    q_single <= j_single; q_xx <= j_xx; q_inv <= j_inv; q_zd <= j_zd; q_payload <= j_payload; q_q <= j_q;
    q_e <= j_e; q_e0c <= j_e0c; q_sden <= j_sden; q_ctl <= j_ctl; q_tag <= j_tag; q_exc <= j_exc;
  end
  logic ov, od, rdy; logic [4:0] ot; logic [63:0] ores; fpu_flags_t ofl;
  ppc_fpu_fma #(.TAGW(5), .IT(IT), .SH4(SH4), .P1A(P1A), .P2(P2), .P3(P3), .P4A(P4A), .P5A(P5A), .P5(P5), .P6A(P6A), .P6(P6), .P7(P7)) u (
    .clk, .rst(r_rst), .in_valid(r_v), .in_op(fma_op_t'(r_op)), .in_single(r_single), .in_ctl(r_ctl),
    .in_a(ra), .in_b(rb), .in_c(rc), .in_tag(r_tag),
    .inj_valid(q_v), .inj_next(q_next), .inj_ready(rdy), .inj_special(q_special), .inj_payload(q_payload),
    .inj_sign(q_sign), .inj_q(q_q), .inj_sticky(q_sticky), .inj_e(q_e), .inj_e0c(q_e0c), .inj_sden(q_sden),
    .inj_cap(q_cap), .inj_single(q_single), .inj_ctl(q_ctl), .inj_xx_en(q_xx), .inj_exc(fpu_exc_t'(q_exc)),
    .inj_invalid(q_inv), .inj_zdiv(q_zd), .inj_tag(q_tag),
    .x_valid(1'b0), .x_tag(5'd0), .x_res(64'd0), .x_flags('0),
    .out_valid(ov), .out_tag(ot), .out_div(od), .out_res(ores), .out_flags(ofl));
  always_ff @(posedge clk) begin
    o_v <= ov; o_div <= od; o_rdy <= rdy; o_tag <= ot; o_res <= ores; o_fl <= 32'(ofl);
  end
endmodule
