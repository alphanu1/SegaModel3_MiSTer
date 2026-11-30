#!/usr/bin/env python3
# mka47.py: proto/attr43/a47.sv, v47 with group A's rest taken out (A47_NOALL), for the size of that piece alone.
# Exact-match edits on proto/ipipe47/ipipe.sv; it refuses to run on a miss. What goes:
#   - the decode arms of rlwnm, sraw / srawi, cntlzw, extsb / extsh, and Rc on slw / srw, in all three copies (the
#     words fall to the program exception as in v46); the reads-rS predecode bit's new words;
#   - the pieces themselves, at their controls in EX and M1: v47 adds no field to the uop (each new op rides on
#     fields that were there: sx / sz on a uop that is not a load, slow with sx, rot with ub), so nothing of it loops
#     through the queue, the head, EX's register or the crack (section 95's trap); the controls that pick the new
#     logic are tied off where they are made, and the two changes of shape (the rotator's amount from y with sh in
#     the head's y term; CR0 from the shift's second step) go back to v46's form.
import sys
src = '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/proto/ipipe47/ipipe.sv'
dst = '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/proto/attr43/a47.sv'
s = open(src).read()
def rep(old, new, count=1):
    global s
    n = s.count(old)
    if n != count: sys.exit('mka47: %d matches (want %d) for %r' % (n, count, old[:100]))
    s = s.replace(old, '`ifdef A47_NOALL\n' + new + '`else\n' + old + '`endif\n')
