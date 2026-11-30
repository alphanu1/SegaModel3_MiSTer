#!/usr/bin/env python3
# mkc50.py [PARTS [OUT]]: proto/attr43/c50.sv, v50 with group C taken out, for the size of that piece alone (the stub's
# netlist should be v49's). Exact-match edits on proto/ipipe50/ipipe.sv; it refuses to run on a miss. PARTS: a comma list
# of dec, rv, rsv, cb, alg (default all: the stub proper); a subset takes out that piece alone (OUT names the file).
# v50 adds no field to the uop: group C's marks are srn's bits on other uops (mtsr's alone use them, as a number), read
# only through the six functions u_rv, u_lr, u_sc, u_cb, u_ic, u_pv. So what goes:
#   dec: group C's decode arms in all three copies (the words fall to the program exception, as in v49);
#   rv / rsv / cb: the functions made constant zero: every use of a mark, at every stage (the head's sources included:
#     there is no field to force at x1 / the undo / the keep / the step, and srn stays live for mtsr, as in v49); rv
#     also puts the load path's select codes back to v49's form (v50 recoded them so that the reverse is other values
#     of the same selects, byte 1's zero in M2's gate); cb also S_IC in the state type;
#   alg: the alignment exception of lwarx / stwcx. / lmw / stmw (m1_alg) and the cause-11 arms of the vector and DSISR.
# Everything else (the reservation, the cache ops' paths in WB, the page attributes, icbi's tag write, the store lanes'
# reverse) must be removed by synthesis; the removed-register list says if it was.
import sys, re
src = '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/proto/ipipe50/ipipe.sv'
parts = sys.argv[1].split(',') if len(sys.argv) > 1 else ['dec', 'rv', 'rsv', 'cb', 'alg']
dst = sys.argv[2] if len(sys.argv) > 2 else '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/proto/attr43/c50.sv'
s = open(src).read()
def rep(old, new, count=1):
    global s
    n = s.count(old)
    if n != count: sys.exit('mkc50: %d matches (want %d) for %r' % (n, count, old[:100]))
    s = s.replace(old, new)
def cut(a, b):          # from the line starting a to the end of the line containing b (after a)
    global s
    i0 = s.index(a); i1 = s.index('\n', s.index(b, i0)) + 1
    s = s[:i0] + s[i1:]
    return i0
if 'dec' in parts:
    arms = re.findall(r"          // \(v50\) group C \(srnc in the package\).*?// icbi: not translated\n", s, re.S)
    if len(arms) != 3: sys.exit('mkc50: %d decode blocks' % len(arms))
    for a in arms: rep(a, '')
if 'rv' in parts:
    rep("u_rv = (u.ld || u.st) && u.srn[0];", "u_rv = 1'b0;")
