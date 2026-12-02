#!/usr/bin/env python3
# mk89c.py: v89c from v89b (NOTES 199): EX's mtcrf fields and the CR's flush as registers; M2's value for the operands made
# once with every select in the last LUT; the hash takeover's SPR matches as registers
import sys
p = 'proto/ipipe89c/ipipe.sv'; s = open(p).read()
def rep(old, new, n=1):
    global s
    c = s.count(old)
    if c != n: sys.exit('count %d (want %d) for: %s' % (c, n, old[:100]))
    s = s.replace(old, new)
rep('// (v89b, on v89:', '''// (v89c, on v89b: EX's mtcrf by field (exm_q) and a copy of the flush for the CR (flq_c) as registers; M2's value for the
// operands made once (om_v) with each port's M2 select in its last LUT; the hash takeover's SPR matches in WB and M2 as
// registers (wsp_q, msp_q). NOTES 199)
// (v89b, on v89:''')
# ---- 1. the CR
rep('''  logic [31:0] crn, crr;
  logic [7:0]  cr_e, cr_m;''', '''  logic [31:0] crn, crr;
  logic [7:0]  cr_e, cr_m;
  (* dont_merge *) logic [7:0] exm_q;      // (v89c) EX holds a live mtcrf writing field f (loaded and cleared as ex_v is)
  (* dont_merge *) logic       flq_c;      // (v89c) the flush, a copy for the CR alone''')
rep('''      cr_e[f] = ex_live && ex.mtc && ex_fxm[7 - f];''', '''`ifdef FLC_BREAK
      cr_e[f] = exm_q[f];      // (planted: a flushed mtcrf in EX written)
`else
      cr_e[f] = exm_q[f] && !flq_c;
`endif''')
rep('''  wire ex_m0 = ex_live && ex.mtc && ex_fxm[7];      // mtcrf in EX writes field 0: it is younger than a record form in M1''',
    '''  wire ex_m0 = exm_q[0] && !flq_c;      // mtcrf in EX writes field 0: it is younger than a record form in M1 (v89c: from registers)
`ifdef VERILATOR
  always_ff @(posedge clk) if (!rst) for (int f = 0; f < 8; f++) if (exm_q[f] != (ex_v && ex.mtc && ex_fxm[7 - f]) || flq_c != flq)
    $fatal(1, "EX's mtcrf fields or the CR's flush copy differ");
`endif''')
rep("redir_q <= 1'b0; exc_q <= 1'b0; tgc_q <= 1'b0; tgc_f <= 1'b0; flq <= 1'b0;", "redir_q <= 1'b0; exc_q <= 1'b0; tgc_q <= 1'b0; tgc_f <= 1'b0; flq <= 1'b0; flq_c <= 1'b0; exm_q <= '0;")
rep("redir_q <= 1'b0; exc_q <= 1'b0; flq <= 1'b0; tgc_q <= 1'b0; tgc_f <= 1'b0;", "redir_q <= 1'b0; exc_q <= 1'b0; flq <= 1'b0; flq_c <= 1'b0; tgc_q <= 1'b0; tgc_f <= 1'b0;")
rep("if (ex_miss) begin redir_q <= 1'b1; flq <= 1'b1; flq_d <= 1'b1; end", "if (ex_miss) begin redir_q <= 1'b1; flq <= 1'b1; flq_c <= 1'b1; flq_d <= 1'b1; end")
rep("exc_q <= 1'b1; flq <= 1'b1; flq_d <= 1'b1; wb_x <= m2_fault ? 2'd1 : m2.rfi ? 2'd2 : 2'd3;", "exc_q <= 1'b1; flq <= 1'b1; flq_c <= 1'b1; flq_d <= 1'b1; wb_x <= m2_fault ? 2'd1 : m2.rfi ? 2'd2 : 2'd3;")
rep("if (ft_q || fa_q) begin exc_q <= 1'b1; flq <= 1'b1; flq_d <= 1'b1;", "if (ft_q || fa_q) begin exc_q <= 1'b1; flq <= 1'b1; flq_c <= 1'b1; flq_d <= 1'b1;")
rep("        ex_v <= issue && !m2_hb; undo_q <= issue && m2_hb;", """        ex_v <= issue && !m2_hb; undo_q <= issue && m2_hb;
        for (int f = 0; f < 8; f++) exm_q[f] <= issue && !m2_hb && h.mtc && fxm(h)[7 - f];""")
