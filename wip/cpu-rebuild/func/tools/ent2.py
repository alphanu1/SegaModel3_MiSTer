#!/usr/bin/env python3
# ent2.py FIT ...: ALM of the CPU, ipipe's own, cf_fpx's own and the units (the fitter's entity table) for each fit
import sys, re
B = "/home/ben/source/Mister_Cores/SegaModel3_MiSTer/sm3-builds/cpu-func-brd/fits/"
for f in sys.argv[1:]:
    out = {}
    for l in open(B + f + "/output_files/Model3.fit.rpt", errors="replace"):
        if not l.startswith(";") or "|" not in l: continue
        c = l.split(";")
        if len(c) < 4: continue
        n = c[1].strip()
        for k, p in (("cpu", r"^\|cf_cpu:g_cpun\.u_cpu\|$"), ("ipipe", r"^\|ipipe:u_ip\|$"), ("fpx", r"^\|cf_fpx:g_fp\.u_fpx\|$"), ("units", r"^\|cf_fpu_units:u_units\|$"), ("fma", r"^\|cf_fpu_fma:u_fma\|$")):
            if k not in out and re.search(p, n): out[k] = c[2].strip().replace(" ", "")
    print(f, " ".join(f"{k} {v}" for k, v in out.items()))