if 'rv' in parts or 'rvsel' in parts:      # (rvsel: the selects' revert alone, for the comparison of forms)
    i0 = cut("  function automatic logic [31:0] align(input logic [31:0] wd, input logic [1:0] sz, input logic [1:0] bo, input logic sx, input logic rv);",
             "the alignment by selects made ahead differs")
    if not s.startswith('`endif\n', i0): sys.exit('mkc50: the check block')
    s = s[:i0] + s[i0 + len('`endif\n'):]      # (the check's own `endif, after the cut)
    s = s[:i0] + """  function automatic logic [31:0] align(input logic [31:0] wd, input logic [1:0] sz, input logic [1:0] bo, input logic sx);
    logic [15:0] hh; logic [7:0] bb;
    hh = bo[1] ? wd[15:0] : wd[31:16]; bb = wd[31 - 8*bo -: 8];
    case (sz) 2'd2: align = wd; 2'd1: align = sx ? {{16{hh[15]}}, hh} : {16'd0, hh}; default: align = {24'd0, bb}; endcase
  endfunction
  logic [1:0]  lk_sz, lk_bo; logic lk_sx;
  // the predicted way's word, aligned by selects made as the lookup's registers load: two levels after the arrays
  logic [1:0]  lk_b0; logic lk_b1s, lk_b1z, lk_hw, lk_hs;
  function automatic logic [5:0] alsel(input logic [1:0] sz, input logic [1:0] bo, input logic sx);
    case (sz) 2'd2: alsel = {2'd0, 1'b0, 1'b0, 1'b1, 1'b0};
              2'd1: alsel = {bo[1] ? 2'd0 : 2'd2, !bo[1], 1'b0, 1'b0, sx};
              default: alsel = {2'd3 - bo, 1'b0, 1'b1, 1'b0, 1'b0}; endcase
  endfunction
  wire [31:0]  pwd = dq_w[pw];
  // (v31) M1's word is zero-extended always: the sign's fill (a level that waits for the data) is done into WB
  wire [31:0]  m1_pword = {lk_hw ? pwd[31:16] : 16'd0,
                           lk_b1z ? 8'd0 : (lk_b1s ? pwd[31:24] : pwd[15:8]), pwd[8*lk_b0 +: 8]};
""" + s[i0:]
    rep("""  // (v50) byte 1 gated on its own: a byte load's is zero (M2's gate, as the load's gate already is: no level)
  assign m2_val = m2_res | (m2_word & {{16{m2_ld}}, {8{m2_lb1}}, {8{m2_ld}}});
""", """  assign m2_val = m2_res | (m2_word & {32{m2_ld}});
""")
    rep("  wire [5:0]  wb_al = alsel6(wb.sz, wb_ea[1:0], wb.sx);\n", "  wire [5:0]  wb_al = alsel(wb.sz, wb_ea[1:0], wb.sx);\n")
    for u, ea in (('wb', 'wb_ea'), ('m1', 'm1_ea'), ('ex', 'ea')):
        rep(f"""lk_sx <= {u}.sx; {{lk_b0, lk_b1, lk_hu, lk_hs}} <= alsel({u}.sz, {ea}[1:0], {u}.sx, u_rv({u}));
`ifdef VERILATOR
                  lk_rv <= u_rv({u});
`endif
      end""", f"""lk_sx <= {u}.sx; {{lk_b0, lk_b1s, lk_b1z, lk_hw, lk_hs}} <= alsel({u}.sz, {ea}[1:0], {u}.sx); end""")
    rep("                                                                     alsel6(lk_sz, lk_bo, lk_sx));", "                                                                     {lk_b0, lk_b1s, lk_b1z, lk_hw, lk_hs});")
    rep("                alsel6(lk_sz, lk_bo, lk_sx);", "                {lk_b0, lk_b1s, lk_b1z, lk_hw, lk_hs};")
    # S_BRV
    rep(", S_DIV, S_IC, S_BRV } st_t;", ", S_DIV, S_IC } st_t;")
    rep("        S_FIX:  st_q <= wb_brv ? S_BRV : S_RUN;\n        S_BRV:  st_q <= S_RUN;\n", "        S_FIX:  st_q <= S_RUN;\n")
    rep("        S_FM2:  st_q <= wb_brv ? S_BRV : S_RUN;\n", "        S_FM2:  st_q <= S_RUN;\n")
    rep("(((st_q == S_FIX || st_q == S_FM2) && !wb_brv) || st_q == S_BRV || dv_end)", "(st_q == S_FIX || st_q == S_FM2 || dv_end)")
    rep("    if (st_q == S_BRV) wb_res <= swp(wb_res, wb.sz[1]);      // (v50)\n", "")
if 'rsv' in parts:
    rep("u_lr = u.ld && u.srn[1];", "u_lr = 1'b0;")
    rep("u_sc = u.cmp && u.srn[1];", "u_sc = 1'b0;")
if 'cb' in parts:
    rep("u_cb = (u.ld || u.st) ? u.srn[3:2] : 2'd0;", "u_cb = 2'd0;")
    rep("u_ic = !u.ld && !u.st && u.mmw == 2'd0 && !u.ill && u.srn[2];", "u_ic = 1'b0;")
    rep("u_pv = u.ill && u.srn[3];", "u_pv = 1'b0;")
    rep(", S_DIV, S_IC", ", S_DIV")
    rep("""        // (v50) icbi (603e 3.7.8, not translated): the four tags of its set made invalid through the I-cache's tag port, in a
        // cycle the fill does not start (its tag write goes first); the hold rises after it
        S_IC:   if (!f2_fill) st_q <= S_FIX;
""", "")
    rep("st_q <= u_ic(m2) ? S_IC : m2_miss ? S_WAIT", "st_q <= m2_miss ? S_WAIT")
    rep("  assign      ic_go = st_q == S_IC;\n", "  assign      ic_go = 1'b0;\n")
    rep("(m2_ldp ? !m2_okp", "(m2_ld ? !m2_okp")      # (the touch's test: v49's register)
if 'alg' in parts:
    rep("""  wire         m1_alg = m1_ea[1:0] != 2'd0 && ((m1.srn[1] && m1.mmw == 2'd0) || (m1.crk[1] && !m1.cont));      // (srn[1]: lwarx / stwcx., mtsr aside)
""", """  wire         m1_alg = 1'b0;      // (stub: group C)
""")
    rep(" 4'd11: vecw = 30'h180;", "")
    rep("  wire [31:0] dar_x = wb_ea + {29'd0, wb_cause == 4'd11 && !wb.srn[1] && !wb.srn[2], 2'b00};\n", "  wire [31:0] dar_x = wb_ea;\n")
    i0 = s.index("            // (v50) alignment (4.5.6, table 4-14; today's m_alg)"); i1 = s.index("`endif\n", s.index("if (wb_cause == 4'd11) begin dsisr_q", i0)) + len("`endif\n")
    s = s[:i0] + s[i1:]
s = "// made by tools/mkc50.py %s from proto/ipipe50/ipipe.sv (v50 with group C, or a piece of it, taken out; for its size only)\n" % ','.join(parts) + s
open(dst, 'w').write(s)
print('mkc50: wrote', dst)
