#!/usr/bin/env python3
# mk89.py: v89 from v85 (NOTES 195): the TGPR bank swapped into the file's rows at the flush; the others rebuilt; M2's
# registers copied for the operand network (NOM2X takes the copies out)
import sys
p = 'proto/ipipe89/ipipe.sv'; s = open(p).read()
def rep(old, new, n=1):
    global s
    c = s.count(old)
    if c != n: sys.exit('count %d (want %d) for: %s' % (c, n, old[:90]))
    s = s.replace(old, new)

rep('// (v73, on v65:', '''// (v89, on v85: the TGPR shadow off the read. MLAB rows 0-3 hold the bank MSR[TGPR] names; a flush that changes the bit
// exchanges them with the four flip-flop words in its own cycle and the three after it (tgc_q, made with exc_q), before
// the first issue can read them; WB's value into the operands in two LUTs; M2's registers copied for the operand LUTs.
// NOTES 195)
// (v73, on v65:''')

# ---- the register file: 5-bit reads, the swap
rep('''  cf_regfile u_rf (.clk, .ra({ht_a, hr_a}), .rb({ht_b, hr_b}), .rs({ht_s, hr_s}), .qa(rf_a), .qb(rf_b), .qs(rf_s),
                    .qa_t(rf_at), .qb_t(rf_bt), .qs_t(rf_st),
                    .we(wb_we && wb_v && run_e), 
`ifdef TG_BREAK
                    .wa({1'b0, wb_rdk})
`else
                    .wa({tgw_q && wb_rd[4:2] == 3'd0, wb_rdk})
`endif
                   , .wd(wb_res));
`ifdef TG_BREAK
  wire  [5:0] rf_wa = {1'b0, wb_rdk};
`else
  wire  [5:0] rf_wa = {tgw_q && wb_rd[4:2] == 3'd0, wb_rdk};
`endif
''', '''  // (v89) the bank swap. tgc_q: this flush changes MSR[TGPR] (made in exc_q's branch, from the terms MSR's write uses);
  // the swap's cycles are tgc_q's (the flush's own) and sw_q's three after it, rows 0, 1, 2, 3 in turn (sw_k); bank_q is
  // the bank the rows hold. The drain is three for such a flush, so issue cannot come before the fourth cycle after it.
  logic       tgc_q, sw_q, bank_q;
  logic [1:0] sw_k;
`ifdef SWL_BREAK
  // (planted: the swap started a cycle late, from MSR's change, as the first form of NOTES 137 did)
  logic       swl_q;
  always_ff @(posedge clk) swl_q <= tgc_q;
  wire        sw_a = swl_q;
`else
  wire        sw_a = tgc_q;
`endif
  always_ff @(posedge clk)
    if (rst) begin sw_q <= 1'b0; sw_k <= 2'd0; bank_q <= 1'b0; end
    else if (sw_a) begin sw_q <= 1'b1; sw_k <= 2'd1; end
    else if (sw_q) begin sw_k <= sw_k + 2'd1; if (sw_k == 2'd3) begin sw_q <= 1'b0; bank_q <= !bank_q; end end
  cf_regfile89 u_rf (.clk, .ra(hr_a), .rb(hr_b), .rs(hr_s), .qa(rf_a), .qb(rf_b), .qs(rf_s),
                     .we(wb_we && wb_v && run_e), .wa(wb_rd), .wd(wb_res), .sw_a, .sw_b(sw_q), .sw_k, .bank(bank_q));
`ifdef VERILATOR
  // the swap against what it serves: MSR's change foretold right; no issue, WB write or flush during a swap; the rows'
  // bank is MSR[TGPR]'s outside one
  logic tgm_p = 1'b0, tgc_d = 1'b0;
  always_ff @(posedge clk) begin
    tgm_p <= msr_q[17]; tgc_d <= tgc_q;
    if (!rst && (msr_q[17] != tgm_p) != tgc_d) $fatal(1, "the TGPR change foretold differs from MSR's");
    if (!rst && issue && (sw_a || sw_q)) $fatal(1, "an issue during the TGPR swap");
    if (!rst && issue && (sw_a || sw_q) && (|(h.ua ? 5'd0 : 5'd0))) ;
    if (!rst && wb_we && wb_v && run_e && (sw_a || sw_q)) $fatal(1, "a register write during the TGPR swap");
    if (!rst && exc_q && sw_q) $fatal(1, "an exception's flush during the TGPR swap");
    if (!rst && !sw_q && !sw_a && bank_q != msr_q[17]) $fatal(1, "the rows' bank differs from MSR[TGPR] outside a swap");
  end
  int tgs_n = 0; always_ff @(posedge clk) if (!rst && tgc_q) tgs_n <= tgs_n + 1;
  final $display("COV89 TGPR swaps %0d", tgs_n);
`endif
''')
rep('''  wire  [5:0] rf_wa = {tgw_q && wb_rd[4:2] == 3'd0, wb_rdk};''', '', 0) if False else None

