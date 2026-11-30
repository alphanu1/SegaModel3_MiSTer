// SPDX-License-Identifier: GPL-3.0-or-later
//
// Sega Model 3 core for MiSTer FPGA
//
// An FP operand's exponent tests and leading-zero counts, for ppc_fpu_fma with PRE: made in the cycle that loads the
// operand register and kept beside it. {e0, e1, f0, cn[1:0], lz[5:0]}. LZ = 0 leaves the 53-bit count out (frA and
// frC need only the 16-bit groups).
module ppc_fpu_pre #(parameter bit LZ = 1'b1) (
  input  logic        clk,
  input  logic [63:0] x,
  output logic [10:0] k
);
  wire e0 = x[62:52] == 11'd0;
  wire [52:0] m = {~e0, x[51:0]};
  wire [1:0] cn = (m[52:37] != 16'd0) ? 2'd0 : (m[36:21] != 16'd0) ? 2'd1 : (m[20:5] != 16'd0) ? 2'd2 : 2'd3;
  logic [5:0] lz;
  generate if (LZ) begin : g_lz
    ppc_fpu_lzc #(.W(53)) u_lz (.clk (clk), .x(m), .n(lz));
  end else begin : g_nolz
    assign lz = 6'd0;
  end endgenerate
  assign k = {e0, x[62:52] == 11'h7FF, x[51:0] == 52'd0, cn, lz};
endmodule