rep("        ex_v <= 1'b0; m1_v <= 1'b0; m2_v <= 1'b0;\n", "        ex_v <= 1'b0; m1_v <= 1'b0; m2_v <= 1'b0; exm_q <= '0;\n")
rep("      end else if (redir_q) ex_v <= 1'b0;", """`ifdef EXM_BREAK
      end else if (redir_q) ex_v <= 1'b0;      // (planted: EX's mtcrf fields not cleared on the redirect)
`else
      end else if (redir_q) begin ex_v <= 1'b0; exm_q <= '0; end
`endif""")
# ---- 3. M2's value once, the selects last
rep('''  (* keep = 1 *) wire [31:0] om_x = {32{fl_x}} & (m2_rx | m2_gx);
  (* keep = 1 *) wire [31:0] om_y = {32{fl_y}} & (m2_rx | m2_gx);
  (* keep = 1 *) wire [31:0] om_s = {32{fl_s}} & (m2_rx | m2_gx);''', '''  // (v89c) M2's value for the operands made once, with no select in it; each port's M2 select joins in its last LUT
  (* keep = 1 *) wire [31:0] om_v = m2_rx | m2_gx;
  wire  [31:0] om_x = {32{fl_x}} & om_v;
`ifdef OMY_BREAK
  wire  [31:0] om_y = {32{fl_x}} & om_v;      // (planted: y's M2 gate from x's select)
`else
  wire  [31:0] om_y = {32{fl_y}} & om_v;
`endif
  wire  [31:0] om_s = {32{fl_s}} & om_v;''')
# ---- 4. the hash takeover's SPR matches
rep('''  wire        hb2 = m2_v && m2.spw, hbw = wb_v && !wb_exc && wb.spw;''', '''  wire        hb2 = m2_v && m2.spw, hbw = wb_v && !wb_exc && wb.spw;
  // (v89c) "M2 / WB holds an mtspr to SPR k" for the five the hash reads (8, 9, 12, 13, 15), loaded with m2 and wb
  (* dont_merge *) logic [4:0] msp_q, wsp_q;
  function automatic logic [4:0] spk(input uop_t u); spk = {5{u.spw}} & {u.sprn == 6'd15, u.sprn == 6'd13, u.sprn == 6'd12, u.sprn == 6'd9, u.sprn == 6'd8}; endfunction
`ifdef VERILATOR
  always_ff @(posedge clk) if (!rst && {msp_q, wsp_q} != {spk(m2), spk(wb)}) $fatal(1, "the hash's SPR matches differ from M2's / WB's uop");
`endif
  wire        hm2_e = m2_v && (last_i_q ? msp_q[2] : msp_q[0]), hm2_c = m2_v && (last_i_q ? msp_q[3] : msp_q[1]), hm2_s = m2_v && msp_q[4];
  wire        hwb_e = wb_v && !wb_exc && (last_i_q ? wsp_q[2] : wsp_q[0]), hwb_c = wb_v && !wb_exc && (last_i_q ? wsp_q[3] : wsp_q[1]), hwb_s = wb_v && !wb_exc && wsp_q[4];''')
rep('''  wire [15:0]  hn_e = (hm1 && m1.sprn == hk_ea) ? m1_y[27:12] : (hb2 && m2.sprn == hk_ea) ? m2_y[27:12] : (hbw && wb.sprn == hk_ea) ? wb_y[27:12] : hq_ea;
  wire [18:0]  hn_c = (hm1 && m1.sprn == hk_cm) ? m1_y[25:7] : (hb2 && m2.sprn == hk_cm) ? m2_y[25:7] : (hbw && wb.sprn == hk_cm) ? wb_y[25:7] : hq_cm;
  wire [24:0]  hn_s = (hm1 && m1.sprn == 6'd15) ? {m1_y[31:16], m1_y[8:0]} : (hb2 && m2.sprn == 6'd15) ? {m2_y[31:16], m2_y[8:0]} :
                      (hbw && wb.sprn == 6'd15) ? {wb_y[31:16], wb_y[8:0]} : hq_sd;''',
'''  wire [15:0]  hn_e = (hm1 && m1.sprn == hk_ea) ? m1_y[27:12] : hm2_e ? m2_y[27:12] : hwb_e ? wb_y[27:12] : hq_ea;
  wire [18:0]  hn_c = (hm1 && m1.sprn == hk_cm) ? m1_y[25:7] : hm2_c ? m2_y[25:7] : hwb_c ? wb_y[25:7] : hq_cm;
  wire [24:0]  hn_s = (hm1 && m1.sprn == 6'd15) ? {m1_y[31:16], m1_y[8:0]} : hm2_s ? {m2_y[31:16], m2_y[8:0]} :
                      hwb_s ? {wb_y[31:16], wb_y[8:0]} : hq_sd;''')
rep("        m2_v <= m1_v && !exc_q && !m2_fault && !m2_sync; m2 <= m1; m2_ea <= m1_ea;", "        m2_v <= m1_v && !exc_q && !m2_fault && !m2_sync; m2 <= m1; m2_ea <= m1_ea; msp_q <= spk(m1);")
rep("        m2_v <= m1_v && !exc_q; m2 <= m1; m2_ea <= m1_ea;", "        m2_v <= m1_v && !exc_q; m2 <= m1; m2_ea <= m1_ea; msp_q <= spk(m1);")
rep("        wb_v <= m2_v && !exc_q; wb <= m2;", """`ifdef HSP_BREAK
        wb_v <= m2_v && !exc_q; wb <= m2; wsp_q <= {spk(m2)[4], spk(m2)[2], spk(m2)[2:0]};      // (planted: WB's SPR 13 bit from SPR 12)
`else
        wb_v <= m2_v && !exc_q; wb <= m2; wsp_q <= spk(m2);
`endif""")
open(p, 'w').write(s); print('ok')
