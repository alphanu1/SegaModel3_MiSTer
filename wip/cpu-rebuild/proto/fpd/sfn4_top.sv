// cpu-rebuild, a measurement: the seven-stage single unit with the op's facts decoded in front of its input register
// (proto/fpd/ppc_fpu_sfn4.sv, Q0 = 0, PL = 1, PD = 1) alone or as an island: every input from a register, every output into one.
// The decode is made here, in the cycle before the unit's S1, as the issuer would make it.
module sfn4_top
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
  function automatic logic [3:0] sfn4_dec(input fma_op_t op);      // {has_b, has_c, subb, negr}
    case (op)
      FMA_ADD:   sfn4_dec = 4'b1000;
      FMA_SUB:   sfn4_dec = 4'b1010;
      FMA_MUL:   sfn4_dec = 4'b0100;
      FMA_MSUB:  sfn4_dec = 4'b1110;
      FMA_NMADD: sfn4_dec = 4'b1101;
      FMA_NMSUB: sfn4_dec = 4'b1111;
      default:   sfn4_dec = 4'b1100;
    endcase
  endfunction
  logic r_rst, r_v; logic [3:0] r_dec; logic [7:0] r_ctl; logic [4:0] r_tag; logic [63:0] ra, rb, rc;
  always_ff @(posedge clk) begin r_rst <= rst; r_v <= i_v; r_dec <= sfn4_dec(fma_op_t'(i_op)); r_ctl <= i_ctl; r_tag <= i_tag; ra <= i_a; rb <= i_b; rc <= i_c; end
  logic ov; logic [4:0] ot; logic [63:0] ores; fpu_flags_t ofl;
  ppc_fpu_sfn4 #(.TAGW(5), .Q0(1'b0), .PL(1), .PD(1'b1)) u (
    .clk, .rst(r_rst), .in_valid(r_v), .in_op(FMA_ADD), .in_ctl(r_ctl), .in_a(ra), .in_b(rb), .in_c(rc), .in_tag(r_tag), .in_dec(r_dec),
    .o_valid(ov), .o_tag(ot), .o_res(ores), .o_flags(ofl));
  always_ff @(posedge clk) begin o_v <= ov; o_tag <= ot; o_res <= ores; o_fl <= 32'(ofl); end
endmodule
