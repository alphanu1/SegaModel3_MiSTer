// cpu-rebuild, a measurement: the seven-stage single unit with the early forward (proto/fpef/ppc_fpu_sfn3.sv, Q0 = 0, PL = 1,
// EF = 1) alone as an island: every input from a register (the operand marks too), every output into one
module sfn3_top
  import ppc_fpu_pkg::*;
(
  input  logic        clk, rst,
  input  logic        i_v,
  input  logic [3:0]  i_op,
  input  logic [7:0]  i_ctl,
  input  logic [4:0]  i_tag,
  input  logic [2:0]  i_sel,
  input  logic [63:0] i_a, i_b, i_c,
  output logic        o_v,
  output logic [4:0]  o_tag,
  output logic [63:0] o_res,
  output logic [31:0] o_fl
);
  logic r_rst, r_v; logic [3:0] r_op; logic [7:0] r_ctl; logic [4:0] r_tag; logic [2:0] r_sel; logic [63:0] ra, rb, rc;
  always_ff @(posedge clk) begin r_rst <= rst; r_v <= i_v; r_op <= i_op; r_ctl <= i_ctl; r_tag <= i_tag; r_sel <= i_sel; ra <= i_a; rb <= i_b; rc <= i_c; end
  logic ov; logic [4:0] ot; logic [63:0] ores; fpu_flags_t ofl;
  ppc_fpu_sfn3 #(.TAGW(5), .Q0(1'b0), .PL(1), .EF(1'b1)) u (
    .clk, .rst(r_rst), .in_valid(r_v), .in_op(fma_op_t'(r_op)), .in_ctl(r_ctl), .in_a(ra), .in_b(rb), .in_c(rc), .in_tag(r_tag), .in_sel(r_sel),
    .o_valid(ov), .o_tag(ot), .o_res(ores), .o_flags(ofl));
  always_ff @(posedge clk) begin o_v <= ov; o_tag <= ot; o_res <= ores; o_fl <= 32'(ofl); end
endmodule
