import sys, os
# usage: mkstubFP.py DIR: every FP instruction stubbed in DIR/*.sv (decode to illegal, the predecode's FP fields
# zeroed at the queue's read side, the FP load / store rows of the predecode table removed)
d = sys.argv[1]
E = []
def e(f, old, new, n=1): E.append((f, old, new, n))
DEC, PD, C = 'ppc_decode.sv', 'ppc_pdec.sv', 'ppc_core.sv'
e(DEC, "              fp_ls(xo10[7], xo10[6], xo10[5], 1'b1, 1'b0);", "              u.op = OP_ILLEGAL;")
e(DEC, "            10'd983: fp_ls(1'b1, 1'b0, 1'b0, 1'b1, 1'b1);", "            10'd983: u.op = OP_ILLEGAL;")
e(DEC, "        fp_ls(opcd[2], opcd[1], opcd[0], 1'b0, 1'b0);", "        u.op = OP_ILLEGAL;")
e(DEC, "      6'd59, 6'd63: if (FPA) fp_arith(opcd[2]); else u.op = OP_ILLEGAL;", "      6'd59, 6'd63: u.op = OP_ILLEGAL;")
for r in ["6'd48: vo = 29'h0C400110;", "6'd49: vo = 29'h04400101;", "6'd50: vo = 29'h0C400A10;", "6'd51: vo = 29'h04400A01;",
          "6'd52: vo = 29'h0C600410;", "6'd53: vo = 29'h04600401;", "6'd54: vo = 29'h0C600C10;", "6'd55: vo = 29'h04600C01;",
          "10'd535: v31 = 29'h0C400132;", "10'd567: v31 = 29'h04400123;", "10'd599: v31 = 29'h0C400A32;",
          "10'd631: v31 = 29'h04400A23;", "10'd663, 10'd983: v31 = 29'h0C600432;", "10'd695: v31 = 29'h04600423;",
          "10'd727: v31 = 29'h0C600C32;", "10'd759: v31 = 29'h04600C23;"]:
    e(PD, "        " + r + "\n", "")
e(C, "    .r_insn (q_hi), .r_pc (q_hp), .r_pred (q_hd), .r_pd (q_pd),\n    .r1_insn (q1_hi), .r1_pd (q1_pd), .r2_pd (q2_pdv), .r3_pd (q3_pdv), .r_rf (q_rf)\n  );\n",
  "    .r_insn (q_hi), .r_pc (q_hp), .r_pred (q_hd), .r_pd (q_pd_r),\n    .r1_insn (q1_hi), .r1_pd (q1_pd_r), .r2_pd (q2_pdv), .r3_pd (q3_pdv), .r_rf (q_rf)\n  );\n"
  "  always_comb begin q_pd = q_pd_r; q1_pd = q1_pd_r; q2_pd = pd_t'(q2_pdv); q3_pd = pd_t'(q3_pdv);\n"
  "    `NOFP(q_pd) `NOFP(q1_pd) `NOFP(q2_pd) `NOFP(q3_pd) end\n")
e(C, "  pd_t pd_w1, pd_w2f;\n", "  pd_t pd_w1, pd_w2f, q_pd_r, q1_pd_r;\n"
  "`define NOFP(p) p.fua = 1'b0; p.fub = 1'b0; p.fuc = 1'b0; p.fpw = 1'b0; p.fdx = 1'b0; p.fwcr = 1'b0; p.fck1 = 1'b0; \\\n"
  "  p.ffma = 1'b0; p.fdiv = 1'b0; p.fmsc = 1'b0; p.fmw = 1'b0; p.ffsx = 1'b0; p.ff2c = 1'b0; p.frq = 1'b0; p.frs = 1'b0; p.frc = 1'b0;\n")
e(C, "  assign q2_pd = pd_t'(q2_pdv);\n  assign q3_pd = pd_t'(q3_pdv);\n", "")
txt = {}
for f, old, new, n in E:
    p = os.path.join(d, f)
    if p not in txt: txt[p] = open(p).read()
    c = txt[p].count(old)
    if c != n: sys.exit(f"{f}: {c} matches, want {n}: {old[:70]!r}")
    txt[p] = txt[p].replace(old, new)
for p, t in txt.items(): open(p, 'w').write(t)
print("ok", len(txt), "files")
