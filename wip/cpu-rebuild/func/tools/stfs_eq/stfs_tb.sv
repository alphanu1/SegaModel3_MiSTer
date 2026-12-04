module stfs_tb;
  function automatic logic [31:0] stfs_f(input logic [63:0] d);
    logic [10:0] e; logic [52:0] m, t; logic [22:0] dn; logic c0, c1, s873;
    e = d[62:52]; m = {1'b1, d[51:0]};
    c0 = e > 11'd896; c1 = !c0 && e >= 11'd874;
    s873 = e == 11'd873 && d[51:0] != 52'd0;
    dn = '0;
    for (int k = 0; k < 32; k++)
`ifdef SLW_BREAK
      if (e[4:0] == 5'(k)) begin t = m >> ((k == 0) ? 1 : 32 - k); dn = t[51:29]; end      // (planted: the denormal's shift one short)
`else
      if (e[4:0] == 5'(k)) begin t = m >> ((k == 0) ? 1 : 33 - k); dn = t[51:29]; end
`endif
    stfs_f = c0 ? {d[63:62], d[58:29]} : c1 ? {d[63], 8'd0, dn} : {d[63], 30'd0, s873};
  endfunction
  logic [63:0] d; logic [31:0] w; int bad = 0, n = 0;
  ppc_fpu_ldst #(.PIPE(1'b0)) u (.clk(1'b0), .lfs_word(32'd0), .lfs_dbl(), .stfs_dbl(d), .stfs_en(1'b1), .stfs_word(w));
  initial begin
    for (int e = 0; e < 2048; e++) for (int r = 0; r < 2003; r++) begin
      d[63] = $urandom & 1; d[62:52] = 11'(e);
      d[51:0] = (r == 0) ? 52'd0 : (r == 1) ? 52'd1 : (r == 2) ? {52{1'b1}} : {20'($urandom), $urandom};
      #1; n++;
      if (stfs_f(d) != w) begin bad++; if (bad < 5) $display("MISMATCH %016x: %08x against %08x", d, stfs_f(d), w); end
    end
    $display("stfs_eq: %0d of %0d differ", bad, n); $finish;
  end
endmodule
