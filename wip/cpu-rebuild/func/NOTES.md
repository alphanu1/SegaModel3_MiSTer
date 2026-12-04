# cpu-func: the rebuilt 603e running real code (function track)

Base: `sm3-builds/cpu-rebuild/proto/ipipe89c` (v89c, the closure track's base on 2026-12-02), copied to `rtl/ipipe_v89c.sv`
(untouched, for the diff) and `rtl/ipipe.sv` (mine). The FP units are copied from `cpu-rebuild/proto/fpas` (the
seven-stage single unit ppc_fpu_sfn5) and `cpu-rebuild/proto/dfpre` (the double unit as multi-clock paths with the
pre-count, ppc_fpu_fma MC + PRE, inside dfpre's ppc_fpu_fast). Nothing in `cpu-rebuild/` is edited. Nothing on the board,
nothing committed.

## Handover (kept current)

**2026-12-04, early-morning handover (sections 30.5 and 31; read this first).**
- **Stopped on the rule "fits running without 0.2 ns".** Three-seed worst CPU setup (slow 100 / slow -40): c12 -2.994 /
  -2.788; c13 -2.924 / -3.161; c14 -3.304 / -3.228; c15 -3.324 / -3.259 (table in 31.6). Hold +0.075 or better on every
  fit; chip 41,141-41,266 ALM, inside the cap. Floorplan C (30.5) -3.837 / -3.395, so floorplan B was not run.
- **Section 31's method (fan-out cut at the source) did what it was built for and did not move the number**: the FP operand
  family is gone from the front, and drivers of 17+ loads carry 25 % of the route on rc15_s1's paths under -1.8 ns (was 52 %).
  The front moves to the next family at the same slack (the issue into the head's load, fwo_b -> dr_kb, wb.ld -> wb_res),
  and every seed of c12-c15 lies between -2.6 and -3.3 ns. Next is the author's choice: less logic in the pocket, or fewer
  levels on the issue's loop (31.6's last points).
- **Finding (31.3)**: a `keep` copy of a net that is not itself kept takes the original's loads (rc14: p_rdk 247, n_fm all
  of n_f's). A copy holds only when the original is kept too (c15, checked post-map with tools/nfo_map.tcl).
- **Versions** (all proved, zero cycles, replays' busy cycles equal to c12's): c13 = OPR (operand registers without n_f,
  per-candidate hits, the issue on copies, tp / ld a bank), h_mf, n_fm, the stfs word in fewer levels; c14 = c13 + the
  conversion port's exponent in S3 and FPRF from the case (units c14), slot registers on !sl_k, ex_rdf, e_neq, p_rdk /
  p_wek; c15 = c14 + p_rd / p_we / n_f kept, the head's code in eighths, WB's kinds as registers. Frozen rtl/frz/*_c13.sv,
  *_c14.sv, *_c15.sv (units cf_fpu_units_c14.sv for c14 and c15); fit sources cpu-ref/src/c13..c15. **rtl/ipipe.sv,
  rtl/cf_fpx.sv, rtl/cf_fpu_units.sv are unchanged (c12, c12, c6)**; the working copies rtl/ipipe_c.sv, cf_fpx_c.sv,
  cf_fpu_units_c.sv are c15.
- **Proofs**: logs/proof_c13.txt, proof_c14.txt, proof_c15.txt (from 27001, 28001, 29001): every DIFFER today's assertion
  (tools/dchk.sh), tb75 as c12, latency loops as c12, Real3D as c12. Plants in logs/plant.txt (31.1-31.5): all at 12-16 of
  16 except CFP and CEX (0 of 16: rare cases, caught by tools/cvt_eq) and the first WKQ (a plant that changed nothing).
- New tools: tools/stfs_eq (stfs against ppc_fpu_ldst, every exponent), tools/cvt_eq (cf_fpu_cvt against another units
  file, 4M random ops), tools/fodrv.py (drivers of N+ loads on a kept fit's paths), tools/nfo.tcl / nfo_map.tcl (a node's
  copies and fan-out in a kept fit / a post-map netlist). diff/build.sh takes UN= / FM= (other units / fma files).
- Kept databases: rc14_s1, rc15_s1 (hops.txt, nfo.txt). cpu-ref/alone/c15map keeps its post-map db.

**2026-12-04, night handover (section 29; read this first).**
- **Stopped on the rule "two fits without improvement after a change of method".** Three-seed worst (slow 100 / slow -40):
  c10 -2.907 / -2.974; c11 -2.872 / -2.974 (flat); c12 -2.994 / -2.788 (flat: worse at 100, better at -40; but failing CPU
  endpoints 3,034-3,073 against c11's 3,495-3,741 and paths under -2 ns 43-138 against 134-218). rc12a (c12 + the FP DSPs
  anchored at X 54) did not place: an anchor on one atom of a chained DSP is refused (29.10). CPU hold +0.086 or better on
  every fit.
- **What is left is distance, not depth** (29.5, 29.9): paths under -2 ns are 5-8 levels with 65-70 % routing, 0.9 ns a
  level; the long hops are LAB to LAB from drivers of fan-out 17-64 over 6-15 LABs. The CPU (both today's and mine)
  overflows the X 50-89 / Y 0-29 pocket beside the HPS by 30 %; mine puts its FP units outside (the double unit, divider,
  and the single unit or the conversion port by seed) and the fitter must keep the units' output register with the
  double unit (its last stage uses 19.8 of 22.2 ns), so every single-cycle edge from out_res into the pocket is long.
  LogicLock is refused by the Lite licence; per-node anchors are the only placement tool.
- **Open for the author's choice of the next method:** (1) shrink the CPU by about 1,000 ALM so all but the double unit
  and the divider fit the pocket (the held decisions: the double unit's adders shared, the timing copies); (2) move the
  units' crossing edges onto registers at the cost of a cycle on FP results (not taken: a cycle beyond the decided ones);
  (3) a hand floorplan by anchors (DSP chains as whole macros, the FPR MLABs, the D side's M10Ks), redone per netlist.
- **Versions** (all zero cycles; replays to the cycle c4's): c11 = c10 + the FPSCR instruction in EX (area), slots by the
  issue last, pend's set last, the prefill from wb_y, n_f by qm_ne last, ma_ea + 4 a register, STM (the slot's stfs case in
  the units: +120 ALM, taken out in c12); c12 = c11 - STM + dont_merge copies of run_e / ex_v / exc_q / wb_exc / qm_ne for
  cf_fpx, kept copies of wt_ea, u_full / u_none / n_p == r_p as registers, fpw_q without EX's terms. Frozen:
  rtl/frz/ipipe_c11.sv, cf_fpx_c11.sv, cf_fpu_units_c11.sv, cf_fpu_fma_c11.sv; ipipe_c12.sv, cf_fpx_c12.sv (units / fma c6);
  plants in *_c11p.sv, *_c12p.sv. **rtl/ipipe.sv and rtl/cf_fpx.sv are c12** (promoted after its proof; c10 was promoted
  first); rtl/cf_fpu_units.sv and cf_fpu_fma.sv are c6's. Fit sources cpu-ref/src/c11, c12.
- **Proofs:** c10, c11, c12 complete (logs/proof_cN.txt): every DIFFER is tlbx's today's assertion (tools/dchk.sh), sys 100 of
  100 on c11 and c12, tb75 as c9 (_bus set 2 seed 2 the known one), loops as c4, Real3D identical. Plants: 29.3, 29.7
  (UFR, WTE and PFY are not observable in results by the mixes; PFY shows in cycles; their checks hold every cycle).
- **28.9 answered** (29.1, 29.2): sys 22065 / 23042 are the generator's (lwarx / stwcx. with rD = rB -> a DSI into the
  reset stub; fixed from seed 25000). The new core's extra bus traffic on the replays is store-miss fills (today's
  write-validate, held): beats +7.0 % (Daytona 2) / +14.0 % (Sega Rally 2), worth at most 3.2 % / 5.1 % of today's busy
  frame.
- **Area:** chip 41,144-41,245 (c11), 41,187-41,282 (c12); CPU 13,089-13,117 (c12). Not under 41,100: the FPSCR item gave
  about -40 registers; the other zero-cycle candidates of 28.12 are timing copies or held decisions.
- New tools: tools/uni.py (union of families over fits), tools/paths2.tcl, tools/shape.py, tools/hops.tcl (hops of a kept
  fit with fan-out and sites), cpu-ref/tools/reffit2.sh (XQSF), rep/tb_cpurep.cpp --buslog (rep/pub_bl.vlt,
  -DBUSLOG_NEW; obj/rep_c10bl, obj/rep_refbl), diff/dtb.cpp env BUSLOG. gen.py blocks from 25000 (mtf_blk, stm_blk, the
  lwarx index) and 26000 (ufl_blk). Kept databases: rc10_s1, rc12_s1, refT_s1 (with allcells.txt: every cell's site).

**2026-12-03/04, late-night handover (section 28; read this first).**
- **Goal unchanged: timing closure** of the complete CPU in the full chip at 135 MHz (setup >= 0 at both slow corners,
  hold >= +0.05, one of seeds 1-3), loop by loop, zero cycles against c4 except decided items. Fit flow: cpu-ref/tools/
  reffit.sh NAME SEED N SRC (bar off), sources frozen in cpu-ref/src/cN.
- **Versions (all zero cycles, replays to the cycle c4's, each proved with the full round unless noted):**
  c5 (fwo_*, the slot's compare by candidate, pending by bit, fsel and stfs split into EX), c6 (fpw_rdy a register,
  the route bits frt in the uop, the micro-TLB ages by candidate, the estimate pipe from dr_*, the slot's compare by
  number, c5's area taken back), c7 (EX's FP registers on EX free, the hazard decode fzd in the uop, the BAT carry
  chosen last), c8 (rdl and u_k / u_c without the send), **c9** (NOTES 14's BAT forms (a) and 2, lk_eap copy, x_c0 /
  x_c1 ANDed, mv_q folded into fa_q). Frozen: rtl/frz/ipipe_cN.sv, cf_fpx_cN.sv; units / fma c6 = rtl/frz/
  cf_fpu_units_c6.sv, cf_fpu_fma_c6.sv (= rtl/cf_fpu_units.sv, rtl/cf_fpu_fma.sv now). Working copies rtl/ipipe_c.sv,
  rtl/cf_fpx_c.sv = c10.
- **Three-seed worst (s100 / s-40):** c4 -4.101 / -4.258; c5 -3.765 / -3.733; c6 -3.366 / -3.848; c7 -3.244 / -3.171;
  c8 -3.419 / -3.474 (no improvement: one); c9 -3.894 / -3.905 (two: form 2's lk_bpb / lk_bms, 28.11); **c10 -2.907 / -2.974**
  (c9 without form 2, the BAT's OR and priority chosen last, SPRG0-3 in MLABs; 28.12). c10's chip 41,166-41,276: at the
  cap, so an area pass is next (28.12's list). Chip ALM: c7 41,162-41,228, c8 41,147-41,236 (the
  cap is about 41,300; the line 40,710; 94-96 % = 39,395-40,234). CPU hold +0.09 or better throughout.
- **Proofs:** c5, c6, c7 complete (logs/proof_cN.txt; every DIFFER today's assertion: tools/dchk.sh). c8 complete (from 21001). c9 from
  22001 and c10 from 23001 running at this writing. Plants all at 8 of 16 or more except as noted in 28.x (SWM, DAH observed in
  cycles; BPB re-run as "EA bits under BL not taken": logs/plant_c9c.out).
- **Rules added:** at the ~41,300 cap, a zero-cycle area pass before more timing steps; if a second fit does not
  improve the three-seed worst, change method. Not yet done: NOTES 14 form 1 (the "page has an entry already" compare
  a cycle ahead), SPRG0-3 into MLABs (about -40 ALM; the write sits in WB's nested commit block), E4 in full (fz from
  registers for the next head: needs the next head's fields from ipipe).
- New tools: tools/qchk.sh (quick check against a base's cycles), tools/dchk.sh, tools/ent2.py (CPU entities' ALM),
  tools/paths.tcl (node-by-node paths in a kept fit). gen.py blocks from seed 19000: vez_blk, swc_blk, rc1_blk, a BAT
  block crossing (pmap mixes), DBAT2 remapped (other mixes); diff/gen_18k.py is gen.py as it was (for the byte check).
- rtl/ipipe.sv and rtl/cf_fpx.sv are still f27 / a1: the old plant chain (diff/plant.sh ... 15001 16 all) was still
  running at this writing; promote c4 (or later) once it ends.

**2026-12-03, night handover (sections 23-27; read this first).**
- **Goal now: timing closure** (the author): the complete CPU in the full chip at 135 MHz, nothing relaxed, setup >= 0 at
  both slow corners and hold >= +0.05 on at least one of seeds 1-3. Loop: the worst CPU family of the last fit -> a
  zero-cycle form -> the proof -> seeds 1-3 -> a NOTES entry. Stop only for: a form that needs a cycle (beyond the
  decided ones), the chip over 40,710 with no zero-cycle offset, a fix worse two fits running, or a handover. D side's
  cycles (write-validate, fill length) held.
- **Where it is:** c3 = b1 + the issue side from registers (E1-E7) + the narrow store slot + the multiply's cycle
  (rtl/frz/*_c3.sv; section 25). Proved (1,292 of 1,300 to the end; 8 tlbx are today's assertion). Replays at 200
  +13.1 % / +10.7 % against today's (b1 +13.7 / +11.9). Chip rc3_s1..3: CPU -4.572 / -3.957 / -4.842 (s100), -4.492 /
  -3.889 / -4.973 (-40); chip 41,020-41,081 ALM (over the line by 310-371); hold +0.099 or better.
- **c4** (sections 26-27: the small unit split, the selects with the issue last, the slot's busy as a register): zero
  cycles against c3 (replays to the cycle); proved but for the sys mix (running at this handover: logs/big_c4.txt).
  rc4_s1..3: CPU -4.101 / -3.734 / -4.096 (s100), -4.258 / -4.081 / -4.042 (-40); hold +0.056 or better; chip 40,939-
  41,028 (over the line by 229-318). Next in the loop (section 27, on paper): sw_a's candidate compares with h_ld last;
  o_wr out of RR's choice select; the store word's conversion to EX; then TLBX's families (du_age, lk_bat) and the long
  route ex.inv_x -> lk_ea. The area ledger is section 27's last table.
- **Reference row** (section 24, bar off, same tree): today's CPU -3.73 to -4.38 (11.13-11.79 ns); b1 -4.74 to -5.49
  (12.14-12.90 ns); b1 alone (a record) -5.003 / -5.560, 13,362 ALM alone.
- **Area is the open stop condition**: c3's chip is over 40,710 by 310-371 and no zero-cycle offset is in hand (pend_c
  from the stages and pend's decode were not buildable: section 25). Ask before taking the double unit's adders shared
  or the timing copies out.
- **Files and tools.** Working copies rtl/ipipe_c.sv (= c4's ipipe + the MC3C plant), rtl/cf_fpx_c.sv (= c4).
  rtl/cf_fpu_units.sv and rtl/cf_fpu_fma.sv are c3's (behind cf_fpu_units' C1, b1-compatible); b1's own are
  rtl/frz/cf_fpu_units_b1.sv / cf_fpu_fma_b1.sv. rtl/ipipe.sv and rtl/cf_fpx.sv are still f27 / a1 (the old plant chain
  diff/plant.sh ... tlbx builds from them; it was still running). New: diff/gen.py blocks from 16000 (fsw, bwp) and 17000
  (the store slot); diff/plant2.sh, plant3.sh (own build tags and runs folders); diff/lat.py kinds mul_use, fadds_stfd;
  diff/build2.sh (UN= / FM= for other unit files); sm3-builds/cpu-ref/tools: reffit.sh (the chip fit, bar off, frozen
  sources), afit.sh (the CPU alone; map, or fit + alone.tcl), row.py (the reference row), split.sh, flat.sh (FP loops),
  plants_*.sh; sources for fits in cpu-ref/src/{b1,c3,c4}.
- Known: tb75 BUS seed 14 (51 of 52) as every version since f20. Quartus 17 rejects `wire <typedef> x = ...` (rc3's first
  launch) and a use before declaration (m2_mw): run cpu-ref/tools/afit.sh NAME SRC (map only) before any chip fit.

**2026-12-03, evening handover (sections 21-22; read this first).**
- **The FP issue is rebuilt on today's method: rtl/frz/cf_fpx_b1.sv** (paper: section 21; results: section 22). No result
  queue, no hold register: a unit's result is written from the units' output register as it comes, a busy bit an FPR
  (pend, with pend_c for flushes), the WB side through one register (W), RR the only sender for the single unit, the
  estimate pipe and the double unit, the conversion port and the divider from EX's registers. Beyond today's: a kill
  bit a unit op in flight and a side store E for a result that comes before its op retires (a stall case).
- rtl/cf_fpu_units.sv has two additions for it (the conversion port's own operand input f_bc behind parameter CVP, and
  the output f_cvt_ok1); the file as it was is rtl/frz/cf_fpu_units_a1.sv. a1 builds with the new file as before (CVP 0).
- diff/gen.py has the directed block the ASV plants needed (asv_blk, seeds 15000 on; older seeds unchanged).
- **Result (section 22):** differential 1,295 of 1,300 to the end and identical (4 tlbx today's own assertion; sys 15033
  never halts on either core, identical as far as b1 ran); tb75, the latency loops as a1; Daytona 2 Real3D identical;
  busy at 200 +13.7 % / +11.9 % against today's (a1 +13.6 / +12.8), as the board has it 1.1527 against 0.9743 and
  0.8317 against 0.7155. **Chip cB1_s1..3: 40,517 / 40,675 / 40,553 ALM (the line 40,710: met), LABs 4,186 / 4,188 /
  4,186 of 4,191 (still jammed), the CPU 12,650 / 12,673 / 12,633 (its line 12,128: 505-545 over), CPU setup -5.2 to
  -5.8 ns (a1 -8.5 to -9.6), CPU hold +0.12 or better; seed 3 fails hold on clk_hps (-0.234).** The lead path now
  starts at the head's register numbers (the forward's compare into RR's choice into the single unit's and the
  estimate pipe's first stage, 10-12 levels); next on paper: the forward selects a cycle ahead (section 22).
- **Open: two plants (FSW to run on `all`; FKL caught nowhere, section 22's last lines), so rtl/cf_fpx.sv is still a1.**
  The plant run has ended; BWP is caught 16 of 16 on tlbx and all. Not started: anything of section 22's lists.
- New tools: tools/grp.py (the worst CPU paths by source and destination register); cfit.sh keeps the database with
  KEEPDB=1 (cB1_s1 has it).

**2026-12-03, afternoon handover (sections 18-20; read this first).**
- **The chip places with the FP issue's new form** (rtl/cf_fpx.sv = rtl/frz/cf_fpx_a1.sv: the queue's values in MLABs, the
  pending test for three FPRs, the route from one bit an operand; rtl/ipipe.sv = f27). cA1_s1..3: chip 40,938 / 40,878 /
  40,862 ALM, LABs 4,186 / 4,183 / 4,182 of 4,191, M10K 548; the CPU 12,947 / 12,936 / 12,876 (was 14,237). Today's
  reference is now all1_s1 (the CPU 13,528, the chip 41,417; t7_s1 predates the conversion port). **Line: chip 40,710,
  CPU 12,128: still 150-230 / 750-820 over.**
- **Timing in that fit: the CPU -8.5 to -9.6 ns** (a jammed fit). The lead path is the queue head's value through RR's
  bypass into the units' first stage in the issue cycle: a real one-cycle path (section 19, with the ten worst groups
  and five forms on paper). **Next to build: section 19's form 1** (the head's value a cycle ahead in a register;
  +130-170 ALM), then a chip fit.
- a1 is proved (section 18) except one planted fault: ASV (a forward's single bit not taken) is not caught by the
  bench, 0 of 48; a simulation check in the file covers it. To do: a directed block in gen.py, then ASV again.
- f27's tb75 and latency loops passed in the same round.
- Area left: section 20. The zero-cycle list is nearly empty (about -25 measured); the rest are decisions (the double
  unit +470 over today's, the bar 165, the hold register about 150 with a cycle cost).
- Decided and recorded: mtsrin then mfsrin of one segment register gives the new value (the manual's sequential model;
  PEM 2.3.17's synchronisation is about translation context). Today's returning the old value is today's bug. Known
  difference in the bench: sys seeds 10098 and 13064.
- Tools: area/amap.sh (the CPU alone, map and fit), area/vq.py (the netlist priced by what each LUT feeds), area/g_*.txt,
  area/pxrun.sh. tools/csum.py takes fit names (cA1_s1), not paths.


**2026-12-03, midday handover (sections 15-17; read this first, then the decisions below).**
- **The chip does not fit with the complete new CPU** (section 16): 42,841 ALM needed of 41,910, 4,314 LABs of 4,191,
  seeds 1-3 (cpu-func-brd/fits/cF26w_s1..3). The CPU is 14,237 ALM in the chip against today's 13,287: the non-FP
  side 1,880 smaller, the FP side 2,830 bigger (cf_fpx's own logic 2,377; the units 4,690 against 4,099). The line is
  12,128: about 2,100 over. **No timing reading counts until it fits; area is now first.**
- The same fit without the CPU's synthesis bar (cF26wnb_s1, env M3_NOBAR=1): 42,586 ALM, 4,288 LABs, the CPU 14,073,
  cf_fpx 7,411 (own 2,457). So the bar costs about 165 ALM in the CPU and is not the cause. (The SDC's message prints
  "ON" by executable only; that the bar was off is read from the netlist: 18,303 CPU keepers against 18,464.)
- **Asked for next, in this order** (2026-12-03, after the fit):
  1. (done above) the CPU's ALM with and without the bar, and on seed 3.
  2. **Price cf_fpx's own 2,377 ALM by function, measured** (FPR file and its storage, the queue / hazard, the forward
     and bypass muxes, issue control, FPSCR, load / store paths), against where today's ppc_core holds each; and the
     units' 4,690 against 4,099 (single 969 against sfma 1,145, but convert 427 and rsqrte 338 against 214). Not done:
     section 16 has only the list read off the declarations. A way to measure: the fit keeps its database with a
     `--keepdb`-like change to cfit.sh (it deletes db/ at the end), or quartus_map of cf_fpx alone with one block
     stubbed at a time.
  3. **On paper, zero-cycle area reductions that bring the CPU to 12,128 or under**, each with its saving and timing
     risk; build and prove only zero-cycle ones; anything that needs a cycle or removes behaviour is asked first.
     Candidates I can name from the RTL, none measured, none built: (a) the result queue's 8 x 64 bits out of
     registers into MLABs, one small memory a writer (the unit's result by tag, EX's small-unit result, the load's
     word) with a two-bit "which holds it" an entry, the head's read from the three: takes most of 512 registers and
     their input muxes, and the 8:1 x 64 head mux; risk: the head's read feeds RR's bypass (fq_wd -> rr_a/b/c) in
     the issue cycle; (b) the hold register beside EX (hq_a / b / c, 192 registers and the sender's 64-bit two-way
     choice on three operands): hold the op's operands by not loading fa / fb / fc instead, if the uop behind can be
     shown never to need them in that cycle (a cycle question: check before building); (c) the pending test (32 FPRs
     x 8 entries) made only for the three FPRs RR reads and the one it writes; (d) the conversion unit (427) against
     today's, which has it inside the fma; (e) rsqrte 338 against today's 214: the same module (ppc_fpu_rsqe), so the
     difference is how it is hooked up. The units' multi-clock form and sfn5 are closure decisions: not touched.
- **f26w is proved** (section 15): 1,300 programs (1,285 compared to the end and identical; 14 tlbx where today's
  core stops on its own assertion; sys 10098, a segment register read right after its write, where today's returns
  the old value and every rebuilt version since f20 the new), tb75 as f25, planted 7-16 of 16, latency loops and
  busy as f25, Real3D identical at 200. **rtl/ipipe.sv is still f25**; copy rtl/frz/ipipe_f26w.sv over it when the
  next step starts (cfit.sh, proof.sh, speed.sh all take the file as an argument).
- **f27 = f26w + the posted store miss** (section 17; rtl/frz/ipipe_f27.sv): differential round seeds 12001 on in
  logs/big_f27.txt: all, int, fpchk, pg, tlb 200 of 200 each, tlbs 100 of 100, tlbx 93 of 100 (the seven are
  today's core stopping on its assertion at ppc_core.sv 4753, each checked in its .out), sys 100 of 100: 1,293 compared to the end and
  identical. Planted 16 of 16. Busy at 200: Daytona 2 +13.6 %, Sega Rally 2 +12.8 %
  (f26w +14.0 / +13.3); as the board has it +18.4 % / +17.3 %. **Still to run on f27: tools/full.sh (tb75, both
  forms) and diff/ulat.sh.** Not carried into anything yet. It adds about 6 registers.
- **Sega Rally 2's Real3D words move with CPU speed** (section 17): today's own core at 177, 190 and 215 MHz leaves
  its stream at 200. A difference there is not a fault by itself and not a pass either; Daytona 2 and the
  differential bench carry the proof.
- The six timing forms of section 14: none built. They were ranked on the BUS = 1 probe, which is no longer the gate;
  rank again on the first full-chip fit that places.
- New tools: tools/proof.sh (the whole round), diff/big2.sh (with tlbx), tools/speed.sh, tools/cfit.sh, tools/cpurep.tcl,
  tools/csum.py, tools/ent.py. gen.py has the posted-store block from seed 12000 on (older seeds unchanged).
- Rules kept: nothing committed, nothing on the board. cpu-rebuild/PLAN.md has the decisions of 2026-12-03 added
  (the one edit there).

**2026-12-03, decisions (binding; also in cpu-rebuild/PLAN.md).**
1. f26w is carried forward: its full proof round first (the differential bench, 1,200 programs or more over every mix,
   the tb75 sets, planted faults, the latency loops, the replays with Real3D identical), then the six zero-cycle timing
   forms of section 14, each proved the same way.
2. Cache misses: the posted store miss first (a store miss that does not wait for its word, as today's core posts),
   before write-validate in full. Zero cycles against today's core, the same proof, speed measured.
3. Held, not built: load-use back to 3 and a shorter single FP unit. They wait for timing.
4. The CPU's slack is checked only in the full chip: the complete new CPU in the real core (the board tree with
   CPU_NEW, the system clock at 135 MHz, every path at its real constraint, nothing relaxed), seeds 1-3, with the CPU's
   own worst setup and hold at every corner, the chip's worst a clock, the failing endpoints by block and the chip's
   ALM, LAB and M10K fill. Alone fits, island probes and the BUS = 0 probe are not the gate (section 14's pT fits are
   a record). The rest-relaxed form may run beside it as a diagnostic.
- Kept: zero added cycles against today's core except decided items; the manual as the authority; every change judged
  by busy a frame on the replays at 200 MHz and as the board has it (new at 135, today's at 140); at least about
  1,200 ALM free against today's 13,328 in chip figures; paper first, then the full proof.

**2026-12-03, evening (sections 11-14; read this first).** rtl/ipipe.sv is **f25** (rtl/frz/ipipe_f25.sv): the data
side's translation replaced (parameter TLBX, 1 with BUS; 0 builds the page guess), plus four cycle fixes behind
localparams (UDM, MFA, FWF, SSM) and three behaviour fixes (FP unavailable's priority, stwcx. without the reservation
translated, the dirty bit's write seen by the registered read). Frozen copies: f20 the start, f21 = f20 + profile
counters, f23 TLBX alone, f25 current, **f26w = f25 + two timing reworks of TLBX (the entry written in S_FIX from
registers; "a load may use the page" made in M1), tested on 30 programs and the loops only, not the whole round**.
- Speed (section 13): busy at 200 MHz Daytona 2 0.781 (+14.0 % against today's 0.685; was +25.5 %), Sega Rally 2 0.572
  (+13.3 %; was +21.9 %). As the board has it, new at 135 MHz against today's at 140: 1.162 against 0.973 (+19 %, over
  the frame) and 0.843 against 0.717 (+17.6 %). Every later change is to be measured the same way: tools/rbuild.sh new
  TAG 200000000 / 135000000 with +define+PROF -CFLAGS -DCPUREP_PROF, tools/run1.sh, tools/acct.py against runs/h_rr200
  (today's at 200) and runs/rr140 (today's at 140).
- Proof of f25: differential bench 1,200 of 1,200 identical to today's core (logs/big_f25.txt: all, int, fpchk, pg, tlb
  200 each; tlbs, sys 100 each; diff/big.sh TAG FROM N); tb75 memory-port sets 51 / 52, 16 / 16, 16 / 16 (the one is the
  bench's order around a snooped write, section 13); BUS = 0 on f22 all nine sets at v89c's cycle counts, f25's round
  in logs/full_f25.txt (was running when this was written: read its last lines); planted faults in logs/plant.txt
  (every one at 8 of 16 or more on some mix: DTF and SSM need the mix `tlbx`, UDM the form UDM0_BREAK).
- Timing result (section 14, three seeds each, slow 100 C): old form -0.61 to -0.64; TLBX as first built -2.46 to -2.87;
  f26w -1.35 to -1.92 and 430 ALM smaller than the old form. Six zero-cycle forms for what leads are listed there,
  none built. f26w is the copy to carry on from once it has had the whole round (big.sh, fullbus.sh, full.sh, the
  replays): it is not rtl/ipipe.sv yet.
- Timing method (section 14): the BUS = 1 form in the probe at 135 MHz (tools/pfit.sh, tree wt/pT with rtl/frz/ipipe_f22.sv,
  macro PT_TLBX0 for the old form; wt/pT2 holds f26w). fits/pT1_s1..3 TLBX, pT0_s1..3 the old form, pT2_s1..3 f26w.
- gen.py's mixes now: all, int, fpchk, sys, pg, tlb, tlbs, tlbx (section 12; seeds under 4000 / 5000 / 7000 / 9500 keep
  the older programs). A program of tlbx (seed 9606) stops **today's core** on its own assertion ("the shared merge
  against ld_align for an unsplit load", ppc_core.sv 4753) at a misaligned store to an unmapped address: not chased,
  for the study.
- Next, in the order of section 13's table: the store miss that does not wait for its word (1b), S_TC -> S_RDC (1c),
  the FP store slot and the FPSCR rule (2), then the questions that are the author's (the FP units' stages, load-use,
  write-validate in full). For timing: the BAT compare's form of section 14.
- Rules kept: nothing committed, nothing on the board, cpu-rebuild not edited (its tools are read in place; the probe
  tree and fit scripts are copies under cpu-func/wt and cpu-func/tools).

**2026-12-03, handover.** Function proven on the replay: both CPUs at 200 MHz give identical Real3D hashes on Daytona 2
frames 1-4 and Sega Rally 2 frames 1-6. Groups D and F are in, the misaligned split included (section 8); the FP issue
with the double unit at today's 12 cycles from EX (sections 4, 5). Differential bench: every batch SAME (mixes all, int,
fpchk, sys, pg; sections 6, 9, 10), the one difference left being today's own (seed 104, section 9). Planted faults all
caught in at least 9 of 16 (section 9, logs/plant.txt). Speed (section 10): +25.5 % Daytona 2, +21.9 % Sega Rally 2 busy
against today's core at the same clock, from +39 % / +31 %; the rest is mostly the closure designs' latencies (the
seven-stage single unit, the DTLB's registered read, the replay after a walk, load-use) and is listed there with its
size. UGX (a failed page guess fixed through S_FIX) is built but OFF: tb75 BUS seed 8 (ROTF 1) loads a wrong word
through it (an lwbrx); not yet understood. Not done: the board-test build (prepared: tools/bfit.sh, tree
sm3-builds/cpu-func-brd/tree with CPU_NEW in m3_system; cf_cpu synthesises alone in Quartus 17, 11,830 registers);
posted single writes. The full round on rtl/frz/ipipe_f19.sv (logs/full_f19.txt): BUS = 0 passes every set with cycle
counts equal to v89c's (t59, t59k, bt, real, hin, t59k_real, ev, iev, ist); BUS = 1 51 of 52 (the one failure is UGX's,
now off: rtl/frz/ipipe_f20.sv passes 16 of 16), busl 16 / 16, busev 16 / 16. Merge: merge/ipipe_v89c_to_func.diff.
Builds: diff/build.sh (IP= / FX= for frozen copies in rtl/frz), tools/rbuild.sh (+define+PROF -CFLAGS -DCPUREP_PROF for
the buckets), tools/acct.py, diff/lat.py, diff/tlbloop.py, tools/price.sh.

## The plan (2026-12-02)

What the prototype has against what the system needs, read off v89c and today's ppc_cpu / ppc_core / caches:

| piece | v89c | needed for the system | where it goes |
|---|---|---|---|
| memory | two bench backing memories (`bm`, I side, 2,048 words; `dbm`, D side, four pages) read with a fixed delay, one word every two clocks | ppc_cpu's memory port (ppc_cache_pkg: line fill critical word first, cast-out, single read, single write; one transaction at a time, in order) | a bus interface in its own module (`cf_biu.sv`); in `ipipe` the fill units take words as they come (`BUS = 1`), `BUS = 0` keeps the stand-ins so the integer benches run as before |
| line state | no valid bit: a tag of FFFFF is "absent"; the bench writes every tag before reset | the 603e's tags start invalid; HID0[ICFI] / [DCFI] and reset sweep them | a sweep per side; the absent tag a parameter (today's RSV_TAG F00FF, a page Model 3 always maps I = 1, with `BUS = 1`) |
| cache-inhibited, cache disabled, locked | not there: every access is cached | group F: single accesses (I = 1, HID0[DCE] = 0, a miss under DLOCK; the fetch side likewise with ICE / ILOCK) | the D side's WB states, a posted single-write buffer; the fetch side's miss path |
| write-through | not there | group F: a W = 1 store updates a line that hits (not dirty) and goes to memory; a miss does not allocate | WB |
| snoop | not there | group F: the 53C810's RAM accesses (D-41) | the line-thrown-out path (S_EA ...) by physical line |
| misaligned split | not there (the bench never makes one) | group F | to be decided after counting them on the replay |
| reset, vectors | pc 0x100, MSR 0, vectors low | RESET_PC FFF00100, MSR[IP] = 1 at reset (group D) | |
| group D | mtsr only | mfsr / mfsrin / mtsrin, BAT read-back, TB, PVR, HID0 / HID1 / IABR / EAR rows, sync / isync / eieio / tlbsync, tw / twi, MSR[IP] | decode and the SPR rows |
| FP | none | the whole FP issue | `cf_fpx.sv` beside the pipeline, the units in `cf_fpu_units.sv` |

The oracle for function is today's core: a differential bench (today's ppc_cpu and the new CPU on the same random
programs, each on its own memory model, retirements and FPR writes compared in order), then the replay bench on the
game snapshots. The prototype's own benches (tb75, tb75k, latency loops) stay the gate for the integer pipeline:
with `BUS = 0` they must give v89c's cycle counts exactly.

## Port map: ppc_cpu, what the system uses

ppc_cpu (rtl/cpu/ppc_cpu.sv) parameters: RESET_PC, PVR, PVR2, BTB, FETCH2, DIRN, LA, SNOOP, LU2, ISB, FAST, EWL, WV, RPE, F1S,
F1C, RPX. m3_system sets PVR, PVR2, ISB (1 on the board), WV, RPE; the replay bench PVR 0x00060103, PVR2 0x00071202,
ISB 1, WV 1, RPE 1.

| port | dir | protocol / use |
|---|---|---|
| clk, rst | in | rst held until the ROMs are in (rst_cpu) |
| pvr_alt | in | mfpvr reads PVR2 while high (step2) |
| m_req, m_cmd, m_addr, m_be, m_wdata, m_wbe | out | one transaction at a time; m_req and its fields held until m_ack. MC_LINE_RD: m_addr the critical word, eight m_rvalid beats critical word first, wrapping. MC_LINE_WR: m_addr the line, eight beats word 0 first, one per m_wnext, m_wdata shows the beat taken next, m_wbe its lanes (4'hF without WV). MC_RD: one m_rvalid, the m_be lanes. MC_WR: done at m_ack. In order; a read after a write sees it; the first read beat comes no earlier than the cycle after m_ack |
| m_ack, m_wnext, m_rvalid, m_rdata | in | as above |
| sn_req, sn_addr[31:5], sn_inv | in | a level held until the sn_ack pulse; sn_inv 0 a read (a modified line pushed, kept clean), 1 a write (pushed if modified, then invalid). The push goes out on the memory port before sn_ack, so the port keeps being served while sn_req waits. Not looked at with HID0[DCE] = 0 |
| sn_ack | out | |
| tb_tick | in | the time base and DEC tick (33 MHz / 4 rate made by the system) |
| ext_int | in | level |
| dec_wr, dec_val | out | an mtdec, a clock late, and DEC (m3_frame_busy) |
| ev[7:0], ev_mmu[5:0], ev_btb | out | m3_cpu_mon's counters; ev_mmu[3:0] the debug overlay's exception catch |
| rt_valid, rt_pc, rt_insn, rt_gpr_we, rt_gpr, rt_gpr_sh, rt_irq, rt_gpr_val, rt_lr, rt_msr, rt_srr0, rt_srr1 | out | the overlay, the CPU monitor and m3_frame_busy (rt_valid / rt_pc) |
| rt_last, rt_cr, rt_xer, rt_ctr, rt_fpscr, rt_fpq, rt_fw_*, rt_dly, t_d* | out | benches only |

## Section log

## 1. The memory ports (BUS = 1), 2026-12-02

- `ipipe` gets two ports in ppc_cache_pkg's protocol, one a side (`im_*`, `dm_*`, a shared `m_rdata`), and cf_biu (in
  `cf_cpu.sv`) puts them on ppc_cpu's one port as ppc_cpu's own arbiter does (one transaction at a time, the D side first).
- Fetch side: F2's fill asks for the line at the critical word (`{f_pg_q, f2_pc[9:0], 00}`); each word goes into the
  write registers as it comes (xw_we on im_rvalid; bm_r takes m_rdata), so the predecode and the RAM write are v89c's.
- Data side: the fill asks at S_FS (not for dcbz's zeros); the words go into an eight-word MLAB (`dfb`) as they come and
  from it into the write register when the store port lets it (a store leaving WB has the port first, so a word may
  wait). The write-back of a cast-out buffer is one MC_LINE_WR, its beat shown from the buffer's MLAB.
- Tags: the absent tag is the parameter INVT (FFFFF for the bench, F00FF in cf_cpu as today's RSV_TAG). Both caches are
  swept after reset (the fetch side 256 cycles with nothing fetched, the data side 128 in that time) and at HID0[ICFI] /
  [DCFI] (the data side's sweep holds issue behind the HID0 write's refetch).
- The bench: tb75.cpp with `-DTBBUS` serves both ports in C++ from the backing memories the RTL had (the same aliasing),
  with a random wait before each acknowledge (`TBBUS_LAT`, default up to 12) and random gaps between beats (`TBBUS_GAP`,
  3), one beat a cycle on the shared data. With BUS = 1 every page is cacheable and copy-back in this bench (I and W are
  taken out of the generator under TBBUS): its four physical pages are reached through many mappings, and an inhibited
  mapping of a page another maps cacheable reads memory under a modified line, which is boundedly undefined (603e
  3.6.4.1), not a fault the model can follow.

## 2. Group D, 2026-12-02 (today's core's set, section 84 of cpu-rebuild's notes)

- mfsr (the SR number in sh), mfsrin (rB in y), read on the SPR path as index 46 from a third copy of the segment
  registers (`rsr`, MLAB, written with the other two); mtsrin (rB in y so the sum is rB, rS in the s slot; WB takes the
  number from wb_ea[31:28] and the word from wb_sd). With BUS = 1 every mtsr / mtsrin refetches what follows (mfsr reads
  in EX, so a write still in M1 / M2 / WB would not be seen otherwise); with translation on v89c already did.
- BAT read-back (`batm`, MLAB, written with the BATs); HID0 (37), HID1 (38), IABR (39), EAR (40) as stored rows; TBL /
  TBU (41 / 42 for both the read and the write numbers), counted on tb_tick and read in M1 as DEC is; PVR (43, PVRA or
  PVRB by pvr_alt). The read / write classes by number (`sprc_r`, `sprc_w`) replace v89c's kept terms in BUS builds only.
- tw / twi: TO's five conditions on EX's compare copies into m1_trap, the program exception from M2 with SRR1[14].
- isync: a sync (the next instruction fetched again). sync, eieio, tlbsync: nothing (one memory port, in order).
- MSR[IP] (BUS builds): the vectors at FFF0_0000; reset with MSR = 0x40 and the pc at RESET_PC.
- Not built, as today's core has none: the privilege checks other than dcbi's, the other exceptions of section 84's list.

## 3. Group F without the misaligned split, 2026-12-02

- The page's I and W bits travel with the micro-TLB entries (du_i, du_wt; from the BAT, the PTE, the prefill).
- A load or store to an I page, any access with HID0[DCE] = 0, a W store, and a miss under HID0[DLOCK] go to WB's new
  state S_UC: once the D port has nothing older (no fill streaming, every cast-out buffer written back: in order, write-back
  first) the word is read (MC_RD with the load's lanes) or written (MC_WR); a W store also writes the line it hit as it
  leaves WB, without the dirty bit (uc_wt). The store is not posted (today's core posts single writes): a cycle cost on
  I/O writes, to be measured on the replay.
- Fetch: HID0[ICE] = 0, a cache-inhibited page or a miss under ILOCK reads one word (MC_RD) into the victim way with the
  line's tag left invalid, then fetches it again from that way with the tag not looked at (fr_uc / f1_uc / f2_ucw).
- HID0[NOOPTI] and HID0[DCE] = 0 make touches no-ops.
- The snoop runs as a line thrown out on request by its page (S_EB finds the way, S_SN reads its dirty bit), once no fill
  streams and every cast-out buffer is written back; a read as dcbst, a write as dcbf. A modified line's push goes out
  whole before sn_ack, with the hold down (S_SW): no access of this CPU may come between the push and the other master's
  access, which m3_bus grants at the acknowledge. A first form acknowledged after the pipeline had moved on: the bench
  caught a line refilled and written between the push and the acknowledge. With DCE = 0 nothing is snooped.
- A snooped write clears the reservation if it is to the reservation's set (the page is not carried to WB): a stwcx. can
  fail where today's core would not; the architecture allows a reservation to be lost for other reasons. Not benched
  (the bench's snooped writes keep away from the reservation's set).
- Benched (tb75 TBBUS): 26 seeds with snoops (a read or write of a random line every few hundred cycles, held to its
  acknowledge; at the acknowledge a read finds memory equal to the program's view, a write puts new words in memory and
  in the model); ICE = 0 (every fetch a single word, 514,704 single reads in one seed), ILOCK, DLOCK (14,054 single reads
  and 6,763 single writes in one seed): all pass. DCE = 0 is not a valid bench case: dcbz still makes a zero line in the
  disabled cache, which a later single read does not see, exactly as the manual says (3.?, "cache operations are not
  affected by disabling the cache, causing potential coherency errors").
- Snoop latency on the bench: mean 15-19 clocks, longest 85-122 clocks from sn_req to sn_ack.
- Not built: the misaligned split (section 84 puts it at 160 ALM in today's core); posting single writes; write-validate
  (today's WV, a store miss in work RAM allocating without a read: a cycle item, to be measured on the replay).

## 4. The double unit's 13th cycle (2026-12-02)

cf_fpu_units' double path is 13 cycles from f_valid: the operand register the multi-clock first path needs, then the
fma's 12. Today's core issues as the uop leaves EX, from EX's operand registers, into a one-clock first path. The FP issue
gives a double op's f_valid in the issue cycle (RR into EX) with f_ad / f_bd / f_cd from RR's operand choice, so the
operand register is loaded at the edge EX's registers load and the result comes 12 cycles after the op's EX cycle, as
today. The single unit and the conversion port stay fed from EX's registers. Cost: the 53-bit pre-counts sit behind
RR's FP operand choice in the issue cycle (for the closure track).

## 5. The FP issue (cf_fpx), 2026-12-02 / 03

- An FP instruction is a uop of the integer pipeline (uop_t fp, fk, fsg, fdw, p4, frc, fac): it issues, faults, flushes and
  retires there. cf_fpx holds the FPR file (today's ppc_fpregfile), the FPSCR, the operand registers, the units, and a
  result queue (eight entries) in program order: an entry is taken as an FPR / FPSCR writer issues, done when its value is
  in (a unit's result by the entry's number as tag; the small unit's and the FPSCR instructions' in EX; a load's word as it
  retires), committed as its uop leaves WB, killed by a flush before that. The head writes the FPR and applies the flags
  (one a cycle, in program order), so nothing a flush drops is ever written and the FPSCR changes in order.
- RR's hazard (fz, combinational into issue: a closure item): reads / writes of pending FPRs (the head's write this cycle
  forwarded), a full queue, FPSCR readers and writers wait for an empty queue, nothing FP behind an FPSCR writer in flight,
  one unsent unit op at a time (a hold register beside EX keeps an op its unit cannot take yet), and an Rc = 1 arithmetic op
  serializes everything (its CR1 is written as it retires, from the FPSCR with its own flags: it waits in WB in S_DIV).
- Units: unit ops go from EX's registers (or the hold register) as they leave EX; double-unit ops go from RR in their
  issue cycle when nothing older waits, so cf_fpu_units' operand register loads where EX's does and the result comes 12
  cycles after the op's EX cycle, today's timing (section 4). A double op sent from RR and then killed by the redirect that
  drops EX's uop stays in the queue, killed, until its result comes (the commit point passes it): the first form took
  its entry back and the result landed in the next op's entry (found by the differential bench).
- FP loads and stores are word steps of the integer pipeline: a double is two (the second at EA + 4 by p4, its own add
  beside the sum), an update form a step more. A store's word comes from cf_fpx's EX register (stfs converted, stfiwx the
  low word). The alignment exception for an FP access not word-aligned, and for a double whose second word is on the next
  page with translation on (today's core also lets a DBAT hit pass: here any such double faults; to check against
  today's on a bench). FP unavailable (MSR[FP] = 0): 0x800 from M2.
- Compares, mcrfs and the Rc = 1 moves / FPSCR instructions write their CR field in EX as an integer compare does.
- Not built: FE0 / FE1 other than 00 (today's precise mode; the games run with 00); the FP store slot (a store's frS must
  be written before it issues); the out-of-order write of a load behind an older unit op (here a load's FPR write waits
  for the older results: a cycle item to measure on the replay).

## 6. The differential bench (diff/), 2026-12-02 / 03

- `dtb_top.sv` + `dtb.cpp`: one CPU (today's ppc_cpu, or cf_cpu with CPU_NEW) on a memory port served in C++ (32 MiB RAM,
  1 MiB ROM; random waits and beat gaps; snooped reads now and then). `gen.py` makes a random program: a stub in ROM (caches
  on, IBAT0 / DBAT0 cacheable over 0-8 MiB, DBAT1 inhibited over 8-16 MiB, DBAT2 write-through over 16-24 MiB, GPRs, FPRs,
  FPSCR cleared, rfi into the program), then blocks of integer, memory (all three regions), CR / SPR, FP memory and FP
  arithmetic (zeros, infinities, QNaN, SNaN, denormals, single values, ...), forward skips and CTR loops; at the end CR, LR,
  CTR, XER and the FPSCR stored, the data stored back (dcbst), the halt. `cmp.py` compares the instructions retired, the
  GPR writes, each FPR's writes, the FPSCR's values (as a subsequence: two updates in one cycle in one core show one value
  fewer) and memory at the end. Mix `fpchk` puts mffs after every FP op (the FPSCR op by op).
- Bugs it found in my RTL, all fixed: the FP decode function returned nothing; mtfsfi / mtfsb with Rc took CR1's field as
  their FPSCR field; the queue's commit point did not pass killed entries; **a single write's data was muxed onto the
  memory port while S_UC waited behind a cast-out, so the cast-out wrote the single write's word into a cacheable line**
  (the integer bench could not see it: no I / W pages there); the double sent from RR (section 5); a redirect's kill left
  the Rc = 1 serializer set.
- Results: 454 of 454 programs identical (seeds 100-553, before the RR change); after it seeds 1-6 and 21-24 identical; the
  full batch (2,500 programs, four settings) is in `runs/diff/batch_*`.

## 7. The replay bench (rep/), 2026-12-03

- cpu-rebuild's board-like bench (bench_brd) with the CPU chosen by CPU_NEW (cf_cpu, the same ports); its profiling of
  today's core's internals is left out for the new CPU (every cycle counted as issue or other: only busy time, instructions
  and the Real3D hash are compared). The stub (mtsr, BATs, SDR1, SPRGs, DAR / DSISR / EAR, tlbie, HID0, mtfsf, lfd, TB, DEC,
  mtcrf, XER / LR / CTR / SRR0 / SRR1, rfi) runs on the new CPU.
- First run: the game looped in its ITLB-miss vector: `ba 0x1FBC` at 0x1000 went to 0x2FBC. **The prototype took every b /
  bc displacement from the branch's address (AA ignored).** Fixed in BUS builds (F2's target and the BTB check's base); not
  a group of section 84's list, a gap of the prototype's decode against today's core.
- (later, 2026-12-03) Daytona 2 then ran into unaligned lhz (pc 0005fd8c, ea 0010838f, a half at an odd address): the
  prototype has no misaligned split (section 8).

## 8. The misaligned split (group F), 2026-12-03

- An integer load or store not aligned to its size (a half at an odd address, a word not on a word; lmw / stmw, lwarx /
  stwcx., the byte-reversed and the FP accesses keep their own rules) is marked in M1 (m1_ma), made "not good" in M2 and
  done in WB: phase 0 looks its line up again (the replay) and throws it out as dcbf does if it is there (S_EA ... S_EW,
  copied if dirty); phase 1 does the same for the next word's line when the access reaches a second word; phase 2 looks
  the first line up once more and goes to S_UC, which reads or writes each word alone (MC_RD / MC_WR) on the access's
  lanes and puts the loaded value together from the two words. The page walk takes the phase's word (wt_ea), so a
  second word on the next page is translated (and faults) on its own page.
- Cost: no cycle on aligned code. A split costs one or two lookups and evictions and one or two single accesses (with
  the replay bench's SDRAM about 40 to 60 clocks); Daytona 2's unaligned loads are a few a frame. Today's core does
  them inside its cache; mine is slower per access and simpler (no second line in flight).
- A bug of my first form, found by the sys mix (section 9): the eviction's mark (ev_m) was left set when the split went
  back to S_WAIT, so the next ordinary miss threw its victim out instead of filling (a zero read). Daytona 2's frame 1
  hash differed from today's because of it; with it fixed the hash is today's.
- Planted: MA2_BREAK (the second word never taken).

## 9. The system mix in the differential bench, 2026-12-03

- gen.py's mix `sys` adds, at one block in four: tw / twi, an illegal word, sc, MSR[FP] off before an FP op (FP
  unavailable), mfsr / mfsrin, mtsr / mtsrin, BAT read-back, the spare BATs / HID1 / IABR / EAR written and read, mfpvr,
  HID0, lwarx / stwcx., stmw, dcbz, a misaligned lfs (alignment), a misaligned lwarx, mfmsr, and misaligned integer
  loads and stores (D and X forms, all three regions, some across a line). Handlers at 0x700 / 0x600 (skip and read
  SRR1, DAR, DSISR), 0xC00 and 0x800 (sets MSR[FP] in SRR1). The end now stores back all three regions' lines (a
  real-mode stretch can leave I / W lines dirty in the cache: seed 5's only difference was such a line, cast out by my
  core and still in today's).
- Bugs found in my RTL, fixed: mtsrin wrote rS as a byte copied into four lanes (the uop had byte size, so the store
  data path replicated it: 8B8B8B8B); an Rc = 1 FP op that takes FP unavailable waited in WB for a result that never
  comes (the run hung at the first such op); the split's eviction mark (section 8).
- A difference that is not a bug of either core: a spare BAT written valid can map the program over BAT 0 (two BATs on
  one address, which the manual leaves undefined; seed 106). The generator now clears Vs / Vp / PP first.
- A difference that is today's core's (seed 104): `sthx` of a half at 0x4029D (bytes 1-2 of a cached word), then `lha`
  of 0x4029C. Memory after the stfd and the sthx holds 00 00 at 0x4029C (r22 = 0), so lha must give 0, which mine
  gives; today's core gives FFFFDEAD, the bench's marker for unmapped memory. Not chased into today's RTL (it is not
  mine to change); recorded for the study.

## 10. Speed against today's core, 2026-12-03

**Method.** The replay bench (rep/) at 200 MHz for both CPUs (no frame overruns, so both run the same game work),
Daytona 2 frames 1-4 and Sega Rally 2 frames 1-6, busy cycles only. The new CPU's cycles are bucketed by ipipe's PROF
block (`+define+PROF`, the bucket passed to the replay driver with `-DCPUREP_PROF`, one line "nb" a frame); today's by the
driver's own causes. `tools/acct.py NEW REF` makes the table. Today's core as main builds it (`runs/h_rr200`).
- Like for like: same bus, SDRAM model, snapshots, D-cache geometry. The I-cache is 32 KiB in both (v73's geometry,
  confirmed: 6,701 I fills a frame on Daytona 2 against today's 7,816 at ISB = 1 and 22,506 at ISB = 0). My first table
  said the new CPU had 16 KiB: wrong, from not reading v73's header.
- Today's features the new CPU lacks, priced on today's core (each turned off alone, `tools/price.sh`): WV
  (write-validate) +1.9 % Daytona 2 / +1.6 % Sega Rally 2; RPX +2.8 % / 0; RPE 0 / 0 (no effect with RPX on).

**Busy a frame** (today's 0.685 Daytona 2, 0.504 Sega Rally 2):

| build | change | Daytona 2 | Sega Rally 2 |
|---|---|---:|---:|
| rn200 | the function build | 0.951 | 0.659 |
| rprof6 | micro-TLB kept over exceptions (UKEEP), LRU (ULRU), no FPR WAW wait | 0.925 | 0.644 |
| rprof7 | + the page guess from either operand (UPY) | 0.900 | 0.643 |
| rprof8 | + the walk without the replay first (UFAST) | 0.883 | 0.633 |
| rprof9 | + a unit's result forwarded into RR (UFWD), single-unit ops sent from RR (URS) | 0.859 | 0.614 |
| (rprof10) | + UGX, the failed guess through S_FIX: built, the integer bench fails one seed with it, so it is off | - | - |

**Latency loops** (diff/lat.py, diff/tlbloop.py; cycles a dependent op or a loop):

| loop | today's | v1 | now |
|---|---:|---:|---:|
| fadds chain | 5 | 9 | 7 |
| fadd chain (double) | 12 | 14 | 13 |
| fadds then stfs | 8.1 | 10.1 | 8.1 |
| lwz then add | 3.1 | 4.1 | 4.1 |
| DTLB miss, minimal handler, round trip | 25 | 46 | 44 |

**Where the rest is** (rprof9, cycles a frame, % of today's busy frame, Daytona 2): micro-TLB refills 308 k (13.0;
18,400 walks a frame, about today's count of micro-TLB misses, but each costs the two WAITs, TA-TC, the replay and FIX,
and a new page's line is often a miss too), D misses 266 k (11.2; today's whole D wait is 332 k), single-unit waits
218 k (9.1: sfn5 is seven stages), page-guess replays 177 k (7.4), double-unit waits 97 k (4.1), load-use 89 k (one
cycle more than today's on every load-use pair), FP store's frS 61 k, stale M2 lookups 53 k.

**What is left structurally** (not fixable inside the WB machine without undoing a closure decision): the single unit's
seven stages (+2 a dependent single op against today's), the double's operand register (+1), the load-use cycle, the
DTLB's registered read and compare (v35, v57: four cycles from the address), the replay's three cycles after a walk.

**Findings recorded on the way.**
- WAW on FPRs was never needed: the queue writes in program order. Removing it is bench-equal.
- The profiler's first form counted a predicted-way load's miss as a "wrong way"; the table I sent first had 186 k
  "wrong way" on Daytona 2 that were misses. With the order fixed the wrong-way count is zero on both games.
- The differential bench never crossed a page or put the base in rB, so the page-guess paths were not exercised: the
  `pg` mix adds lwzx with the base in rB, a base near a page's end, absolute addresses; it caught the guess fix's first
  form at once (a check that took the guessed page's hit as M2's hit).

**v89c lines changed** (for the merge): `merge/ipipe_v89c_to_func.diff` (unified, 118 hunks) and `merge/hunks.txt`
(each hunk's v89c line range against mine). Every addition is behind BUS / FP / UKEEP / ULRU / UPY / UFAST / UGX or an
ifdef, so BUS = 0 builds v89c's behaviour.

## 11. The data side's translation: what it is, what today's core does, and the form that replaces the guess (2026-12-03)

Design note, written before the RTL. Loops: `diff/uloop.py`, `diff/ulat.sh` (cycles a loop of eight loads, no bus waits).

**(a) The rebuilt CPU as it stands (f20), cycle by cycle.** c0 = the access's EX cycle.
- c0 EX: the arrays' index is a 12-bit add of its own (ram_s). The micro-TLB (four entries, pages of 4 KiB, BAT blocks and
  real mode included: each new 4 KiB page of a BAT block or of real mode is an entry of its own) is compared against the
  **base register's page** (op_x[31:12]; with UPY the other operand's when the first adds nothing), and that is the
  access's page only if the other operand's upper 20 bits are zero with no carry out of the low 12 (samepg): lk_pv.
- c1 M1: arrays out; the four tags against du_pa[lk_ue] (halves into registers); the predicted way's word.
- c2 M2: the hit from registers; m2_bad if the page was not valid (guess failed, or no entry), or a miss / wrong way.
  The hold falls for c3.
- A failed guess (the page is in the micro-TLB, the base's page was another): S_WAIT, S_RDA (the lookup again with
  the registered EA, exact compare), S_RDB, S_RDC, S_FIX: 5 held cycles.
- No entry (UFAST): S_WAIT, S_WAIT (the DTLB's read address is M2's EA from c2; its output registered twice: v35, v57),
  S_TA (segment register, BAT compares), S_TB (entry compares), S_TC (outcome; the entry written), then the replay
  S_RDA, S_RDB, S_RDC, S_FIX: 9 held cycles, and the uop behind it in M2 has a stale lookup and replays too. Measured
  11.5 cycles a miss in a stream of loads (u8: 101 cycles a loop of eight against 9 on four pages).
- A DTLB miss: the same walk to S_TC, S_FIX with the flush: 6 held cycles before the exception.

**(b) Today's core (ppc_core / ppc_dcache), cycle by cycle.**
- c0 EX: an address adder of its own; the four DBATs and the four micro-TLB entries (page translations only) are
  compared against the **real EA** without waiting for the adder (x + y = K tested a bit at a time from x, y, K at the
  bit and the one below; the carry into bit 12 from the 12-bit low add; a BAT's lowest compared bit against the sum).
  Real mode needs nothing. The request leaves EX with its physical page; the DTLB's block RAMs are read every cycle at
  EX's EA[15-19].
- c1: the D-cache compares its tags against the registered page. c2: the answer (load-use 3).
- A micro-TLB miss (RPX): the request leaves EX with its page pending; in c1 MEM compares the DTLB's two entries (read
  in c0) and registers the outcome; in c2 it gives the page to the D-cache (d_xgo) and fills the micro-TLB; the cache
  compares in c3. Measured: +2 cycles a miss in a stream of loads (u8: 26 a loop against 9), +3 when the next
  instruction uses the value (u8a 49 against 25). No refetch, no replay of the instruction.
- A DTLB miss: the outcome is in registers after c1, the exception is taken from MEM in c2.

| loop (cycles a loop of 8) | today's | rebuilt, f20 |
|---|---:|---:|
| u4: four pages, all hit | 9 | 9 |
| u8: eight pages (every load misses the micro-TLB, hits the DTLB) | 26 | 101 |
| u8s: the same with stores | 26 | 101 |
| u4a / u8a: each load's value used by the next instruction | 25 / 49 | 33 / 121 |
| g8: the page is not the base register's (displacement over the page's end) | 9 | 16 |
| x4: lwzx with the base in rB | 9 | 9 (UPY) |
| r8: eight pages in real mode | 9 | 101 |
| DTLB miss, minimal handler, round trip (a new line each time) | 25 | 44 |

**(c) Why the guess was there, and why it costs.** It was never a cycle saving. Section 3 of the closure notes (v3):
"the page comes from the base register's micro-TLB match made in EX (taken on trust while the displacement stays in
the page; a replay translates its registered EA exactly), so M1 compares four tags against one registered page
instead of sixteen tag and entry pairs". The measurement behind it was v1 / v2's fits (124-135 MHz at a 165 constraint)
and v4's list (op_xb -> lk_pa -1.23 ns): it took the adder out of the micro-TLB compare for the clock. The bench it was
proved on kept its pointers inside four mapped pages, so the guess almost never failed there and refills were not
counted as a cost (section 60 of those notes says so: "which game code does not do at that rate").
In the games (rprof9, a frame of Daytona 2 / Sega Rally 2): 177 k / 92 k cycles of guess replays and 308 k / 139 k of
refills, 20.4 % / 13.2 % of today's busy frame. Counted on the replay (runs/k0, per 4.19 M cycles): Daytona 2 31,900
walks = 3,079 real mode + 3,104 BAT + 22,300 pages + 3,415 faults; **Sega Rally 2 19,510 walks, every one a BAT page**.
Today's core translates real mode and the BATs in EX at no cost and keeps its four entries for pages; the rebuilt one
spends its four entries, and a walk each, on 4 KiB pieces of BAT blocks and of real mode. That is most of the refill
bucket, and all of it on Sega Rally 2.

**(d) The form that replaces it (parameter TLBX; 0 builds the old form).** Today's scheme, in this pipeline's stages:
- c0 EX. (1) The micro-TLB against the real EA by today's carry-free test (sum_is: op_x, op_y, the entry's page, the
  carry into bit 12 from ram_s): one LUT a bit, the AND in two levels, then the entry's number: three to four levels
  from registers, no adder (the guess's compare plus samepg was four to five). (2) The four DBATs against the real EA
  by today's dbat_hit (carry-free bits; a run's lowest bit against the address adder's upper part, a 20-bit add of
  its own behind ram_s's carry). (3) Real mode: nothing to compare. The lookup's registers take a kind (entry, BAT,
  real), the entry's or the BAT's number, "a store may use it". (4) The DTLB's two block RAMs are read with the
  arrays, at the same lookup's EA[15-19] (the address add's low five bits), every lookup.
  One corner is not exact in the carry-free tests: a double's second word (EA + 4 as a third term) when the low 12 bits
  carry 2. ram_s is made 14 bits; that carry makes the lookup "no page", and its replay (the registered EA) is exact.
- c1 M1. The page for the tag compare is chosen from registers by the kind: an entry's du_pa, a BAT's BRPN with the
  EA's bits under BL, or the EA (two LUT levels where the entry's 4:1 was one; the tag RAM's side is the long one).
  Beside it, for a lookup with no page: the DTLB's two entries (RAM out) against the segment register's VSID (MLAB
  read at the lookup's EA) and EA[4-14], and each entry's RPN against the four tags (RAM against RAM, two levels,
  halves), into registers with M2's. No walk states.
- c2 M2. m2_bad as before when the page is not valid. From M2's registers, in the same cycle: the walk's outcome
  (hit, way, protection, C, the cause), and "the DTLB's entry's way hits tag k".
- c3, the one held cycle. A page found, its line in the cache, a plain load or store of a cacheable page: S_FIX
  directly, WB's hit taken from the DTLB entry's compare, the entry written to the micro-TLB. **A micro-TLB miss
  costs what a wrong way costs: one held cycle** (today's core: two). A fault: S_TC in c3 (the outcome's registers),
  the flush from S_FIX in c4: two held cycles where there were six. Anything else (the line not there, a store
  behind the load, an inhibited page, a cache operation): the entry is written and the old replay runs (S_RDA ...)
  with the page now in the micro-TLB.
- A replay's lookup reads the DTLB too, so a replay that finds no page decides from its own read (S_RDC -> S_TB ->
  S_TC / S_FIX): S_TA and both S_WAITs of the walk are gone, with the DTLB's output registers and the compare's
  registers of v35 / v57.
- Shared in each cycle, levels from registers: EX has the entry compares (3-4) and the BAT compares (the address
  add's chain, then 2-3); M1 has the page's choice (2) into the tag compare (2), and RAM against RAM (2); M2 has the
  outcome (4-5) into the state, WB's hit and the micro-TLB's write, none of it into the hold's copies, which fall on
  m2_bad as before.
- The micro-TLB holds page translations only (BAT blocks and real mode never enter it), as today's.
- The 603e's behaviour is unchanged: the same DTLB, BATs, segment registers, protection, C, the three miss
  exceptions and their registers; the micro-TLB stays a subset of the DTLB (D-88).

## 12. TLBX built and proved; UDM and MFA (2026-12-03)

**What is in the RTL** (rtl/ipipe.sv; frozen copies: f21 = f20 + profile counters, f22 the first TLBX build, **f23 TLBX as
proved**, f24 = f23 + UDM + MFA):
- TLBX as section 11 (d). The lookup's registers: lk_real / lk_bat / lk_bn / lk_bm / lk_c2 beside lk_ue / lk_any; the
  page and the attributes in M1 by the kind (lk_pau, lk_wok, lk_wi, lk_wg, lk_pi, lk_pwt). The DTLB's M10Ks are read with
  ram_en at dta (EA[15-19] of the lookup). x_c0 / x_c1 (each entry's V and VSID in two halves and EA[4-14]), x_d0 / x_d1,
  x_sr, x_bh, x_t0a / x_t0b / x_t1a / x_t1b (each entry's RPN against the four tags, halves) load as M1 leaves or in
  S_RDB; x_m2 says they are M2's uop's. The outcome (t_fault_c, t_cause, t_pa, t_wok, t_at, t_iw, t_hit4) is
  combinational from them in M2's cycle (S_RUN) or in S_TB. tx_f: S_RUN -> S_FIX with wb_hit <= t_hit4 and the entry
  written; tx_c: S_RUN -> S_TC (the exception from S_FIX the cycle after; or the entry written and S_RDA); tb_f: the
  same from S_TB after a replay that found no page (S_RDC -> S_TB; S_TA is unused). The micro-TLB holds pages only.
- Found on the way and fixed, each by a bench that had not been pointed there before:
  1. **A micro-TLB entry replaced under the uop in M1.** The fix path writes the victim entry as the hold falls; a uop in
     M1 whose lookup named that entry would have compared its tags against the new page. The existing assertion ("the
     entry chosen in M1 differs from the micro-TLB's") stopped Daytona 2's replay and the directed mix at once. Now the
     cycle after such a write clears M1's lookup if it names the written entry (du_wq / du_wn); that uop then leaves M2
     with no page and its own DTLB read answers it. Planted DWK: 13 of 16.
  2. **FP unavailable ahead of the data exceptions** (603e table 4-3: priority 3; DSI 6-7, DTLB miss 8). An FP load or
     store with MSR[FP] = 0 to a page with no translation took the DTLB miss in the rebuilt CPU (f20 too: its bench
     never had FP off on page-mapped data); today's core takes 0x800. m2_chk now leaves such a uop's lookup alone.
     Planted FPU: 13 of 16.
  3. **stwcx. without the reservation is translated as a store.** 603e 4.5.3: "If an stwcx. instruction has an
     effective address for which a normal store operation would cause a DSI exception, the MPC603e takes the DSI
     exception without checking for the reservation." Today's core does; the rebuilt CPU (since v50) made no lookup
     for it. Now m1_scd / m2_scd / wb_scd: the lookup is made, only the page is looked at, nothing is filled or
     written; with no page the walk runs as for a store (DSI, or the store miss for C = 0). tb75's model had v50's
     rule; it follows the manual in TBBUS builds now. Planted SCD: 16 of 16.
- The differential bench's new mixes (gen.py): `tlb` (pg's programs) and `tlbs` (sys's) with the data mapped by pages
  and DTLB handlers at 0x1100 / 0x1200 (the RPA from DMISS: I and W by address, C preset on odd pages only, a
  read-only page), a DSI handler; from seed 4000 a read-only and a no-access DBAT; from 5000 directed blocks (four
  loads from four other pages, then a store and a load of one word; a store to a write-through word whose line is in
  the cache; pages 0x440 / 0x441, whose numbers differ from 0x40 / 0x41 in the upper ten bits only); from 7000 a lone
  stwcx. to protected pages and tlbie. Wrong turns in the generator, each of which looked like a core's bug for a
  while: a random mtsr with T = 1 makes every access a DSI, the end's write-back included, so memory at the end is
  whatever each cache had cast out (T is kept 0 now); the longer programs ran into pg's absolute-address data at
  0x7000 and stored into their own last instructions (bounded now); my stub overran the DSI vector.
- **UDM** (f24): the uop issued in the cycle the hold falls is taken back only if it reads a GPR that M2's uop writes
  (h.da | h.db | h.ds against s_m2). Any other stays in EX through the hold, as one issued beside an eviction always
  has. v89c took every one back, which cost the issue and a cycle for the head's selects.
- **MFA** (f24): a miss found in M2 (page valid, no way, lookup not stale) goes to S_RDC with M2's compares in the
  replay's registers; the victim's tag, the page and the page's W | I, W | I | G are kept from M1 (42 registers).
  v89c replayed first (S_WAIT, S_RDA, S_RDB).

**Latency loops** (diff/ulat.sh; cycles a loop of eight; today's, f20, f23, f24):

| loop | today's | f20 | f23 (TLBX) | f24 (+ UDM, MFA) |
|---|---:|---:|---:|---:|
| u4 (hit) | 9 | 9 | 9 | 9 |
| u8 (micro-TLB miss, DTLB hit) | 26 | 101 | 29 | **17** |
| u8s (stores) | 26 | 101 | 29 | **17** |
| u4a / u8a (the value used at once) | 25 / 49 | 33 / 121 | 33 / 57 | 33 / 57 |
| g8 (page not the base register's) | 9 | 16 | 9 | 9 |
| x4 (base in rB) | 9 | 9 | 9 | 9 |
| r8 (real mode, eight pages) | 9 | 101 | 9 | 9 |
| DTLB miss round trip (a new line each time) | 25 | 44 | 40 | 37 |

A micro-TLB miss alone costs one cycle (today's two). With the value used by the next instruction it is three over
the hit in both cores; the hit itself is a cycle longer here (load-use, section 10). The round trip's remaining 12 are
not translation: the fill's path after a miss (S_RDC, S_FB, S_FS, the word, S_RN, S_FIX against today's early
restart), the refetch through a longer pipeline at the exception and at rfi, and mfspr's two cycles into its reader.

**Proof of f23** (TLBX alone):
- Differential bench against today's core (diff/big.sh, logs/big_ty.txt), seeds 6001 on: all 200 of 200, int 200, fpchk
  200, pg 200, tlb 200; sys and tlbs: see the Handover (the first tlbs round had five programs that stored into their
  own code, the generator's fault above). f22 on seeds 3001 on: all, int, fpchk, pg, tlb 200 each, tlbs 100 of 100.
- Planted (logs/plant.txt, f23, 16 programs each): UHS 16, XCA 16, XTB 10, XHW 16, TH4 16, TCI 10, UXW 16, XCV 13,
  DWK 13 (tlb); SCD 16, FPU 13, BWK 14, BPP 15 (tlbs); **TXS 7 of 16** (a load behind a store to its word answered from
  the arrays: under 8, to be run again on more programs). C2_BREAK is not reachable: the carry of 2 needs a double
  whose second word starts the next page, which takes the alignment exception with translation on, and in real mode
  the page is the EA's own. The logic stays (it is exact by construction).
- tb75's memory-port sets: see the Handover (first run 8 + 6 + 3 failures, all the model's old stwcx. rule).
- Quartus 17 `quartus_map --analyze_file` of ipipe.sv: no errors (qa/an).

**Speed, f23** (TLBX alone; runs/t23, runs/t23_135, today's runs/h_rr200 and runs/rr140; logs/acct_t23_*.txt):

| | Daytona 2, frames 1-4 | Sega Rally 2, frames 1-6 |
|---|---:|---:|
| busy at a 200 MHz bench clock, today's | 0.685 | 0.504 |
| f20 | 0.859 (+25.5 %) | 0.615 (+21.9 %) |
| f23 | **0.801 (+17.0 %)** | **0.576 (+14.1 %)** |
| frame time as the board has it: today's at 140 MHz | 0.973 | 0.717 |
| f23 at 135 MHz | 1.197 (+23 %; over the frame) | 0.849 (+18.5 %) |

Real3D words: Daytona 2 identical to today's over the whole run; Sega Rally 2 frames 1-5 identical, frame 6 has 23
words more than today's at the frame's edge (86,585 against 86,562), **and f20's run has the same 86,585**: it is not
this change, and section 7's "frames 1-6" was true of the words' hash only up to frame 5. Not chased yet.

What the accounting says after TLBX (cycles a frame, % of today's busy frame, Daytona 2 / Sega Rally 2): the page
guess 0 / 0 (was 177 k / 92 k); "refill" 144 k / 0 (was 308 k / 139 k), and what is left under that name on Daytona 2
is the D miss of an access whose page was also new: 22,600 micro-TLB misses a frame, 71 % answered in the fix cycle,
12 % DTLB misses, the rest go on to a fill. D fills 14,000 / 7,600 a frame against today's 10,900 / 5,900: the
difference is today's write-validate.

## 13. f25: the cycle fixes beyond the translation; speed at both clocks; what is left (2026-12-03)

**f25** (rtl/ipipe.sv = rtl/frz/ipipe_f25.sv) = f23 + UDM + MFA (section 12) and:
- **the dirty bit's write seen by the registered read** (DTF): with MFA a store that left WB as the miss came in is
  still writing its line's dirty bit when the victim's bit is registered. If that line is the victim it would have
  been dropped without its cast-out. The existing assertion ("the registered dirty bit is stale") caught it in one
  program of 200 (all, seed 8057). The registered bit now takes the value being written.
- **FWF**: the fill's word in, S_FIX at once, M1's lookup read again in S_FIX's own cycle (was S_RN, then S_FIX).
- **SSM**: M2's lookup is marked stale by a fill's start or a line thrown out only if it is in that set, or is a load
  behind a store to its word (the store log is emptied at the fill's start). m2_vok keeps MFA from using a victim tag
  kept from before the victim's turn moved.

**Speed** (runs/t25, t25_135, t21_135; today's runs/h_rr200, rr140; logs/acct_t25_*.txt):

| | Daytona 2, frames 1-4 | Sega Rally 2, frames 1-6 |
|---|---:|---:|
| busy at 200 MHz: today's | 0.685 | 0.504 |
| f20 (the start) | 0.859 (+25.5 %) | 0.615 (+21.9 %) |
| f23 (TLBX) | 0.801 (+17.0 %) | 0.576 (+14.1 %) |
| **f25** | **0.781 (+14.0 %)** | **0.572 (+13.3 %)** |
| frame time as the board has it: today's at 140 MHz | 0.973 | 0.717 |
| f20 at 135 MHz | 1.278 (+31 %) | 0.907 (+27 %) |
| f23 at 135 MHz | 1.197 (+23 %) | 0.849 (+18.5 %) |
| **f25 at 135 MHz** | **1.162 (+19 %)** | **0.843 (+17.6 %)** |

At 135 MHz Daytona 2 is over the frame (1.16): the new CPU misses the vblank there where today's core at 140 makes it
with 3 % to spare. Real3D words: Daytona 2 identical to today's at 200 and at 135 / 140 (frames 1-3). Sega Rally 2 at
200: frames 1-6 identical to today's with f25; the 23 words that f20 and f23 had early at frame 6's edge are the next
frame's first words, placed by speed, not a difference in what is written (at 135 they fall before frame 5's edge).

**Proof of f25.** Differential bench, seeds 8001 on (logs/big_f25.txt): all 200 of 200, int 200, fpchk 200, pg 200, tlb
200, tlbs 100 of 100; sys: see the Handover. tb75 memory-port sets (logs/fullbus_f25.txt): 51 of 52, 16 of 16 (slow
bus), 16 of 16 (evictions and snoops). **The one failure (seed 14, ROTF 0) I read as the bench's order, not the RTL's (traced on f25; not reproduced on
f20, whose timing does not land there, so this is an argument and not a measurement)**: a
snooped write hits the very line a load has just read; the load is in WB with its word when the snoop starts, and
retires after the acknowledge, where the model already has the snoop's words. In the system the other master's write
comes after the acknowledge and the load came before it. v89c's flow is the same (the uop that leaves M2 as an
eviction starts has always kept its lookup); it took this run's timing to land the snoop on that line. Turning any one
of UDM / MFA / FWF / SSM off moves the timing and the run passes. BUS = 0: f22 passes all nine sets with v89c's cycle
counts (logs/full_f22.txt); f25's round is logs/full_f25.txt.
Planted on f25 (logs/plant.txt, 16 programs each): MFI 16; TXS 8; DWK 12; UHS 16; XCA 16; XTB 8; XHW 16; TH4 16; TCI 9;
UXW 16; XCV 13 (tlb); SCD 9; FPU 9; BWK 15; BPP 12; MFI 16 (tlbs). **Under 8, on the seeds before the directed blocks
for them existed: DTF 0, SSM 0, UDM 2** (UDM's planted form only drops the store-data slot, which is nearly always
harmless: UDM0_BREAK, never taken back, is the stronger one). Their rerun on seeds 9500 on is in the Handover.

**The accounting after f25** (cycles a frame; % of today's busy frame; Daytona 2 / Sega Rally 2), largest first, with
what each would take:

| # | what is left | Daytona 2 | Sega Rally 2 | cause, and the zero-cycle form if there is one |
|---|---|---:|---:|---|
| 1 | D misses | +130 k (5.5 %) | +93 k (5.3 %) | 14,000 / 7,600 fills a frame against today's 10,900 / 5,900: **today's write-validate** (a store miss in work RAM allocates without a read). Each fill is 33-37 cycles here against 28-30. Zero-cycle forms: (a) write-validate as today's (a U bit a byte, the 9th bit of the lanes; a large piece); (b) cheaper and most of the time: a store miss does not wait for its word (the line allocated, the store's lanes kept out of the fill's write by a 32-bit mask; loads of that word wait as now), which is today's posted store; (c) S_TC -> S_RDC when the walk's own compare already says "no way" (3 cycles on 3,800 misses a frame); (d) S_RDC folded into S_RUN's edge (1 a fill; needs the victim's dirty bit read in M1) |
| 2 | FP waits | +93 k (3.9 %) | +68 k (3.9 %) | the single unit's seven stages (+2 a dependent op: 218 k / 124 k of waits in all), the double's operand register (+1), a store's frS (61 k / 55 k: the FP store slot is not built), FPSCR writers serialised (45 k / 0). **The unit latencies are closure decisions: zero here means the five-stage unit, which did not close; the author decides.** The store slot and the FPSCR rule are zero-cycle work in cf_fpx |
| 3 | integer hazards | +63 k (2.6 %) | +77 k (4.4 %) | load-use is 4 here against today's 3 (89 k / 77 k): M1 compares, M2 forwards. **Structural (the load path's three stages); the author decides.** The put-back head's extra cycle (49 k / 29 k left after UDM): its selects made for the uop in EX as a third candidate each cycle; in the operand network, so a timing question |
| 4 | issue | +40 k (1.7 %) | +20 k (1.2 %) | more uops than instructions: a double's load or store is two word steps, update forms two. A double as one step needs a 64-bit load path |
| 5 | exceptions, syncs | +18 k (0.8 %) | +7 k (0.4 %) | the refetch through nine stages at every exception and rfi (11,200 of each a frame on Daytona 2) |
| 6 | other D slow paths | +18 k (0.7 %) | 0 | the line being filled (22 k: a load of a word not yet in waits, then replays), store log merges, the stale lookup (20 k left) |
| - | front end | -101 k (-4.3 %) | -17 k (-1.0 %) | the new front end is ahead of today's |

The DTLB miss round trip (25 today's, 36 now) is items 1 (the fill's path), 3 (mfspr into its reader) and 5.

## 14. The timing cost: the BUS = 1 pipeline in the probe at 135 MHz (2026-12-03)

**Method.** The closure track's probe holds the pipeline in its bench form (BUS = 0), where none of this exists. So the
probe here is the form the system builds: `wt/pT` (a copy of cpu-rebuild's wt/pZ89c, the 135 MHz tree) with
rtl/cpu/cf_ipipe.sv = the pipeline and a cf_probe that sets BUS = 1, FP = 0 and feeds the memory ports from registers of
the mixing register (the FP islands are not in it). `tools/pfit.sh TREE NAME SEED [MACROS]` (cpu-rebuild's prbm.sh and
fit140.sh copied as tools/pfit.sh and tools/fit135.sh, fits under cpu-func/fits): the whole chip at 135 MHz, dual,
release, the rest relaxed, cpu-rebuild's probe.tcl and fam.py read in place. PT_TLBX0 builds TLBX = 0 from the same file.
**This is the first fit of the BUS = 1 form at all**: its own floor is part of the result.

| fit | RTL | setup slow 100 / -40 C, seeds 1, 2, 3 (ns) | failing endpoints (slow 100) | hold | ALM (whole chip) |
|---|---|---|---|---|---|
| pT0 | f22 with TLBX = 0 (the page guess, f20's form) | -0.630 / -0.644, -0.639 / -0.773, -0.611 / -0.657 | 99, 63, 90 | +0.18, +0.28, +0.18 | 34,124, 34,106, about the same |
| pT1 | f22, TLBX as first built | -2.754 / -3.080, -2.462 / -2.465, -2.866 / -3.342 | 1,304, 915, 912 | +0.31, +0.35, +0.34 | 34,202, 34,211, 34,210 |

- The old form itself is 0.6 to 0.8 ns short at 135 in this probe (the bench form's best seeds were -0.24). Its worst
  are the group D / F additions, not the lookup: wb.sprn -> isw_act / dtw_d (the HID0 sweep), run_e / wb_ea -> fb_sel
  (the store log), the tag RAM -> vt_q / co_way, wb.srk -> pf_* (the prefill).
- **TLBX as first built costs about 2 ns and about 90 ALM, +1 M10K.** Its families, all mine:
  1. wb_ea / msr_q / du_pg -> du_age, du_pg, du_pa, du_* (-2.0 to -2.9, 5-8 levels, 250 endpoints): the entry written
     as the hold falls, through M2's / WB's address mux, the "page has an entry already" compare and the outcome.
  2. op_xc / op_xa / rpl_ea_q -> lk_pv (-2.1 to -2.8, 7-8 levels): the BAT compare, then its number, its PP, then
     "a load may use the page".
  3. op_xc / rpl_ea_q -> lk_bat, lk_bn (-1.5 to -2.3, 6 levels): the BAT compare (behind the address add's 32-bit
     chain), the replay's choice, the OR and the priority.
- **f26w** (rtl/frz/ipipe_f26w.sv, tree wt/pT2) takes out 1 and 2 with no cycle: the entry is written in S_FIX's cycle
  from the outcome's registers and WB's address (the uop in M1 is checked against the victim at that same edge);
  "a load may use the page" is made in M1 from the lookup's registers. Its fits are the table's next row (below).
- Family 3 needs the compare's form changed. Two forms, neither built:
  (a) exact for any BL: the EA's upper 15 bits as two sums made from registers, x + y and x + y + 1, each compared
  under BL against the four BEPIs, the carry out of the low 17 bits choosing between them in the last LUT. The
  long chain then ends in one LUT, and the compare is behind a 15-bit add only. About +50 ALM.
  (b) for the legal BL values only (a run of ones from the low end, the only ones the manual defines): today's
  carry-free bit tests for both carries into the lowest compared bit, and that carry from an 11-bit chain of its own
  for each BAT in which the compared bits are made to propagate. No add in front of the compare at all.
  (a) is the one to build first: it keeps today's behaviour for every BL.

**f26w's fits** (pT2, the same method):

| fit | RTL | setup slow 100 / -40 C, seeds 1, 2, 3 (ns) | failing endpoints (slow 100) | hold | ALM (whole chip) |
|---|---|---|---|---|---|
| pT2 | f26w (f25 + the entry written in S_FIX, "may use the page" in M1) | -1.347 / -1.551, -1.923 / -2.231, -1.491 / -1.702 | 655, 858, 978 | +0.33, +0.14, +0.35 | 33,683, 33,668, 33,684 |

- Half of TLBX's cost is back: f26w is 0.7 to 1.5 ns behind the old form where the first build was 1.8 to 2.7 behind.
  **It is 430 ALM smaller than the old form** (33,680 against 34,115): the walk's states and their registers, the
  second operand's page compare and the guess's fix are gone.
- What leads now, each with a zero-cycle form that is not built:
  1. wb_ea / m2_ea -> du_pg, du_pa, du_*, du_age (-1.2 to -1.9, 5-9 levels, 100-plus endpoints): still the "page has
     an entry already" compare (four 20-bit compares on the walk's address mux) in front of the write enable of
     every field. Form: that compare made the cycle before into one register, and S_TC's write from WB's address.
  2. lk_bat -> m2_oka (-1.29, 7 levels): the page's choice in M1 is now too deep in front of the tag compare for a
     BAT (its number -> BRPN and BL by number -> the EA's bits under BL -> the compare). Form: the BAT's page base and
     mask chosen as the lookup's registers load (two registers of 15 bits), so M1 has one level as for an entry.
  3. op_xa -> lk_bat (-1.33) and the BAT compare: the form of (a) above.
  4. m2_hwa -> ex_v (-1.35, 5 levels, 6.5 ns of routing): UDM's term. The hold's part of it is as before (issue and
     not the hold); h_dm2 is one more input. Form: h_dm2 folded into the kept LUT with M2's qualifiers.
  5. the tag RAM -> vt_q (-1.3; -0.64 in the old form): MFA's kept tag and the snoop's way share its input now.
  6. the segment register's MLAB -> x_c0 (-1.38): the VSID compare behind the MLAB's read. Form: the read registered
     at the lookup (the EA's top four bits are the adder's last; or read by both candidates and chosen late).
- So, side by side at this point: **speed +11.5 points of the 25.5 / +8.6 of the 21.9 recovered; timing 0.7 to 1.5 ns
  worse than the old form in this probe, with the six forms above not yet built; area 430 ALM better.**

## 15. f26w's full proof round (2026-12-03)

`tools/proof.sh f26w rtl/frz/ipipe_f26w.sv 10001` (logs/proof_f26w.txt; the round with the tlbx mix is diff/big2.sh).
- **Differential bench, 1,300 programs, seeds 10001 on** (logs/big_f26w.txt): all 200 of 200, int 200, fpchk 200, pg 200,
  tlb 200, tlbs 100 of 100, sys 99 of 100, tlbx 86 of 100. The 15 that are not "same":
  - **14 of tlbx: today's core stops on its own assertion** ("the shared merge against ld_align for an unsplit load",
    ppc_core.sv 4753; a misaligned store to an unmapped address, the case of seed 9606). Each is identical up to the
    instruction today's stops at (checked: every one has that assertion in its .out). So 1,285 programs compared to
    the end, identical; 14 identical as far as today's core runs.
  - **sys seed 10098: one GPR write differs, and it is not f26w's: f25 and f20 give the same.** `mtsrin r12, r16`
    (r12 = 0000008B, segment register 0) at 0x2108, then `mfsrin r6, r3` (segment register 0) at 0x210C: the rebuilt
    CPU reads 0000008B, the value just written; today's core reads 00000040, the value before. Memory at the end and
    every other write are equal. A read of a segment register in the instruction after its write: today's returns
    the old value. For the study, and a decision: the rebuilt CPU follows the architecture here, not today's core.
- **tb75**: BUS = 0, all nine sets pass with cycle counts equal to v89c's (t59 52, t59k 52, bt 12, real 12, hin 12,
  t59k real 16, ev 16, iev 16, ist 16). Memory-port sets: 51 of 52, 16 of 16 (slow bus), 16 of 16 (evictions and
  snoops); the one is seed 14, ROTF 0, the same run and the same line as f25's (section 13: the bench's order around
  a snooped write).
- **Planted** (logs/plant.txt, seeds 10001 on, 16 programs each): UXW 16, DWK 10, XTB 13, XCV 13, TCI 7 (tlb); TCI 8
  (tlbx); BPP 13, BWK 15, SCD 14 (tlbs). C2_BREAK stays unreachable (section 12).
- **Latency loops** (diff/ulat.sh): u4 9, u8 17, u4s 9, u8s 17, u4a 33, u8a 57, g8 9, x4 9, r8 9, DTLB miss round trip 36:
  f25's.
- **Replays** (runs/f26w, runs/f26w_135): busy at 200 MHz Daytona 2 0.7811 (+14.0 %), Sega Rally 2 0.5716 (+13.3 %):
  f25's to the digit. As the board has it (new at 135, today's at 140): 1.1616 against 0.9743 (+19.2 %; over the
  frame), 0.8415 against 0.7155 (+17.6 %). Real3D words at 200: Daytona 2 4 of 4 frames and all 18 running hash
  points equal to today's; Sega Rally 2 6 of 6 frames and all 24 hash points equal. At 135 / 140: Daytona 2 3 of 3;
  Sega Rally 2 2 of 7, and its hashes are f25's at 135 exactly (section 17 says why they differ from today's at 140).
- **f26w is proved. rtl/ipipe.sv is still f25**: I left the copy to the next step, because the chip result below
  changes what is built next.

## 16. The first full-chip fit: the chip does not fit, and the CPU is bigger than today's (2026-12-03)

**The gate's method** (decision 4). Tree `sm3-builds/cpu-func-brd/tree135`: the board tree (main's HEAD with CPU_NEW in
m3_system) with the PLL at an 810 MHz VCO (pll_0002.v of cpu-rebuild/wt/pZ65c135: 135 MHz, 48 steps of 154.3 ps),
SYS_HZ 135, the SDC's capture band 2.160 / 1.235 ns, and added at the SDC's end: the double FP unit's multi-clock lines
(fpu/cf_fpu_units.sdc; the fit's log shows the sets non-empty: 231, 220, 308, 382, 230, 89 keepers) and the CPU's
6.667 ns bar in synthesis and the fitter only (the double unit left out of it; env M3_NOBAR turns it off). Nothing is
relaxed. `tools/cfit.sh NAME SEED [IPIPE] [FPX]`: the CPU's files copied into the fit's folder, dual SDRAM, M3_RELEASE,
M3_CPU_NEW, CF_FP; fits in `cpu-func-brd/fits`; after the flow sys140's wp.tcl and fitsum.py, `tools/cpurep.tcl` (the
CPU's own worst setup and hold a corner, its boundary paths, cpu_worst.txt for fam.py), cpu-rebuild's chipfail.tcl;
`tools/csum.py FIT...` prints the report the decision asks for. `tools/ent.py RPT [NAME] [DEPTH]` lists the fitter's
ALMs by block. No RBF is kept (outclk_0 is 20.25 MHz there: not a build to load).

**Result: f26w, seeds 1, 2, 3: the fitter stops, the design does not fit.**

| fit | ALM needed / 41,910 | LABs needed / 4,191 | the CPU (u_cpu) |
|---|---|---|---|
| cF26w_s1 | 42,841 (102 %) | 4,314 | 14,237 |
| cF26w_s2 | the same netlist (stopped at the same place) | | |
| cF26w_s3 | 42,905 | 4,323 | 14,281 |
| today's chip (sys140/fits/t7_s1, 140 MHz) | 41,328 (99 %) | 4,191 | 13,287 |

There is no timing reading: the fitter never placed it. (These are the fitter's estimates at the point it gave up,
"ALMs needed".)

**Where the CPU's 14,237 ALM are** (cF26w_s1's fit report; today's from t7_s1):

| part | rebuilt | today's | |
|---|---:|---:|---|
| the pipeline with its caches and MMU, without the FP side | 6,860 (ipipe's own 6,302, its RAMs and the register file about 540, cf_biu 17) | about 8,740 (ppc_core's own 5,666 with its FP issue inside, alu / btb / decode / fetch queue / muldiv / predecode / register file about 1,300, D-cache 1,173, I-cache 597) | 1,880 smaller |
| the FP side | 7,378 | about 4,550 (ppc_fpu_fast 4,099, FPR file, FPSCR, load / store conversions, the small unit about 450; the issue's own logic is inside ppc_core's 5,666 and not counted here) | 2,830 bigger |
| of it: cf_fpx's own logic | **2,377** (4,002 LUTs, 1,256 registers) | | |
| the units (cf_fpu_units) | 4,690: double 2,508, single 969, convert 427, divide 288, rsqrte 338, pre-counts 88, own 73 | 4,099: double 2,462, single 1,145, divide 278, rsqrte 214 | +590: the conversion unit is a block of its own (427), rsqrte +124, the pre-counts and operand register |
| FPR file, FPSCR, conversions, small unit | 312 | about 450 | |
| **the CPU** | **14,237** | **13,287** | **+950** |

**So the line (at least about 1,200 free against 13,328, that is 12,128 or less) is missed by about 2,100 ALM, and the
projection of 11,700 was wrong**: it was made from the pipeline's probe figures plus the units, and never held
cf_fpx's own 2,377. What cf_fpx's own logic is, from its declarations (rtl/cf_fpx.sv; not yet measured piece by
piece): the result queue, eight entries of 64 bits as registers with three writers at three indexes (a unit's result
by tag, EX's small-unit result, a load's word at commit) and the head's 8:1 read (512 of the 1,256 registers, and
their input and output muxes); the operand registers fa / fb / fc and the hold register beside EX (384 registers,
with RR's three-way choice and the sender's two-way choice, 64 bits wide, three operands); the pending test (32 FPRs
against eight entries' numbers); the single unit's route test on three operands in RR; the FPSCR and the flags.
Today's core has no queue (a result is written to the FPR file as it comes) and no hold register.

The diagnostic without the synthesis bar (cF26wnb_s1) is in the Handover.

## 17. The posted store miss (f27, PSM), and what Sega Rally 2's Real3D words can and cannot prove (2026-12-03)

**Design** (decision 2; rtl/frz/ipipe_f27.sv = f26w + PSM, localparam PSM = BUS). Today's core: "a store that misses
waits in the miss holder and is merged after the line arrives" (ppc_dcache), one posted store, nothing else posted
while a fill runs. Here: a plain store (wb_st) whose line is not in the cache starts the fill (S_FS) and leaves S_FW
in its first cycle, as a touch or dcbz already does, with wb_hit the fill's way; it writes its lanes as it leaves WB.
The line is read critical word first, so the store's word is the fill's first word: that word is written without
the store's lanes (dfl_km, four registers loaded at S_FS; dfw_f marks the first word in the write register). Either
order of the two writes is right, and in one cycle the store goes first as before. Nothing else changes: any later
access to a word of that set that is not in yet waits for it (wb_wait, lk_nf), so only the posted store can be ahead
of the fill and only in the first word; this is checked in simulation (three assertions, "PSM: ..."). Cost: 6
registers and one more input on the data RAMs' write enable. BUS = 0 builds v89c's form.
- **Proof so far**: differential bench with a directed block for it in every mix (gen.py, seeds 12000 on: a line
  thrown out, a store of any size, then up to four of: the word read back, a byte or half of it, another lane
  stored, another word of the line read or stored, another line read, an FP load): the round's result is in the
  Handover. Planted (logs/plant.txt): PSM_BREAK (the fill's first word written over the store) 16 of 16 (tlbx) and
  16 of 16 (all); PSM2_BREAK (the whole word kept out) 16 and 16. **Not yet run on f27: the tb75 sets (tools/full.sh)
  and the latency loops.**
- **Speed** (tools/speed.sh; runs/t27, t27_135; logs/speed_t27.txt, acct_t27_*): busy at 200 MHz Daytona 2 0.7782
  (+13.6 %; f26w +14.0 %), Sega Rally 2 0.5689 (+12.8 %; f26w +13.3 %). As the board has it: 1.1532 against 0.9743
  (+18.4 %), 0.8391 against 0.7155 (+17.3 %). The gain is 0.4 to 0.5 points: after a store miss the next access is
  most often to the same line, and it waits for its word as before. The larger piece is still today's
  write-validate (section 13, item 1a).
- **Real3D**: Daytona 2 identical to today's (4 of 4 frames, 18 of 18 hash points at 200; 3 of 3 at 135 / 140).
  **Sega Rally 2 at 200 differs from today's from word 43,711 on (frame 4), and that is not evidence of a fault,
  because today's own core does the same when only its clock changes.** Measured with the word log (`--htrace`,
  runs/ht/, logs/htcmp.txt): today's core at a bench clock of 177 MHz and of 215 MHz leaves today's stream at 200 at
  that same word 43,711; at 190 MHz at word 72,565; each then carries 23 words more a frame edge. The game's output
  on this replay moves with CPU speed (the snapshot's I/O replay and interrupts meet the game's loop at another
  point). f26w happens to stay on today's stream at 200; f27, 0.5 % faster, does not.
  **What follows for the method: Sega Rally 2's Real3D words are a proof only while the stream stays today's; a
  difference there must be checked against today's core at other clocks before it is called a fault, and cannot be
  called clean either. Daytona 2's stream did not move in any run so far. The differential bench is the proof of
  function.** Section 13's reading of the 23 words ("the next frame's first words, placed by speed") was right about
  the cause and wrong about the content: the stream's words differ after that point.

## 18. Area: the CPU priced by function, and the FP issue's first reduction (cf_fpx a1) (2026-12-03)

**Method.** `area/amap.sh NAME [IPIPE] [FPX] [UNITS] [fit]`: cf_cpu (CF_FP) synthesised on its own with the chip's synthesis
settings, the post-map netlist written out (quartus_cdb --vqm), and with `fit` a fit alone (every pin virtual) for the
ALMs by entity. `area/vq.py CPU.vqm PREFIX [-g GROUPS]` prices the netlist: every register under its own name, every LUT
under the registers, memories and ports its fan-out reaches (shared out equally), so a register bank carries its own
input muxes. Groups: area/g_fpx.txt, area/g_ip.txt. The alone fit's ALM figures are larger than the chip's (the CPU alone
15,018, in the chip 14,237) and are for comparing forms only; the chip's figure comes from cfit.sh. Today's core the
same way: area/today (ppc_cpu, main's HEAD).

**A correction to section 16's reference.** sys140/fits/t7_s1 (the CPU 13,287) was built before the conversion port went
into main (c5d4783, 2026-11-26: "conversions on their own port, the double unit's front iterative"); its ppc_core has
no CVL. Today's main in the chip is sys140/fits/all1_s1: **the CPU 13,528 ALM, the chip 41,417**, with ppc_fpu_fast 4,196
= double 2,035 (the iterative front), single 1,151, conversion port 457, divide 291, rsqrte 232. So:
- **The conversion unit (427) is not larger than today's**: today's has the same block at 457. Against t7 it looked new
  because t7 ran conversions on the double unit.
- **rsqrte, 338 against 214 (t7) / 232 (all1)**: the same module. About 55 ALM is the synthesis bar (the fit without the bar,
  cF26wnb_s1, has it at 273: 232 ALUTs against 364 with the bar); the rest is one more delay stage (DLY = 2, the single
  unit being seven stages: 348 registers against 273) and a deeper side memory (624 bits against 320).
- **The block that is larger than today's is the double unit: 2,508 against 2,035.** The multi-clock form keeps the
  pipelined front's adders and shifter; today's iterative front shares them over its three cycles (cpu-rebuild NOTES:
  2,814 against 2,135 alone, "+680", a to-do there: "whether the front's two-clock groups can share adders as IT
  does"). That is +470 in the chip, and the largest single item left on the FP side.

**cf_fpx's own logic by function** (base: f27 with rtl/frz/cf_fpx_f27.sv = the file of section 16; at map 2,826 LUT cells
and 1,247 registers; in the chip 2,377 ALM, 4,002 ALUTs, 1,256 registers):

| function | LUT cells | registers | today's core |
|---|---:|---:|---|
| the result queue's values (q_res: three writers at three indexes, the head's 8:1 read) | 874 | 512 | none: a result is written to the FPR file as it comes (wb_fdat_q, ms_res_q, dq_a / dq_b: 256 registers, a few LUTs) |
| the queue's flags (q_fl) | 83 | 184 | none |
| the queue's control (taken, done, killed, committed, FPR numbers, pointers, tags) | 226 | 122 | pend 149 LUTs + 32 registers, part of hd_fz |
| into the units: RR's three-way choice (FPR file, the head's write, a unit's result), the sender's choice (RR, EX's registers, the hold register), the route, each unit's first-stage logic that synthesis folded into those muxes: single 440, double 243, estimate 187, conversion 178, divider 43 | 1,091 | 0 | fa_q / fb_q / fc_q 200 LUTs, fx_a / b / c |
| to the pipeline: fz (the pending test: 32 FPRs x 8 entries, then three 32:1 choices, about 450 LUTs with its compares), the store word, the CR field, the trace | 392 | 0 | hd_fz 241, hd_fn 87 |
| EX's operand registers fa / fb / fc | 25 | 192 | fa_q, fb_q, fc_q 192 |
| the hold register | 12 | 202 | none (EX waits) |
| the FPSCR | 65 | 32 | fpscr_q 18 + 32 |
| the divider's block, the schedule, the FPR file's write | 58 | 3 | |

Today's FP issue sits inside ppc_core's own 5,648 ALM (8,729 LUT cells at map): by the same count about 700 LUTs and
750 registers carry its operands, pending bits and FP hazard.

**ipipe's own logic at the top level of its functions** (9,262 LUT cells, 6,374 registers at map; 6,302 ALM in the chip).
Today's holds the same in ppc_core's own (8,729 LUT cells, with its FP issue), ppc_dcache (1,426) and ppc_icache (897):
11,052 LUT cells against 9,262.

| function (what the LUTs feed) | LUT cells | registers |
|---|---:|---:|
| EX to WB: the ALU, shifter, results and their muxes (wb_res 388, m1_spc 300, m2_res 276, m1_shp 110) | 1,526 | 510 |
| D side: stores, the store log, fills, cast-outs, snoop, tags, LRU, the state machine | 1,177 | 807 |
| fetch side: PC, I-cache, its translation, BTB, predecode, the fetch queue (pc_q 214) | 1,130 | 919 |
| decode and the queue head's uop (d.imm 175) | 1,060 | 467 |
| RR: the operand registers and their timing copies (op_x, xm, xa, xb, xc, op_y, ya, yb, yc, ym, op_s: 665 LUTs, 330 registers), forward selects, hazard | 1,055 | 412 |
| D side's translation: micro-TLB, BATs, segment registers, DTLB, walk | 942 | 703 |
| SPRs, CR, MSR, exceptions (sprg_q 128 registers, tb_q 64) | 614 | 733 |
| D side: the four ways' words carried to WB and the load's alignment (wb_dq4 375 LUTs, 256 registers) | 549 | 371 |
| the uop's fields down the pipe | 5 | 545 |
| not sorted | 1,181 | 907 |

**The first reduction, built: rtl/frz/cf_fpx_a1.sv** (three changes, no cycle moves: every signal is the same function of
the same registers at the same clock).
- **A1, the queue's values and flags in MLABs.** One memory a writer (a unit's result with its flags, 8 x 87; EX's
  small-unit value or an FPSCR instruction's new FPSCR, 8 x 87; a load's high and low words, 8 x 32 each), because the
  three can write in one cycle. Which memory holds an entry is known as the entry is taken (q_ld, the new q_sm), so
  the head reads all three and chooses. The form is the FPR file's own (ppc_fpregfile: MLAB, read by a registered
  number, written at the clock). Quartus built 72 + 86 + 32 + 32 = 222 MLAB cells (it dropped the flag bits that are
  constants).
- **A2, the pending test for the three FPRs RR reads** (eight 5-bit compares each) instead of for all 32 and then a
  32:1 choice three times. The same function.
- **A3, the route from one bit an operand.** "The value is a single" is made once where a value enters (the head's write:
  the FPR file already keeps that bit beside each word and nothing read it; a unit's result) and carried with the
  operand, so RR's route and the sender's route do not test 64-bit operands again behind the muxes.
- Planted: AQS_BREAK (the small unit's value read from the units' memory), AQL_BREAK (lfs's high half not written),
  APD_BREAK (frC's pending test made for frB), ASV_BREAK (a forwarded result's bit not taken).

| | LUT cells (cf_fpx own, map) | registers | the CPU alone (fit) | cf_fpx own alone |
|---|---:|---:|---:|---:|
| base (f27, cf_fpx_f27) | 2,826 | 1,247 | 15,018 | 1,907 |
| a1 | 1,367 | 573 | 13,830 (-1,188) | 877 + 222 MLAB cells |

**Proof of a1 on f27** (`tools/proof.sh a1 rtl/frz/ipipe_f27.sv 13001 rtl/frz/cf_fpx_a1.sv`, logs/proof_a1.txt; this round is also
f27's tb75 and latency loops, which section 17 still owed).
- Differential bench, 1,300 programs, seeds 13001 on: all, int, fpchk, pg, tlb 200 of 200 each, tlbs 100 of 100, tlbx 90 of
  100, sys 99 of 100: **1,289 compared to the end and identical.** The ten of tlbx are today's core stopping on its own
  assertion (ppc_core.sv 4753; each .out checked). The one of sys, seed 13064: `mtsrin` at 0x1984, `mfsrin r1` at 0x1988,
  today's reads 000000F4, the rebuilt CPU 00000000: the decided difference (below). f27 with the old cf_fpx gives the
  same output file byte for byte on that program, so it is the pipeline's, not a1's. (Not checked: that the two name
  the same segment register; the pattern and the kind of value are seed 10098's.)
- tb75 (logs/full_a1.txt): BUS = 0 all nine sets pass with v89c's cycle counts; memory-port sets 51 of 52, 16 of 16, 16
  of 16, as f26w.
- Latency loops: u4 9, u8 17, u4s 9, u8s 17, u4a 33, u8a 57, g8 9, x4 9, r8 9, DTLB miss 36: f26w's.
- Replays: busy **to the digit f27's**: Daytona 2 0.7782 at 200 (+13.6 % against today's 0.6850), Sega Rally 2 0.5689
  (+12.8 %); as the board has it (new at 135, today's at 140) 1.1532 against 0.9743 and 0.8391 against 0.7155. Real3D:
  Daytona 2 4 of 4 at 200 and 3 of 3 at 135 / 140; Sega Rally 2 3 of 6 and 2 of 7, which is f27's own (section 17).
- Planted (logs/plant.txt, seeds 13001 on, 16 programs each): AQS 16 (fpchk), AQL 16 (fpchk), APD 3 (fpchk) and 11
  (all). **ASV and ASV2 (a forward's bit not taken, the FPR file's old bit used instead): 0 of 16 on fpchk and on all:
  not caught.** ASV3 (frA always taken for a single) 14 of 16 (fpchk) and 16 of 16 (all), so the bench does sense a
  wrong route; what it does not make is an FPR that held a single, is written with a non-single, and is read by a
  single op in the cycle of the forward. So A3 does not have its planted proof. What it has instead: a simulation
  check in the file (the route from the bits against fpu_fast_route on the operands, at every issue and every send),
  silent on 80 programs (fpchk and all, seeds 13001-13040) and in every later run. **To do: a directed block in gen.py
  for that case, then ASV again.**
- rtl/ipipe.sv is now f27 and rtl/cf_fpx.sv is a1 (the old one is rtl/frz/cf_fpx_f27.sv).

**The chip with a1** (cfit.sh cA1, seeds 1-3, f27 + cf_fpx_a1, 135 MHz, nothing relaxed; cpu-func-brd/fits/cA1_s1..3).
**It places.** Reference from here: today's main, all1_s1 (the CPU 13,528, the chip 41,417). The line: the chip at
40,710 or less (about 1,200 free), the CPU 12,128.

| fit | chip ALM / 41,910 | LABs / 4,191 | M10K / 553 | the CPU | cf_fpx own | CPU own setup slow 100 / -40 C | CPU hold, worst corner | chip hold, least |
|---|---:|---:|---:|---:|---:|---|---:|---:|
| cF26w_s1 (before) | 42,841, not placed | 4,314 | | 14,237 | 2,377 | none | | |
| cA1_s1 | 40,938 | 4,186 | 548 | 12,947 | 827 | -8.517 / -8.553 (6,632 / 5,990 endpoints) | +0.119 | +0.074 |
| cA1_s2 | 40,878 | 4,183 | 548 | 12,936 | 870 | -9.480 / -9.415 (6,595 / 6,080) | +0.111 | -0.001 (xmem, 1 endpoint) |
| cA1_s3 | 40,862 | 4,182 | 548 | 12,876 | 839 | -9.560 / -9.619 (6,488 / 6,084) | +0.151 | +0.038 |
| all1_s1 (today's, 140) | 41,417 | | 536 | 13,528 | | | | |

- The CPU is 1,290 to 1,360 ALM smaller and 580 to 650 under today's; the chip is 150 to 230 over the line and the CPU
  750 to 820 over its own. Other clocks: capture 1 / 2 +0.53 to +0.77, clk_hps +0.73 to +1.33, HDMI -0.23 to -0.70 (slow).
  Failing endpoints by block at slow 100 C (seed 1): the CPU 6,742 (-8.517), u_rast 3,162 (-3.339), u_geo 2,901
  (-6.888), u_scsi 343, u_r3mem 328, u_bus 297, u_tg 295, u_sdram 270, u_r3tex 262; 16,383 in all.
- **This is a jammed fit** (nine or fewer LABs free of 4,191): five-level paths of the integer divider read -5.4 ns in
  it. The order of the families is worth reading; the sizes are not the CPU's own.

## 19. The CPU's lead path in the chip: the queue head's value into the units in the issue cycle (2026-12-03)

**The ten worst CPU path groups, cA1_s1, slow 100 C** (cpu_worst.txt, 8,000 worst endpoints, grouped by source register and
destination block):

| worst (ns) | levels | endpoints | from -> to |
|---:|---:|---:|---|
| -8.517 | 16 | 160 | q_h (the queue's head pointer) -> the estimate pipe's first register (ra_q) |
| -8.300 | 13 | 236 | q_h -> the double unit's operand register and pre-counts (dr_a / b / c, dr_ka / kb / kc) |
| -7.723 | 14 | 103 | q_h -> the conversion port's first register (c1) |
| -7.070 | 13 | 202 | q_h -> the single unit's first register (r1_q, r1m_q) |
| -6.212 | 8 | 10 (301 on seed 3) | hq_v -> the divider's operand registers |
| -5.440 | 5 | 2 | ipdiv: d_sgn -> d_run, d_special (congestion: five levels) |
| -5.262 | 10 | 291 | q_h -> the queue head uop's registers h.* (fz: the issue hold) |
| -4.903 | 6 | 64 | fa_q -> the small unit -> the queue's EX memory (qm_e) |
| -4.818 | 7 | 3 | fb_q -> crl_q (a compare's CR field) |
| -4.649 | 10 | 151 | q_h -> the queue's control (q_v, q_d, q_k, q_c, q_unit) |

Behind them, the pipeline's own worst is wb_ma -> du_age at -4.454 (11 levels). On seed 3 the first four start at the
units' memory (qm_u) instead of q_h: the same path from its write side.

**Is the lead path a real one-cycle path? Yes, by design; the SDC is not missing a line.** From the RTL (cf_fpx):
1. `fq_wd` is the head entry's value: `q_h` (a register) reads the three memories and `q_ld / q_sm[qh_i]` choose. `fq_w`
   (the head writes this cycle) is `q_v & q_d & q_c & ~q_k` of the head entry, `fq_wf` needs the head's flag `wr`.
2. `byp_a = fq_w && fq_wf && fq_wa == f_a(h)`, and `rr_a = fw_a ? o_res : byp_a ? fq_wd : rf_qa`: a reader that waited for
   a pending FPR issues in the very cycle the head writes it (`pq` leaves the head's entry out while `fq_w`), taking the
   value from the bypass. That is the zero-wait the hazard was built for.
3. `rr_go = iss && ((rr_dbl && ok_dbl) || (rr_sgl && ok_fast)) && ...` sends the op to its unit from RR in its issue
   cycle (section 10's URS and the double unit's 12 cycles), with `f_a = rr_go ? rr_a : s_a`.
4. The units' first registers take the port in that cycle: `dr_a <= f_ad` on `dbl_i` with the pre-counts beside it
   (cf_fpu_units), `r1_q <= s1_d` every clock (cf_fpu_sfn5 line 249), `ra_q <= sa_d` every clock behind a 52-bit
   leading-zero count (ppc_fpu_rsqe), `c1 <= ...` every clock (cf_fpu_cvt). The multi-clock lines of
   fpu/cf_fpu_units.sdc start **from** dr_* (dr -> r1 -> r3 -> r4 ...); nothing into the first registers is multi-clock.
So when `rr_go` and `byp` hold together the value really travels head -> bypass -> port -> first-stage logic -> register
in one clock, and the registers that load every clock cannot be told apart by a constraint (their valid bit is data).
The same path was there before a1 with an 8:1 register mux where the memory read now is: a1 did not make it, and
may have added a level to it. It was never seen because nothing placed.

**Zero-cycle forms for it, on paper** (none built; levels counted from the RTL, ALM from the map counts above):
1. **The head's value a cycle ahead, in a register.** A register hv (64 value bits, the `wr` flag, the single bit, the
   FPR number, and "the head writes next cycle") loaded every clock with what the head will be next cycle: the entry at
   q_h or q_h + 1, taken from the writer if one of the three writes that entry this cycle, else from the memories.
   Exact, because an entry is written at least a cycle before the head may write it. The lead path then starts at a
   register and loses the memory read, the three-way choice and the 8:1 control reads: about 4 levels of 13-16, and
   the bypass compare (5 bits) starts from registers too. Cost: about 75 registers and 200-260 LUTs (a 4:1 choice a
   bit into the register), 130-170 ALM. Timing risk: low (it ends in a register). This is the first to build.
2. **A copy of that register a unit** (the estimate pipe, the conversion port, the single unit, the double unit's
   pre-counts): 64 registers each, to cut the 6.9 ns of routing the path has now. +30 ALM a copy. After 1, only for
   the units that still lead.
3. **The bypass behind the first register** (each unit registers the FPR file's word and takes the head's value in
   stage 1): the units' first-stage logic sits in front of their first register (classes, the pre-counts, the
   estimate pipe's count), so it would have to be made twice and chosen last: about +500 ALM (the single unit's
   first stage alone is 440 LUTs at the port). Not worth it.
4. **The first-stage classes of the head's value made once on the write side** (as A3 does for the single bit): the
   exponent tests and the 52 / 53-bit counts of the value at the head, made a cycle ahead beside hv and chosen with
   it. Takes the count's 6 levels out of the bypass case for the estimate pipe and the double unit; about +120 ALM
   (one count, one set of tests). After 1, if the estimate pipe still leads.
5. Needs a cycle, so not on this list: no send from RR when the operand comes from the bypass (the op goes from EX a
   cycle later). To cost it: count `rr_go && (byp_a | byp_b | byp_c)` on the replays first.
The second family (q_h -> fz -> h.*, 10 levels) gets shorter with 1 as well: `fq_w` and the head's FPR number in the
pending test come from hv's registers.

## 20. What is left to the line, on paper (2026-12-03)

The chip is 150-230 ALM over 40,710 with a1; form 1 above adds 130-170. So about 300-400 more must come out.

Zero-cycle, measured, not built:
| item | measured | note |
|---|---|---|
| fctiw / fctiwz taken out of the double unit (they always go to the conversion port; rtl/frz/cf_fpu_units_a2.sv ties the two decode bits off, with a check) | -39 LUT cells in the double unit at map (3,648 -> 3,609), about -25 ALM | no timing risk; needs the units' miter run again |
| SPRG0-3 in an MLAB (rtl/frz/ipipe_a5.sv) | -128 registers, +32 MLAB cells, the CPU's LUT cells +77 at map | no gain: dropped |

Not zero-cycle or not zero-risk (for a decision; none built):
| item | ALM | cycles | timing | speed |
|---|---|---|---|---|
| the double unit's two-clock groups sharing adders as today's iterative front does (2,590 in the chip against today's 2,035) | up to -470; a design of its own | none (latency 12, spacing 3 as now) | high: the multi-clock form exists because the iterative front was 1.26 ns short at 140 alone (119 MHz) | none |
| the synthesis bar off the CPU | -165 in the CPU, -255 in the chip (cF26wnb_s1, before a1) | none | unknown: no placed fit without it | none |
| the hold register out (EX's unit op waits in EX instead) | -228 LUT cells, -205 registers at map: about -150 | yes: every uop behind a held op waits | better (hq_v -> the divider is a lead family) | not measured: must be run on the replays |
| no forward of a unit's result into RR (UFWD = 0) | -92 LUT cells: about -60 | yes (section 10's gain given back) | better | section 10 has its gain |
| no send from RR (URS and the double from RR off) | -92 LUT cells: about -60 | yes: +1 on every unit op | much better: the lead path loses the units' first stage | section 10 |
| ipipe: the operand registers' timing copies (665 LUTs, 330 registers), the four ways' words carried to WB (549 LUTs, 371 registers) | a few hundred | none | each was put in to close timing | none |

## 21. The FP issue rebuilt on today's method (cf_fpx b1): paper (2026-12-03)

**Why.** Sections 18-19: a1's queue is the highest offender in both area (827-870 ALM own logic + 222 MLAB cells) and
timing (every lead family starts at q_h). It was built on the function track without the gates. The agreed design is
cpu-rebuild NOTES section 84 group E (1,330 ALM with today's 471 of entities: the FPR file with the per-FPR count, the
multi-clock double unit at latency 12 with no thirteenth clock, three 64-bit operand forwards, the port schedule) under
PLAN's gate (no cycle added against today's FP timing). The queue departed from it. This section is that design brought
up to date against today's core (rtl/cpu/ppc_core.sv, "floating point", lines 2917-3760), with every place I differ
named.

**What today's core does** (read off ppc_core): the FPR file read in ID into fa_q / fb_q / fc_q; a unit op issued as it
leaves EX (fp_go: "once issued nothing older can fault"), the result written to the file from the unit's output register
(fo_res) when it comes, its flags into fpscr_q in the same cycle; pend[32], set as the producer leaves EX, cleared by
the write; RAW and WAW wait in ID unless the write lands this cycle; small-unit results and FP loads written from WB
(wb_fdat_q, the load slot fl_*), held off the port's cycles by the schedule fr_at; forwards from registers only (fo_res,
wb_fdat_q, the slot), selects made a cycle ahead; FPSCR instructions, compares, mffs and Rc = 1 moves wait until
nothing older can change the FPSCR (fs_idle); an Rc = 1 arithmetic op waits in MEM for its result; EX waits when a
unit cannot take its op. No queue, no hold register.

**What the rebuilt pipeline changes, and the two things it forces.** A uop here issues RR -> EX -> M1 -> M2 -> WB and an
exception flushes from WB (exc_q), so a unit op is in its unit before anything older is known not to fault, and a
stall in front (a miss in WB) can keep it uncommitted until after its result is out (the shortest result is 4 cycles
after EX, the commit 3 cycles after EX with no stall, so only a stall does it). Today's "once issued nothing older can
fault" does not hold. So, beyond today's:
- **a kill bit per unit op in flight** (eight, with a taken and a committed bit: 24 registers and four 4-bit pointers):
  a flushed op's result is dropped as it comes out, in order (the units give results in issue order, rule 4);
- **a side store for a result that comes before its op is committed** (E: one MLAB, 8 x 92: value, flags, FPR number;
  written by the units' output register, read into the write port only). It is off every issue path: nothing is
  forwarded from its read.

**The form (b1).**
- *Pending FPRs.* pend[32], set at issue, cleared by the write (today's). pend_c[32]: the same for writers that have
  retired; a flush loads pend from it (the flushed writers' bits go; today needs none because nothing issued is
  flushed). A redirect that drops EX's uop clears its bit. A reader waits while its FPR is pending; a writer waits
  while its FPR is pending (WAW, today's rule; a1 had none), each unless the write lands this cycle.
- *Writes.* One port, one write a cycle, three sources, all registers or the side store:
  1. W, the WB side's register (today's wb_fdat_q and load slot in one): loaded as a small-unit op, an FPSCR
     instruction, a compare or an FP load retires (the small unit's value carried from EX in an 8 x 87 MLAB by a
     3-bit number; lfs converted; lfd's high word kept from its first step), written the cycle after. First on the port.
  2. A unit's result straight from the units' output register (o_res), in the cycle it comes out, when its op has
     retired, W is not writing and E is empty: the case in every run without a stall.
  3. E's oldest entry, once its op has retired and W is not writing. A result goes into E when it is early, when W
     has the port, or when E is not empty (order).
- *Forwards into RR's operand choice*: o_res in the cycle the result comes out (whether it is then written or goes
  to E; a result of a flushed op is not forwarded), and W in its write cycle. Both registers; the file is the third
  input. Three 64-bit 3:1 choices, as section 84 has them. A reader that misses the o_res cycle of a result that went
  to E waits for E's write and reads the file the cycle after (a stall case only).
- *FPSCR order.* A unit result's flags are applied with its write (results come in issue order, so in program order
  among themselves). FPSCR instructions, mffs and Rc = 1 moves wait in RR until nothing FP is outstanding; nothing FP
  issues behind an FPSCR writer in flight (a1's rules; today's fs_idle). A compare's flags are applied from W as it
  retires (a1 the same through its queue); an older unit result still to come then applies everything but FPRF, FR
  and FI (the sticky bits are order-free; FPRF, FR and FI are the youngest's): a 4-bit mark "results up to here are
  older than the last compare applied". The FPSCR is only read when nothing is outstanding, so it is exact where it
  can be seen. FE0 / FE1 = 00 as the games run; other settings are not built here (a1's state, section 5).
- *Flushes and exceptions.* An exception's flush: every unit op in flight not retired gets its kill bit, E's
  entries not retired are dropped as they reach its head, pend <- pend_c, the WB side's carried values are given
  back. A redirect: EX's uop's bits only. Nothing a flush drops is written to an FPR or the FPSCR: precise, as a1.
  FP unavailable and the alignment exceptions are the pipeline's (unchanged).
- *Rc = 1.* Moves, fsel, FPSCR instructions: CR1 in EX with nothing outstanding (unchanged). Arithmetic: serializes
  as in a1; it waits in WB for its result, which comes early by definition and stands at E's head; CR1 is the FPSCR
  with that entry's flags (fpw_rdy / fpw_cr1 unchanged at the port).
- *Loads and stores.* Word steps of the pipeline, unchanged. A load's value into W as it retires and to the file and
  the forward the cycle after: a1's timing exactly. A store's word from EX's operand register, unchanged.
- *The units.* One sender for the single unit, the estimate pipe and the double unit: RR, in the issue cycle, with
  RR's operand choice (so the double unit's operand register loads where EX's does: latency 12 from EX, no
  thirteenth clock; the single unit's seven stages give today's six from EX). An op waits in RR until its unit can
  take it (today: EX waits). The conversion port and the divider are sent from EX's operand registers as the uop
  leaves EX (a1's timing; today's too), on operand ports of their own (cf_fpu_units gets f_bc for the conversion
  port: the wrapper's wiring only, no unit touched), and issue only when their unit will take them. **No hold
  register, no second sender, no sender's mux.**

**The issue paths, levels counted from the RTL.**

| path | a1 (measured, cA1_s1) | b1 (counted) |
|---|---|---|
| a forwarded value into a unit's first register | q_h -> three MLAB reads -> the 3:1 by q_ld / q_sm -> bypass compare -> RR's 3:1 -> the sender's 2:1 -> the unit's first stage: 13-16 | o_res or W (registers) -> RR's 3:1 (its selects two levels from o_tag / W's number and the head's fields, beside the data) -> the unit's first stage: the first stage plus 1 on the data, 3 on the select |
| the conversion port, the divider | the same path (the port is shared), 14 and 8 | EX's operand registers -> the first stage: no forward in it |
| the hazard into the head's registers (fz) | q_h -> the entries' reads -> 8 compares x 3 -> fz: 10 | pend[32] by the head's four numbers (3 levels) beside the two write numbers' compares, then fz: 5-6. New in it: the route (which unit) and that unit's "may take" bit, 2 levels beside |

The forward into the first register in the issue cycle stays: with the units as they are (the single unit's first
register behind its first-stage logic, seven stages for today's six) no form at zero cycles sends a forwarded
operand without it, and today's core has the same path (FBYP: fo_res -> fa_x -> the unit, one clock). What goes is
everything in front of it: the path starts at a register and has one choice. What section 84 adds beyond this, **the
per-FPR count** (the double unit's exponent tests and counts kept beside each FPR), I leave out of this build and say
why: the file's read is not the path that leads; on a forward the count has to be made from o_res in that cycle
either way (the units cannot give it without their last stage changed), so it would move 88 ALM of counts in front
of the choice and add 33 MLAB cells for no level on the lead path. It stays on the list as the form for the file's
side if the read ever leads.

**Area, expected in the chip** (a1's measured map counts as the base):

| piece | a1 | b1 expected | today's |
|---|---|---|---|
| values waiting for the port | 222 MLAB cells (three writers) | 92 (E) + 87 (the WB side's carrier) = 179 MLAB cells, W 92 registers, lfd's high word 32 | wb_fdat_q, ms_res_q, the slot: about 256 registers |
| control | queue: 8 x 15 registers and pointers, about 310 LUT cells | 8 x 3 bits, four pointers, two 3-bit numbers, the FPRF mark: about 60 registers, 120 LUT cells | fr_at / fr_ix 78 registers, pend 149 LUT + 32 |
| pending test | 24 five-bit compares with the entries' flags, about 200 LUT cells | pend, pend_c 64 registers, set / clear decode and four 32:1 reads about 170 LUT cells | hd_fz 241, hd_fn 87 |
| into the units | RR's 3:1 and the sender's 2:1 on 192 bits x 2 ports, the hold register 205 registers | RR's 3:1 on 192 bits; none | fa_x / fb_x / fc_x, fx_a / b / c 192 registers |
| the write port's choice | at the head: 3:1 on 87 bits | 3:1 on 92 bits | 2:1 to 4:1 on 64 |
| EX's operand registers, FPSCR, conversions, small unit | as now | as now | as now |
| **own logic** | **827-870 ALM + 222 MLAB cells** | **about 600-680 ALM + 179 MLAB cells** | about 1,464 flat (section 84's stub figure; with the 470 of entities 1,934) |

Against section 84's 1,330 (issue 850 + entities 480): b1's 600-680 own plus the entities' about 310 (section 16) is
about 910-990.

**Cycles against today's core, piece by piece: none added.** RAW with the write-cycle forward: today's. WAW: today's
rule. The unit busy: today holds EX, here RR, the same uops wait. The WB side's write the cycle after retirement:
today's slot. Compares do not wait for the units to drain (today's do): a gain kept from a1. Against a1 two places can
lose and are measured before anything else: a writer behind a pending write of its FPR (a1 had no WAW), and a uop
behind a unit op that waits in RR (a1 moved it to the hold register). The profile counts both (fz reasons 9 and 11).
E's cases (a stall in front of a unit op in flight, or W and a unit result in one cycle) cost a reader that
comes after the result's cycle one or two cycles against a1; today's core in the same stall issues the op after it.

**Differences from section 84, in one place.** (1) No per-FPR count yet (above). (2) The kill bits and the side store
E: section 84 priced "the port schedule" as today's; the pipeline's later commit point needs these instead. (3) The
schedule itself stays inside cf_fpu_units (its `due` bits and the three "may take" outputs); cf_fpx keeps no copy of
fr_at / fr_ix. (4) The forward selects are not made a cycle ahead (today's are): two levels beside the data;
the form for it (the result's FPR number a cycle before the output register) needs a tag tap in the units and is
left for the fit to ask for.

## 22. b1 built, proved and fitted in the chip (2026-12-03)

**Built as section 21 has it** (rtl/frz/cf_fpx_b1.sv; rtl/cf_fpu_units.sv with the conversion port's own operand input,
f_bc behind CVP, and f_cvt_ok1), with one change found on the bench: **compares wait in RR until no unit op is
outstanding, as today's core has it (fs_idle).** The form of section 21 (a compare's flags applied as it retires, an
older unit result then leaving FPCC alone) gives the same FPSCR wherever an instruction can read it, but its values
in between come in another order, and the differential bench compares the list of FPSCR values (3 of 10 programs of
the mix `all` differed in that list only). It is in the file behind localparam CMPO = 0 with its mark (sup_on), not
proved. Cost of the wait on Daytona 2: 4,891 clocks a frame (0.2 % of today's busy frame).

**Proof** (`tools/proof.sh b1 rtl/ipipe.sv 15001 rtl/frz/cf_fpx_b1.sv`, logs/proof_b1.txt; rtl/ipipe.sv is f27).
- Differential bench, 1,300 programs, seeds 15001 on (with the new directed block): all, int, fpchk, pg, tlb 200 of 200
  each, tlbs 100 of 100, tlbx 96 of 100, sys 99 of 100: **1,295 compared to the end and identical.**
  - The four of tlbx (15019, 15020, 15053, 15078): today's core stops on its own assertion (ppc_core.sv 4753; each
    .out checked).
  - **sys 15033 is not the mtsrin / mfsrin case and not a fault of b1: the program never halts on either core.**
    Both run to the bench's 20,000,000 cycles ("NO HALT" twice in runs/big_b1_sys/s15033.out): today's retires
    6,868,030 instructions in them, b1 5,194,968, and cmp.py's first "difference" is instruction 5,194,968, where
    b1's list ends ("ref 00002A64 new (end)"): every instruction, GPR write and FPR write b1 made equals today's.
    a1 on the same seed the same way (runs/chk_a1/s15033.cmp: ends at 5,339,600, equal up to there). Why the
    program loops is not chased (a generator matter: sys seeds can).
  - The known difference is still there and only there: sys 10098 (r6 0000008B against today's 00000040 at
    instruction 2,100,195) and sys 13064 (r1 00000000 against 000000F4 at 2,101,145), nothing else in either
    (runs/chk_b1).
- tb75 (logs/full_b1.txt): BUS = 0 all nine sets pass with v89c's cycle counts; memory-port sets 51 of 52, 16 of 16,
  16 of 16: a1's.
- Latency loops: u4 9, u8 17, u4s 9, u8s 17, u4a 33, u8a 57, g8 9, x4 9, r8 9, DTLB miss 36: a1's. FP loops
  (diff/lat.py, cycles for 8 ops; today's / a1 / b1): fadds 40 / 56 / 56, fadd 96 / 104 / 104, fmuls 40 / 56 / 56,
  fmadds 40 / 56 / 56, lfs then fadds 41 / 72 / 58, fadds then stfs 65 / 65 / 65, 8 independent fadds 9 / 9 / 9.
- **Speed against today's core** (logs/speed_b1.txt, acct_b1_*): busy at 200 MHz Daytona 2 0.7786 against today's
  0.6850 (+13.7 % cycles a frame; a1 0.7782, +13.6), Sega Rally 2 0.5647 against 0.5043 (+11.9 %; a1 0.5689,
  +12.8). As the board has it (new at 135, today's at 140): Daytona 2 1.1527 against 0.9743 (a1 1.1532), Sega
  Rally 2 0.8317 against 0.7155 (a1 0.8391). In b1's own waits on Daytona 2 (clocks a frame): a writer behind a
  pending write of its FPR 1,520; a unit that cannot take its op 12,885; the compare's wait 4,891; the FP issue's
  whole bucket 501,655 against a1's 502,720.
- Real3D: Daytona 2 identical to today's (4 of 4 frames at 200, 3 of 3 at 135 / 140). Sega Rally 2 4 of 6 and 5 of
  7: its stream moves with speed (section 17); a1's were 3 of 6 and 2 of 7. Not checked against today's at other
  clocks this round.
- The directed block (gen.py asv_blk, seeds 15000 on): ASV 14 of 16 (fpchk) and 14 of 16 (all), ASV2 16 and 16;
  both were 0 of 16 before it.

**Area.** The CPU alone (area/b1, for comparing forms only): 13,375 ALM against a1's 13,830; cf_fpx's own 723 against
877 (1,197 LUT cells and 459 registers at map against 1,367 and 573), its MLAB cells 92 against 130 in the fit's
count; the estimate pipe 214 against 313 and the divider 287 against 366 (their operand side no longer shares the
sender's choice). What is large inside b1 at map: pend with its set / clear decode 215 LUT cells, pend_c 51, the
WB side's carrier's input 154 (the small unit's and the FPSCR instruction's value), W's single bit 79, W 59.

**The chip** (cfit.sh cB1, seeds 1-3, f27 + cf_fpx_b1, 135 MHz, nothing relaxed; cpu-func-brd/fits/cB1_s1..3; seed 1
keeps its database, KEEPDB=1). Every figure from the fit's own files (csum.py, ent.py on Model3.fit.rpt, cpu_worst.txt).

| fit | chip ALM / 41,910 | LABs / 4,191 | M10K / 553 | the CPU | cf_fpx own | CPU setup slow 100 / -40 C (failing) | CPU setup fast 100 / -40 | CPU hold s100 / s-40 / f100 / f-40 | chip hold, least |
|---|---:|---:|---:|---:|---:|---|---|---|---:|
| cA1_s1..3 (before) | 40,938 / 40,878 / 40,862 | 4,186 / 4,183 / 4,182 | 548 | 12,947 / 12,936 / 12,876 | 827 / 870 / 839 | -8.517 to -9.619 | | | |
| cB1_s1 | 40,517 | 4,186 | 548 | 12,650 | 657 | -5.328 / -5.752 (6,135 / 5,324) | +0.705 / +1.627 | +0.326 / +0.266 / +0.178 / +0.160 | +0.059 |
| cB1_s2 | 40,675 | 4,188 | 548 | 12,673 | 646 | -5.158 / -5.710 (4,450 / 4,053) | +0.841 / +1.892 | +0.255 / +0.238 / +0.142 / +0.123 | +0.105 |
| cB1_s3 | 40,553 | 4,186 | 548 | 12,633 | 636 | -5.169 / -5.635 (5,030 / 4,433) | +0.561 / +1.599 | +0.260 / +0.247 / +0.142 / +0.124 | **-0.234 (clk_hps; every corner -0.086 to -0.234)** |
| all1_s1 (today's, 140) | 41,417 | 4,191 | 536 | 13,528 | | | | | |
| the line | 40,710 | | | 12,128 | | | | | |

- **The chip is under its line on all three seeds (35 to 193 ALM under); the CPU is 505 to 545 over its own** and
  855 to 895 under today's. The LABs did not move: 4,186-4,188 of 4,191. It is still a jammed fit, so the sizes of
  the slacks are not the CPU's own; the order of the families is.
- The whole chip's worst a clock, slow 100 / -40 C (seed 1 / 2 / 3): system -5.328 / -5.752, -5.158 / -5.710,
  -5.169 / -5.635; capture 1 +0.630 / +0.612, +0.674 / +0.651, +0.634 / +0.619; capture 2 +0.609 / +0.635,
  +0.531 / +0.593, +0.553 / +0.616; clk_hps +1.408 / +1.578, +1.067 / +1.552, +1.294 / +1.588; HDMI -0.062 /
  -0.360, -0.186 / -0.379, -0.245 / -0.364.
- Failing setup endpoints by block, slow 100 C: seed 1 13,212 in all: the CPU 6,626 (-5.328), u_rast 2,370
  (-2.708), u_geo 1,723 (-3.768), u_r3tex 255, u_r3mem 234, u_r3cmd 213, the sound 208, u_bus 196, u_scsi 176,
  u_sdram 159. Seed 2 11,525: the CPU 4,676, u_rast 2,215, u_geo 1,962. Seed 3 13,072: the CPU 5,290, u_rast
  2,486 (-3.438), u_geo 2,292 (-3.303). (cA1_s1: 16,383, the CPU 6,742, u_geo -6.888.)
- Seed 3's hold failure is on clk_hps, not in the CPU; seeds 1 and 2 have none.

**The ten worst CPU path groups, cB1_s1, slow 100 C** (tools/grp.py on cpu_worst.txt: by source register and
destination register; seeds 2 and 3 the same families, starting at h.rb / h.rd, and on seed 2 at u_k):

| worst (ns) | levels | endpoints | from -> to |
|---:|---:|---:|---|
| -5.328 | 12 | 13 | h.st (the head's register numbers) -> the single unit's first register (r1_q.e0p) |
| -4.699 | 10 | 11 | h.rb -> the estimate pipe's first register (ra_q.sd.exp) |
| -4.675 | 12 | 27 | h.st -> the single unit's first register (r1_q.bq) |
| -4.490 to -4.159 | 10-11 | 8 | h.rb -> the estimate pipe's first register (wr, spc, fprf, frfi_we) |
| -4.103 | 5 | 28 | wb_y -> pf_pa (the pipeline: five levels, congestion) |
| -4.066 | 9 | 23 | h.st -> the single unit's multiplier input (r1m_q.mc) |
| -4.047 | 12 | 9 | ma_ph -> du_age (the pipeline's own lead, as before) |
| -3.982 to -3.846 | 10-12 | 28 | h.st -> the head's own registers (h.rd, h.us, h.ds, h.dm: fz into the issue) |
| -3.785 | 8 | 1 | rp_on_q -> lk_bat |
| -3.752 | 5 | 5 | m2_wok -> the dirty bits' bypass |

- **No family starts at a queue any more; the lead now starts at the head's register numbers**: h.st / h.rb / h.rd ->
  the forward's compare with o_tag and W's number, and the file's read -> RR's choice -> the unit's first-stage logic
  -> its first register, and through the route (single or double) into the unit's "may take" and fz. The double
  unit's operand register and counts are no longer in the first ten (dr_kb is at -4.085 on seed 3, 8 levels); the
  conversion port and the divider are gone from the list (they start at EX's registers).
- Against section 21's count: I counted the first stage plus 1 on the data and 3 on the select; the fit has 9-12
  levels in all, most of them the single unit's first stage behind the choice. The select side is what leads.

**What I would take next, zero-cycle, on paper only** (not built; section 21's difference 4): the forward selects made
a cycle ahead. The unit's result number is known the cycle before the output register loads (a tag tap in
cf_fpu_units, 5 bits and the valid) and W's a cycle before it writes (wb's fields); the head's numbers a cycle ahead
are the pipeline's two candidates (hn_r* in ipipe), so each select is a register beside the operand and the path is
register -> one choice -> first stage. Estimate +60-90 ALM (two candidates x three operands x two compares, 18
registers). u_k's read (o_live) goes with it: the kill bit of the next result, registered.

**Area still to find for the CPU's own line (505-545 ALM), ranked.** Measured where it says so.

| item | figure | cycles | state |
|---|---|---|---|
| fctiw / fctiwz out of the double unit (rtl/frz/cf_fpu_units_a2.sv) | -39 LUT cells at map, about -25 ALM (measured, section 20) | none | zero-cycle; needs the units' miter again and b1's f_bc carried into that file |
| pend_c replaced by the flushed writers' own numbers (EX, M1, M2, WB carry rd) | 51 LUT cells + 32 registers at map now; the replacement about 20: about -30 ALM (estimate) | none | zero-cycle; needs the four stages' FP-writer bits from the pipeline |
| pend's set / clear decode shared with the pipeline's own register-number decodes | part of 215 LUT cells: -30 to -60 ALM (estimate) | none | zero-cycle; a form to find |
| compares no longer waiting (CMPO = 1, in the file) | +10 ALM, -4,891 clocks a frame on Daytona 2 | a gain | needs a decision: the FPSCR's in-between values come in another order than today's (the bench's FPSCR list would be read at the visible points only) |
| the synthesis bar off the CPU | -165 in the CPU, -255 in the chip (measured before a1, cF26wnb_s1) | none | a decision (section 20): no placed fit without it |
| the double unit's two-clock groups sharing adders | up to -470 (2,590 against today's 2,035) | none | a decision (section 20): timing risk high, a design of its own |
| ipipe: the operand registers' timing copies, the four ways' words carried to WB | a few hundred | none | a decision (section 20): each was put in to close timing |

The zero-cycle items that need no decision come to about 85-115 ALM: they do not reach the CPU's line by themselves.
The chip's line is met without them.

**Planted faults on b1** (logs/plant_b1.out, also in logs/plant.txt; seeds 15001 on, 16 programs each; diff/plant.sh counts
a program that differs from today's core, hangs or stops on a check).

| plant | what | fpchk | tlbx | all |
|---|---|---:|---:|---:|
| FBY | W's write not forwarded into port A | 16 | | |
| ASV / ASV2 / ASV3 | a forward's single bit not taken / the file's bit always / frA always single | 14 / 16 / 16 | | 14 / 16 / - |
| APD | frC's pending test made for frB | 16 | not run yet | not run yet |
| FPD | a load's FPR not pending | 16 | | |
| FCR, FST | a compare's LT and GT swapped; stfd's words swapped | 16, 16 | | |
| AQL, AQS | lfs's high half not written; the small unit's value under another number | 16, 16 | | |
| BWW | a writer does not wait for a pending write of its FPR | 16 | not run yet | not run yet |
| FRO | a unit op issued whether or not its unit can take it | 12 | | |
| BEO | a result written before its op retires | 16 | 16 | not run yet |
| BKP | a flush leaves the flushed writers' FPRs pending | 16 | 16 | not run yet |
| FKA | a flush kills nothing | 8 | running | not run yet |
| **FSW** | FP ops issued behind an FPSCR writer | **0** | | not run (a1's history: 0 on fpchk, 9 of 16 on all) |
| **BWP** | a unit result written in W's cycle, W's write lost | **0** | not run yet | not run yet |
| **FKL** | the retire point not moved past the flushed ops | **0** | not run yet | not run yet |

- fpchk cannot show BWP: every FP op there is followed by mffs, which waits until nothing is outstanding, so W and a
  unit result never meet. It needs the mix `all` or a directed block (an FP load or a move retiring in the cycle an
  older unit result comes out).
- **The plant run was still going when I stopped work** (FKA on tlbx; then FKL, BWW, BWP, APD on tlbx and the seven
  on all). A tlbx program under a plant takes about four minutes, so the rest is hours. Its counts land in
  logs/plant_b1.out and logs/plant.txt. FSW on `all` is not in that run: to do.
- **So the round passes everything but three plants that have no catch yet (FSW, BWP, FKL). rtl/cf_fpx.sv is left as
  a1 for that reason**; copy rtl/frz/cf_fpx_b1.sv over it once those three are caught on most of their programs.

## 23. The round of 2026-12-03 (night): the issue side from registers, the store slot, the hard blocks (paper)

Base: f27 (rtl/ipipe.sv) + b1 (rtl/frz/cf_fpx_b1.sv). The reference row (today's core and b1 by the same fit, the bar
off) is section 24. Everything here is on paper; levels are counted from the RTL and from cB1_s1's node-by-node read of
its lead path (cpu-review/fits/q_names/names.txt). ALM are chip estimates. Cycles are against today's core and against
b1. Rule for the round: zero added cycles against today's core except the decided items (the single unit's seventh
stage, a cycle on the multiply and on the divide); anything else that needs a cycle is reported, not built.

### 23.1 What b1's issue cycle is, read off the fit
cB1_s1's worst path (-5.328, 12 levels): h.st -> ra_k (the file's read number, one LUT) -> the FPR file's MLAB (0.45 ns
cell) -> fast_n (the route) -> h_can -> fz -> issue -> the unit port's op (`rr_go ? h.fk : ex.fk`) -> sfn5's has_c ->
two exponent adds -> r1_q.e0p. Three things are in front of the single unit's first stage that do not belong there: the
MLAB read, the issue decision (through the op's choice), and the route. The second family (h.st -> h.rd, -3.98) is the
same start through fz into the head's own load. rRF_s2 (these families taken out of timing) bounds what the issue side
is worth: -5.65 -> -3.20 at slow 100, -6.19 -> -3.43 at -40 (measured, one seed).

### 23.2 The form (E1-E7)
**E1. The FPR file read a cycle ahead, into the head's operand registers.** Three registers of 64 bits and the single
bit (ha, hb, hc: frA or frS, frB, frC of the uop at the head), loaded as the head loads. The MLAB is read in the cycle
before, at the number of the uop that becomes the head if the head changes: `!h_v ? d : h.more ? h : qm_ne ? x1 : d`.
Every select of that choice is a register (h_v, h.more, qm_ne); the issue decision is not in it, because when the head
does not change the registers keep their value. The four cases at the registers' input (one LUT a bit, the case code
made once a port):
- the head changes (issue, or the queue was empty): the MLAB's word, or the write port's value if the port writes that
  FPR in this cycle (write-through: the MLAB gives the old word in its write cycle);
- the head stays: the register itself, or the port's value when the port writes the head's FPR (a waiting reader picks
  up its producer's write as it lands);
- undo (EX's uop put back): EX's operand registers. It issued with its operands ready, and nothing older can write them
  between (checked in simulation);
- flush: nothing (the head reloads from the push).
x1's numbers come from the queue's MLAB (x1 = qm[hp + 1]); reading the FPR MLAB behind it would put two MLAB reads in
one cycle. So x1's three FP numbers are kept in a register (xf, 15 bits) beside the head: loaded from a second small
MLAB of the FP numbers alone (qf, written with qm) at hp + 2 on a pop, from the push when it writes that entry, from the
head on an undo. d's numbers (the decode register) get the same 15 bits as a register beside d. So the read's address is
one LUT from registers, then the MLAB, then the one-LUT choice into the register.
**E2. The forward selects as registers.** In RR the operand is `(fw_q & o_wr) ? o_res : byp_q ? W : ha`: six inputs,
one LUT, two of them registers made the cycle before. fw_q: "the units' result next cycle is this operand's FPR and
live". cf_fpx keeps the FPR number of each unit op in flight by its number (8 x 5 registers; b1 has it in simulation
only, sq_rd), cf_fpu_units gives `due[1]` (a result is on the port next cycle: the schedule's own bit, exact by its
check), and the next result's number is o_p (+1 if a result is out now). o_wr (the result's write enable, from its
flags) stays in the cycle; it is a register of the output stage. byp_q: "W writes this operand's FPR next cycle", from
wb's fields as W loads, with W's write enable made as W loads (w_we as a register). Each select is made for the two
candidates (the head stays, the head changes) and chosen with the head's load code, as the pipeline's own fs_* are.
Kills: a result killed in the cycle before cannot meet a valid head (a flush or a redirect empties the queue), so
fw_q takes u_k as it stands.
**E3. The units' ports off the issue.** The single unit, the estimate pipe and the double unit take op, single bit and
tag from h directly; the conversion port gets its own op / tag / control from EX (two ports more on cf_fpu_units). Only
the valid bits carry `iss` and the route. The double unit's operand register loads whenever it may (`!dbl_b`: not in
the two cycles after a double op, which is what the multi-clock path needs), not on `dbl_i`, so the route and the issue
leave its 230 enables; its valid (dr_v) still takes both.
**E4. fz from registers.** fz = `fzr_q | (h_rrk & rsgl & !ok_fast)`. fzr_q is everything that does not depend on this
cycle's unit result, made the cycle before for the next head (the two candidates, chosen by the load code): a read of
a pending FPR not covered by next cycle's forward, the WAW wait not covered by next cycle's write, an FPSCR writer in
flight, an FPSCR reader / writer or a compare with something outstanding, no number free, the divider's block, EX
holding a unit op, the conversion port's and the divider's own "may take", and `!ok_dbl` for an RR op. In the cycle:
the route of a single-precision op (rsgl), which needs the forwarded value's single bit, against ok_fast (ok_fast
implies ok_dbl: a double op in the two cycles before leaves a result due beyond LS). rsgl's inputs are registers:
the file's bit (ha's), W's bit (w_sv), and the units' result's bit as a new bit of the output register (**out_sv**,
made in each unit's last stage: the double unit's three-clock last path; the single unit's is 1 by construction,
checked; the estimate pipe's from its last delay register; the conversion port's from C3's registers:
`rsp ? 1 : invalid ? !bigp : ia == 0`, beside C4). So rsgl is two LUTs (each operand's bit chosen with the "needed" bit
folded in, then the AND with fsg and the op's class), and fz three. The WAW cover's "written from o_res this cycle"
(o_dir) is made the cycle before as well (the next result's op retired by then, E empty, W not writing).
**E5. The small unit, the FPSCR instructions, the compare's CR field and the store word in RR, into registers.** They
read only RR's choice (registers -> one LUT) and fpscr_q, which cannot change between RR and EX for them (an FPSCR
reader issues only with nothing outstanding, and nothing FP issues behind a writer). Their results go into registers at
RR's end (ms_q: value, flags, CR field; sd_q: the step's store word, stfs converted) and EX writes qm_c and gives
ex_crv and ex_sd from those registers. EX's FP operand registers then feed the conversion port and the divider alone:
fc_q goes.
**E6. E written from registers.** E's MLAB write enable becomes o_v (every result is written into E at o_p; E's
pointers alone say what is in it). The address and data are already registers.
**E7. W's single bit by parts.** `w_sv = wb.ld ? (wb.fsg | (lh_sg & wb_w[28:0] == 0)) : cr_sv`, with lh_sg the
exponent test of lfd's high word made as lh_q loads and cr_sv the small unit's bit carried in qm_c. b1 builds it as
fpu_sgl_val of w_in behind lfs's conversion (rRF_s2's lead, 11 levels).

### 23.3 The store slot (S)
An FP store whose frS is pending issues anyway when the slot is free and FPSCR[VE] = FPSCR[ZE] = 0 (every result is
then written). The slot (one store instruction, its one or two steps) holds frS's number and the words: it takes the
value at the write port's write of that FPR (stfs converted there; stfd's two words; stfiwx's low word), the write
that clears the pending bit; younger writers of frS wait for that bit as now, so the capture is the right value. In
the pipeline the store's data is late in WB's way: a slotted store that reaches M2 -> WB with its word not in goes to
S_DIV (the state the Rc = 1 FP op and the divide already wait in) and leaves when the slot has it; its word goes into
wb_sd from the slot (one more input on wb_sd's choice, which already has two). A store whose word is in by M2 -> WB
loses no cycle. Flushes free the slot (an exception's for a store not retired; a redirect's for EX's). A second FP
store with frS pending while the slot is held waits in RR as now.
- Cycles: a gain. b1's bucket "FP: store's frS not ready" is 61,180 / 49,644 cycles a frame (2.6 % / 2.8 % of today's
  busy frame, measured) and is the ceiling; the slot takes back up to four cycles a store (the store's own way from RR
  to WB) and lets the uops behind it issue. Estimate -2.0 to -2.6 % / -2.0 to -2.8 % (the review's range, capped by the bucket).
- Area +80 to +120 ALM (64 bits of words, the capture compare, stfs's conversion at the port, the WB choice).
- Paths: the capture (p_val -> stfs -> slot) from registers and E's MLAB, about six levels into registers; wb_sd's input
  +1 level (its two current inputs are registers).

### 23.4 The multiply (M): the decided cycle, v71m's form
EX loads each DSP block's own input registers from op_xm / op_ym (no LUT between: v54's keep LUTs go); M1 is the
multiply inside the blocks, block register to block register; M2 the three-way sum and the word, into WB's register's
own choice (wb_mn) as a divide's quotient is. The class becomes 3 (from WB, as lha's); mullwo's OV and the record
form's CR0 are made in WB as a divide's are; the record / OE forms keep serializing. Cycles: +0.037 % / +0.097 % of the
busy frame rigid (cpu-rebuild NOTES 151, a count), still ahead of today's multiply (-0.029 / -0.513). Area about +0 to
+30 (v71m alone +28 against v65; the input registers pack into the blocks). Families: op_xm -> m1_phh / m1_pmd /
m1_pll (rRF_s2: -1.80 / -1.61 / -0.18, 103 endpoints, one level with 3.6-4.9 ns of route) become block-internal;
m1_pll -> m2_y / m2_o1 / m2_z1 (-1.23 / -0.82 / -0.71) go (the sum is in M2 from the blocks' output registers).

### 23.5 The ledger of the round
| piece | cycles against b1 | against today's | chip ALM (estimate) | levels, b1 -> new (counted) | failing families it takes (cB1_s1 / rRF_s2, measured) |
|---|---|---|---|---|---|
| E1 head operands a cycle ahead | 0 | as b1 | +140 to +190 (195 registers, a LUT a bit; xf and qf +20) | MLAB read leaves the issue cycle: its path is reg -> LUT -> MLAB -> LUT -> reg | h.st / h.rb -> r1_q, r1m_q, ra_q, dr_* (-5.33 to -4.07, 10-12 levels, about 90 endpoints on seed 1); h.rb -> fb_q (-1.81), h.st -> fa_q (-1.24) |
| E2 forward selects as registers | 0 | as b1 | +30 to +50 | the operand choice 3-4 -> 1 | the select side of the same families (section 22: "the select side is what leads") |
| E3 ports off the issue | 0 | as b1 | 0 to +10 (out_sv) | issue -> op choice -> first stage: gone | issue / comb -> has_c (in the lead path above) |
| E4 fz from registers | 0 | as b1 | +60 to +90 | fz 5-8 -> 3; issue -> head load as the integer side's plus 3 | h.st -> h.* (-3.98 to -3.85, 28 endpoints); h.st -> h_can -> fz -> issue in every lead path |
| E5 small unit, FPSCR ops, CR field, store word in RR | 0 | as b1 | +30 to +50 (ms_q, sd_q +122 registers, fc_q -64) | EX's logic before qm_c / crl_q / m1_sd: 4-7 -> 0-1 | fb_q -> crl_q (-2.51), fa_q -> m1_sd (-2.12, 29), fb_q -> m1_crv (-1.90), ex.fk / ex.rd / fa_q / fb_q -> qm_c's MLAB (-0.24 to -2.09, about 45) |
| E6 E's write from registers | 0 | as b1 | 0 | 2-3 -> 0 | o_p -> E's MLAB (-0.03 to -0.99, about 90) |
| E7 W's single bit by parts | 0 | as b1 | -10 to -30 | 11 -> 3 | wb_res -> w_sv (-3.20, rRF_s2's lead) |
| S the store slot | -2.0 to -2.6 / -2.0 to -2.8 % (estimate; ceiling the measured bucket) | a gain | +80 to +120 | none on the lead; wb_sd +1 | none |
| M the multiply's blocks registered | +0.04 / +0.10 % (count) | decided; still ahead of today's multiply | 0 to +30 | 1 level with 4-5 ns route -> inside the block; the sum behind the blocks -> M2 | op_xm -> m1_phh / m1_pmd / m1_pll (103), m1_pll -> m2_y / m2_o1 / m2_z1 (26) |
| **the round** | **about -2.0 to -2.5 % / -1.9 to -2.8 %** | b1's +13.7 / +11.9 becomes about +11.2 to +11.7 / +9.1 to +10.0 | **+330 to +510** | | |

The area is the cost of the round: b1's chip is 35-193 ALM under the line (40,710), so this round goes over it by about
150-470 unless something comes out with it. What is on file to take out, none of it in this round: the bar (section
24 measures it in a placed fit), fctiw / fctiwz out of the double unit (-25), pend_c by the flushed writers' numbers
(-30), the timing copies section 20 lists.

### 23.6 The hard blocks that are not in this round
- **The D-cache's M10K reads** (rRF_s2: the tag RAM -> vt_q -2.43 (20), -> co_way -1.80, -> wb_hit -1.67, -> tx_wq,
  ft_q, sh_q; the data RAMs -> m2_word -0.98 (22), -> wb_dq4, m2_wx): the lookup's address is EX's sum, so the RAMs'
  output registers would need it a cycle ahead, which does not exist: **a cycle on every load (load-use 4 -> 5), not
  built**. The ones read in WB's state machine (vt_q, co_way, ft_q, tx_wq: the miss, eviction and snoop states) could
  have their address a state earlier; they are the D side's state machine, which waits for the decision (fill length,
  write-validate) and goes in with it.
- **M10K addresses and enables** (qn -> the I-side RAMs -1.35 (about 150 endpoints over eight blocks); m2_hwa -> the
  data RAMs -2.06; wb_st -> the data RAMs' write -0.98; rpl_ea_q, run_d, ex_sca, run_e -> RAMs): the front end's fetch
  enable and the lookup's own address. The integer pipeline's forms; the review (3.4) holds per-path work there until
  this round's decision.
- **dm_addr, rpa_q, db_brpn are not RAM ports.** dm_addr is the D side's memory-port address register (to cf_biu and the
  system bus), loaded in WB's states (cob_q / sh_q -> dm_addr, 3 levels, -0.93 to -1.08, 27 endpoints): D side. rpa_q
  (the RPA SPR) and db_brpn (the DBATs' upper words) are written from WB with the hold (run_e -> rpa_q -1.07, run_e /
  exc_q -> db_brpn -1.45 / -0.23): their enables carry run_e's fan-out. A form: the write made a cycle later from
  registers (the value and the select registered as the mtspr leaves WB), zero cycles if no reader can see the SPR in
  the next cycle (to check: tlbld right behind mtspr RPA). Translation's forms: held with them.
- **The translation and alignment paths** (lk_bn -> m2_okb / m2_hwb / m2_pv, rpl_ea_q -> lk_bat / lk_bn, wb_ea -> du_*,
  ex_sca / run_d -> lk_ea, m2_y): TLBX's families (section 14), held by the round's rule.

### 23.7 Proof for each piece (2b)
- E1-E7 are zero-cycle against b1, so the strongest check is equality with b1: the replays' busy figures to the digit
  and the latency loops equal, beside the differential round (1,300 programs, every mix, mtsrin seeds as known), tb75,
  planted faults at 8 of 16 or more, Daytona 2's Real3D words. Checks in simulation: each register made a cycle ahead
  against the same thing made in the cycle (operands, selects, pending, fzr_q, out_sv against fpu_sgl_val, xf against
  x1's fields). Plants: a write-through missed (the head stays), the undo case's operands, a forward select from the
  wrong candidate, out_sv wrong for a double result, fzr_q's WAW cover, xf not loaded on a push into hp + 1.
- S: the slot's plants (the capture from the wrong write, the slot not freed by a flush, a second store let in), a
  directed block in gen.py (a unit op and an FP store of its result right behind, stfd's two steps, a flush between).
- M: the multiply's plants (the class left at 2; the OV / CR0 from M2), the bench sets' cycle counts change only where
  a multiply's consumer is within three uops (the decision), the latency loops with a multiply.
- Then the chip at 135, seeds 1-3, the reference row's flow (section 24).

## 24. The reference row: today's core and b1 in the same fit, the bar off (2026-12-03, night)

**Method.** `sm3-builds/cpu-ref/tools/reffit.sh NAME SEED T|N [SRC]`: cfit.sh's flow (tree135, 135 MHz, the double unit's
multi-clock lines, dual SDRAM, M3_RELEASE, nothing relaxed) with the CPU's synthesis bar taken out of the fit's own
Model3.sdc (the condition made false; the fit log says "the bar of 6.667 ns is off") and the CPU's files from a frozen
folder (cpu-ref/src/b1 = cB1's sources to the byte). T is today's CPU (no M3_CPU_NEW, no CF_FP; the new files are in the
project because m3_system names cf_cpu in its CPU_NEW branch: the first refT launch failed on that, error 10932). Fits
in cpu-func-brd/fits/refT_s1..3, refB_s1..3 (refT_s1 and refB_s1 keep their databases). `cpu-ref/tools/row.py` reads
them: the CPU's own worst a corner (cpurep.tcl), worst path = 7.407 less the slow-corner slack, failing endpoints counted
over the 8,000 worst (8000 = 8,000 or more), the chip's fill (result.txt), the CPU's ALM (the fit's entity table).

| fit | chip ALM / 41,910 | LABs / 4,191 | M10K | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | worst path s100 / s-40 (ns) | failing s100 / s-40 | CPU hold s100 / s-40 / f100 / f-40 |
|---|---:|---:|---:|---:|---|---|---|---|
| refT_s1 (today's) | 41,405 | 4,191 | 537 | 13,326 | -4.382 / -4.338 / +0.604 / +1.770 | 11.79 / 11.75 | 7,727 / 7,162 | +0.311 / +0.247 / +0.161 / +0.141 |
| refT_s2 (today's) | 41,468 | 4,191 | 537 | 13,442 | -3.725 / -3.638 / +0.809 / +2.064 | 11.13 / 11.04 | 8,000+ / 7,431 | +0.305 / +0.287 / +0.161 / +0.139 |
| refT_s3 (today's) | 41,422 | 4,191 | 537 | 13,485 | -3.950 / -3.673 / +1.095 / +2.115 | 11.36 / 11.08 | 7,666 / 7,225 | +0.374 / +0.293 / +0.178 / +0.151 |
| refB_s1 (b1) | 39,529 | 4,191 | 548 | 12,484 | -4.738 / -5.149 / +1.055 / +2.117 | 12.14 / 12.56 | 4,807 / 4,125 | +0.264 / +0.244 / +0.155 / +0.137 |
| refB_s2 (b1) | 40,490 | 4,187 | 548 | 12,582 | -4.964 / -5.415 / +1.174 / +2.049 | 12.37 / 12.82 | 4,482 / 3,843 | +0.301 / +0.275 / +0.165 / +0.148 |
| refB_s3 (b1) | 40,564 | 4,189 | 548 | 12,547 | -5.489 / -5.913 / +0.998 / +1.822 | 12.90 / 13.32 | 4,372 / 4,114 | +0.349 / +0.276 / +0.177 / +0.132 |
| cB1_s1..3 (b1, the bar on; section 22) | 40,517-40,675 | 4,186-4,188 | 548 | 12,633-12,673 | -5.16 to -5.33 / -5.64 to -5.75 | 12.57-12.74 / 13.04-13.16 | 4,450-6,135 | +0.12 or better |

All measured (each fit's own files). The chip's system clock (every path, slow 100 / -40): refT -5.192 / -4.588,
-3.725 / -3.638, -4.674 / -4.321 (u_geo leads on seeds 1 and 3); refB -4.738 / -5.149, -4.964 / -5.415, -5.489 / -5.913
(the CPU leads). No hold failure in the CPU at any corner in any of the six.

- **The reference: today's CPU's own worst path in this fit is 11.13-11.79 ns at slow 100 and 11.04-11.75 at -40
  (three seeds), so -3.7 to -4.4 ns at 135.** all1_s1's 11.24 at 140 sits inside that band.
- **b1 by the same fit: 12.14-12.90 / 12.56-13.32 ns, 0.36 to 1.54 ns behind today's seed for seed** (s100: +0.36,
  +1.24, +1.54; s-40: +0.81, +1.78, +2.24). Today's core is ahead at -40 by more, because b1's lead (the FP issue's
  issue cycle, below) carries more cell delay.
- **The bar.** Taking it off moved b1 by +0.59 / +0.19 / -0.32 ns at slow 100 against cB1 (one seed against one seed: inside
  the seeds' spread) and the chip by -988 / -185 / +11 ALM, the CPU by -166 / -91 / -86. So the bar costs about 90-170 ALM
  in the CPU and buys no slack that the seeds can show. refB_s1's chip figure (39,529) is the low one of six; s2 and s3
  are within 30 ALM of b1 with the bar on.
- **Today's chip with today's CPU is full** (4,191 of 4,191 LABs, 41,405-41,468 ALM); b1's chip is 860-1,940 ALM smaller.
- What leads. refT_s1: today's operand registers into its M-stage and D-cache (op_c -> m_rpx / m.rp / op_c, op_x -> the
  D-cache's ready, 7-8 levels, -4.27 to -4.38). refB_s1: the FP issue's issue cycle as section 22 found it (h.rd -> the
  single unit's r1_q, 12 levels, -4.738; h.rd -> the head's own registers, 8-9 levels, -3.71 to -4.08; o_p -> the single
  unit and the estimate pipe, -3.67 to -3.99), then rpl_ea_q -> lk_bat (-4.04) and wb_res -> W's single bit (14 levels,
  -3.88) (tools/grp.py on cpu_worst.txt).

**The CPU alone, b1 (a record; `cpu-ref/tools/afit.sh b1alone src/b1 fit`, every pin virtual, 7.407 ns, the double
unit's multi-clock lines, no bar):** see section 25's last table.

## 25. c1-c3 built: the issue side from registers, the store slot, the multiply's cycle (2026-12-03, night)

Files: rtl/frz/ipipe_c3.sv, rtl/frz/cf_fpx_c3.sv, rtl/frz/cf_fpu_units_c3.sv, rtl/frz/cf_fpu_fma_c3.sv (c1 and c2 frozen
beside them; c1 and c2 carry the xf bug below). Working copies rtl/ipipe_c.sv and rtl/cf_fpx_c.sv (= c3, ipipe_c.sv with
the MC3C plant added). rtl/cf_fpu_units.sv and rtl/cf_fpu_fma.sv are the c3 files in place: their changes sit behind
cf_fpu_units' parameter C1 (default 0 = b1's unit, checked: b1 with them, 24 programs SAME, out_sv's check silent) and an
unused port pair on cf_fpu_fma (x_sv / out_sv), so b1 and a1 still build from them. rtl/ipipe.sv and rtl/cf_fpx.sv are
untouched (f27, a1) because the old plant chain builds from them.

**What was built, against section 23's paper.**
- E1-E7 as written, with two changes found on the bench:
  - **pend_c stays** (section 22's area item "pend_c from the flushed writers' numbers" does not work here): the first
    form cleared the bits of the FP writers in EX, M1, M2 and WB at a flush, and the check against b1's pend_c fired on
    the first program (fpchk 16001): M2's valid is already 0 in exc_q's cycle while its writer (f18) is still pending.
    The valids fall a cycle ahead of the flush, so the stages cannot say which writers were dropped. A tracked form (a
    small FIFO of the unretired writers' numbers) costs what pend_c costs. Not built; b1's pend_c is kept.
  - **x1's numbers on an undo with no head** (found by c3's run, int 17003, through the check "xf against x1's
    fields"): the head taken back when the queue was empty leaves the push as x1, not the head register. c1 and c2 have
    the first form; c3 has the fix.
- "pend's decode shared": no form found that takes LUTs out (the set and clear decodes are 5 -> 32 each a bit already;
  the pipeline has no 32-bit decode of the FP numbers to share). Not built.
- fctiw / fctiwz out of the double unit: in (cf_fpu_units C1; CF_KEEPCTIW keeps them for the area measurement).
- **S, the store slot: built in a narrower form than section 23.3.** A store whose frS is pending issues if frS's
  result comes out of the units in one of the next three cycles (cf_fpx knows each unit op's FPR number and the units'
  schedule, due[4:1], a cycle ahead), VE = ZE = 0, and no other slotted store is in EX, M1 or M2. The word is taken from
  o_res as it comes; the store carries frc = 1 (a field stores never use) and takes the word as it moves from M2 into
  WB, at least three cycles after its issue, so the word is always in by then (checked in simulation). There is no wait
  in WB: section 23.3's form (S_DIV) would have to cover a slotted store that misses and posts (PSM writes wb_sd as it
  leaves S_FW), which is the D side's state machine. So the slot takes three cycles a store at most, only from a unit
  result, and the loads' W side is not slotted.
- M, the multiply's cycle: v71m's form with the class at 3, the record / OE form's CR0 and OV made in WB from
  registers loaded as the multiply moves into WB (its word's zero, mullwo's six group flags), as a divide's. BUS = 0
  keeps v89c's multiply (MC3 = BUS), so the tb75 BUS = 0 sets keep v89c's cycle counts.

**Proof of c3** (`tools/proof.sh c3 rtl/frz/ipipe_c3.sv 17001 rtl/frz/cf_fpx_c3.sv`, logs/proof_c3.txt; seeds 17001 on,
so gen.py's asv, fsw, bwp and slot blocks are all in).
- Differential bench, 1,300 programs: all, int, fpchk, pg, tlb 200 of 200 each, tlbs 100 of 100, tlbx 92 of 100, sys
  100 of 100: **1,292 compared to the end and identical.** The eight of tlbx (17007, 17010, 17027, 17031, 17045, 17052, 17076, 17083) are today's core stopping on its own
  assertion (ppc_core.sv 4753), each identical up to that instruction (their .cmp files: "ref (end)").
- tb75 (logs/full_c3.txt): BUS = 0 sets pass with v89c's cycle counts (MC3 = BUS keeps v89c's multiply there); the
  memory-port sets 51 of 52 (seed 14: the bench's order around a snooped write, as every version since f20), 16 of 16, 16 of 16 (evictions and snoops), ev / iev / ist 16 of 16.
- The checks in simulation (every register made a cycle ahead against b1's form of it in the cycle; xf against x1;
  out_sv against fpu_sgl_val; the slot's word in by M2 -> WB; the multiply's product against its operands in M2) are
  silent on every program of the round.
- Latency loops (diff/ulat.sh): u4 9, u8 17, u4s 9, u8s 17, u4a 33, u8a 57, g8 9, x4 9, r8 9, DTLB miss 36: b1's.
- FP and multiply loops (`cpu-ref/tools/flat.sh`, cycles for 8 ops a loop; today's / b1 / c3): fadds 40 / 56 / 56, fadd
  96 / 104 / 104, fmuls 40 / 56 / 56, fmadds 40 / 56 / 56, lfs then fadds 41 / 58 / 58, **fadds then stfs 65 / 65 / 56,
  fadd then stfd 121 / 121 / 104**, 8 independent fadds 9 / 9 / 9, lwz then add 25 / 33 / 33, **mullw then add 33 / 33 /
  41**. So the slot takes the store's wait off a dependent store entirely in a chain, and the multiply's cycle is one a
  dependent use, against today's as well as against b1 (cpu-rebuild NOTES 151 had today's multiply holding two cycles
  more; this loop does not show it).
- Planted faults (logs/plant.txt; 16 programs each, seeds 17001 on): the new ones CWT (a staying head does not take
  its FPR's write) 16 (fpchk) and 16 (all), CFS (a forward select made for the wrong candidate) 16 and 16, SLW (any
  result to come taken as frS's) 14 (all), SLB (a second slotted store let in) 16 (all), SLC (stfs's word not converted
  at the capture) 15 (all), MC3C (the multiply's class left at 2) 14 (int); carried onto c3: FBY 16, APD 16, BWW 16,
  ASV 16, FCR 16, FST 16, AQS 16 (fpchk), FSW 16 (all), BWP 16 (all; each program runs to the 300 s limit: the reader of the lost write never issues). SLW's first form (a result in the store's own
  cycle taken as one to come) was 0 of 16, and is unobservable by construction: a result in the store's own cycle is
  forwarded, so the store is not pending and the slot is not asked; replaced.
- **Replays** (runs/c3, runs/c3_135; logs/acct_c3_*): busy at 200 MHz Daytona 2 0.7748 against today's 0.6850 (+13.1 %;
  b1 +13.7), Sega Rally 2 0.5584 against 0.5043 (+10.7 %; b1 +11.9). As the board has it (new at 135, today's at 140):
  1.1498 against 0.9743 (b1 1.1527) and 0.8243 against 0.7155 (b1 0.8317). Real3D: Daytona 2 4 of 4 at 200 and 3 of 3 at
  135 / 140; Sega Rally 2 6 of 6 and 6 of 7 (its stream moves with speed: section 17).
- **The pieces apart** (`cpu-ref/tools/split.sh`, at 200 MHz, busy cycles a frame, Daytona 2 / Sega Rally 2):

| build | Daytona 2 | Sega Rally 2 | against b1 |
|---|---:|---:|---|
| b1 | 2,707,090 | 1,960,008 | |
| c3e = c3 with NOSLOT and MC2 (E1-E7 alone) | 2,707,090 | 1,960,008 | **identical to the cycle** |
| c3s = c3 with MC2 (E1-E7 and the slot) | 2,693,542 | 1,936,698 | -13,548 / -23,310 (-0.57 / -1.33 points of today's frame) |
| c3 (and the multiply's cycle) | 2,693,676 | 1,938,186 | the multiply +134 / +1,488 (+0.006 / +0.085 points) |

  The slot took 12,688 / 25,157 cycles out of "FP: store's frS not ready" (61,180 -> 48,492; 49,644 -> 24,487); the
  rest of that bucket is stores whose frS comes later than three cycles or from the W side, which this form does not
  slot. Section 23's estimate (-2.0 to -2.6 / -2.0 to -2.8) assumed the WB wait; the measured narrow form gives about a
  quarter / a half of it.

**b1's three plants without a catch (the handover's condition for building on b1).** gen.py has two directed blocks from
seed 16000 on (older seeds byte-identical, checked): fsw_blk (mtfsfi sets RN, then at once ops whose rounding differs
by mode; twice) and bwp_blk (a unit op, a run of nops drawn over the window, then six FP loads / moves, so a W write
meets the unit result on the port). b1 unplanted on them: fpchk 16001-16012 and all 16001-16011, 23 of 23 SAME.
- FSW 16 of 16 (fpchk, seeds 16001 on); BWP 16 of 16 (fpchk: every program runs to the 300 s limit, the reader of the
  lost write never issuing).
- **FKL is unobservable, measured:** a copy of b1 with a simulation-only counter (cpu-ref/meas/cf_fpx_b1_fkl.sv) built
  with FKL_BREAK, on 30 programs (sys, tlbs and all, seeds 16001-16010; cpu-ref/logs/fklm.txt): 10,494 exception flushes,
  1,336 of them with unit ops in flight. With the plant the retire point is left behind and walks past the killed ops one
  a cycle; the longest walk was 3 cycles, and the shortest time from a flush to the next unit op's retirement was 8
  cycles (the refetch). So the walk always ends before anything can retire through it, and the line FKL removes changes
  nothing a program can see. FKL 0 of 16 on fpchk agrees.
- b1 copied over nothing: rtl/cf_fpx.sv is still a1, because the old plant chain builds from it; c3 is built from
  rtl/frz/cf_fpx_c3.sv by file name.

**c3 in the chip** (cpu-ref/tools/reffit.sh rc3 SEED N src/c3; section 24's flow, the bar off; fits rc3_s1..3, s1 keeps
its database). Measured.

| fit | chip ALM | LABs | M10K | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | worst path s100 / s-40 | failing s100 / s-40 | CPU hold, four corners |
|---|---:|---:|---:|---:|---|---|---|---|
| rc3_s1 | 41,020 | 4,190 | 548 | 12,977 | -4.572 / -4.492 / +1.231 / +2.066 | 11.98 / 11.90 | 4,740 / 3,932 | +0.249 / +0.218 / +0.142 / +0.099 |
| rc3_s2 | 41,024 | 4,186 | 548 | 12,990 | -3.957 / -3.889 / +1.137 / +2.143 | 11.36 / 11.30 | 4,413 / 3,881 | +0.262 / +0.196 / +0.148 / +0.117 |
| rc3_s3 | 41,081 | 4,187 | 548 | 13,031 | -4.842 / -4.973 / +1.143 / +2.056 | 12.25 / 12.38 | 3,811 / 3,411 | +0.203 / +0.174 / +0.149 / +0.106 |
| refB (b1), s1..3 | 39,529 / 40,490 / 40,564 | | 548 | 12,484-12,582 | -4.738 / -4.964 / -5.489 at s100; -5.149 / -5.415 / -5.913 at -40 | 12.14-12.90 | | |
| refT (today's), s1..3 | 41,405-41,468 | 4,191 | 537 | 13,326-13,485 | -4.382 / -3.725 / -3.950; -4.338 / -3.638 / -3.673 | 11.13-11.79 | | |

- **Against b1 seed for seed: +0.17 / +1.01 / +0.65 ns at slow 100, +0.66 / +1.53 / +0.94 at -40.** Against today's:
  -0.19 / -0.23 / -0.89 at slow 100, -0.15 / -0.25 / -1.30 at -40 (behind by that much).
- **Area: the chip 41,020-41,081, over the 40,710 line by 310-371** (b1's s2 / s3 40,490 / 40,564: +534 / +517; the CPU
  +493 / +408 / +484). cf_fpx's own logic 946 ALM against b1's 643 (rc3_s1 against refB_s1): the head's operand
  registers, the selects and the slot. Section 23.5 estimated +330 to +510: measured +410 to +530 in the chip. fctiw out of
  the double unit is in this figure; the pend_c and decode items were not buildable (above). No offset found in this
  round; what is left on file: the double unit's adders shared (up to -470, a decision), ipipe's timing copies (a few
  hundred, each to be fitted out alone).
- What leads now (tools/grp.py on cpu_worst.txt): s1 fw_a -> the small unit in RR -> ms_sv_q (13 levels, -4.572), ms_fl_q
  (-3.85), ms_crc_q (-3.54); m2_v -> pn_* / cw_* / by_* (10-11 levels, -3.15 to -3.50: the slot's "busy" from the stages'
  valids -> fz -> the issue -> the head's load -> the selects' candidates); s3 h.fk -> pn_* (12 levels, -4.16 to -4.84:
  the same issue -> pending path); s2 the same families. The FP issue's issue-cycle families of b1 (h.rd / h.st -> r1_q,
  ra_q, dr_*) are gone from the first page on all three seeds.

## 26. c4: the small unit split at its test record, the selects with the issue last, the slot's busy as a register (2026-12-03)

Goal from here (the author, 2026-12-03 night): **timing closure, not today's core**: the complete CPU in the full chip at
135 MHz, nothing relaxed, setup >= 0 at both slow corners and hold >= +0.05 on at least one of seeds 1-3. refT is a
diagnostic. Each step: the worst family of the last fit, a zero-cycle form, the proof, seeds 1-3.

| family (rc3) | form (c4) | levels before -> after (counted) | ALM (estimate) |
|---|---|---|---|
| RR's choice -> the small unit -> ms_sv_q / ms_fl_q / ms_crc_q (13 / 11 / 10, -3.5 to -4.6) | ppc_fpu_misc split where its own PIPE option splits it: RR makes the test record (classes, the halves' magnitude compares) and the value fsel / fmr / fneg / fabs / fnabs start from, into registers at issue; EX joins the compare, makes the flags and the value from them, and W's single bit is made in EX before qm_c's write | RR: 13 -> about 5; EX: register -> join / value (2-3) -> crl_q / qm_c's write | about 0 (the same logic, registers move: +77 for the test record and value, -90 for ms_res_q / ms_fl_q / ms_crc_q / ms_sv_q) |
| m2_v / h.fk -> fz -> issue -> h_ld -> the selects' candidates -> pn_* / cw_* / by_* / fw_* (10-12, -3.2 to -4.8) | each select made for both candidates and chosen by h_ld last; the pending bits' issue set (p_set) joined last; the slot's busy a register (a count of slotted steps between their issue and their move into WB), not the stages' valids | the issue to those registers: 5-7 -> 1-2 | +10 to +20 |

- Zero cycles against c3, checked: 12 programs (fpchk, all, sys, seeds 17001-17004) with the same cycle count as c3 to the
  cycle, results SAME, every check silent. A first form of the busy register (set at a slotted issue, cleared when a
  slotted last step moved into WB) was slower than c3 (17002 fpchk +54 cycles): an stfd whose first step went slotted and
  whose second did not left it set. The count replaced it; a check holds it equal to the stages' form outside the two
  cycles around a flush.
- Proof round: tools/proof.sh c4 rtl/frz/ipipe_c4.sv 17001 rtl/frz/cf_fpx_c4.sv (logs/proof_c4.txt), running when this
  was written. Fits rc4_s1..3 (src cpu-ref/src/c4) launched behind it.

## 27. c4 in the chip, and the area ledger (2026-12-03, night)

**Proof of c4** (logs/proof_c4.txt): differential all, int, fpchk, pg, tlb 200 of 200, tlbs 100 of 100, tlbx 92 of 100
(the same eight seeds as c3, today's assertion), sys running when this was written (logs/big_c4.txt); tb75 as c3 (BUS = 0
sets at v89c's cycle counts, memory-port 51 / 16 / 16, ev / iev / ist 16); **replays to the cycle c3's** (2,693,676 /
1,938,186 busy cycles a frame at 200; 4 of 4 and 3 of 3 Real3D frames on Daytona 2). c4 is zero-cycle against c3.

**The chip** (rc4_s1..3, measured):

| fit | chip ALM | gap to 40,710 | LABs | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | against c3 (s100 / s-40) | failing s100 / s-40 | CPU hold, four corners |
|---|---:|---:|---:|---:|---|---|---|---|
| rc4_s1 | 41,028 | +318 | 4,191 | 12,952 | -4.101 / -4.258 / +1.485 / +2.277 | +0.47 / +0.23 | 3,954 / 3,411 | +0.249 / +0.171 / +0.137 / +0.082 |
| rc4_s2 | 40,939 | +229 | 4,186 | 12,957 | -3.734 / -4.081 / +1.362 / +2.327 | +0.22 / -0.19 | 3,945 / 3,408 | +0.244 / +0.113 / +0.140 / +0.079 |
| rc4_s3 | 41,021 | +311 | 4,185 | 12,973 | -4.096 / -4.042 / +0.760 / +1.827 | +0.75 / +0.93 | 4,300 / 3,731 | +0.253 / +0.096 / +0.133 / +0.056 |

- Better than c3 on five readings of six, worse on one (s2 at -40 by 0.19). Against today's (refT): +0.28 / -0.01 /
  -0.15 at slow 100 (seed 1 now ahead of today's seed 1), +0.08 / -0.44 / -0.37 at -40. Not closed: 3.7-4.3 ns short.
- What leads now (tools/grp.py):
  - s1: h.ld -> sw_a (10 levels, -4.10): the slot's "frS comes in the next three cycles" still takes the candidate
    through h_ld before its compares (c4 moved the other selects, not this one; the same form fixes it).
  - s2: ma_ph -> du_age (12 levels, -3.73), rpl_ea_q -> lk_bat (-3.51): TLBX's families (section 14).
  - s3: ex.inv_x -> lk_ea (2 levels, -4.10, 8 endpoints: a long route into the lookup's address register), the units'
    out_flags.wr -> mv_q (7 levels, -3.63, 71 endpoints: the forward's o_wr in the select of RR's choice into the small
    unit's value register) and -> s_l3 (-3.46).
  - On every seed: fw_a -> sd_q (the store word made in RR, 10 levels, -3.25 / -3.45), fw_a -> mv_q (-3.00 / -3.38),
    h.ld -> oc (the operand registers' load, 7 levels, -2.99), the tag RAM -> vt_q (-3.15 / -3.41).
- Next forms, on paper (none built): sw_a's compares made for both candidates with h_ld last (as c4's other selects);
  o_wr out of the operand choice's select (the result's write enable as a register beside the output register: wr is
  made in the units' last stage, so a bit of the output register, three-clock for the double unit); the store word's
  conversion (stfs) moved to EX from a registered RR choice, as c4 did for the small unit; then TLBX's families.

**Area ledger** (chip ALM, the gap to 40,710; measured unless marked):

| step | chip ALM (s1 / s2 / s3) | gap to 40,710 | the step |
|---|---|---|---|
| b1, the bar on (cB1) | 40,517 / 40,675 / 40,553 | -193 / -35 / -157 | |
| b1, the bar off (refB) | 39,529 / 40,490 / 40,564 | -1,181 / -220 / -146 | the bar off |
| c3 | 41,020 / 41,024 / 41,081 | +310 / +314 / +371 | +410 to +530 against b1 (s2 / s3: +534 / +517): E1-E7, the slot, the multiply's cycle |
| c4 | 41,028 / 40,939 / 41,021 | +318 / +229 / +311 | -85 to +8 against c3 |
| the rule: about 1,200 free at the end | 39,510 | | about 1,430-1,520 still to come out after closure |

## 28. c5: the forward's write enable a cycle ahead, the slot's compare and the pending selects with the issue last, fsel and stfs split into EX (2026-12-03, night)

**The line, written plainly** (section 27's last ledger row had it wrong: it took 1,200 off the line a second time).
The part has 41,910 ALM. **The line is 40,710 ALM: about 1,200 free**, the rule of 2026-12-03; c4's chip is 229-318
over it. **The expectation for the finished rebuild was 94-96 % full: 39,395-40,234 ALM**, 705-1,633 under c4's
figures. "39,510" and "1,430-1,520 still to come out" in section 27 are withdrawn.

Paper (c4's fits, tools/grp.py and the union of the three seeds' cpu_worst.txt). Each form is zero cycles: it moves
logic or makes a value a cycle ahead from the same inputs.

| family (rc4, worst of three seeds) | form (c5) | levels before -> after (counted) | ALM (estimate) |
|---|---|---|---|
| h.ld -> the issue -> h_ld -> ca -> the slot's three compares -> sw_a (10, -4.10, s1) | the compare made for both candidates (n_fa, ha_n), h_ld last (as c4 did for the other selects) | 10 -> h_ld + 1 (about 7) | +5 |
| out_flags.wr -> fo_a -> rr_a / rr_sa -> the route -> h_can -> fz -> the issue -> h.*, mv_q, oa / ob, fa_q, s_l*, pend (7-9, -3.0 to -3.6, about 400 endpoints on s3) | fwo_a / b / c: fw_* and the next result's write enable, a register; the units give that enable a cycle ahead (f_wr1 = out_flags.wr's own input: x_flags.wr, the fast units' output registers, or wr8 from the double unit's side data r6_q.sd) | the output register's flag leaves RR: rr_a 2 -> 1 LUT from registers, the issue one level less | +3 registers, +5 |
| fw_a -> RR's choice -> stfs's conversion -> sd_q (7-10, -3.45, 43) | stfs split at ppc_fpu_ldst's own PIPE point: its case, shift and 873 bit as registers at issue (frS's value is fa_q), the shift and the word's choice in EX into m1_sd | RR: 7-10 -> about 4; EX: fa_q -> shift (3) -> choice -> m1_sd's choice | -20 (sd_q's 32 registers go, 8 come) |
| fw_a -> frA's NaN / zero tests -> fsel's choice -> mv_q (7-8, -3.4, 130) | mv_q takes frC for fsel (frB otherwise) by the op alone; EX chooses between mv_q and fb_q with the test record's a_nan, a_zero, a_s (already registered) | RR: 7-8 -> 2-3; EX +1 into ms_res | 0 |
| u_c / o_p -> p_clr -> pend_pre (32 bits) -> [n_fa] -> pn_* (10, -3.2) | pend_pre's bit written out: the registered bit's 32-way read and the port's clear of that FPR side by side, the clear meeting the bit at the end | 10 -> about 7 | 0 to +10 |

Checks in simulation: fwo_* against fw_* && o_fl.wr every cycle with an FP head; the store word in two parts against
EX's one-part conversion (c1's check, kept); the small unit's value against ppc_fpu_misc from EX's operands (kept). Plants
(16 programs each, seeds 18001 on): FWO (the next result's write enable not taken), PNX (the port's clear not looked
at), SWC (the slot's compare made for the staying head whatever loads), FSL (fsel's frC not taken), FST (stfd's words
swapped, now in EX). Quartus 17 stopped with an internal error (VRFX, veriname_elab.cpp line 836) on the first form,
which had pnx / swc as functions reading the module's signals; with every input an argument it maps.

**c5's proof, as far as it has run** (logs/proof_c5.txt, seeds 18001 on): all, int, fpchk, pg, tlb 200 of 200; replays
to the cycle c4's (2,693,676 / 1,938,186 busy cycles a frame at 200; board-like 1.1498 / 0.8243 against today's 0.9743 /
0.7155); Daytona 2 Real3D 4 of 4 at 200 and 3 of 3 at 135 / 140. Quick check before it (tools/qchk.sh, new): 16
programs (fpchk, all, sys, int, 17001-17004) SAME and equal to c4 to the cycle, every check silent. Plants (logs/plant.txt):
PNX 16 (fpchk), FST 16 (all), FSL 16 (all); FWO 0 and SWC 1 of 16 on the old mixes, so gen.py has three directed
blocks from seed 19000 on (older seeds byte-identical, checked on 15001-18001): vez_blk (VE or ZE set, an invalid op or
a zero divide, its FPR read at once: FWO 16 of 16), swc_blk (a single op, a double op a cycle later, one to five integer
adds whose rA field names the single op's FPR, then a store of the double's FPR: SWC 16 of 16; the first form with the
double op first gave 0, the single op waits behind it and the double's result is then near), rc1_blk (the FPSCR cleared
with mtfsfi, an Rc = 1 op that raises an exception, mfcr: for c6's FPW). c5 unplanted on 19001-19008 (fpchk, all): 16
of 16 SAME.

### 28.1 c6 on paper (built and quick-checked while c5 fitted)

| family (rc4) | form (c6) | levels before -> after (counted) | ALM (estimate) |
|---|---|---|---|
| u_k / c_p -> c_t -> fpw_rdy -> dv_end -> run_n -> wb_res and the hold (10-11, -3.4, 79 endpoints) | fpw_rdy a register: the same test on the next cycle's state, from the state block's next values (u_v, u_k, c_p written out as uv_n, uk_n, cp_n; e_p, o_p, w_v as e_in, o_n, wb_cw) | the WB side's from a register: 11 -> about 6 | +10 to +20 |
| the route in the issue: h.fk -> fast_n (two levels an operand) -> rr_sgl -> h_can -> fz (in every issue family) | the decode's route bits in the uop (frt: always / may go when single / the operands it tests), one LUT an operand and one for the AND | rr_sgl 3 -> 2 | +5 (5 bits a uop: the queue MLAB, d, h) |
| wb_ea / ma_ph / wb_ma -> uxw -> age_new -> age_e -> du_age[age_e] -> compares -> du_age (12, -3.7) | both updates (a new entry at du_vic, a hit at lk_ue) made side by side, chosen by age_new / age_hit last | 12 -> about 7 | +5 |

Checks: fpw_q against the test in the cycle, every cycle; rr_sgl against fast_n of the op on every FP head; the ages by
candidates against the ages by age_e. Plants: FPW (the result's arrival not waited for: 0 of 16 on fpchk 19001 before
rc1_blk, 16 of 16 with it), FRT (frC's bit not tested), DAH (a hit does not age: the LRU changes only which entry a miss
replaces, so it shows in cycles, not results; observed with qchk against c5's cycles). Quick check: 18 programs (fpchk,
all, sys, int, tlb, pg, 17001-17003) SAME and equal to c4 to the cycle.

### 28.2 c5 in the chip (rc5_s1..3, measured) and its proof

| fit | chip ALM | gap to 40,710 | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | against c4 (s100 / s-40) | failing s100 / s-40 | CPU hold, four corners |
|---|---:|---:|---:|---|---|---|---|
| rc5_s1 | 41,175 | +465 | 13,115 | -3.442 / -3.623 / +1.423 / +2.363 | +0.66 / +0.64 | 4,064 / 3,379 | +0.370 / +0.191 / +0.179 / +0.110 |
| rc5_s2 | 41,231 | +521 | 13,177 | -3.765 / -3.645 / +1.231 / +2.234 | -0.03 / +0.44 | 3,760 / 3,292 | +0.254 / +0.208 / +0.178 / +0.106 |
| rc5_s3 | 41,217 | +507 | 13,141 | -3.614 / -3.733 / +1.522 / +2.584 | +0.48 / +0.31 | 3,670 / 3,116 | +0.255 / +0.144 / +0.147 / +0.103 |

Worst of three: s100 -4.101 -> -3.765, s-40 -4.258 -> -3.733. rc5_s2's chip has a hold
failure outside the CPU (-0.300 at slow 100; the CPU's own hold is +0.106 or better).
- **Area: the CPU +163 / +219 / +168 against c4, over the step's 150.** By entity (tools/ent2.py, new): the double
  unit +60 to +73, the rest of the units +17 to +51, cf_fpx's own +8 to +10, ipipe's own +34 to +100 (its RTL did not
  change: the store word's shift now sits in front of m1_sd, and the issue's copies). The cause I can name: f_wr1 took
  wr8 whole, and wr8 has the conversion's invalid (cvt_inv, from r7_q.cvt_big, the round's chain three clocks deep);
  in a one-clock path to fwo_* Quartus rebuilt that chain (rc5_s2: n2q -> fwo_*, 10-11 levels, -3.38). With C1 the
  double unit takes no fctiw, so the term is 0 there. Also ppc_fpu_ldst's PIPE copy of frS (64 registers) was not
  merged with fa_q (c5map: +10 registers net where -54 was expected), and fsel's choice in EX adds a 64-bit 2:1.
- Proof (logs/proof_c5.txt): differential 1,300 programs from 18001: all, int, fpchk, pg, tlb 200, tlbs and sys 100,
  tlbx 93 of 100; the seven are today's core stopping on its own assertion (ppc_core.sv 4753), each identical up to
  there (tools/dchk.sh, new). tb75 as c4 (BUS = 0 sets at v89c's cycle counts; 51 / 16 / 16; ev / iev / ist 16).
  Latency loops as c4 (u4 9, u8 17, u4a 33, u8a 57, DTLB miss 36). Replays to the cycle c4's; Daytona 2 Real3D 4 of 4
  and 3 of 3.
- What leads (tools/grp.py): s1 fwo_b -> the estimate pipe's first stage (ra_q, -3.44) and wb_ea -> du_age (-3.40);
  s2 by_b -> ra_q (-3.77), n2q -> fwo_* (-3.38); s3 wb_ea -> du_age (-3.61), then -2.7 to -2.8: rpl_ea_q -> lk_bat,
  fwo_c -> s_l3 (the issue), o_p -> sw_a (11 levels), e_p / wb_ma -> wb_res.

### 28.3 c6 as built (c5 + 28.1 + the area taken back + two more forms)
- f_wr1 without cvt_inv (wr8_nx: the side data's invalid and zero divide alone); a check in the unit that it equals
  wr8 on every double result (it fires if a conversion ever reaches the double unit).
- stfs's split written out in cf_fpx with fa_q as the value: RR's case, shift and 873 bit (8 registers), EX's shift.
- The estimate pipe from the double unit's operand registers (dr_b, dr_ctl, dr_tag), a cycle later, with one delay
  register less at its end (RDLY 2 -> 1): same latency. dr_* load in every cycle no double op holds them, and a fast
  op's issue implies that (a check). Takes RR's choice out of the pipe's first stage and drops its own 64-bit input.
- The slot's compare by numbers: each unit op's FPR against the two candidates (8 x 2 compares from registers), then
  read at the three numbers to come, so the numbers' adds and the compares run side by side (check against c5's form).
- c6map: 11,545 registers (c5 11,743). Quick check: 18 programs equal to c4 to the cycle, every check silent.
- Plants: FPW, FRT, STC (stfs's exponent bits one place off), SWM (the fourth cycle's result left out of the slot's
  compare), RQD (the estimate pipe given frA's register), DAH (tlb / tlbs: 7 of 8 programs change in cycles, results
  the same: the LRU only moves which entry a miss replaces).
- c6's plants (logs/plant.txt, fpchk 19001 on): FPW 16, FRT 16, STC 16, RQD 16 of 16; SWM 0 of 16 in results and 16 of
  16 in cycles (qchk against c4: leaving the fourth cycle out only loses a slot, the store then waits as before).

### 28.4 c7a (built while c6 fitted): EX's FP registers load when EX is free
fa_q, fb_q, fc_q (simulation), the small unit's test record and value (mt_q, mv_q), the FPSCR instruction's (fs_new_q,
fs_cr1_q, fs_crf_q) and stfs's case (st_*) load at every edge where EX is free (empty, or its uop leaving: !ex_v ||
ex_go, registers through one LUT), not on the issue. They take RR's values at the uop's issue edge and keep them while EX
holds it, as before; at other free edges they take the head's values, which nothing reads (EX is empty after). An undo
reloads them at the uop's issue again. So the issue (fz -> issue, the head's FP selects and the route) leaves about 200
enables (rc4_s3: out_flags.wr -> ... -> fa_q 71, fb_q 63, mv_q 71). Zero area. Quick check 16 programs equal to c4 to
the cycle, the EX checks (small unit, FPSCR instruction, store word against EX's one-part forms) silent. Plant EXE
(loaded while EX holds its uop) 16 of 16 (fpchk 19001).

### 28.5 c6 in the chip (rc6_s1..3, measured)

| fit | chip ALM | gap to 40,710 | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | against c5 (s100 / s-40) | failing s100 / s-40 | CPU hold, four corners |
|---|---:|---:|---:|---|---|---|---|
| rc6_s1 | 41,156 | +446 | 13,054 | -3.360 / -3.848 / +1.553 / +2.514 | +0.08 / -0.23 | 3,962 / 3,635 | +0.359 / +0.244 / +0.178 / +0.116 |
| rc6_s2 | 41,116 | +406 | 13,059 | -3.366 / -3.753 / +1.537 / +2.412 | +0.40 / -0.11 | 4,004 / 3,318 | +0.255 / +0.161 / +0.144 / +0.101 |
| rc6_s3 | 41,160 | +450 | 13,114 | -3.219 / -3.257 / +1.518 / +2.478 | +0.40 / +0.48 | 3,991 / 3,348 | +0.337 / +0.196 / +0.177 / +0.124 |

- Worst of three: s100 -3.765 -> -3.366, s-40 -3.733 -> -3.848 (seed 1's -40 worse). The CPU +102 / +102 / +141 against
  c4 (c5 was +163 / +219 / +168): the fixes of 28.3 took 26-117 back.
- Node by node (tools/paths.tcl, new; rc6_s1 kept): rpl_ea_q -> ram_s (Add52 + Add50, the replay's choice and the low
  add with the +4 of a double's second word) -> eah (Add53) -> the run's lowest bit -> bh_n (two LUTs) -> lk_bat: three
  carry chains, about 4.5 ns in them (rc6_s1 -3.36, rc6_s2 op_ya -> lk_bat -3.37). m2_v -> m2_ud -> the issue -> uk_n ->
  fpw_q (-3.06): the issue in fpw_q's next state. out_flags_sv -> rr_sa -> rr_sgl -> fz -> the issue -> s_l1 (-2.86: the
  route). ex_v -> ex_upend -> h_can -> fz -> issue_dk -> h_ld -> oc's enable (1.7 ns of route into 64 enables, -2.66).
  lk_bn -> lk_pau -> m2_oka (-2.85, 2.8 ns of route out of lk_bn). wb_res -> lfs's count and shift -> w_val (-2.79).
- Proof of c6 (logs/proof_c6.txt, seeds 19001 on, so vez, swc and rc1 blocks are in): all, int, fpchk, pg, tlb 200,
  tlbs 100, tlbx 96 of 100 (the four today's assertion, tools/dchk.sh); replays to the cycle c4's; Daytona 2 Real3D 4 of
  4 and 3 of 3. (sys, tb75 and the loops: below when done.)

### 28.6 c7 (built; fits rc7_s1..3 launched)
c6 + 28.4 (EX's FP registers on EX free) + the following, each zero cycles, each with its check:
- The head's FP hazard decode as uop bits (fzd: the FPRs read, writes an FPR, FPSCR sync, compare, unit, divider,
  fctiw, frsp), made in fpdec; fz, h_can, h_cvt and EX's ex_unit read them. Check against k_* of the head. Plant FZD
  (the divider's ops not unit ops).
- fpw_q's next state without RR's sends (the issue): read only while an Rc = 1 arithmetic op waits in WB, when nothing
  issues; the check now holds it equal while rca_on has stood two cycles.
- The DBATs' compare with the low add's carry chosen last (eh0 / eh1 / eh2: the page add for carry 0, 1, 2 from EX's
  registers; each BAT's run-lowest bit tested on all three; ram_s[13:12] picks). +2 adders of 20 bits and the low-bit
  tests (estimate +30 to +45 ALM). The ipipe check (bhs against bat_match of the real EA) holds it. Plant BCS (the carry
  not taken) 16 of 16 on tlb 19001 with that check left out for the plant, through a new gen.py block (from seed 19000,
  pmap mixes): a base 16-28 bytes under a BAT block's end (0x1FFF0, 0x181FFF0, 0x183FFF0) and a displacement that carries
  into the next block. Older seeds byte-identical (checked 17001, 18001 on tlb and tlbx).
- c7map: 11,696 registers (c6 11,545). Quick checks equal to c4 to the cycle (16 + 15 programs), c7 unplanted on the new
  block's seeds (tlb, tlbs, tlbx 19001-19004) 12 of 12 SAME.

### 28.7 c7 in the chip (rc7_s1..3, measured) and its proof

| fit | chip ALM | gap to 40,710 | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | against c6 (s100 / s-40) | failing s100 / s-40 | CPU hold, four corners |
|---|---:|---:|---:|---|---|---|---|
| rc7_s1 | 41,217 | +507 | 13,168 | -2.752 / -2.549 / +1.776 / +2.707 | +0.61 / +1.30 | 3,466 / 2,961 | +0.267 / +0.185 / +0.144 / +0.123 |
| rc7_s2 | 41,228 | +518 | 13,205 | -3.244 / -3.009 / +1.427 / +2.356 | +0.12 / +0.74 | 4,085 / 3,376 | +0.364 / +0.159 / +0.177 / +0.121 |
| rc7_s3 | 41,162 | +452 | 13,120 | -3.228 / -3.171 / +1.430 / +2.337 | -0.01 / +0.09 | 4,005 / 3,377 | +0.230 / +0.254 / +0.155 / +0.123 |

- Worst of three: s100 -3.366 -> -3.244, s-40 -3.848 -> -3.171. Chip +2 to +112 against c6; the CPU +147 to +248 against
  c4 (ipipe's own logic 6,020 -> 6,257 on seed 1, the biggest part of it).
- Proof (logs/proof_c7.txt, seeds 20001 on): all, int, fpchk, pg, tlb 200, tlbs and sys 100, tlbx 93 (the seven today's
  assertion, identical to its end); tb75 51 / 16 / 16 and the BUS = 0 sets at v89c's counts; loops as c4; replays to
  the cycle c4's; Daytona 2 Real3D 4 of 4 and 3 of 3. Plants FZD 16 (every program runs to the limit: divides sent with
  the divider busy hang), BCS 16, EXE 16.
- What leads: s1 d_run -> m2_dw -> rp_p -> rp_go -> rp_on_q (-2.75), wb_ma -> wb_sl -> wb_res (-2.73, the misaligned
  split's word), dm_req -> uc_end -> sh_n -> run_c (-2.54), r_p -> fp_idle -> fz -> issue_ek -> h.* (-2.48); s2 w_sv ->
  the route -> fz -> the issue -> qm_ne (-3.24), w_val -> rr_a -> the NaN tests -> mt_q (-3.23), h.fk -> fz -> h_ld -> oc
  (-3.09), op_xc -> lk_bn / lk_bat (-3.07 / -2.98); s3 m2_ist -> m2_ud -> the issue -> rdl (-3.23, 40), x_c1 -> wb_hit,
  wb_sd -> pf_pg / pf_pa, out_res -> the slot's stfs -> wb_sd (-2.89, 10 levels). Routing is 55-65 % of every lead path
  (1.5-1.9 ns hops), LABs 4,189-4,191 of 4,191.

### 28.8 c8 (fits rc8_s1..3 launched)
c7 + two forms in cf_fpx: rdl[a_i] written whenever a number is free (not on the send; check: every number in flight
holds its sent op's FPR; plant RDL 16 of 16), and a free number's u_k / u_c cleared whenever it is free, only u_v and
a_p waiting on the send (plant UKC). Zero area. Quick check 16 programs equal to c4 to the cycle. Proof from 21001.
Rule from here: when the chip reaches about 41,300, an area pass comes first, zero cycles (logic the new forms made
redundant, copies, b1 / a1 leftovers in cf_fpx, arrays that can go to MLABs within the M10K / MLAB budget), each measured
at map, proved and fitted with the next timing step.

### 28.9 c8 in the chip (rc8_s1..3, measured)

| fit | chip ALM | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | against c7 (s100 / s-40) | failing s100 / s-40 | CPU hold, four corners |
|---|---:|---:|---|---|---|---|
| rc8_s1 | 41,236 | 13,226 | -3.189 / -3.399 / +1.465 / +2.416 | -0.44 / -0.85 | 3,317 / 2,735 | +0.360 / +0.204 / +0.177 / +0.114 |
| rc8_s2 | 41,147 | 13,221 | -3.419 / -3.474 / +1.365 / +2.470 | -0.18 / -0.47 | 3,733 / 3,036 | +0.286 / +0.150 / +0.152 / +0.090 |
| rc8_s3 | 41,233 | 13,231 | -3.076 / -3.114 / +1.827 / +2.673 | +0.15 / +0.06 | 2,731 / 2,380 | +0.259 / +0.184 / +0.148 / +0.132 |

- **Worse than c7 on the three-seed worst** (-3.419 / -3.474 against -3.244 / -3.171): the first fit without
  improvement. c8's RTL is zero area; the CPU's +16 to +111 is the placement's spread. The BAT lookup (op_yc / op_xc ->
  lk_bat / lk_bn / lk_any) leads on every seed (-2.9 to -3.4), as it has on three fits running.
- Plants: RDL 16, UKC 16 of 16 (fpchk 19001).

### 28.10 The BAT lookup: why it is deeper than v89c's and today's, and c9's form
- **v89c** had no BAT compare in EX's lookup at all: the DBATs were compared in the walk (S_TA) from wb_ea, a register,
  after a micro-TLB miss, and the outcome went into the micro-TLB. Nothing in EX's chain; the cost was a walk for a
  BAT page's first touch and after every flush (section 11).
- **Today's core** compares the DBATs in EX: dbat_hit's carry-free test for every unmasked bit but a run's lowest,
  that bit from one 32-bit sum (ea_x), the + 4 of a double's second word folded into op_c at its register (ppc_core's
  "Fix B"), and the whole compare laid out by hand with keep wires (db_cf, db_ml, db_ag -> db_a; db_bp -> db_b), so
  the hit is two LUTs behind the bit tests. The replay does not share it.
- **TLBX (f23 to c8)** took today's compare but not its layout: (1) the low add ram_s is a three-input sum (ra_x + ra_y
  + cin + 4 a double's second word) with the replay's rpl_ea_q through a mux on its inputs, and the page add eah chains
  behind it, so the run's lowest bit sat behind three carry chains (rc6_s1, node by node: Add52 -> Add50 -> Add53,
  about 4.5 ns in the chains); (2) no keep layout, so the bit tests, the run masks, the AND and the valid bit are merged
  as Quartus likes (bh_n two or three LUTs); (3) bh_n = rp_on_q ? bhr : bhs, then |bh_n (lk_bat), the priority (lk_bn),
  lk_bm and lk_any all from it, behind ram_en. c7's carry-select (eh0 / eh1 / eh2 on 20 bits) took the low add out of
  the middle, but Quartus built eh1 and eh2 as (x + y) + c, two chains again (rc8_s1: op_yc -> Add53 -> Add56 -> the
  lowest bit, -3.19).
- **c9 = section 14's form (a)**: EA[31:17] made twice from EX's registers, x + y and x + y + 1 (15 bits, one chain each:
  the + 1 by a 1 on both operands' low ends), each compared whole under BL as bat_match does, the carry into bit 17
  (the low add's top bits through bits 12-16) choosing last. A carry of 2 into bit 17 comes only with ram_s[13], whose
  lookup is replayed (lk_c2), as the existing check already assumes. No carry-free tests are left; the replay's EA
  stays out of both sums. Plant BCS (the carry not taken) 16 of 16 (tlb 19001).
- **Section 14's form 2** (lk_bat -> m2_oka): the BAT's page base (BRPN under ~BL) and BL as lookup registers (lk_bpb,
  lk_bms), from bhs's priority (or bhr's for a replay), so M1's page for a BAT is one LUT; and M1's EA page bits from a
  copy of lk_ea of their own (lk_eap, dont_merge: rc8_s1 lk_ea -> lk_pau had 5.06 ns of route in one hop). Check in M1:
  the registers against the BAT by number. Plant BPB: the first form (EA bits not masked) is invisible with identity
  BATs (0 of 16 on tlb and on all even with DBAT2 remapped, since BRPN's bits cover BEPI's there); the plant is now
  "the EA's bits under BL not taken". gen.py from seed 19000 (not pmap mixes): DBAT2 maps EA 16-24 MiB to PA 24-32 MiB.
- **Section 14's form 6 side**: each DTLB way's three compares ANDed into one register (x_c0 / x_c1), one level less
  on x_c* -> u_h* -> t_hit4 -> wb_hit / sh_q (-2.8 to -3.2 on rc6-rc8).
- **The area pass (c9)**: mv_q folded into fa_q (fsel's frC rides in fa_q, whose other readers are not fsel), 64
  registers out; p_set from the decode's bit. Priced at map (area/vq.py, c4 against c9): cf_fpx's own logic 1,624 LUTs /
  868 registers -> 1,611 / 783; ipipe's own 9,344 / 6,537 -> 9,499 / 6,619 (+155 LUTs: the store word's shift now in
  front of m1_sd +100, the BAT and translation forms +48 LUTs +38 registers, the decode's fzd / frt +61 LUTs +29
  registers). c9map 11,672 registers (c8 11,696).
- c9 quick checks: 24 + 18 programs equal to c4 to the cycle, every check silent; c9 unplanted on 19001-19004 (all,
  with the remapped DBAT2) SAME. Fits rc9_s1..3 and the proof from 22001 launched together.

### 28.11 c9 in the chip (rc9_s1..3, measured): form 2 was a mistake; c10

| fit | chip ALM | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | failing s100 / s-40 | CPU hold, four corners |
|---|---:|---:|---|---|---|
| rc9_s1 | 41,164 | 13,110 | -3.894 / -3.905 / +1.176 / +2.266 | 4,031 / 3,345 | +0.348 / +0.220 / +0.174 / +0.130 |
| rc9_s2 | 41,053 | 13,021 | -3.283 / -3.103 / +1.306 / +2.385 | 3,671 / 3,203 | +0.272 / +0.131 / +0.145 / +0.108 |
| rc9_s3 | 41,148 | 13,093 | -3.527 / -3.855 / +1.498 / +2.421 | 3,473 / 2,900 | +0.241 / +0.157 / +0.131 / +0.085 |

- **The second fit running without improvement** (worst -3.894 / -3.905; c8 -3.419 / -3.474). One form did it: lk_bpb /
  lk_bms (section 14's form 2 as I built it, the BAT's page base chosen by the hit's priority as the lookup loads) lead
  all three seeds (op_xc / op_yc / rp_on_q -> lk_bpb, -3.28 to -3.89). The compare's own form (a) works: op_xc ->
  lk_bat is -3.12 on s1 and out of the first six on s2 / s3 (node by node, s1: the 15-bit add, then bhs four LUTs, the
  replay's bh_n two, the OR two).
- The chip went down 72-94 ALM against c8 (mv_q's 64 registers out). c9's proof from 22001: logs/proof_c9.txt.
- **c10** (method change: the bad form out, then the union of families): lk_bpb / lk_bms removed (M1 keeps its own copy
  of the lookup's page, lk_eap); lk_bat and lk_bn made on each compare set (bh0, bh1, bhr) with the replay and the carry
  chosen last; SPRG0-3 in two MLABs (EX's and M1's read port), written as sprg_q was, with the registers kept for
  simulation as the reference (check every cycle). c10map 11,518 registers (c9 11,672). Quick checks equal to c4 to
  the cycle; plants BPB 16 (all 19001), SGW 16 (sys 17001: the index not turned). Fits rc10_s1..3 and the proof from
  23001 launched together.
- The union of families below -2.8 on rc9 once lk_bpb is set aside, for the next step: the issue -> p_set -> pend (fwo_a
  / by_b, -2.96 to -3.20, 29 endpoints); qm_ne -> the next head's FPR MLAB read -> ob / os_b / pn_b (-2.84 to -3.16, 64);
  fwo_b -> RR's choice -> the double unit's pre-count dr_kb (-3.13); the conversion port's Add4 -> out_flags.fprf (14
  levels, -2.85); w_sv -> the route -> fz -> the issue -> h.crf (-2.81); msr_q -> flq (-2.73).
- c9's proof (logs/proof_c9.txt, from 22001): all, int, fpchk, pg, tlb 200; tlbs 100; tlbx 87 (the thirteen today's
  assertion, identical to its end); sys 99 of 100: **sys 22065 never halts on either core** (20,000,000 cycles each,
  NO HALT), every list identical as far as the new core ran (its first difference is "new (end)" in all 34 lists). Not
  a fault. But the new core ran 5,673,197 instructions in those cycles against today's 7,619,658, with 660,368 bus beats
  against 359,380: a loop where the new core is about 26 % slower and moves 1.8 times the data. Not chased; it is the D
  side's (fill length / write-validate are held decisions). Worth a look with the profile counters.

### 28.12 c10 in the chip (rc10_s1..3, measured)

| fit | chip ALM | gap to 40,710 | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | failing s100 / s-40 | CPU hold, four corners |
|---|---:|---:|---:|---|---|---|
| rc10_s1 | 41,276 | +566 | 13,165 | -2.907 / -2.974 / +1.382 / +2.397 | 3,330 / 2,841 | +0.263 / +0.088 / +0.149 / +0.106 |
| rc10_s2 | 41,166 | +456 | 13,127 | -2.728 / -2.657 / +1.644 / +2.660 | 2,873 / 2,427 | +0.302 / +0.211 / +0.178 / +0.089 |
| rc10_s3 | 41,237 | +527 | 13,155 | -2.814 / -2.828 / +1.447 / +2.458 | 2,976 / 2,534 | +0.193 / +0.154 / +0.139 / +0.092 |

- **Three-seed worst -2.907 / -2.974, the best so far** (c7 -3.244 / -3.171, c9 -3.894 / -3.905): taking form 2 out and
  choosing the BAT's OR and priority last moved every seed. The BAT lookup is out of the first eight on all three.
- **The chip is at the cap** (41,166-41,276; seed 1 is 24 under 41,300). By the rule, an area pass comes before more
  timing steps.
- Proof so far (logs/proof_c10.txt, from 23001): all, int, fpchk, pg, tlb 200; tlbs 100; tlbx 94 (the six today's
  assertion); sys 99 of 100: sys 23042 never halts on either core (NO HALT both, every list identical as far as the new
  core ran; new 4,797,107 instructions against today's 6,723,579 in the same 20,000,000 cycles: the same slow loop as
  22065); replays to the cycle c4's; Daytona 2 Real3D 4 of 4 and 3 of 3; loops as c4. tb75 was still running.
- What leads now: the issue into the scoreboard and pend (a_p / ex.fp / m2_hwb / m2_wok -> fz / the issue -> s_l*,
  pend: -2.58 to -2.91, 30-plus endpoints), the walk's PTE word into the prefill (wb_sd -> pf_pg / pf_pa / pf_at,
  -2.69 to -2.81: section 14's form 1 neighbourhood), the slot's capture (out_res -> stfs -> wb_sd, -2.89, 9 levels), wb_ea
  -> du_age (-2.55 to -2.66), qm_ne -> ob (-2.70), w_sv -> oa (-2.61).

**Next, in order:** (1) the area pass at the cap: candidates measured at map, none built: fs_new_q's 40 registers by
moving the FPSCR instruction's unit to EX (timing risk on qm_c's write), the store word's shift (about 100 LUTs in front
of m1_sd: could share the slot's o_stfs), the decode bits' h-load muxes; (2) the issue into pend: the set joined at the
register as c4 did for pn_* (pend <= pend_pre | (p_set ? onehot : 0) with the one-hot made from h.rd ahead); (3) the
prefill from wb_sd (section 14 form 1's neighbourhood: the walk's fields a cycle ahead); (4) the slot's capture with
stfs's case made from the units' next result where it is a register (the fast port's x_res).

**The plant run ended (2026-12-04; logs/plant_b1.out).** tlbx / all, of 16: BEO 16 / 16, BKP 16 / 16, FKA 16 / 12, BWW 16 /
16, **BWP 16 / 16** (so it is caught where W and a unit result can meet), APD 16 / 16, **FKL 0 / 0** (and 0 on fpchk).
- FKL (the retire point not moved to a_p in a flush) is caught nowhere. My reading, not established: in b1 the line
  may be redundant, because the retire point passes a flushed op by itself, one a cycle, and a retirement skips one.
  Either show that with a check (c_p reaches a_p before the next unit op retires, in every run) and take the line
  out, or find the program that needs it. Until then it has no proof.
- FSW on `all` is still not run.
- **Open plants: FSW (to run on all) and FKL. rtl/cf_fpx.sv stays a1 until both are settled.**

## 29. c10's proof closed; the bus traffic of 28.9 measured; c11: the area items and the union of families (2026-12-04, night)

### 29.1 c10's proof, and the two programs that never halt
- c10's round is complete (logs/proof_c10.txt): tb75 as c9 (the BUS = 0 sets at v89c's cycle counts; _bus 51 of 52, the one
  being set 2 seed 2, identical in c9's run; _busl 16, _busev 16); tlbx's six all today's assertion and identical to its
  end (tools/dchk.sh); loops as c4; replays to the cycle c4's. rtl/ipipe.sv and rtl/cf_fpx.sv are now c10 (the old plant
  chain has ended; f27 / a1 stay as rtl/frz/ipipe_f27.sv, cf_fpx_a1.sv).
- **sys 22065 and 23042 never halt on either core, and the cause is the generator, not a core.** Both have, in the k = 10
  system block, `lwarx rD,r28,rB` then `stwcx. rD,r28,rB` with rD = rB (gr() drew the same register twice): the lwarx
  overwrites the index, the stwcx. goes to r28 + the loaded word, outside every BAT, and takes a DSI. In the mixes
  without page mapping there is no DSI handler: 0xFFF00300 is the middle of the reset stub (its lfd run), so the DSI
  runs the stub's tail (FP unavailable first, then the lfds), rfi goes to 0x1000 and the program starts again, forever.
  Read from the traces: 22065 at 0x2C88 (rD = rB = r5), 23042 at 0x29B0 (r23); every pass runs 3,137 instructions on
  both cores, the same instructions in the same order; today's core makes 2,143 passes in the 20 M cycles, mine 1,529.
  gen.py from seed 25000 on draws the index again when it equals rD (older seeds byte-identical: 23042 checked).
- **Why mine is slower in that loop (28.9's question).** Measured with a bus log (diff/dtb.cpp, env BUSLOG: every port
  transaction at its start) over the same 700,000 instructions of 23042: line fills in RAM 11,301 against today's 3,661,
  cast-outs 7,919 against 5,132, single reads in cacheable RAM 3,124 + 2,230 (W region) against 0, single writes in RAM
  1,784 against 0. The singles are the misaligned split of section 8 (section 8: "today's core does them inside its
  cache; mine is slower per access"): each split throws the line out and reads or writes the words alone, and the line
  is filled again on the next access. The sys mix puts a misaligned integer access in one block in five of its system
  blocks (COVMA 44,360 in 4.8 M instructions, 29 a pass); the pass costs 13,080 cycles against 9,333, about 130 cycles
  a split more than today's. It is the decided simplicity of the split, not a fault, and it matters only where misaligned
  accesses are common.

### 29.2 Bus traffic on the replays (28.9, measured)
Bus log in the replay bench (rep/tb_cpurep.cpp `--buslog FILE`; with -DBUSLOG_NEW and rep/pub_bl.vlt the new core's
transactions carry WB's store bit, the split bit and the D state). obj/rep_c10bl (c10 at 200), obj/rep_refbl (today's
at 200), runs/bl/{d2,sr2}_{new,ref}.bus; a transaction a line: frame, cycle, kind (0 line read, 1 cast-out, 2 single
read, 3 single write), address, side. Per frame (frames 1-4 / 1-6), a line = 8 beats:

| | Daytona 2 today | Daytona 2 c10 | Sega Rally 2 today | Sega Rally 2 c10 |
|---|---:|---:|---:|---:|
| beats a frame | 178,864 | 191,418 (+7.0 %) | 113,387 | 129,230 (+14.0 %) |
| D line fills | 10,283 | 12,750 | 5,846 | 7,547 |
| ... started by a store miss in WB | 0 | 2,138 | 0 | 1,451 |
| ... the rest | 10,283 | 10,612 (+3.2 %) | 5,846 | 6,096 (+4.3 %) |
| cast-outs | 4,359 | 4,687 (+7.5 %) | 3,875 | 4,204 (+8.5 %) |
| I line fills | 7,524 | 6,297 | 3,058 | 3,235 |
| single accesses in RAM (the split) | 0 | 12 | 0 | 0 |
| single accesses to I/O | 1,538 | 1,538 | 11,151 | 9,345 |

- **The cause: store misses that fill.** 87 % (Daytona 2) and 85 % (Sega Rally 2) of the extra D fills start with a
  store miss in WB. Today's core allocates such a line without reading it (write-validate); mine reads the line (the
  posted store of section 17 no longer waits for its word, but the line still comes over the bus). That is 17,100 and
  11,600 beats a frame. Write-validate is a held decision; this is its measured weight, not a new fault.
- What is left: +330 fills and +330 cast-outs a frame on both games (+3-8 %), not split out further (the split is 12
  singles a frame on Daytona 2 and none on Sega Rally 2, so it is not that). Sega Rally 2's fewer I/O singles are the
  game's polling loop running fewer times on the slower core.
- **Cycle cost** (c10's accounting against today's at 200, cycles a frame): Daytona 2 "line being filled" 48,423 (2.0 % of
  today's busy frame; today's has no such wait) and the D miss path +28,520 (1.2 %); Sega Rally 2 the D miss path +71,984
  (4.1 %) and "line being filled" 17,350 (1.0 %). Write-validate would take most of these: about 3.2 % on Daytona 2 and
  5.1 % on Sega Rally 2 at most, as an upper bound (the remaining +330 fills sit in the same buckets).

### 29.3 c11: the area items and the union of families below -2.5 on rc10 (built, quick-checked, fitted, in proof)
The union over rc10_s1..3 of every CPU family worse than -2.5 (tools/uni.py, new: source -> destination register, the
worst on each seed): fifteen families in seven groups. Node by node on rc10_s1 (tools/paths2.tcl, new: paths.tcl that
reports a pair it cannot match instead of stopping; names are matched whole, brackets as they are).

| family (rc10, worst of three) | path read node by node | form (c11), zero cycles | check / plant |
|---|---|---|---|
| a_p / ex.fp -> the issue -> s_l1 / s_l3 (-2.91, 9 levels) | a_p -> u_full -> fp_idle -> fz -> issue -> st (the issue's choice of state) -> s_l1 -> s_l3 three LUTs: **five LUTs behind the issue** | every slot register (s_st, s_cl, s_nr, s_l1-3, s_ex ... s_gn) from two next values made beside the issue (sb_i with it, sb_n without; the undo first in both), the issue choosing last | SBI (s_l3 with the issue ORed with the no-issue one) 16 of 16 |
| m2_hwb / m2_wok / ex.fp -> pend (-2.87) | m2_hwb -> hn01 -> m2_bl -> m2_bad -> m2_ud -> p_set -> (1.93 ns) the decode of h.rd -> pend_nx | the FPR's one-hot from the head's registers (p_oh, kept), pend_nx = pend_pre or (iss and p_oh): iss one LUT from pend | check against p_set's form; FPD (a load's FPR not pending, now through p_oh) 16 of 16 |
| wb_sd -> pf_pg / pf_pa / pf_at / pf_pr / pf_iw (-2.44 to -2.81) | wb_sd -> (2.55 ns) cw_y's mtsrin choice -> the page compare (4 LUTs) -> (1.96 ns) the prefill's enable | the compare and the page from wb_y (tlbld's rB): cw_y's other choice is mtsrin's, never a tlbld's | check cw_tld -> cw_y == wb_y every cycle; PFY below |
| out_res -> stfs -> wb_sd (-2.89, 9 levels) | out_res -> stfs's exponent tests (3 LUTs) -> the case -> (1.64 ns) the slot's word -> wb_sd (2 LUTs) | stfs's case, shift and 873 bit for out_res made beside it in the units' output register (out_flags_stm, under the SDC's multi-clock set for out_flags*), so the slot's word is the shift and the choice only | check against ppc_fpu_ldst of o_res; STM below |
| qm_ne -> ob (-2.70) | qm_ne -> n_f (2 LUTs) -> (2.97 ns) the FPR file MLAB's read address -> (1.96 ns) ob | n_f with qm_ne chosen last (n_f0 / n_f1) | NFQ (the next step's numbers not taken while x1 waits) 16 of 16 |
| wb_ea -> du_age / du_pa / du_w* (-2.66) | wb_ea -> the add wb_ea + 4 (ma_ea, the split's phase 1; a 12-bit carry chain) -> uxw's page compare -> du_age's enable | the next word's address a register (ma4_q, loaded with wb_ea from m2_ea + 4): ma_ea a choice of two registers | check ma4_q = wb_ea + 4; MA4 (+4 only from an odd word) 16 of 16 |
| w_sv -> the route -> the issue -> oa (-2.61, s3 only; s1 -0.62) | w_sv -> rr_sgl -> issue_dk -> h_ld -> oa's enable (1.28 ns) | not in c11 (placement: -0.62 on seed 1) | |

Area item (28.12's list): **the FPSCR instruction made in EX** (ppc_fpu_fpscr from EX's uop, fb_q and the FPSCR, beside
the small unit, which is already in EX): fs_new_q, fs_cr1_q, fs_crf_q's 40 registers go; RR's form stays in simulation
for the check (equal on every FPSCR instruction since c1, and through c11's runs). FSX below.

c11 = c10 + the above (rtl/frz/ipipe_c11.sv, cf_fpx_c11.sv, cf_fpu_units_c11.sv, cf_fpu_fma_c11.sv; units and fma gain
the out_stm port, which c10's cf_fpx leaves open). Plants in rtl/frz/ipipe_c11p.sv / cf_fpx_c11p.sv (identical to c11
without a plant's macro, checked on the preprocessed text). c11map (cpu-ref/tools/afit.sh): 11,520 registers (c10 11,518).
Quick check: 18 programs (fpchk, all, sys, int, tlb, pg) and 8 (tlbs, tlbx) SAME and equal to c10 to the cycle, every
check silent.
- FSX (mtfsf's frB taken from the high word) 0 of 16 and STM (a value below the single range stored as a normal) 7 of 16
  on the old mixes: no program did mtfsf from anything but a zero (the reset stub's), and few stored a product outside
  the single range through the slot. gen.py from seed 25000 on (older seeds byte-identical: every mix, seeds 19001,
  23042, 24001, 24999, against the same file with the new blocks gated off): mtf_blk (mtfsf from a random frB under a
  random mask over fields 0-6, mffs, stfd, the fields cleared) and stm_blk (1.5 x 2^-600 or 1.5 x 2^-140 by a double or
  single fmul, stfs at once, the word read back).
- PFY: the first plant (the page's low bit not compared) is 0 of 16 and cannot be seen: every tlbld in the bench is the
  handler's, for the page that missed. Planted again as "cw_y's mtsrin choice (wb_sd) taken", the fault c11 removes.

### 29.4 c11 in the chip (rc11_s1..3, measured)

| fit | chip ALM | gap to 40,710 | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | failing s100 / s-40 | CPU hold, four corners |
|---|---:|---:|---:|---|---|---|
| rc11_s1 | 41,238 | +528 | 13,188 | -2.860 / -2.922 / +1.747 / +2.677 | 3,495 / 2,875 | +0.364 / +0.150 / +0.178 / +0.088 |
| rc11_s2 | 41,144 | +434 | 13,145 | -2.872 / -2.974 / +1.817 / +2.588 | 3,741 / 2,918 | +0.176 / +0.134 / +0.134 / +0.086 |
| rc11_s3 | 41,245 | +535 | 13,181 | -2.872 / -2.877 / +1.671 / +2.590 | 3,580 / 3,111 | +0.265 / +0.111 / +0.149 / +0.129 |

- **Three-seed worst -2.872 / -2.974** (c10 -2.907 / -2.974): a little better at slow 100, the same at -40. Every family
  of 29.3 that c11 aimed at is gone from the list but one (the slot's word, now out_flags_stm -> wb_sd, -2.76 on s3): the
  worst is now a broad front of new families at -2.5 to -2.87, not one path.
- **Area ledger:** chip 41,144-41,245 (c10 41,166-41,276: -22 to -38); the CPU 13,145-13,188 (+18 to +23); cf_fpx's own
  1,141-1,153 (c10 1,130 on s1); **the double unit's own (cf_fpu_fma) 2,480-2,494 against c10's 2,366: +114 to +128, on
  every seed.** That is the slot's stfs case made in the units (out_flags_stm): stm_of is on the fast units' x_res, which
  is not a register (rc11: the single unit's r6_q.z and the conversion port's Add4 -> out_flags_stm, 10-12 levels, -2.38
  to -2.61), and Quartus rebuilt that logic to meet it. 0.13 ns on one family for about 120 ALM: a bad trade; c12 takes
  it out. The FPSCR item and the rest of c11 come to about -140 ALM against that +120 (the chip moved -22 to -38).
- The union below -2.5 on rc11 (tools/uni.py): an M10K's write-enable register -> vt_q (-2.87, 14 endpoints, s2 / s3);
  d.ra -> oa (-2.87, 32, s3: the decode's register field -> n_f -> the FPR file's MLAB read); ex_v / u_k -> fpw_q (-2.86,
  -2.69); out_res -> mt_q.a_nan / a_snan (-2.82); wb_res -> w_val (-2.79); out_flags_stm -> wb_sd (-2.76); w_val -> mt_q
  (-2.68); by_b -> dr_kb (-2.63); sh_q -> du_pg (-2.62); h.more -> pn_b (-2.61); w_v -> ob (-2.55); undo_q / h.more -> oc
  (-2.52); o_p -> fwo_a (-2.51); d.rd -> sw_a (-2.50).

### 29.5 The shape of what is left (rc11's cpu_worst, rc10_s1's kept database), and the method it points to
Measured with tools/shape.py (new: cpu_worst.txt, one path an endpoint, CPU to CPU, slow 100) and tools/hops.tcl (new:
the N worst paths in a kept fit, every routed hop with its driver's fan-out and both ends' sites; rc10_s1, the only
c10 / c11 fit with its database: 584 paths under -1.5 ns, 7,526 routed hops).

**Failing CPU endpoints by slack band (slow 100):**

| fit | all | < -2.5 | -2.5..-2.0 | -2.0..-1.5 | -1.5..-1.0 | -1.0..-0.5 | -0.5..0 |
|---|---:|---:|---:|---:|---:|---:|---:|
| rc10_s1 | 3,330 | 10 | 118 | 456 | 610 | 857 | 1,279 |
| rc11_s1 | 3,495 | 4 | 130 | 356 | 774 | 1,004 | 1,227 |
| rc11_s2 | 3,741 | 10 | 208 | 349 | 530 | 1,127 | 1,517 |
| rc11_s3 | 3,580 | 36 | 180 | 314 | 810 | 1,010 | 1,230 |

**Paths under -2 ns: routing against cells and levels.**

| fit | paths | routing / cells a path | routing share | mean levels | routing a level | cell a level |
|---|---:|---|---:|---:|---:|---:|
| rc10_s1 | 128 | 5.38 / 3.60 ns | 60 % | 6.8 | 0.79 ns | 0.53 ns |
| rc11_s1 | 134 | 6.03 / 2.94 ns | 67 % | 6.7 | 0.90 ns | 0.44 ns |
| rc11_s2 | 218 | 5.72 / 3.12 ns | 65 % | 6.1 | 0.93 ns | 0.51 ns |
| rc11_s3 | 216 | 5.80 / 3.14 ns | 65 % | 6.6 | 0.88 ns | 0.47 ns |

Levels: 5-7 for most (rc11_s3: 6 levels 109 of 216, 7 levels 54); a handful at 9-14. Ends of those paths: logic to logic
201 of 218 (s2), 201 of 216 (s3); an MLAB at the start 47 of 134 on s1 (the FPR file's read); an M10K 5-17; no DSP.

**The routed hops** (rc10_s1, 584 paths under -1.5): hops under 0.5 ns 5,231 (485 ns of route, fan-out median 1); 0.5-1.0
ns 1,122 (862 ns; median fan-out 6, distance 2.7 LABs); 1.0-1.5 ns 868 (1,027 ns; median fan-out 13, distance 5.5); 1.5-2.0
ns 196 (326 ns; median fan-out 54, distance 11.8); over 2 ns 109 (254 ns; distance 18.6). Of the 676 hops of 1.2 ns or more:
by sites, LAB to LAB 585 (LABCELL / FF), with an MLAB at one end 82, an M10K 5, a DSP 0; by the driver's fan-out, over 64
144, 17-64 258, 5-16 196, 4 or less 78; by distance (|dX| + |dY| in LABs) 6-15 430, 16-30 109, over 30 4. The CPU's hops
span X 31-85, Y 1-35 of the part. Drivers with the most long hops: qm_ne 86, wt_ea 71, wb_sd 33, issue_ek 33, p_set 32
(c11 took that one), the prefill's compare 31 (c11 took it), oa 27, hr_b 26, os_b 21, du_pa 19, h.rd 18. On rc11 the
sources with the most failing endpoints are the pipe's control registers: run_e 683 (s2), wb_exc 284 / 523, sl_bq 370,
by_a 372, ex_v 143-302, sh_q 308, wb_ma 141-240, exc_q 103-203, os_a 194, h.frt 206.

**Reading.** It is not depth: 6-7 levels at a normal 0.45 ns of route a level would meet 7.4 ns; the paths fail because
route is 0.8-0.9 ns a level, twice that. It is not the hard-block columns: 87 % of the long hops are LAB to LAB, and no
DSP hop is in the list (the multiply's cycle did its work). It is **fan-out and distance together**: the long hops are
drivers with tens of loads spread over 6-15 LABs, in a CPU that is spread over a 55 x 35 LAB area of a jammed part
(4,190 of 4,191 LABs). The forms of c5-c11 each took a level or two off one family, and the front moved to the next
family with the same shape, which is why c11 gained 0.035 ns.

**Next method (c12 on): fan-out at the source.** For the drivers above, copies made at the source and given each to one
group of loads (dont_merge registers for registers; kept LUT copies for the few combinational ones such as wt_ea), so no
copy reaches across the CPU; and area taken out (STM's 120 ALM back), since every ALM freed loosens the placement. The
fitter's own duplication (850-990 duplicated CPU registers a fit) is already on and does not reach these, because it
duplicates for one critical sink at a time. A placement region for the CPU is not to be had:
Quartus Lite 17.0 refuses LogicLock regions (critical warning 140003, r3d140 14:31, review140), and a good seed's
placement cannot be carried onto a new synthesis (tc130 R1056); only per-node location assignments remain.

**Where the CPU sits** (rc10_s1, every cell's site from the kept database: 32,828 CPU cells; LAB, MLAB and FF cells per
10 x 5 block): the part's fabric is X 0-89, Y 0-81 with the HPS taking X 50-89 above Y 30. The CPU fills the bottom-right
pocket (X 50-89, Y 0-29: about 23,400 cells there, 94-100 % of them the CPU's) and, because that pocket holds only about
70 % of it, runs on along the bottom rows to the left edge (X 0-49, Y 0-9: 70-100 % CPU) and up X 40-49. X spans 6-88
(10th-90th percentile 24-82), Y 1-35. Of its hard blocks the M10Ks are in the pocket (columns X 49, 58, 69, 76), but five
of its nine DSPs are at X 20 and X 32 at the far end of the strip (the multiply's), and about 1,700 of its 4,682 MLAB cells
are in the strip. So the distance is the part's shape against the CPU's size: the CPU does not fit in the pocket next
to the HPS, and the fitter strings the rest along the bottom. Shrinking the CPU moves logic out of the strip; per-node
anchors (the five far DSPs into the pocket's X 54 column) are the one placement tool left, at the cost that anchors hold
only for the RTL they were taken from.

### 29.6 c12: fan-out at the source, STM out, the issue's inputs from registers (built, quick-checked, fitted, in proof)
c12 = c11 with:
- **STM taken out** (rtl/cf_fpu_units.sv and cf_fpu_fma.sv back to c6's; the slot's stfs word made from o_res in cf_fpx as
  in c10).
- **The FP issue's own copies of the pipe's control registers** (dont_merge, written at every site the original is):
  run_ef, ex_vf, exc_qf, wb_excf, qm_nef; cf_fpx's m2_go, wb_go, ex_v, kill_all and n_f's choice take them. Check: equal
  to the originals every cycle. Plant CPY (ex_vf not cleared on a redirect).
- **wt_ea's two far load groups on kept copies**: wt_eaa (the DTLB M10Ks' and the segment MLAB's read address), wt_eau
  (the micro-TLB's page compare uxw and its page write). Plant WTE (wt_eau without the split's second word).
- **u_full, u_none and "n_p == r_p" as registers** (next value for a send and for none, the send chosen last; n_p's with
  the issue's number and without, the issue chosen last), so f_none and h_can's u_full are one LUT from registers (rc10:
  a_p -> u_full -> fp_idle -> fz -> the issue, four LUTs before the issue). Check against the pointers every cycle. Plant
  UFR (the send's own number not counted in u_full).
- **fpw_q's next state without EX's sends and the redirect's kill of EX's sent op** (rc11_s1: ex_v -> ex_upend -> the send
  -> uv_n -> ct_n -> fpw_q, -2.86): fpw_rdy is read only with the Rc = 1 op in WB, and in the cycle before, EX holds no FP
  op (a new check: no FP op in EX with the Rc = 1 op in M2); c6's check is now made at the read (the op in WB). FPW
  (planted, c6's) again.
c12map 11,519 registers. Quick check: 18 programs (fpchk, all, sys, int, tlbs, tlbx 23001-23003) SAME and equal to c10 to
the cycle, and fpchk / tlbx 25001 on (the new blocks) SAME, every check silent. Fits rc12_s1..3 (seed 1 keeps its
database for tools/hops.tcl) and the proof from 25001 launched together.

### 29.7 c12 in the chip (rc12_s1..3, measured)

| fit | chip ALM | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | failing s100 / s-40 | under -2.0 (s100) | CPU hold, four corners |
|---|---:|---:|---|---|---:|---|
| rc12_s1 | 41,187 | 13,089 | -2.994 / -2.601 / +1.614 / +2.545 | 3,034 / 2,628 | 138 | +0.276 / +0.173 / +0.148 / +0.112 |
| rc12_s2 | 41,282 | 13,117 | -2.973 / -2.788 / +1.672 / +2.552 | 3,073 / 2,563 | 43 | +0.212 / +0.194 / +0.175 / +0.109 |
| rc12_s3 | 41,240 | 13,100 | -2.634 / -2.401 / +1.627 / +2.592 | 3,063 / 2,601 | 116 | +0.394 / +0.151 / +0.177 / +0.134 |

- **Three-seed worst -2.994 / -2.788** (c11 -2.872 / -2.974): 0.12 worse at slow 100, 0.19 better at slow -40. Flat: the
  second fit in a row that does not move the front by 0.2 ns. What did move is the body: failing CPU endpoints 3,034-3,073
  (c11 3,495-3,741, about -500 a seed), paths under -2 ns 43-138 (c11 134-218), and the CPU 13,089-13,117 ALM (c11
  13,145-13,188; c10 13,127-13,165), the double unit's own back to 2,397-2,406 with STM out.
- What leads: h.more -> ob (-2.99, 52 endpoints, s1): the head's step bit into n_f -> the FPR file's MLAB read -> ob, the
  family that has led in some form on every fit since rc10 (d.ra / h.more / undo_q / qm_ne -> oa / ob / oc); out_res ->
  wb_sd (-2.97, s2: the slot's word, back with STM out, as expected); du_v -> lk_any / du_pg / du_age (-2.46 to -2.63, s3);
  the conversion port's Add4 -> out_flags.fprf (-2.60, 14 levels); h.frt -> oa (-2.45).
- Shape (tools/shape.py): routing 68-70 % of the paths under -2 ns, 0.91-0.97 ns a level; levels 5-8.
- Plants (logs/plant.txt): FPW 16 of 16 (fpchk 25001); CPY (ex_vf not cleared on a redirect) 0 of 16: harmless as
  planted (the copy is reloaded before anything reads it; the copy check catches it), so planted again as CPY2 (the FP
  side's wb_go without wb_excf): 16 of 16 on sys and on tlbx. UFR (the send's own number not counted) 0 of 16 on fpchk,
  and 0 of 16 on all 26001 with a directed block (gen.py from seed 26000: ufl_blk, nine to twelve independent single ops
  from two lfs values; older seeds byte-identical): with eight numbers, a single unit of seven stages and results written
  as they come, eight ops are never in flight in these programs, so "no number free" is not reached; u_full's register is
  held by the check against the pointers every cycle. WTE (wt_eau without the split's second word) 0 of 16 sys, 2 of 16 and
  0 of 32 tlbx: a split across a page whose second page misses the micro-TLB is rare in the mixes; the check (wt_eau's
  page against wt_ea's) holds it.

### 29.8 Third method: distance, by anchoring the CPU's far hard blocks (rc12a, launched)
My rule after two flat fits is a change of method. Depth forms and fan-out copies both leave the front
where it is; 29.5 says the rest is distance, and the CPU's far hard blocks are its FP units' DSPs: rc12_s1 has the double
unit's four at X 32 (Y 2-8) and the single unit's at X 86, the other CPU DSPs at X 54 (Y 4-18). rc12a = c12's RTL with
the five FP DSPs anchored in the X 54 column (DSP_X54_Y2 ... Y12, free in rc12_s1; cpu-ref/src/c12/anchors_dsp.qsf through
cpu-ref/tools/reffit2.sh, env XQSF, which appends a file to the fit's qsf). A placement assignment, not a relaxation; the
anchors hold only for this netlist's DSP names.

### 29.9 Where each CPU's blocks sit against the pocket (kept databases of refT_s1, rc10_s1, rc12_s1)
The pocket is X 50-89, Y 0-29 (the HPS above it). Cells of every kind, from each fit's site list:

| fit | CPU cells | in the pocket | X 10 / 50 / 90 % | DSP in pocket | M10K in pocket | outside the pocket, by block (LAB / MLAB / FF cells) |
|---|---:|---:|---|---|---|---|
| refT_s1 (today's) | 34,355 | 24,208 (70 %) | 35 / 65 / 84 | 9 of 9 (X 54, X 86) | 32 of 64 (also X 38, 41, 49) | the D-cache 2,777 of 2,819; ppc_core's own 3,950; the FPU 984 of 11,510; the I-cache 900 of 1,635; the multiply 767 of 788 |
| rc10_s1 (c10) | 32,828 | 23,049 (70 %) | 24 / 61 / 82 | 4 of 9 | 66 of 75 | the double unit 5,013 of 5,352; the single unit 2,106 of 2,958; the divider 875 of 892; the estimate 384 of 603; cf_fpx's own 300 of 3,433; ipipe's own 890 of 17,975 |
| rc12_s1 (c12) | 32,905 | 24,078 (73 %) | 28 / 63 / 82 | 5 of 9 | 63 of 75 | the double unit 5,197 of 5,403; the conversion port 1,083 of 1,177; the divider 845 of 886; the estimate 403 of 596; the single unit 126 of 2,936; cf_fpx's own 56 of 3,441; ipipe's own 1,030 of 17,998 |

- Both CPUs overflow the pocket by the same 30 %; today's is bigger and spreads its D-cache, multiply and part of its core
  out, mine spreads its FP units out. The fitter already makes the floorplan one would draw: ipipe, cf_fpx's own logic and
  the FPR file's and queues' MLABs (fm_a / fm_b / fm_c, qm_c, qm_x: every one of their 360 MLAB cells) in the pocket; the
  double unit and the divider (multi-clock or iterative, whose paths have room) outside, at X 20-32 with their DSPs.
- What it cannot do is keep the units' **single-cycle** edges short: the units' output register (out_res and its flags,
  inside cf_fpu_fma, so placed with the double unit outside) feeds the slot's word (out_res -> wb_sd, -2.97 on rc12_s2),
  RR's forward (fwo / by -> rr_* -> mt_q, dr_kb) and E; and whichever of the single unit or the conversion port lands
  outside on a seed brings its edges with it (rc10: the single unit; rc12: the conversion port, Add4 -> out_flags.fprf).
- **What a floorplan by node anchors would take:** everything but the double unit and the divider in the pocket is about
  32,900 - 5,400 - 890 = 26,600 cells against the pocket's 24,000-24,200 that the CPU gets today, so the pocket cannot
  hold the rest whole either: about 2,500 cells (some 1,000 ALM) still have to go out. The candidates that cost least are
  the estimate pipe (600 cells, its own registered ends) and the conversion port (1,200 cells, registered at both ends with
  C1). Anchors would be: the five FP DSPs left at X 20 / X 32 (the double unit's four, the single unit's one), the FPR
  file's and queues' MLAB LABs and the D side's M10K columns fixed where they are, and a register group at the pocket's
  left edge for every single-cycle edge that crosses (the units' output register first). With per-node anchors only, and
  anchors valid only for the netlist they come from, that is a hand floorplan to redo on every RTL change: the zero-cycle
  form of it is to make every crossing edge start and end at a register on the pocket's side (a copy of the units'
  output register in cf_fpx, for instance), and let the fitter place the rest.
- rc12a anchors the FP DSPs the other way (into X 54), which by this table pulls the double unit into the pocket and pushes
  something else out; it was launched before this reading and is kept as the measurement of that direction.

### 29.10 rc12a does not place; why that direction is wrong anyway; where it stops
- **rc12a_s1 stopped in the fitter** (flow rc 3): "Error (16645): Location constraint on block ... u_fma|Mult2~8 conflicts
  with the constraint on the macro to which it belongs", then "Can't fit design in device". Mult2~8 is one atom of a
  chained DSP pair (the 53 x 53 product's cascade), and an anchor on one atom of a chain is refused. Seeds 2 and 3 carry
  the same assignments and stop the same way. No timing reading.
- By 29.9 the direction was wrong in any case: the fitter keeps the double unit outside the pocket on purpose. Its last
  stage is a three-clock path from R6 (q6 / m6q / n2q / shl6) to the output register, 15 levels, and it uses nearly all of
  it: rc12_s1 n2q[54] -> out_flags_sv slack +1.78 against 22.2 ns (rc12_s1's kept database). So the output register stays
  by the double unit, and the units' single-cycle edges into the pocket (out_res -> the slot's word, RR's forward, E; the
  conversion port's and the single unit's x_res -> out_res, -1.78 / -1.77 on rc12_s1) carry the distance. No register
  can be put between R6 and out_res for nothing (two clocks are not enough for that stage), and a register on the pocket's
  side after out_res is a cycle on every FP result.
- **Stop.** Two fits running have not moved the three-seed worst (c11 -2.872 / -2.974, 0.035 ns; c12 -2.994 / -2.788, worse
  at slow 100) after the change of method to fan-out copies, and the third method (anchors) cannot be applied to the
  DSPs that matter and points the wrong way. Per the stop rules I stop here and leave the choice of the next method to
  the author (the Handover lists what is open).

## 30. Placement alone: how far node anchors and the fitter's own options take c12 (2026-12-04, night)
Method (the third of 29's Handover): c12's RTL unchanged (cpu-ref/src/c12, md5 as rc12), only qsf lines added through
cpu-ref/tools/reffit2.sh's XQSF. Each anchor set is a file in cpu-ref/src/c12/ (anc_*.qsf, side_*.qsf). Fits in
cpu-func-brd/fits. The reference is rc12_s1..3 (29.7). New tools: cpu-ref/tools/anc.py (anchors from a kept fit's site list,
with the qsf's full names rebuilt from the fit report's hierarchy column), cpu-ref/tools/fo.tcl (a register's loads and their
sites in a kept fit).

### 30.1 Where the CPU can go (kept databases rc12_s1, rc10_s1, refT_s1; measured)
Occupancy of rc12_s1 by 10 x 5 LAB blocks (hundreds of LAB / MLAB / FF cells, the main owner, the CPU's share in tenths;
C ipipe, F cf_fpx's own, D the double unit, S the single unit, V conversion, Q divider, E estimate; g geometry, r raster,
s SDRAM, b bus, v tile generator, o other):

```
Y25   .    10g0  11g0  10o0   9b0   9C7  11C9  11C9  10C9
Y20   .     2g0  12v0  11b0   8b2   9C9  11C9  12C9  10C9
Y15   .     8s0  11o0  11o0  10C5   8C9  11C9  10C9  10C9
Y10   0o0   8o1  10o2  11Q5   9V8   8F9  11C9  11C9   8C9
Y 5   0D9   8D9   8D9   8D9   8V9  10F9  11F9   9C9   7C9
Y 0   .     7D9   7D9   4D9   5E9   9S9  10S9   7S9   8S9
    X0    X10   X20   X30   X40   X50   X60   X70   X80
```
(Y 30 and up: the HPS over X 50-89; geometry, raster, texture and the rest over X 0-49.)

| region | LAB + MLAB sites | rc12_s1 CPU / other cells | refT_s1 (today's) CPU / other | rc10_s1 CPU / other |
|---|---:|---|---|---|
| the pocket X 50-89, Y 0-29 | 753 + 232 | 24,010 / 455 | 24,167 / 383 | 22,979 / 463 |
| the bottom strip X 0-49, Y 0-9 | 232 + 69 | 6,014 / 71 | 4,161 / 2,164 | 6,850 / 16 |
| the left X 0-49, Y 10-29 | 517 + 154 | 2,629 / 13,510 (geometry, SDRAM, bus, tile gen., SDRAM 2) | 4,968 / 11,291 | 2,824 / 12,443 |
| left bottom quarter X 0-49, Y 0-29 | 749 + 223 | 8,643 / 13,581 | 9,129 / 13,455 | 9,674 / 12,459 |

- **No other home is bigger.** The left bottom quarter (beside the pocket, under geometry) has 972 LAB sites against the
  pocket's 985: the same size, and the CPU (32,905 cells, about 1,350 LABs at the pocket's density) is 137 % of either.
  Any placement of this CPU is the pocket plus about 35 % of it somewhere else; the fitter's choice is the pocket plus the
  bottom strip, which holds nearly nothing else (71 cells), so the strip is the cheapest overflow there is.
- **DSP columns.** X 20 and X 32 from Y 14 up are the rest of the chip's (33 + 33 DSPs); X 32 Y 2-8 is the double unit's
  chain; the pocket has X 54 (CPU: the multiply's three at Y 14-18, the estimate at Y 4; Y 2 and 6-12 free) and X 86
  (only the single unit at Y 4). Today's core puts its double unit at X 86 Y 10-16 and its multiply at X 54,
  every DSP in the pocket, and spreads its D-cache, multiply logic and part of its core out instead (29.9).
- **The failing paths are inside the pocket, not across its edge.** Each failing CPU endpoint of rc12_s1 (cpu_worst.txt,
  one path an endpoint) located by both ends' sites:

| endpoints | pocket to pocket | pocket to left | pocket to strip | others | ends' distance p10 / p50 / p90 (LABs) |
|---|---:|---:|---:|---:|---|
| under -1.5 ns (447 located) | 356 (worst -2.994) | 73 (-1.830) | 11 (-1.796) | 7 (-1.847) | 3 / 12 / 33 |
| all failing (2,767 located) | 2,358 | 336 | 37 | 36 | 4 / 12 / 30 |
| rc10_s1 under -1.5 (555) | 506 (-2.907) | 31 (-2.029) | 15 (-2.405) | 3 (-2.246) | 3 / 10 / 28 |

  Every rc12_s1 endpoint worse than -1.85 ns has both ends in the pocket. The FP units' crossing (29.9's reading) is real
  for some families on some seeds (out_res -> wb_sd -2.97 on rc12_s2), but on s1 the front is the pocket's own spread:
  the leader h.more (X 70 Y 10) -> ob (X 55-65, Y 3-7), 6 levels, 7.0 ns of route against 2.7 of cells.
- **Sources of the failing endpoints (rc12_s1, under -1.0: 1,227 endpoints from 97 registers).** Six registers start 727
  of them: fpscr_q[5]~DUPLICATE 147, ex.fzd[3] 139, h.more 131, pn_a 117, wb_ea[12] 114, ma_ph.01~DUPLICATE 79. Their sites
  against their failing endpoints' median site: h.more 12 LABs, pn_a 6, wb_ea 4, ma_ph 4, fpscr_q dup 15, ex.fzd[3] 34
  (its failing endpoints are the divider's and conversion port's at X 33-37, the strip). The worst-slack ones (h.more,
  pn_a, h.db) sit within 6-12 LABs of the median of their failing loads and 19-24 from the farthest: the fitter has put
  them between their load groups, not off to one side.

### 30.2 Why the paths are slow: fan-out, not distance (rc12_s1's kept database, tools/hops.tcl 300 -1.8; measured)
The 197 CPU paths under -1.8 ns at slow 100: 1,480 routed hops, 1,190 ns of route. By the driver's fan-out and the hop's
length (|dX| + |dY| in LABs), count / route / ns a hop:

| fan-out \ length | 0-2 | 3-6 | 7-15 | over 15 |
|---|---|---|---|---|
| 1-4 | 566 / 273 ns / 0.48 | 42 / 38 / 0.89 | 27 / 55 / 2.04 | 10 / 18 / 1.79 |
| 5-16 | 108 / 58 / 0.53 | 77 / 61 / 0.80 | 36 / 54 / 1.50 | 11 / 18 / 1.68 |
| 17-64 | 148 / 185 / 1.25 | 93 / 94 / 1.01 | 2 / 4 / 2.23 | 1 / 2 / 1.55 |
| over 64 | 94 / 40 / 0.42 | 194 / 198 / 1.02 | 71 / 92 / 1.29 | 0 |

- Hops from drivers of 17 or more loads carry 615 of the 1,190 ns (52 %), and nearly all of them are **short** (0-6 LABs)
  at 1.0-1.25 ns each, against 0.48 ns for a hop of few loads over the same distance. Hops longer than 6 LABs carry 243 ns
  (20 %). A net that must reach 30-70 sinks in several LABs costs about a nanosecond wherever its driver stands.
- The leader, read hop by hop: h.more (X70 Y10, 31 loads) 1.39 -> n_f[15]~1 (18) 1.04 -> n_f[13]~19 (71) 0.89 -> pnx_f 0.23,
  0.80 -> os_b~0 (66) 1.18 -> ob[28]~0 (65: the enable of the 64 ob registers) 1.49 -> ob at X57 Y6. Every cell of it is in
  X 66-70, Y 5-10; only the last hop crosses 9 columns, to the ob bank. Five of the six hops are 31-71 loads.
- Drivers against their loads (cpu-ref/tools/fo.tcl, then fob.py: the LAB that makes the farthest load nearest): of the 93
  registers that start rc12_s1's failing endpoints, the leaders already sit at that LAB or within a LAB or two of it
  (h.more 7 -> 7, pn_a 0, by_a / by_b 9 -> 8, h.db[3] 3 -> 2, qm_nef 2 -> 1, f2_w[10] 9 -> 7). The ones that would gain are
  registers whose inputs are what holds them (wb_sd: 28-38 LABs from its farthest load, placed beside out_res, its source;
  ex.fk 36 -> 20, run_e 23 -> 14, wb_y 25 -> 19, msr_q 22 -> 13), and their paths are -1.3 to -2.0, not the front.

### 30.3 The fitter's options (seed 1; measured)

| fit | chip ALM | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | failing s100 / s-40 | under -2.0 | boundary in / out (s100) | CPU hold, four corners | anchors ignored |
|---|---:|---:|---|---|---:|---|---|---:|
| rc12_s1 (reference) | 41,187 | 13,089 | -2.994 / -2.601 / +1.614 / +2.545 | 3034 / 2628 | 138 | -1.824 / -1.826 | +0.276 / +0.173 / +0.148 / +0.112 | - |
| rc12pm2_s1 (PLACEMENT_EFFORT_MULTIPLIER 2) | 41,187 | 13,089 | -2.850 / -2.715 / +1.462 / +2.480 | 3395 / 2868 | 114 | -2.130 / -1.694 | +0.324 / +0.165 / +0.165 / +0.130 | - |
| rc12pm4_s1 (PLACEMENT_EFFORT_MULTIPLIER 4) | 41,187 | 13,089 | -2.994 / -2.601 / +1.614 / +2.545 | 3034 / 2628 | 138 | -1.824 / -1.826 | +0.276 / +0.173 / +0.148 / +0.112 | - |
| rc12ar_s1 (FITTER_AGGRESSIVE_ROUTABILITY_OPTIMIZATION ALWAYS) | 41,214 | 13,088 | -4.745 / -4.441 / +0.540 / +1.658 | 4123 / 3487 | 576 | -1.740 / -1.884 | +0.262 / +0.139 / +0.141 / +0.095 | - |

- **The multiplier is already 4.** High Performance Effort sets it to 4.0 by itself (rc12_s1's fit report: "Placement Effort
  Multiplier 4.0"; rc12pm2's: "default for this mode is 4.0"). rc12pm4_s1 is rc12_s1 to the picosecond. Setting 2 lowers it:
  a different placement, +0.14 at slow 100 and -0.11 at slow -40, which is one seed's scatter. Not a lever.
- **Aggressive routability always is 1.7 ns worse** (the mode's default is "automatically"). Not taken to three seeds.

### 30.4 Floorplan A: the hard blocks fixed where rc12_s1 put them (cpu-ref/src/c12/anc_skel.qsf; measured)
1,124 anchors: the CPU's 9 DSPs (the double unit's chain as one macro: Mult3~mac directly below Mult2~8; that is the order
the fitter uses itself, and the form Quartus accepts; rc12a had it upside down), 75 M10Ks and 1,040 MLAB memory cells, each
on its rc12_s1 site. Names carry brackets (g_w[0].g_b[3].dm[0][7]__22) and are taken as written; none was ignored (the fit
report's Ignored Assignments panel has no CPU line) and the RAM summary shows the sites held.

| fit | chip ALM | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | failing s100 / s-40 | under -2.0 | boundary in / out (s100) | CPU hold, four corners | anchors ignored |
|---|---:|---:|---|---|---:|---|---|---:|
| rc12A_s1 | 41,242 | 13,151 | -3.186 / -3.234 / +1.613 / +2.613 | 3165 / 2570 | 140 | -2.483 / -2.080 | +0.345 / +0.105 / +0.178 / +0.077 | 0 |
| rc12A_s2 | 41,215 | 13,084 | -2.695 / -2.854 / +1.875 / +2.748 | 3064 / 2639 | 142 | -1.917 / -1.764 | +0.350 / +0.132 / +0.178 / +0.129 | 0 |
| rc12A_s3 | 41,166 | 13,041 | -3.808 / -3.598 / +1.492 / +2.384 | 2908 / 2538 | 70 | -1.844 / -2.015 | +0.212 / +0.109 / +0.149 / +0.109 | 0 |

- **Three-seed worst -3.808 / -3.598 against rc12's -2.994 / -2.788: 0.8 ns worse.** Seed 1 itself, on the hard-block
  sites of its own unanchored fit, comes out 0.19 / 0.63 worse than rc12_s1: the anchors change the placer's problem enough
  that a seed is a new draw, and a fixed skeleton takes away the freedom to move the memories with the logic. Best single
  seed -2.695 / -2.854 (s2), inside rc12's spread. Failing endpoints 2,908-3,165, the same body as rc12.
- So a skeleton copied from one good fit does not carry that fit's quality onto other seeds; it narrows the search and
  the spread widened (2.70-3.81 against rc12's 2.63-2.99).

### 30.5 Floorplan C: the double unit's DSP chain in the pocket's X54 column (cpu-ref/src/c12/anc_dsp54.qsf; measured)
The double unit's four DSPs (the chain as one macro, Mult3~mac below Mult2~8) on X54 sites free in rc12_s1; nothing else
anchored. It tests 29.10's untested direction: the double unit drawn to the pocket's left edge so the units' output
register sits beside the FP issue's loads.

| fit | chip ALM | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | failing s100 / s-40 | under -2.0 | boundary in / out (s100) | CPU hold, four corners | anchors ignored |
|---|---:|---:|---|---|---:|---|---|---:|
| rc12C_s1 | 41,259 | 13,126 | -2.768 / -2.562 / +1.737 / +2.723 | 3000 / 2623 | 101 | -2.170 / -1.673 | +0.226 / +0.100 / +0.175 / +0.127 | 0 |
| rc12C_s2 | 41,284 | 13,168 | -3.837 / -3.395 / +0.999 / +2.077 | 3057 / 2602 | 124 | -4.252 / -1.755 | +0.233 / +0.163 / +0.136 / +0.118 | 0 |
| rc12C_s3 | 41,181 | 13,062 | -2.774 / -2.882 / +1.540 / +2.565 | 3166 / 2578 | 55 | -1.966 / -2.142 | +0.157 / +0.096 / +0.131 / +0.083 | 0 |

- **Three-seed worst -3.837 / -3.395 against rc12's -2.994 / -2.788: 0.84 / 0.61 ns worse.** Floorplan B (the 21 drivers at
  LAB level) was to run only if C gained 0.3 ns or more: not run.
- What moved: with the double unit in the pocket, the FP operand family no longer leads on any seed; what leads is the
  integer side pushed out of its place: s1 f2_w -> d.fzd (the decode, 12 levels, -2.77), s2 wb_v -> tw_d (-3.84, 6
  levels) and d_special -> c_cr (-3.42, 4 levels), s3 ex.fk -> crl_q (-2.77) and h.frt -> h.pc (-2.43). s1 alone is 0.23
  better than rc12_s1, inside a seed's spread. The pocket has no room to give: whatever comes in, something else of the
  CPU goes out (30.1), and the fitter's own choice (the double unit outside) is the cheaper one.
- That closes the placement study (30.3-30.5): the fitter's options, a skeleton from a good fit and the one hard-block move
  that 29.9 left open all leave the front where it is or make it worse. The method now is section 31's.

## 31. Fan-out cut at the source in RTL, zero cycles: c13 and c14 (2026-12-04, night)
Method (30.2's reading): the front is drivers of 17 or more loads whose hops cost 1.0-1.25 ns however short they are, so
each one is cut where it is made, in the RTL, into terms that reach 8-17 loads each, or taken off the path. Every form is
the old function term by term (a simulation check against the old expression every cycle) and adds no cycle. Kept LUT
copies are `(* keep = 1 *)` wires; register copies are `dont_merge` and written at every site the original is. rc12_s1's
kept database shows keep copies do survive synthesis (hl0 / hl1, both HLE, are two cells each; wt_eau is its own 32
cells), so keep is used as the copy tool for combinational terms.

**ALM budget.** The chip is at 41,187-41,282 against the cap of about 41,300. Each step is to stay under about 100 ALM and
the ledger is kept per version below; the copies are small (24 + 15 + 3 + 5 LUTs in c13) and the stfs word replaces
ppc_fpu_ldst's instance on o_res rather than adding to it.

### 31.1 c13 (built, quick-checked, planted, proved; not fitted on its own: its forms are fitted inside c14)
c13 = c12 with:
- **OPR: the operand registers' load without n_f** (cf_fpx). c12 loaded oa / ob / oc and their single bits as
  `h_ld ? (p_we && p_rd == n_f ? p_val : the file at n_f) : (p_we && p_rd == h_n ? p_val : keep)`; synthesis made one
  "take the port" term (os_b~0, 66 loads) and one enable (ob[28]~0, 65 loads) an operand, both behind n_f's compare and
  h_ld. Now:
  - the port's hit is made for each of n_f's four candidates (EX's uop, F3's, the head's own, x1's; 5-bit compares of
    registers against p_rd) and chosen by n_f's own selects (undo_q, h_v, h.more's copy, qm_ne's copy): the issue case
    `undo_q ? EX : !h_v ? F3 : h.more ? head : qm_ne ? x1 : F3` and the no-issue case `undo_q ? EX : !h_v ? F3 : head`.
    n_f no longer reaches the hit;
  - the issue comes in last, on three kept copies of its own (issue_fa / fb / fc in ipipe, one an operand), and
    h_ld = undo_q || !h_v || issue;
  - "take the port" (tp) and "load" (ld) are kept copies a 16-bit bank (12 of each, 16-17 loads each); the bank's
    registers load on ld with tp ? the port : the file.
  Checks every cycle: h_ld against its parts, the three issue copies equal, the chosen hit equal to p_rd == n_f*.
  Plants: OPI (the issue's next head given the staying head's hit), OPX (x1's candidate taken as F3's).
- **n_f's selects on copies**: h.more's dont_merge copy h_mf (loaded from the head's coded load, hn_w's step bit) for n_f
  alone; the FPR file's three read addresses on a kept copy of n_f of their own (n_fm), so the MLABs' 40-odd address loads
  and the compares no longer share one net (rc12_s1: n_f[13]~19, 71 loads). Check: h_mf = h.more, n_fm = n_f. Plant HMF
  (the copy not loaded on a step).
- **SLW: the slot's stfs word in fewer levels** (cf_fpx), for out_res -> wb_sd (rc12_s2 -2.97, 9 levels): the word made in
  cf_fpx by a function of its own instead of ppc_fpu_ldst's instance on o_res. The case test drops the 63-bit zero test (a
  zero has exponent 0, and the "below 874" case's word for it is {sign, 31 zeros}, as case 0's is), and the denormal's
  shift is read straight off the exponent's low five bits (874..895 are 864 + 10..31 and 896 is 896 + 0, so the shift
  897 - e is 33 - e[4:0], or 1 for 0): no subtraction before the shifter. wb_sd's next value is `stfs's case ? the word :
  the rest` with the rest a kept LUT (wb_sdy), so o_res's conversion is one LUT from wb_sd. Equal to ppc_fpu_ldst's stfs
  for all 4,102,144 inputs of tools/stfs_eq (every exponent, 2,003 fractions each, both signs at random); the planted
  SLW (the denormal's shift one short) differs on 44,066 of them. A check in the bench compares the word with
  ppc_fpu_ldst's every cycle.
c13 quick check: 32 programs (fpchk, all, sys, int, tlbs, tlbx, tlb, pg 25001-25004) SAME and equal to c12 to the cycle,
every check silent.

### 31.2 c14 (built, quick-checked, planted, in proof; fits rc14_s1..3)
c14 = c13 with:
- **The conversion port's exponent a stage early** (cf_fpu_units' cf_fpu_cvt, for rc12_s1's Add4 -> out_flags.fprf,
  -2.60, 14 levels): S3 registers the rounded exponent (e and e + 1 side by side, the add's carry choosing last), its
  overflow test and "still denormal in single"; S4 reads them. frsp's FPRF is made from the result's case (NaN; frB's
  infinity or zero; overflow: infinity or a normal; tiny with nothing kept: 2^-149 or zero; tiny, NI and still
  denormal: zero; tiny: a denormal below 897, else normal; else normal) instead of fprf_of on the chosen result, which
  read the result's exponent and its 52-bit zero test after the choice. tools/cvt_eq: c14's cf_fpu_cvt against c6's,
  4,000,006 random ops (frsp / fctiw / fctiwz, every FPSCR control, exponents uniform, a quarter of them 860-1159,
  fractions with their ends), result, flags and single bit identical every cycle; the planted CFP (NI's flush not looked
  at in FPRF) differs on 73,822. A check compares FPRF and S3's exponent with the old form every cycle.
- **The slot's FPR and kind follow the head while the slot is empty** (cf_fpx; rc12_s1: h.db -> h_dm2 -> the issue's slot
  term, 41 loads, -> sl_r / sl_s / sl_d, -2.11): they are read only while sl_k is set, and no store is slotted while it
  is (a new check), so they hold the slotted store's values from its issue on as before, without the issue in their
  enable. Plant SLE (they keep loading while the slot waits).
- **EX's frD on a copy of its own for the FPSCR instruction** (ipipe ex_rdf, dont_merge, loaded with ex; rc12: ex.rd, 62
  loads, -> mtfsb's bit -> CR1 -> crl_q, -2.12 / -2.34 / -2.23 on the three seeds). Check: equal to ex.rd while EX holds a
  uop. Plant EBN (the copy from rA).
- **"E holds a result" as a register** (cf_fpx e_neq, from e_in and o_n, the pointers' next values; rc12_s3: e_p ->
  e_ne -> the port's choice -> the clear's decode -> pend / pend_c, -2.20 / -2.14). e_ne is the first level of every port
  signal (p_val, p_rd, p_we, p_clr, p_sv, p_fl). Check against the pointers every cycle. Plant ENQ (the result coming out
  not counted).
- **The port's FPR and write enable on kept copies for OPR's twelve compares and 24 terms** (p_rdk, p_wek): c13's twelve
  candidate compares would otherwise add to p_rd's own fan-out (the pending bits' and pend_c's 64 decodes, the pending
  selects' and forwards' compares, the file's write address).
c14 quick check: 24 programs (fpchk, all, sys, int, tlbs, tlbx, tlb, pg 25001-25003) SAME and equal to c12 to the cycle.
c13's proof (logs/proof_c13.txt, from 27001): differential 1,300 programs, every mix SAME but tlbx 90 of 100, the ten
DIFFERs each today's assertion and identical to its end (tools/dchk.sh); tb75 every BUS = 0 set PASS at v89c's cycles,
_bus 51 of 52 (set 2 seed 2, the known one, as c12), _busl / _busev 16 of 16; latency loops as c12; replays' busy cycles
equal to c12's to the cycle (Daytona 2 2,693,676 a frame at 200, Sega Rally 2 1,938,186), Real3D identical (Daytona 2 4 of
4 and 3 of 3; Sega Rally 2 6 of 6 at 200, 6 of 7 at 135 as c12, 17's speed effect). Plants (logs/plant.txt): OPI, OPX 16
of 16 on fpchk and on all; HMF 16 of 16 (fpchk); SLW 16 of 16 (all).
c14's proof (logs/proof_c14.txt, from 28001, units rtl/frz/cf_fpu_units_c14.sv through diff/build.sh's new UN): the same
results (tlbx 89 of 100, the eleven DIFFERs today's assertion), busy cycles equal to c12's. Plants: SLE 16 of 16 (fpchk,
sys); EBN 16 of 16 (fpchk); ENQ 16 of 16 (fpchk); CFN 12 of 16 (fpchk); CFP 0 of 16 and CEX 0 of 16 (fpchk: NI with a
tiny frsp, and a rounding carry out of frsp's 24 kept bits, are rare in the mix; tools/cvt_eq catches them on 73,822 and
20,716 of 4,000,006 ops).

### 31.3 c14 in the chip (rc14_s1..3, measured)

| fit | chip ALM | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | failing s100 / s-40 | under -2.0 | boundary in / out (s100) | CPU hold, four corners |
|---|---:|---:|---|---|---:|---|---|
| rc14_s1 | 41,146 | 13,105 | -3.304 / -3.228 / +1.294 / +2.263 | 3796 / 3231 | 229 | -1.944 / -2.023 | +0.169 / +0.127 / +0.161 / +0.092 |
| rc14_s2 | 41,263 | 13,211 | -2.808 / -2.734 / +1.812 / +2.682 | 2795 / 2433 | 98 | -2.211 / -1.734 | +0.258 / +0.171 / +0.148 / +0.120 |
| rc14_s3 | 41,266 | 13,237 | -2.630 / -2.536 / +1.733 / +2.682 | 3400 / 3007 | 227 | -1.843 / -1.636 | +0.227 / +0.158 / +0.141 / +0.118 |

- **Three-seed worst -3.304 / -3.228 against c12's -2.994 / -2.788: worse, 0.31 / 0.44 ns.** Seeds 2 and 3 alone are as good
  as or better than any c12 seed (s2 -2.808 against rc12_s2's -2.973); seed 1 is the worst CPU number since c11. The body
  is not better either: failing endpoints 2,795-3,796 (c12 3,034-3,073), paths under -2 ns 98-229 (c12 43-138). The first
  flat fit of section 31's method. rc14_s3's chip worst (-4.93) is the tile generator's fetch (nram's write enable ->
  p_req), outside the CPU.
- **What the method did** (rc14_s1's kept database, tools/hops.tcl 300 -1.8, tools/fodrv.py): the FP operand family is gone
  from the front on every seed (no oa / ob / oc endpoint under -2.6), and hops from drivers of 17 or more loads now carry
  357 of 1,869 ns of route on the paths under -1.8 ns (19 %; rc12_s1 52 %). But 300 paths are under -1.8 now against 197.
  The front is the issue into the head's own load (sw_a -> fz -> issue_ek -> hl0[1], 67 loads, one hop of 2.99 ns ->
  h.lrc / h.fzd, -3.28; the same into qm_nef, h.dm, h_mf, hr_a), and run_ef -> fpw_q (-3.30: run_ef at X51 Y14 to a LUT of
  the retirement's decode placed at X34 Y12, 1.78 ns, and back to X57 Y22, 2.35 ns: distance, not fan-out). Then
  uc_k -> wb_res (-2.74, the WB load's alignment placed in the strip at X28-39), m2_hwb -> ft_q (-2.69, through m2_bl, 26
  loads, at X31-40), wb_res -> w_val (lfs, -2.65).
- **Which copies survived** (tools/nfo.tcl, new: every node of a name with its fan-out in a kept fit). The tp / ld copies
  are 24 cells of 16-17 loads, issue_fa / fb / fc 8 loads each, h_mf 14, o_stfs and wb_sdy their own cells. But **a keep
  copy of a net that is not kept itself takes the original's loads**: p_rdk 247 loads (p_rd gone), p_wek 219, n_fm 2,312
  over 30 cells against n_f's 87 over 7. hl0 / hl1 and the tp / ld copies survive because every copy is kept. So c14's
  p_rd / p_we copies made p_rd's net larger, not smaller, and c13's n_f split did not happen. A copy holds only if the
  original is kept too.
- The ledger: CPU 13,105-13,237 ALM (c12 13,089-13,117: +16 to +120), chip 41,146-41,266 (c12 41,187-41,282): inside the
  cap.
- A stacked step that comes out flat is taken apart before more is added: c13 alone is fitted next (rc13_s1..3, 04:40) to tell
  which half moved seed 1.

### 31.4 c13 alone in the chip (rc13_s1..3, measured)

| fit | chip ALM | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | failing s100 / s-40 | under -2.0 | boundary in / out (s100) | CPU hold, four corners |
|---|---:|---:|---|---|---:|---|---|
| rc13_s1 | 41,235 | 13,195 | -2.911 / -3.095 / +1.799 / +2.642 | 3243 / 2754 | 100 | -1.476 / -2.276 | +0.376 / +0.213 / +0.179 / +0.124 |
| rc13_s2 | 41,250 | 13,158 | -2.823 / -2.616 / +1.807 / +2.623 | 3279 / 2744 | 163 | -1.369 / -1.869 | +0.148 / +0.101 / +0.133 / +0.083 |
| rc13_s3 | 41,217 | 13,167 | -2.924 / -3.161 / +1.537 / +2.579 | 3407 / 3020 | 196 | -2.003 / -1.727 | +0.277 / +0.206 / +0.151 / +0.107 |

- **Three-seed worst -2.924 / -3.161** (c12 -2.994 / -2.788; c14 -3.304 / -3.228): 0.07 better at slow 100, 0.37 worse at
  slow -40. Flat. c14's extra items are not what made rc14_s1 bad: every seed of c13 and c14 lies in the same 2.6-3.3 band,
  each seed a new draw.
- Leaders: s1 wb.ld -> fpw_q (-2.91, 11 levels), ex.bo -> crl_q (-2.88), out_flags_sv -> qm_nef / oa (-2.83 / -2.68);
  s2 run_c -> oa / ob (-2.82, 64 endpoints each: the operand registers again, now through the issue's copies);
  s3 wb_res -> w_val (lfs, -2.92), ex_v -> h.imm (-2.91, the head's load), wb.ld -> wb_res (-2.78).
- c13's n_f split had collapsed (31.3), so in c13 and c14 n_f and p_rd still had one net each.

### 31.5 c15: the copies made to hold, the head's load in eighths, WB's kinds as registers (built, proved; fits rc15_s1..3)
c15 = c14 with:
- **The originals kept as well as their copies**: p_rd and p_we (cf_fpx) and n_f (ipipe) get `keep`, so p_rdk / p_wek and
  n_fm stay copies. Measured on the post-map netlist (cpu-ref/alone/c15map, quartus_map kept and tools/nfo_map.tcl, new:
  nfo.tcl on `create_timing_netlist -post_map`): p_rd 236 loads over 5 cells and p_rdk 120 over 10 (12 a cell); p_we 196
  and p_wek 48 over 2 (24); n_f 228 over 20 and n_fm the MLABs' address loads; tp / ld 24 cells; issue_fa / fb / fc 5-8.
- **The head's coded load in eight copies** (ipipe hl0..hl7, each an eighth of the head; hl4 / hl5 on issue_ek beside hl0
  / hl1, hl6 / hl7 on issue_d beside hl2 / hl3; rc14_s1: issue_ek -> hl0[1], 67 loads, one 2.99 ns hop, -3.28). Post-map:
  27-36 loads a bit (c14 67-70). The check of the coded load against the priority it replaces holds every cycle.
- **WB's uop's kinds as registers** (cf_fpx wk_u, wk_w, wk_cf, wk_wf, loaded with the uop's move into WB on m2_go, which
  is the pipe's run_e and WB's own load; for rc13_s1 / rc14_s1 wb.ld / run_ef -> the retirement's decode -> cp_n -> ct_n
  -> fpw_q, -2.91 / -3.30, and pend_c, W's load, cw_* / by_*). Check: equal to the decode of WB's uop every cycle with
  WB valid. Plant WKQ: first planted as "lfd's first word counted as a unit retirement" (0 of 16: k_unit is 0 for every
  load, so that plant changed nothing; a wrong plant, recorded), then as "a unit op's retirement also taken as the WB
  side's write": 16 of 16 (fpchk).
c15map: Quartus 17 accepts it, 11,542 registers (c12 11,519). Quick check 32 programs (25001-25004, eight mixes) SAME and
equal to c12 to the cycle. Proof (logs/proof_c15.txt, from 29001, units c14's): differential every mix SAME but tlbx 88 of
100, the twelve DIFFERs today's assertion and identical to its end; tb75 as c12 (_bus 51 of 52, the known set 2 seed 2);
latency loops as c12; replays' busy cycles equal to c12's (2,693,676 / 1,938,186 a frame at 200), Real3D 4 of 4, 3 of 3,
6 of 6, 6 of 7 as c12.
Plants on the final c15 files (logs/plant.txt, fpchk from 29001): WKQ 16 of 16; HL (the head's code, every copy) 16 of 16,
caught by the coded load's own check (the message is in all 16 runs), which holds every cycle in the proof.

### 31.6 c15 in the chip (rc15_s1..3, measured), and where the method stops

| fit | chip ALM | CPU ALM | CPU setup s100 / s-40 / f100 / f-40 | failing s100 / s-40 | under -2.0 | boundary in / out (s100) | CPU hold, four corners |
|---|---:|---:|---|---|---:|---|---|
| rc15_s1 | 41,141 | 13,122 | -3.324 / -3.259 / +1.678 / +2.507 | 3481 / 2895 | 349 | -2.529 / -2.051 | +0.259 / +0.165 / +0.140 / +0.121 |
| rc15_s2 | 41,178 | 13,043 | -3.063 / -2.876 / +1.531 / +2.437 | 4190 / 3556 | 226 | -2.001 / -1.986 | +0.242 / +0.204 / +0.137 / +0.113 |
| rc15_s3 | 41,177 | 13,122 | -2.876 / -3.092 / +1.630 / +2.537 | 3092 / 2680 | 78 | -1.709 / -1.254 | +0.218 / +0.128 / +0.130 / +0.075 |

**c12 to c15 side by side** (three-seed worst, slow 100 / slow -40; failing CPU endpoints and paths under -2 ns at slow 100,
the three seeds' range; CPU and chip ALM; CPU hold, the worst of twelve):

| version | three-seed worst | per seed (s100) | failing | under -2.0 | CPU ALM | chip ALM | hold |
|---|---|---|---|---|---|---|---|
| c12 | -2.994 / -2.788 | -2.994 / -2.973 / -2.634 | 3,034-3,073 | 43-138 | 13,089-13,117 | 41,187-41,282 | +0.109 |
| c13 | -2.924 / -3.161 | -2.911 / -2.823 / -2.924 | 3,243-3,407 | 100-196 | 13,158-13,195 | 41,217-41,250 | +0.083 |
| c14 | -3.304 / -3.228 | -3.304 / -2.808 / -2.630 | 2,795-3,796 | 98-229 | 13,105-13,237 | 41,146-41,266 | +0.092 |
| c15 | -3.324 / -3.259 | -3.324 / -3.063 / -2.876 | 3,092-4,190 | 78-349 | 13,043-13,122 | 41,141-41,178 | +0.075 |

- **Three fits running without the 0.2 ns gain: the stop rule.** c13 is 0.07 better at slow 100 and 0.37 worse at slow
  -40; c14 and c15 are worse at both. Hold stays positive everywhere (+0.075 worst); the chip stays inside the cap (c15
  41,141-41,178, the smallest of the four).
- **The method did what it was built to do, and it did not move the number.** The FP operand family that led every fit
  from rc10 to rc12 is gone from the front (no oa / ob / oc endpoint leads on any c14 / c15 seed; on rc15_s2 rdaddr_reg ->
  ob is -2.53, 0.5 behind the leader). With the copies made to hold (c15), drivers of 17 or more loads carry 25 % of the
  route on rc15_s1's paths under -1.8 ns (rc12_s1 52 %). But the same 300-path sample under -1.8 ns appears on every kept
  fit since (197 on rc12_s1), and the front simply moves to the next family at the same slack: on rc15_s1 the issue into
  the head's load (w_sv -> fz -> issue_ek -> hl4[2], 34 loads now, one hop of 2.60 ns from X70 Y9 to X71 Y16 -> h.xc,
  -3.32), on rc15_s2 fwo_b -> dr_kb (-3.06, 5 levels), on rc15_s3 wb.ld -> wb_res (-2.88). A 34-load hop costs 2.6 ns there:
  it is the pocket's congestion, not the load count, that sets the hop's price on the issue's nets.
- **Reading for the next decision.** Two methods of RTL form (depth through c11, fan-out through c15) and three of placement
  (section 30) all leave the CPU between -2.6 and -3.3 ns on any seed, with 3,000-4,000 failing endpoints spread across
  dozens of families, 6-8 levels each, 65-70 % routing. A seed's worst is a draw from that band. What would move the band
  is less logic in the pocket (29.9: the pocket holds 70 % of the CPU) or fewer levels on the issue's loop (the issue
  decision is still 5-6 LUTs from registers before it fans out into the head, the operand registers and the units' sends).
  Both are the author's decisions (area items held; a different issue structure), not more copies.
- Nothing of c13-c15 is promoted: rtl/ipipe.sv and rtl/cf_fpx.sv stay c12, rtl/cf_fpu_units.sv c6. c13, c14 and c15 are
  frozen (rtl/frz/*_c13.sv, *_c14.sv, *_c15.sv; cf_fpu_units_c14.sv for c14 and c15; fit sources cpu-ref/src/c13-c15) and
  proved, zero cycles against c4. Of their forms, the ones worth keeping whatever comes next: the conversion port's
  exponent a stage early and FPRF from the case (c14), the stfs word in fewer levels (c13), WB's kinds as registers (c15),
  e_neq (c14). The copies are worth keeping only with the rule of 31.3: the original kept too.
