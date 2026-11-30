#!/usr/bin/env python3
# mkm51.py: proto/attr43/m51.sv, v51 with multiply and divide taken out, for the size of that piece alone (the stub's
# netlist should be v50's with multiply and divide out). Exact-match edits on proto/ipipe51/ipipe.sv; it refuses to run on a miss. What goes:
#   - the decode arms of mulli and the XO forms of multiply / divide, in all three copies (the words fall to the
#     program exception, as in v48), so the decode's register has md / lrc / loe stuck at zero;
#   - the same three fields forced to zero at every other source of the queue head (section 96's rule): x1 (the queue's
#     read: its memory does not let Quartus see them constant), EX's uop on the undo, the kept head, the cracked step.
#     Everything else of v49 hangs off those fields (the DSPs' gate, the divider's start, S_DIV, the serializer, the
#     late CR0 / XER, the divide's hazard) and must be removed by synthesis; the removed-register list says if it was.
import sys
src = '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/proto/ipipe51/ipipe.sv'
dst = '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/proto/attr43/m51.sv'
s = open(src).read()
def rep(old, new, count=1):
    global s
    n = s.count(old)
    if n != count: sys.exit('mkm51: %d matches (want %d) for %r' % (n, count, old[:100]))
    s = s.replace(old, new)
for p, w in (('d2', 'f2_w'), ('pd2', 'bm_r'), ('cd2', 'f2_w')):
    cl = ('MCLS', 'DCLS') if p == 'd2' else ("2'd2", "2'd3")
    rep(f"""      6'd7:  begin {p}.we = 1; {p}.ua = 1; {p}.uimm = 1; {p}.md = 2'd1; {p}.cls = {cl[0]}; end      // (v49) mulli: the low word, late
""", "")
    rep(f"""          // (v49) mullw(o), mulhw, mulhwu (late, class 2), divw(o), divwu(o) (class 3); mulhw / mulhwu take the OE bit as
          // today's core does (as plain mulhw / mulhwu); Rc and OE go to lrc / loe, not rc / oe (made late, not in M1 / EX)
          10'd235, 10'd747, 10'd75, 10'd587, 10'd11, 10'd523: begin {p}.we = 1; {p}.ua = 1; {p}.ub = 1; {p}.md = 2'd1; {p}.cls = {cl[0]};
            {p}.sz = xo[8:0] == 9'd235 ? 2'd0 : xo[8:0] == 9'd75 ? 2'd1 : 2'd2; {p}.lrc = {w}[0]; {p}.loe = xo == 10'd747; end
          10'd491, 10'd1003, 10'd459, 10'd971: begin {p}.we = 1; {p}.ua = 1; {p}.ub = 1; {p}.md = 2'd2; {p}.cls = {cl[1]};
            {p}.sz = xo[8:0] == 9'd491 ? 2'd0 : 2'd2; {p}.lrc = {w}[0]; {p}.loe = xo[9]; end
""", "")
rep("""  uop_t       h, x1, ex;
""", """  uop_t       h, ex;
  uop_t       x1;
""")
rep("""  assign x1 = qm[hp1];
""", """  always_comb begin x1 = qm[hp1]; x1.md = 2'd0; x1.lrc = 1'b0; x1.loe = 1'b0; end      // (stub: multiply / divide)
""")
rep("""  wire [UW-1:0] hk = h, he = ex, hsw = hs, hx = x1, hd = dq;
""", """  uop_t exm, hkm, hsm;      // (stub: multiply / divide's fields at every source of the head)
  always_comb begin exm = ex; exm.md = 2'd0; exm.lrc = 1'b0; exm.loe = 1'b0;
                    hkm = h;  hkm.md = 2'd0; hkm.lrc = 1'b0; hkm.loe = 1'b0;
                    hsm = hs; hsm.md = 2'd0; hsm.lrc = 1'b0; hsm.loe = 1'b0; end
  wire [UW-1:0] hk = hkm, he = exm, hsw = hsm, hx = x1, hd = dq;
""")
open(dst, 'w').write(s)
print('mkm51: wrote', dst)
