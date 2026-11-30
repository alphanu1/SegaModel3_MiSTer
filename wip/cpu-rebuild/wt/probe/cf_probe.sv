// cpu-rebuild: the pipeline prototype with both caches (proto/ipipe18 ... ipipe37) inside the full chip, fed from a mixing
// register of its own and ending in registers that are kept. Timing only: Model3.sdc limits every path inside this
// instance to 7.143 ns (140 MHz).
(* altera_attribute = "-name AUTO_SHIFT_REGISTER_RECOGNITION OFF" *)
module cf_probe (input logic clk);
  (* noprune *) logic [255:0] x = 256'h1;
  always_ff @(posedge clk) x <= {x[254:0], x[255] ^ x[253] ^ x[100] ^ x[98]} ^ {x[60:0], x[255:61]} ^ 256'h5;
  logic        rt_v, rt_exc, rt_we, c_ca;
  logic [3:0]  rt_cause;
  logic [29:0] rt_pc;
  logic [4:0]  rt_rd;
  logic [31:0] rt_val, c_cr, c_lr, c_ctr, c_xer;      // (v42) c_xer
  // (probeX23) the inputs that are a reduction of the mixing register go through a register, as a core's reset and
  // events do: the reductions were in the probe's own near-critical list
  logic r_rst, r_ipg, r_ipw, r_imiss, r_ev, r_exc, r_mw, r_xi;
  always_ff @(posedge clk) begin
    r_rst <= &x[127:118]; r_ipg <= &x[135:131]; r_ipw <= &x[139:136]; r_imiss <= &x[143:140]; r_ev <= &x[149:144]; r_exc <= &x[9:4]; r_xi <= &x[181:176]; r_mw <= &x[191:184];
  end
  ipipe #(.ROTF(1'b0)) u_ip (
    .clk, .rst(r_rst),
    .im_we(x[0]), .im_way(x[129:128]), .tg_i(x[130]), .inj_ipw(r_ipw),
    .inj_imiss(r_imiss), .ev_req(r_ev), .ev_way(x[151:150]), .ev_set(x[158:152]),
    .im_wa({x[183], x[10:1]}), .im_wd(x[42:11]),
    .tg_we(x[86]), .tg_way(x[88:87]), .tg_set(x[95:89]), .tg_d(x[115:96]),
    .ext_int(r_xi), .tb_tick(x[182]), .inj_miss(x[116]), .inj_exc(r_exc), .inj_pw(x[117]), .inj_n(x[3:0]),
    .rt_v, .rt_exc, .rt_we, .rt_cause(rt_cause), .rt_pc, .rt_rd, .rt_val, .c_cr, .c_lr, .c_ctr, .c_ca, .c_xer);
  (* noprune *) logic [31:0] o_a, o_b;
  always_ff @(posedge clk) begin
    o_a <= rt_val ^ c_cr ^ {rt_pc, rt_v, rt_exc};
    o_b <= c_lr ^ c_ctr ^ {26'd0, rt_rd, rt_we} ^ {31'd0, c_ca} ^ {25'd0, rt_cause, 3'd0} ^ c_xer;
  end
endmodule
