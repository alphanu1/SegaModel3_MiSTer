// the miter for the amount by two adds: sfn5_top (AS = 1) against sfn2_top with Q0 = 0 (the seven-stage unit as decided)
// on the same inputs: valid, tag, value and every flag, every clock
module miter_as (input logic clk, rst, input logic v, input logic [3:0] op, input logic [7:0] ctl, input logic [4:0] tag,
  input logic [63:0] a, b, c, output logic bad, output logic ov, output logic [63:0] ores);
  logic v1, v2; logic [4:0] t1, t2; logic [63:0] r1, r2; logic [31:0] f1, f2;
  sfn5_top #(.Q0(1'b0), .AS(1'b1)) u1 (.clk, .rst, .i_v(v), .i_op(op), .i_ctl(ctl), .i_tag(tag), .i_a(a), .i_b(b), .i_c(c), .o_v(v1), .o_tag(t1), .o_res(r1), .o_fl(f1));
  sfn2_top #(.Q0(1'b0)) u2 (.clk, .rst, .i_v(v), .i_op(op), .i_ctl(ctl), .i_tag(tag), .i_a(a), .i_b(b), .i_c(c), .o_v(v2), .o_tag(t2), .o_res(r2), .o_fl(f2));
  assign bad = v1 != v2 || (v1 && (t1 != t2 || r1 != r2 || f1 != f2));
  assign ov = v2; assign ores = r2;
endmodule
