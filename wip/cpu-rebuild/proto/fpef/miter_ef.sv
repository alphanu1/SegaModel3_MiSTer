// the miter for the early forward: ppc_fpu_sfn3 (seven stages, EF) against the reshaped eight-stage unit ppc_fpu_sfn2.
// An operand marked in sel is, for the seven-stage unit, the result its S7 forms in this cycle; the eight-stage unit is
// given that value as a plain operand. The seven-stage unit's outputs, a clock later, against the eight-stage unit's:
// valid, tag, value and every flag, every clock.
module miter_ef import ppc_fpu_pkg::*; (input logic clk, rst, input logic v, input logic [3:0] op, input logic [7:0] ctl, input logic [4:0] tag,
  input logic [63:0] a, b, c, input logic [2:0] sel, output logic bad, output logic ov, output logic elig, output logic [63:0] ores);
  logic v1, v2, v1q; logic [4:0] t1, t2, t1q; logic [63:0] r1, r2, r1q; fpu_flags_t f1, f2, f1q;
  logic [5:0] oe_ue;      // the producer now in S7 was issued with OE or UE set
  always_ff @(posedge clk) oe_ue <= {oe_ue[4:0], ctl[6] | ctl[5]};
  ppc_fpu_sfn3 #(.TAGW(5), .Q0(1'b0), .PL(1), .EF(1'b1)) u1 (.clk, .rst, .in_valid(v), .in_op(fma_op_t'(op)), .in_ctl(ctl), .in_a(a), .in_b(b), .in_c(c), .in_tag(tag), .in_sel(sel),
    .o_valid(v1), .o_tag(t1), .o_res(r1), .o_flags(f1));
  wire [63:0] ra = sel[0] ? r1 : a, rb = sel[1] ? r1 : b, rc = sel[2] ? r1 : c;
  ppc_fpu_sfn2 #(.TAGW(5), .Q0(1'b1), .PL(1)) u2 (.clk, .rst, .in_valid(v), .in_op(fma_op_t'(op)), .in_ctl(ctl), .in_a(ra), .in_b(rb), .in_c(rc), .in_tag(tag),
    .o_valid(v2), .o_tag(t2), .o_res(r2), .o_flags(f2));
  always_ff @(posedge clk) begin v1q <= v1 & ~rst; t1q <= t1; r1q <= r1; f1q <= f1; end
  assign bad = v1q != v2 || (v2 && (t1q != t2 || r1q != r2 || f1q != f2));
  assign ov = v2; assign elig = v1 && !oe_ue[5]; assign ores = r1;
endmodule
