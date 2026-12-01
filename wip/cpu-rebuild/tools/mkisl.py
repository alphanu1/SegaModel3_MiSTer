#!/usr/bin/env python3
# mkisl.py VER: proto/ipipeVERf/ipipe.sv = proto/ipipeVER/ipipe.sv with the FP islands of section 162 beside it (a measurement,
# not a version): the double unit's 12-clock form (dfmc_top) and the seven-stage single unit with the early forward
# (proto/fpef/sfn3_top.sv), every input from a free-running shift register, every output folded into one register
import sys, os
v = sys.argv[1]; s = open('proto/ipipe%s/ipipe.sv' % v).read()
a = "  output logic [31:0] c_xer           // (v42) the committed XER: SO, OV, CA, the byte count\n"; assert s.count(a) == 1
s = s.replace(a, "  output logic [31:0] c_xer,          // (v42) the committed XER: SO, OV, CA, the byte count\n  output logic        fp_o            // (measurement only: the FP islands' outputs folded to a bit)\n")
blk = '''
  // (measurement only, NOTES sections 162, 173) the FP units as islands beside the integer half
  logic [63:0] fz_l = 64'h9E37_79B9_7F4A_7C15;
  always_ff @(posedge clk) fz_l <= {fz_l[62:0], fz_l[63] ^ fz_l[62] ^ fz_l[60] ^ fz_l[59]};
  function automatic logic [63:0] fzr(input int k); fzr = (fz_l << k) | (fz_l >> (64 - k)); endfunction
  wire        fd_v, fd_div, fd_rdy, fs_v; wire [4:0] fd_tag, fs_tag; wire [63:0] fd_res, fs_res; wire [31:0] fd_fl, fs_fl;
  wire [63:0] fz1 = fzr(7), fz2 = fzr(19), fz3 = fzr(31), fz4 = fzr(43), fz5 = fzr(53);
  dfmc_top #(.PRE(1'b1), .P7(1'b1)) u_fd (.clk, .rst,
    .i_v(fz_l[0]), .i_single(fz_l[1]), .i_op(fz_l[5:2]), .i_ctl(fz_l[13:6]), .i_tag(fz_l[18:14]), .i_a(fz1), .i_b(fz2), .i_c(fz3),
    .j_v(fz_l[20]), .j_next(fz_l[21]), .j_special(fz_l[22]), .j_sign(fz_l[23]), .j_sticky(fz_l[24]), .j_cap(fz_l[25]), .j_single(fz_l[26]),
    .j_xx(fz_l[27]), .j_inv(fz_l[28]), .j_zd(fz_l[29]), .j_payload(fz4[51:0]), .j_q(fz5[55:0]), .j_e(fz4[63:50]), .j_e0c(fz5[63:50]),
    .j_sden(fz1[7:0]), .j_ctl(fz2[7:0]), .j_tag(fz3[4:0]), .j_exc(fz4[$bits(ppc_fpu_pkg::fpu_exc_t)-1:0]),
    .o_v(fd_v), .o_div(fd_div), .o_rdy(fd_rdy), .o_tag(fd_tag), .o_res(fd_res), .o_fl(fd_fl));
  sfn3_top u_fs (.clk, .rst, .i_v(fz_l[32]), .i_op(fz_l[36:33]), .i_ctl(fz_l[44:37]), .i_tag(fz_l[49:45]), .i_sel(fz_l[52:50]), .i_a(fz3), .i_b(fz4), .i_c(fz5),
    .o_v(fs_v), .o_tag(fs_tag), .o_res(fs_res), .o_fl(fs_fl));
  always_ff @(posedge clk) fp_o <= ^{fd_v, fd_div, fd_rdy, fd_tag, fd_res, fd_fl, fs_v, fs_tag, fs_res, fs_fl};

'''
i = s.index("\nendmodule", s.index("\nmodule ipipe")) + 1; s = "// (measurement only; not a version, never benched)\n" + s[:i] + blk + s[i:]
os.makedirs('proto/ipipe%sf' % v, exist_ok=True); open('proto/ipipe%sf/ipipe.sv' % v, 'w').write(s)