# ---- the regfile module
i = s.index('module cf_regfile (')
j = s.index('endmodule', i) + len('endmodule')
s = s[:i] + '''module cf_regfile89 (
  input  logic        clk,
  input  logic [4:0]  ra, rb, rs,
  output logic [31:0] qa, qb, qs,
  input  logic        we,
  input  logic [4:0]  wa,
  input  logic [31:0] wd,
  input  logic        sw_a, sw_b,         // the swap's first cycle (the flush's), and its other three
  input  logic [1:0]  sw_k,               // the row it exchanges
  input  logic        bank                // the bank the rows 0-3 hold (for the check)
);
  // (v89) the 32 GPRs in MLABs 32 deep; rows 0-3 hold the active bank of r0-r3 (TGPR0-3 while MSR[TGPR] = 1), the four
  // flip-flop words the other. A swap cycle writes row sw_k from sh[0] while port s reads its old word into sh[3], the
  // flops shifting down: after rows 0-3 the rows hold the new bank and the flops the old one, both in order.
  (* ramstyle = "MLAB, no_rw_check" *) logic [31:0] mem_a [0:31];
  (* ramstyle = "MLAB, no_rw_check" *) logic [31:0] mem_b [0:31];
  (* ramstyle = "MLAB, no_rw_check" *) logic [31:0] mem_s [0:31];
  logic [31:0] sh [0:3];
  wire         sw = sw_a || sw_b;
  // the write's address through a LUT of its own (the delay the hold wants, v53), the swap's row joined there
`ifdef RFW_BREAK
  (* keep = 1 *) wire [4:0] wa_k = sw ? {3'd0, sw_k} : {wa[4:1], 1'b0};      // (planted: the write address's low bit lost)
`else
  (* keep = 1 *) wire [4:0] wa_k = sw ? {3'd0, sw_k} : wa;
`endif
`ifdef SWD_BREAK
  wire  [31:0] wd_k = (sw && sw_k != 2'd3) ? sh[0] : wd;      // (planted: row 3's swap written with WB's register)
`else
  wire  [31:0] wd_k = sw ? sh[0] : wd;
`endif
  always_ff @(posedge clk) if (we || sw) begin mem_a[wa_k] <= wd_k; mem_b[wa_k] <= wd_k; mem_s[wa_k] <= wd_k; end
  (* keep = 1 *) wire [4:0] ra_k = ra;
  (* keep = 1 *) wire [4:0] rb_k = rb;
  (* keep = 1 *) wire [4:0] rs_k = sw ? {3'd0, sw_k} : rs;
  assign qa = mem_a[ra_k];
  assign qb = mem_b[rb_k];
  assign qs = mem_s[rs_k];
`ifdef SWO_BREAK
  always_ff @(posedge clk) if (sw) begin sh[0] <= sh[1]; sh[1] <= sh[3]; sh[2] <= sh[2]; sh[3] <= qs; end      // (planted: the shift out of order)
`else
  always_ff @(posedge clk) if (sw) begin sh[0] <= sh[1]; sh[1] <= sh[2]; sh[2] <= sh[3]; sh[3] <= qs; end
`endif
`ifdef VERILATOR
  // against a 64-entry file of both banks: every port's word outside a swap at {bank, row} for rows 0-3, and the flops
  // as the other bank's four
  logic [31:0] ref64 [0:63];
  logic [63:0] ref_w = '0;
  always_ff @(posedge clk) if (we && !sw) begin ref64[{bank && wa[4:2] == 3'd0, 1'b0, wa}] <= wd; ref_w[{bank && wa[4:2] == 3'd0, 1'b0, wa}] <= 1'b1; end
  function automatic logic [5:0] lg(input logic [4:0] r); lg = {bank && r[4:2] == 3'd0, 1'b0, r}; endfunction
  always_ff @(posedge clk) if (!sw) begin
    if ((ref_w[lg(ra)] && qa != ref64[lg(ra)]) || (ref_w[lg(rb)] && qb != ref64[lg(rb)]) || (ref_w[lg(rs)] && qs != ref64[lg(rs)]))
      $fatal(1, "the register file's word differs from the 64-entry file's");
    for (int k = 0; k < 4; k++) if (ref_w[{!bank, 3'd0, 2'(k)}] && sh[k] != ref64[{!bank, 3'd0, 2'(k)}])
      $fatal(1, "the other bank's word %0d differs from the 64-entry file's", k);
  end
`endif
endmodule''' + s[j:]

