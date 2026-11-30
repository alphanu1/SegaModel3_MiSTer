#!/usr/bin/env python3
# mkd51.py: proto/attr43/d51.sv, v51 with the divide alone taken out (md's high bit forced to zero at every source;
# the multiply's arms and lrc / loe kept), so v51 - d51 is the divider's share and d51 - m51 the multiply's.
# Derived from mkm51.py. Exact-match edits on proto/ipipe51/ipipe.sv; it refuses to run on a miss. What goes:
#   - the decode arms of the divides, in all three copies (the words fall to the program exception), so md's high bit
#     is stuck at zero in the decode's register;
#   - md's high bit forced to zero at every other source of the queue head (section 96's rule), as mkm51.py does.
#     The divider, its start, S_DIV and the divide's hazard hang off it and must be removed by synthesis; the
#     removed-register list says if they were.
import sys
src = '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/proto/ipipe51/ipipe.sv'
dst = '/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-rebuild/proto/attr43/d51.sv'
s = open(src).read()
def rep(old, new, count=1):
    global s
    n = s.count(old)
    if n != count: sys.exit('mkd51: %d matches (want %d) for %r' % (n, count, old[:100]))
    s = s.replace(old, new)
for p, w in (('d2', 'f2_w'), ('pd2', 'bm_r'), ('cd2', 'f2_w')):
    cl = ('MCLS', 'DCLS') if p == 'd2' else ("2'd2", "2'd3")
    rep(f"""          10'd491, 10'd1003, 10'd459, 10'd971: begin {p}.we = 1; {p}.ua = 1; {p}.ub = 1; {p}.md = 2'd2; {p}.cls = {cl[1]};
            {p}.sz = xo[8:0] == 9'd491 ? 2'd0 : 2'd2; {p}.lrc = {w}[0]; {p}.loe = xo[9]; end
""", "")
rep("""  uop_t       h, x1, ex;
""", """  uop_t       h, ex;
  uop_t       x1;
""")
rep("""  assign x1 = qm[hp1];
""", """  always_comb begin x1 = qm[hp1]; x1.md[1] = 1'b0; end      // (stub: divide)
""")
rep("""  wire [UW-1:0] hk = h, he = ex, hsw = hs, hx = x1, hd = dq;
""", """  uop_t exm, hkm, hsm;      // (stub: divide's field at every source of the head)
  always_comb begin exm = ex; exm.md[1] = 1'b0;
                    hkm = h;  hkm.md[1] = 1'b0;
                    hsm = hs; hsm.md[1] = 1'b0; end
  wire [UW-1:0] hk = hkm, he = exm, hsw = hsm, hx = x1, hd = dq;
""")
open(dst, 'w').write(s)
print('mkd51: wrote', dst)
