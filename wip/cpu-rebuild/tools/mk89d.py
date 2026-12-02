#!/usr/bin/env python3
# mk89d.py: v89d from v89c (NOTES 203 C): EX's mtcrf fields loaded with ex alone (no issue in their D); the live test in cr_e
import sys
p = 'proto/ipipe89d/ipipe.sv'; s = open(p).read()
def rep(o, n, c=1):
    global s
    if s.count(o) != c: sys.exit('count %d for %s' % (s.count(o), o[:90]))
    s = s.replace(o, n)
rep('// (v89c, on v89b:', '''// (v89d, on v89c: EX's mtcrf fields (exm_q) loaded with ex alone, EX's valid joined in cr_e: m2_stl -> issue -> exm_q left
// the register's D. NOTES 203)
// (v89c, on v89b:''')
rep("(* dont_merge *) logic [7:0] exm_q;      // (v89c) EX holds a live mtcrf writing field f (loaded and cleared as ex_v is)",
    "(* dont_merge *) logic [7:0] exm_q;      // (v89c) EX's uop is an mtcrf writing field f (v89d: loaded with ex alone; EX's valid in cr_e)")
rep("      cr_e[f] = exm_q[f];      // (planted: a flushed mtcrf in EX written)", "      cr_e[f] = exm_q[f] && ex_v;      // (planted: a flushed mtcrf in EX written)")
rep("      cr_e[f] = exm_q[f] && !flq_c;", "      cr_e[f] = exm_q[f] && ex_v && !flq_c;")
rep("  wire ex_m0 = exm_q[0] && !flq_c;", "  wire ex_m0 = exm_q[0] && ex_v && !flq_c;")
rep("if (exm_q[f] != (ex_v && ex.mtc && ex_fxm[7 - f]) || flq_c != flq ||", "if ((ex_v && exm_q[f] != (ex.mtc && ex_fxm[7 - f])) || flq_c != flq ||")
rep("        for (int f = 0; f < 8; f++) exm_q[f] <= issue && !m2_hb && h.mtc && h_fxm[7 - f];", """`ifdef EXM_BREAK
        for (int f = 0; f < 8; f++) exm_q[f] <= h.mtc && h_fxm[f];      // (planted: the fields in the wrong order)
`else
        for (int f = 0; f < 8; f++) exm_q[f] <= h.mtc && h_fxm[7 - f];
`endif""")
rep("        ex_v <= 1'b0; m1_v <= 1'b0; m2_v <= 1'b0; exm_q <= '0;\n", "        ex_v <= 1'b0; m1_v <= 1'b0; m2_v <= 1'b0;\n")
rep("""`ifdef EXM_BREAK
      end else if (redir_q) ex_v <= 1'b0;      // (planted: EX's mtcrf fields not cleared on the redirect)
`else
      end else if (redir_q) begin ex_v <= 1'b0; exm_q <= '0; end
`endif""", "      end else if (redir_q) ex_v <= 1'b0;")
rep("flq <= 1'b0; flq_c <= 1'b0; exm_q <= '0; flq_d <= 1'b0;", "flq <= 1'b0; flq_c <= 1'b0; flq_d <= 1'b0;")
open(p, 'w').write(s); print('ok')