# ---- tgc_q made with exc_q; the drain
rep('''      redir_q <= 1'b0; exc_q <= 1'b0; flq <= 1'b0;''', '''      redir_q <= 1'b0; exc_q <= 1'b0; flq <= 1'b0; tgc_q <= 1'b0;''')
rep('''    if (rst) begin ex_v <= 1'b0; m1_v <= 1'b0; m2_v <= 1'b0; wb_v <= 1'b0; redir_q <= 1'b0; exc_q <= 1'b0;''',
    '''    if (rst) begin ex_v <= 1'b0; m1_v <= 1'b0; m2_v <= 1'b0; wb_v <= 1'b0; redir_q <= 1'b0; exc_q <= 1'b0; tgc_q <= 1'b0;''')
rep('''          exc_q <= 1'b1; flq <= 1'b1; flq_d <= 1'b1; wb_x <= m2_fault ? 2'd1 : m2.rfi ? 2'd2 : 2'd3;''',
    '''          exc_q <= 1'b1; flq <= 1'b1; flq_d <= 1'b1; wb_x <= m2_fault ? 2'd1 : m2.rfi ? 2'd2 : 2'd3;
          // (v89) MSR[TGPR] after this flush, by the terms of MSR's write below: a TLB miss sets it, any other fault and
          // rfi clear it, mtmsr takes its register's bit, another sync keeps it
`ifdef TGR_BREAK
          tgc_q <= (m2_fault ? (m2_cause >= 4'd2 && m2_cause <= 4'd5) : m2.msrw ? m2_y[17] : msr_q[17]) != msr_q[17];      // (planted: rfi taken as keeping it)
`else
          tgc_q <= (m2_fault ? (m2_cause >= 4'd2 && m2_cause <= 4'd5) : m2.rfi ? 1'b0 : m2.msrw ? m2_y[17] : msr_q[17]) != msr_q[17];
`endif''')
rep('''      if (ft_q || fa_q) begin exc_q <= 1'b1; flq <= 1'b1; flq_d <= 1'b1; wb_exc <= 1'b1; wb_we <= 1'b0; wb_st <= 1'b0;''',
    '''      if (ft_q || fa_q) begin exc_q <= 1'b1; flq <= 1'b1; flq_d <= 1'b1; wb_exc <= 1'b1; wb_we <= 1'b0; wb_st <= 1'b0;
        tgc_q <= (!fa_q && {1'b0, t_cq} >= 4'd2 && {1'b0, t_cq} <= 4'd5) != msr_q[17];      // (v89) as MSR's write: x_tm''')
rep('''      if (flush) begin drain_q <= 2'd2; drain0_q <= 1'b0; end''',
    '''      if (flush) begin drain_q <= tgc_q ? 2'd3 : 2'd2; drain0_q <= 1'b0; end      // (v89) three across a TGPR swap''')

