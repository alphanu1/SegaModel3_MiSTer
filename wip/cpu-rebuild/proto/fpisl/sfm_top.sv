// cpu-rebuild, a measurement (NOTES section 152): the 8-stage single unit (wt/dmc's ppc_fpu_sfma) alone as an island, every
// input from a register and every output into one
module sfm_top
  import ppc_fpu_pkg::*;
(
  input  logic        clk, rst,
  input  logic        i_v,
  input  logic [3:0]  i_op,
  input  logic [7:0]  i_ctl,
  input  logic [4:0]  i_tag,
  input  logic [63:0] i_a, i_b, i_c,
  output logic        o_v,
  output logic [4:0]  o_tag,
  output logic [63:0] o_res,
  output logic [31:0] o_fl
);
  logic r_rst, r_v; logic [3:0] r_op; logic [7:0] r_ctl; logic [4:0] r_tag; logic [63:0] ra, rb, rc;
  always_ff @(posedge clk) begin r_rst <= rst; r_v <= i_v; r_op <= i_op; r_ctl <= i_ctl; r_tag <= i_tag; ra <= i_a; rb <= i_b; rc <= i_c; end
  logic ov; logic [4:0] ot; logic [63:0] ores; fpu_flags_t ofl;
  ppc_fpu_sfma #(.TAGW(5), .EF(1'b0)) u (
    .clk, .rst(r_rst), .in_valid(r_v), .in_op(fma_op_t'(r_op)), .in_ctl(r_ctl), .in_a(ra), .in_b(rb), .in_c(rc), .in_tag(r_tag),
    .in_sel('0), .in_aq(64'd0), .in_bq(64'd0), .in_cq(64'd0), .in_ax(64'd0), .in_bx(64'd0), .in_cx(64'd0), .in_fo(64'd0),
    .o_valid(ov), .o_tag(ot), .o_res(ores), .o_flags(ofl));
  always_ff @(posedge clk) begin o_v <= ov; o_tag <= ot; o_res <= ores; o_fl <= 32'(ofl); end
endmodule