# the predecode bit
rep("""    psa = op == 6'd20 || op == 6'd21 || op == 6'd23 || (op >= 6'd24 && op <= 6'd29) ||
          (op == 6'd31 && (xo == 10'd28 || xo == 10'd60 || xo == 10'd444 || xo == 10'd412 || xo == 10'd316 || xo == 10'd124 ||
                           xo == 10'd476 || xo == 10'd284 || xo == 10'd24 || xo == 10'd536 ||
                           xo == 10'd792 || xo == 10'd824 || xo == 10'd26 || xo == 10'd954 || xo == 10'd922));      // (v47) sraw srawi cntlzw extsb extsh
""", """    psa = op == 6'd20 || op == 6'd21 || (op >= 6'd24 && op <= 6'd29) ||
          (op == 6'd31 && (xo == 10'd28 || xo == 10'd60 || xo == 10'd444 || xo == 10'd412 || xo == 10'd316 || xo == 10'd124 ||
                           xo == 10'd476 || xo == 10'd284 || xo == 10'd24 || xo == 10'd536));
""")
# the three decode copies
for p, w in (('d2', 'f2_w'), ('pd2', 'bm_r'), ('cd2', 'f2_w')):
    rep(f"""      6'd23: begin {p}.we = 1; {p}.ua = 1; {p}.ub = 1; {p}.rot = 1; {p}.imm = maskf({w}[10:6], {w}[5:1]); {p}.rc = {w}[0]; {p}.cls = ROTF ? 2'd0 : 2'd1; end      // (v47) rlwnm: the amount is rB's low five bits
""", "")
    clz = f"""          10'd26:  begin {p}.we = 1; {p}.ua = 1; {p}.sx = 1; {p}.sz = 2'd2; {p}.cls = ROTF ? 2'd0 : 2'd1; {p}.rc = {w}[0]; end                      // (v47) cntlzw: with the rotate
"""
    if p == 'd2':
        clz = f"""`ifdef CLZC_BREAK
          10'd26:  begin d2.we = 1; d2.ua = 1; d2.sx = 1; d2.sz = 2'd2; d2.cls = 2'd0; d2.rc = f2_w[0]; end                                     // (planted: cntlzw fast with ROTF = 0)
`else
""" + clz + "`endif\n"
    rep(f"""`ifdef RC_BREAK
          10'd24, 10'd536: begin {p}.we = 1; {p}.ua = 1; {p}.ub = 1; {p}.slow = 1; {p}.sdir = xo == 10'd536; {p}.cls = 2'd2; end              // (planted: Rc dropped)
`else
          10'd24, 10'd536: begin {p}.we = 1; {p}.ua = 1; {p}.ub = 1; {p}.slow = 1; {p}.sdir = xo == 10'd536; {p}.cls = 2'd2; {p}.rc = {w}[0]; end   // slw, srw (v47: Rc)
`endif
          // (v47) sraw, srawi: the right shift with the sign filled in and CA; srawi's amount (SH, in sh) is y through the
          // head's immediate term, as the rotates' is
          10'd792, 10'd824: begin {p}.we = 1; {p}.ua = 1; {p}.ub = xo == 10'd792; {p}.slow = 1; {p}.sdir = 1; {p}.sx = 1; {p}.ca_we = 1; {p}.cls = 2'd2; {p}.rc = {w}[0]; end
""" + clz + f"""          10'd954, 10'd922: begin {p}.we = 1; {p}.ua = 1; {p}.tt = 4'b1100; {p}.sx = 1; {p}.sz = {{1'b0, xo == 10'd922}}; {p}.rc = {w}[0]; end      // (v47) extsb, extsh: x, the sign over the rest
""", f"""          10'd24, 10'd536: begin {p}.we = 1; {p}.ua = 1; {p}.ub = 1; {p}.slow = 1; {p}.sdir = xo == 10'd536; {p}.cls = 2'd2; end              // slw, srw
""")
# the head's y term, and the rotator's amount
rep("""  (* keep = 1 *) wire [31:0] ot_y = ({32{fl_y}} & m2_val) | ({32{fs_y[1]}} & m1_res) | ({32{fs_y[3]}} & wb_res) |
                      ({32{h.uimm}} & h.imm) | ({32{h.ylr}} & lr_q) | ({32{h.yctr}} & ctr_q) | {27'd0, {5{!h.ub && (h.rot || h.slow)}} & h.sh};
""", """  (* keep = 1 *) wire [31:0] ot_y = ({32{fl_y}} & m2_val) | ({32{fs_y[1]}} & m1_res) | ({32{fs_y[3]}} & wb_res) |
                      ({32{h.uimm}} & h.imm) | ({32{h.ylr}} & lr_q) | ({32{h.yctr}} & ctr_q);
""")
rep("""    dbl = {op_xb, op_xb} << op_yb[4:0];      // (v47) the amount from y: rB for rlwnm, sh for rlwinm / rlwimi (ot_y)
""", """    dbl = {op_xb, op_xb} << ex.sh;
""")
# the controls of the new logic, tied off
rep("""  wire         cin = ex_sca ? ca_q : ex_cin_q;
""", """  wire         cin = ex_cin_q;
""")
rep("""  wire  [2:0]  xv_n = {x_pre[2] || ex_ov, ex_oe ? ex_ov : x_pre[1], ex.ca_we ? (ex.slow ? sra_ca : sum[32]) : x_pre[0]};      // (v47) sraw's CA
""", """  wire  [2:0]  xv_n = {x_pre[2] || ex_ov, ex_oe ? ex_ov : x_pre[1], ex.ca_we ? sum[32] : x_pre[0]};
""")
rep("""  wire        ex_ext = ex.sx && !ex.ld && !ex.slow && !ex.sz[1];
""", """  wire        ex_ext = 1'b0;
""")
rep("""  wire        ex_clz = ex.sx && !ex.ld && !ex.slow && ex.sz[1];
""", """  wire        ex_clz = 1'b0;
""")
rep("""  wire        ex_sf = ex.slow && ex.sx && op_xb[31];
""", """  wire        ex_sf = 1'b0;
""")
rep("""        ex_sca <= h.cin == 2'd2 && ex_live && ex.slow && ex.ca_we;      // (v47) sraw / srawi ahead: its CA from ca_q, in EX
""", """        ex_sca <= 1'b0;
""")
# CR0 from M1's register, as v46
rep("""  wire         m1_z = m1_rv == 32'd0;
""", """  wire         m1_z = m1_res == 32'd0;
""")
rep("""  wire [3:0]   m1_rcv = {m1_rv[31], !m1_rv[31] && !m1_z, m1_z, so_q};
""", """  wire [3:0]   m1_rcv = {m1_res[31], !m1_res[31] && !m1_z, m1_z, so_q};
""")
open(dst, 'w').write('`define A47_NOALL\n' + s)
print('mka47: wrote', dst)