# ---- the shadow out of the operand choice; the others rebuilt
rep('''  (* keep = 1 *) wire [31:0] ot_xw = ({32{fs_x[3]}} & wb_res) | ({32{fsh_x}} & rf_at);      // (v57) WB's register or a shadow (v61: as v59)
  (* keep = 1 *) wire [31:0] ot_x = ({32{fl_x}} & m2_val) | ({32{fs_x[1]}} & m1_res) | ot_xw;''',
'''  // (v89) no shadow here any more (the rows hold the bank MSR[TGPR] names). M2's value for the operand LUTs from copies of
  // M2's registers of their own (m2_rx, m2_wx: read by nothing else, so placed for these LUTs and shared with no M2
  // logic); x's and s's others one LUT: M2's group, M1's value, WB's register (two LUTs from WB to the operand)
`ifdef NOM2X
  wire  [31:0] m2_rx = m2_res, m2_wx = m2_word;
`else
  (* dont_merge *) logic [31:0] m2_rx, m2_wx;
`endif
`ifdef YGR_BREAK
  wire  [31:0] m2_gx = m2_wx;      // (planted: the load word's gate left out)
`else
  wire  [31:0] m2_gx = m2_wx & m2_wm;
`endif
  (* keep = 1 *) wire [31:0] om_x = {32{fl_x}} & (m2_rx | m2_gx);
  (* keep = 1 *) wire [31:0] om_y = {32{fl_y}} & (m2_rx | m2_gx);
  (* keep = 1 *) wire [31:0] om_s = {32{fl_s}} & (m2_rx | m2_gx);
`ifdef WBX_BREAK
  (* keep = 1 *) wire [31:0] ot_x = om_x | ({32{fs_x[1]}} & m1_res);      // (planted: WB's term left out of x's others)
`else
  (* keep = 1 *) wire [31:0] ot_x = om_x | ({32{fs_x[1]}} & m1_res) | ({32{fs_x[3]}} & wb_res);
`endif''')
rep('''`ifdef YGR_BREAK
  (* keep = 1 *) wire [31:0] oa_y = ({32{fl_y}} & m2_res) | ({32{fl_y}} & m2_word) | ({32{fs_y[1]}} & m1_res);      // (planted: the load word's gate left out)
`else
  (* keep = 1 *) wire [31:0] oa_y = ({32{fl_y}} & m2_res) | ({32{fl_y}} & m2_word & m2_wm) | ({32{fs_y[1]}} & m1_res);
`endif
  (* keep = 1 *) wire [31:0] ot_yw = ({32{fs_y[3]}} & wb_res) | ({32{fsh_y}} & rf_bt);      // (v57; v61 as v59)
  (* keep = 1 *) wire [31:0] ob_y = ({32{h.uimm}} & h.imm) | ({32{h.ylr}} & lr_q) | ({32{h.yctr}} & ctr_q);
  (* keep = 1 *) wire [31:0] ot_y = oa_y | ob_y | ot_yw | {27'd0, {5{!h.ub && (h.rot || h.slow)}} & h.sh};''',
'''  // (v89) y: M2's group, M1's value (its own LUT), the immediate / LR / CTR, and WB's register straight into the last LUT
  (* keep = 1 *) wire [31:0] m1_y = {32{fs_y[1]}} & m1_res;
  (* keep = 1 *) wire [31:0] ob_y = ({32{h.uimm}} & h.imm) | ({32{h.ylr}} & lr_q) | ({32{h.yctr}} & ctr_q);
  (* keep = 1 *) wire [31:0] ot_y = om_y | m1_y | ob_y | ({32{fs_y[3]}} & wb_res) | {27'd0, {5{!h.ub && (h.rot || h.slow)}} & h.sh};''')
rep('''  always_ff @(posedge clk) if (!rst && ot_y != (({32{fl_y}} & m2_val) | ({32{fs_y[1]}} & m1_res) | ot_yw |''',
    '''  always_ff @(posedge clk) if (!rst && ot_y != (({32{fl_y}} & m2_val) | ({32{fs_y[1]}} & m1_res) | ({32{fs_y[3]}} & wb_res) |''')
