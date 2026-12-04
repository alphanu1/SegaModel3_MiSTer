#!/usr/bin/env python3
# fodrv.py FIT [MINFO] [N]: from a kept fit's hops.txt (tools/hops.tcl), the drivers of MINFO (default 17) or more loads
# on its paths, ranked by the route they carry: route ns, hops, fan-out, the worst path through them, the driver's name
import sys, re, collections
d = "/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func-brd/fits/" + sys.argv[1] + "/hops.txt"
mf = int(sys.argv[2]) if len(sys.argv) > 2 else 17; n = int(sys.argv[3]) if len(sys.argv) > 3 else 25
D = collections.defaultdict(lambda: [0, 0, 0.0, 0.0]); cur = 0.0; tot = 0.0; big = 0.0
for l in open(d):
    f = l.split()
    if f[0] == 'P': cur = float(f[1]); continue
    if f[0] != 'H': continue
    dl, fo, nm = float(f[1]), int(f[2]), re.sub(r'emu\|sys3\|g_cpun.u_cpu\|', '', f[5]); tot += dl
    if fo < mf: continue
    big += dl; e = D[nm]; e[0] = fo; e[1] += 1; e[2] += dl; e[3] = min(e[3], cur)
print("route %.0f ns, from drivers of %d+ loads %.0f ns (%.0f %%)" % (tot, mf, big, 100 * big / max(tot, 1)))
for k, v in sorted(D.items(), key=lambda x: -x[1][2])[:n]:
    print("%7.1f ns %4d hops fo %4d worst %.3f %s" % (v[2], v[1], v[0], v[3], k))
