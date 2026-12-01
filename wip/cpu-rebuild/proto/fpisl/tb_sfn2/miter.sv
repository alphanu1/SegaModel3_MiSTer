// the miter: ppc_fpu_sfn (as delivered) and ppc_fpu_sfn2 on the same inputs, every output compared every clock
module miter import ppc_fpu_pkg::*; (input logic clk, rst, input logic v, input logic [3:0] op, input logic [7:0] ctl, input logic [4:0] tag,
  input logic [63:0] a, b, c, output logic bad, output logic ov, output logic [63:0] ores);
  logic v1, v2; logic [4:0] t1, t2; logic [63:0] r1, r2; fpu_flags_t f1, f2;
  ppc_fpu_sfn  #(.TAGW(5), .Q0(1'b1), .PL(1)) u1 (.clk, .rst, .in_valid(v), .in_op(fma_op_t'(op)), .in_ctl(ctl), .in_a(a), .in_b(b), .in_c(c), .in_tag(tag), .o_valid(v1), .o_tag(t1), .o_res(r1), .o_flags(f1));
  ppc_fpu_sfn2 #(.TAGW(5), .Q0(1'b1), .PL(1)) u2 (.clk, .rst, .in_valid(v), .in_op(fma_op_t'(op)), .in_ctl(ctl), .in_a(a), .in_b(b), .in_c(c), .in_tag(tag), .o_valid(v2), .o_tag(t2), .o_res(r2), .o_flags(f2));
  assign bad = v1 != v2 || (v1 && (t1 != t2 || r1 != r2 || f1 != f2));
  assign ov = v1; assign ores = r1;
endmodule