rep('''  (* keep = 1 *) wire [31:0] ot_sw = ({32{fs_s[3]}} & wb_res) | ({32{fsh_s}} & rf_st);      // (v57)
  (* keep = 1 *) wire [31:0] ot_s = ({32{fl_s}} & m2_val) | ({32{fs_s[1]}} & m1_res) | ot_sw;''',
'''  (* keep = 1 *) wire [31:0] ot_s = om_s | ({32{fs_s[1]}} & m1_res) | ({32{fs_s[3]}} & wb_res);
`ifdef VERILATOR
  // the others against v85's, the shadow's term gone (the rows hold it); the copies against M2's registers
  always_ff @(posedge clk) if (!rst && ({ot_x, ot_s} != {({32{fl_x}} & m2_val) | ({32{fs_x[1]}} & m1_res) | ({32{fs_x[3]}} & wb_res),
                                                       ({32{fl_s}} & m2_val) | ({32{fs_s[1]}} & m1_res) | ({32{fs_s[3]}} & wb_res)}))
    $fatal(1, "x's or s's others differ from the AND-OR");
  always_ff @(posedge clk) if (!rst && {m2_rx, m2_wx} != {m2_res, m2_word}) $fatal(1, "M2's copies for the operands differ from M2's registers");
`endif''')
rep('''`ifdef SHR_BREAK
  wire       fsh_x = 1'b0, fsh_y = 1'b0, fsh_s = 1'b0;      // (planted: the shadows read from the MLABs' GPR0-3)
`else
  wire       fsh_x = fs_x[4] && ht_a, fsh_y = fs_y[4] && ht_b, fsh_s = fs_s[4] && ht_s;
`endif
  (* keep = 1 *) wire [1:0] en_x = fsg_x ? 2'd2 : fx_x ? 2'd3 : (fs_x[4] && !fsh_x) ? 2'd1 : 2'd0;      // (v61: as v59)
  (* keep = 1 *) wire [1:0] en_y = fsg_y ? 2'd2 : fx_y ? 2'd3 : (fs_y[4] && !fsh_y) ? 2'd1 : 2'd0;
  (* keep = 1 *) wire [1:0] en_s = fsg_s ? 2'd2 : fx_s ? 2'd3 : (fs_s[4] && !fsh_s) ? 2'd1 : 2'd0;''',
'''  // (v89) the file's word whenever the file is the source: the rows hold the bank MSR[TGPR] names
  (* keep = 1 *) wire [1:0] en_x = fsg_x ? 2'd2 : fx_x ? 2'd3 : fs_x[4] ? 2'd1 : 2'd0;
  (* keep = 1 *) wire [1:0] en_y = fsg_y ? 2'd2 : fx_y ? 2'd3 : fs_y[4] ? 2'd1 : 2'd0;
  (* keep = 1 *) wire [1:0] en_s = fsg_s ? 2'd2 : fx_s ? 2'd3 : fs_s[4] ? 2'd1 : 2'd0;''')
for pt in 'xys':
    rf = {'x': 'rf_a', 'y': 'rf_b', 's': 'rf_s'}[pt]
    rep('({32{fs_%s[4] && !fsh_%s}} & %s)' % (pt, pt, rf), '({32{fs_%s[4]}} & %s)' % (pt, rf))
rep('''  logic [31:0] rf_at, rf_bt, rf_st;\n''', '')

# ---- the copies loaded with M2's registers
rep('''        m2_res <= m2_oth | m1_mw;      // (v54) the product's word joins last; a multiply reads no SPR (asserted), so v52's value''',
    '''        m2_res <= m2_oth | m1_mw;      // (v54) the product's word joins last; a multiply reads no SPR (asserted), so v52's value
`ifndef NOM2X
        m2_rx <= m2_oth | m1_mw;      // (v89) the operand LUTs' copy
`endif''')
rep('''        m2_word <= m1_pword; m2_h4 <= m1_h4;''', '''        m2_word <= m1_pword; m2_h4 <= m1_h4;
`ifndef NOM2X
`ifdef M2X_BREAK
        m2_wx <= {m1_pword[31:8], m1_pword[7:0] & 8'h7F};      // (planted: the copy's bit 7 lost)
`else
        m2_wx <= m1_pword;      // (v89) the operand LUTs' copy
`endif
`endif''')
open(p, 'w').write(s)
print('ok')
