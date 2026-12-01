#!/usr/bin/env python3
# mk72.py SRC DST: section 156's operand-input form applied to a prototype file of v65's shape (v65, v71): the "others"
# of each port as W (WB's register and M2's value taken apart), the shadow's 4:1 and one OR with M1's value (and y's
# immediate / LR / CTR group): three LUTs from every source, no more LUTs than v65.
import sys
s=open(sys.argv[1]).read()
a=s.index("  (* keep = 1 *) wire [31:0] ot_xw = "); b=s.index("  wire        fx_x = fs_x[0], fx_y = fs_y[0], fx_s = fs_s[0];")
new=r"""  // (v72) the "others" by rule, no more LUTs than v65 (NOTES 156). A bit of a port:
  //   wm_p  WB's register and M2's value taken apart (m2_res, m2_word under its per-bit gate): six inputs, registers
  //   the shadow's 4:1 by the head's number (rf_*t, in the file, as before)
  //   ot_p  wm_p | the shadow under its gate | M1's value under its select (| y's immediate / LR / CTR group)
  // then the coded choice (nx_*). From every register three LUTs to the operand registers: the head's number and the
  // shadow words (v65: the 4:1 -> ot_*w -> ot_* -> nx_*, four; hr_a / hr_b -> op_* -0.20 / -0.09 and ht_a -> op_xb -0.28 on
  // probeZ65 seed 2), M1's rotate class into y (v65: m1_res -> oa_y -> ot_y -> nx, four). The cycle: RR (issue); every
  // input a register but m1_res and fsh_*, one shared LUT each; shared with the choice's code (en_*) and EX's loop.
  (* keep = 1 *) wire [31:0] wm_x = ({32{fs_x[3]}} & wb_res) | ({32{fs_x[2]}} & m2_res) | ({32{fs_x[2]}} & m2_word & m2_wm);
`ifdef WMW_BREAK
  (* keep = 1 *) wire [31:0] wm_s = ({32{fs_s[2]}} & m2_res) | ({32{fs_s[2]}} & m2_word & m2_wm);      // (planted: WB's register left out of s's group)
`else
  (* keep = 1 *) wire [31:0] wm_s = ({32{fs_s[3]}} & wb_res) | ({32{fs_s[2]}} & m2_res) | ({32{fs_s[2]}} & m2_word & m2_wm);
`endif
`ifdef YGR_BREAK
  (* keep = 1 *) wire [31:0] wm_y = ({32{fs_y[3]}} & wb_res) | ({32{fs_y[2]}} & m2_res) | ({32{fs_y[2]}} & m2_word);      // (planted: the load word's gate left out)
`else
  (* keep = 1 *) wire [31:0] wm_y = ({32{fs_y[3]}} & wb_res) | ({32{fs_y[2]}} & m2_res) | ({32{fs_y[2]}} & m2_word & m2_wm);
`endif
`ifdef OSH_BREAK
  (* keep = 1 *) wire [31:0] ot_x = wm_x | ({32{fs_x[1]}} & m1_res);      // (planted: the shadow left out of x's others)
`else
  (* keep = 1 *) wire [31:0] ot_x = wm_x | ({32{fsh_x}} & rf_at) | ({32{fs_x[1]}} & m1_res);
`endif
  (* keep = 1 *) wire [31:0] ot_s = wm_s | ({32{fsh_s}} & rf_st) | ({32{fs_s[1]}} & m1_res);
  // (v47) ... and the rotates' and srawi's amount, the uop's sh, as y's low five bits when y reads no register (rlwinm,
  // rlwimi, srawi; rlwnm and the shifts by a register read rB): the rotator and the shift take their amount from y alone
  (* keep = 1 *) wire [31:0] ob_y = ({32{h.uimm}} & h.imm) | ({32{h.ylr}} & lr_q) | ({32{h.yctr}} & ctr_q);
  (* keep = 1 *) wire [4:0]  am_y = {5{!h.ub && (h.rot || h.slow)}} & h.sh;
  (* keep = 1 *) wire [31:0] ot_y = wm_y | ({32{fsh_y}} & rf_bt) | ({32{fs_y[1]}} & m1_res) | ob_y | {27'd0, am_y};
`ifdef VERILATOR
  // against v65's AND-OR: M2's value and M1's value whole, WB's register, the file's shadow read
  always_ff @(posedge clk) if (!rst) begin
    if (ot_x != (({32{fs_x[2]}} & m2_val) | ({32{fs_x[1]}} & m1_res) | ({32{fs_x[3]}} & wb_res) | ({32{fsh_x}} & rf_at))) $fatal(1, "x's others by rule differ from the AND-OR");
    if (ot_y != (({32{fs_y[2]}} & m2_val) | ({32{fs_y[1]}} & m1_res) | ({32{fs_y[3]}} & wb_res) | ({32{fsh_y}} & rf_bt) |
                 ({32{h.uimm}} & h.imm) | ({32{h.ylr}} & lr_q) | ({32{h.yctr}} & ctr_q) | {27'd0, {5{!h.ub && (h.rot || h.slow)}} & h.sh}))
      $fatal(1, "y's others by rule differ from the AND-OR");
    if (ot_s != (({32{fs_s[2]}} & m2_val) | ({32{fs_s[1]}} & m1_res) | ({32{fs_s[3]}} & wb_res) | ({32{fsh_s}} & rf_st))) $fatal(1, "s's others by rule differ from the AND-OR");
  end
`endif
"""
s=s[:a]+new+s[b:]
first=s.index("\n"); s="// (v72: the operands' \"others\" by rule, three LUTs from every source with no more LUTs than v65. NOTES 156)\n"+s
open(sys.argv[2],'w').write(s)
