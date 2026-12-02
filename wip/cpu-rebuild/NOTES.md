# CPU rebuild: the 603e at 140 MHz (D-81, D-87)

Base: main dba80c1 (`git archive` into `tree/`; its rtl/cpu is byte for byte area-cpu's `snap/base`). Everything here is
in `sm3-builds/cpu-rebuild/`; nothing outside it was changed. Desk, bench and fits only: nothing on the board, nothing
committed. Rests on D-30, D-48, D-50, D-57, D-58, D-81, D-82, D-86, D-87, D-88; R61, R63, R105, R108, R129, R140,
R172-R175, R188, R192-R196, R200, R201, R202, R204 (drafts); review140's notes, traces and model.

## Handover (kept current; last updated 2026-11-29 19:50: v49 probed (102: fails, over budget); v50 built (103))

**Running state (2026-12-02, 23:00; read sections 202-204 first, then 199-201):** nothing is running. **The base is v89c (decided 2026-12-02, night; `proto/ipipe89c`, tree `wt/pZ89c`, the double unit `proto/dfpre`).** The seed sweep is done: no seed of nine passes G3 (best s4 -0.235 / -0.274, s9 -0.247 / -0.309; `fits/probeG89c_s1..9`). Ranked over nine (`tools/sinkfits.py`, `logs/sinkfits_v89c9.txt`, `logs/rank_v89c9.txt`): the single unit's S3 (six seeds), op_y from M2 (five), fb_sel (five), the single unit's S7 (four), crl_q (four). v89d (+ exm_q with ex alone) with the single unit's PC / TR (`proto/fpcs`) is proved (bench equal to v85, miter 0 mismatches) and measured on seeds 1-4 and 9 (`fits/probeG89d_s*`, `wt/pZ89d`): worse on four of five and the single unit +105 ALM, the projection about 1,175 free, under the line. **Stopped and reported (204): held for a decision on the ALM line; PC / TR not carried.** Merge diffs for the function track: `patches/v89/`. Instruments: `tools/q89s.sh`, `q89d.sh`, `full89d.sh`, `mcs.sh`, `mk89d.py`, `sinkfits.py`. Earlier state (2026-12-02, 17:30; read sections 195-198 first): nothing is running. **The operand network has a zero-cycle form that takes it off the top: v89b (`proto/ipipe89b`, `tools/mk89.py` then section 197's edits).** The TGPR bank is swapped into the file's MLAB rows 0-3 at the flush that changes MSR[TGPR], in the flush's own cycle and the three after it (tgc_q foretold with exc_q; the old row read from a fourth MLAB copy; issue held by drain0_q while rows remain, which never holds an issue on the bench because the fetch's first uop comes at c + 4), so no shadow reaches the operand choice; WB's value reaches the operands in two LUTs; m2_word has a copy for the operand LUTs. G1 passes with cycle counts equal to v85 on every run (`logs/full89b.out`). With the islands (`fits/probeG89b_s*`, tree `wt/pZ89b`): the pipeline -0.386 / -0.330 / -0.271, mean equal to v85 + SK's, but the operand inputs' TNS is -0.88 against -3.12 and none fails on s3, which is the best placement on file (two pipeline endpoints: flq -> cr_q, wb_exc -> h_pq; the double unit at -40). **G3 not passed; stopped and reported** with the leads of section 198 (flq -> cr_q; the double unit's pre-count; fs_y's first hop). Not carried: v89 (its copy of m2_res and the swap on port s's address cost more than they gave, 197). Instruments: `tools/opnl.tcl` + `tools/opnlsum.py` (operand paths with locations, hop by hop), `tools/full89.sh` / `full89b.sh`, `tools/q89.sh` / `q89b.sh`, `proto/ipipe89m` (the flush-to-issue counter). Earlier state (2026-12-02, 13:30; read sections 193-194 first, then 190-192): nothing is running. **Stopped by the rule and reported**: the highest offender is still the operand registers' inputs, and every zero-cycle form of them is now measured without a gain (v66 grouping, v72 levels, v88 every select a register: the family stays at three levels with 5.1-6.0 ns of routing); what is left for it (the operand choice over two stages, section 165) costs a cycle, which needs a decision. Section 192's form was not built: read node by node (`tools/opnodes.tcl`) it would not have touched the family's paths, and with the 'own ot' it names it breaks the ALM line (193). Measured this round: SK (`fits/probeG85k_s*`: the single unit +0.088 / +0.274 / +0.189, closes on all three); v88 + GT (`fits/probeG88_s*`: the pipeline -0.898 / -0.392 / -0.812, worse than v85 + SK's -0.295 / -0.218 / -0.474; the single unit +0.126 / +0.391 / +0.216). **Carried: SK and GT in `proto/fpas/ppc_fpu_sfn5.sv` (both on by default; SR, AS, KC, GR too). Not carried: v88 (`proto/ipipe88`, bench whole, cycles equal).** The base stays v85; its island tree with the current unit would be `wt/pZ85k` with sfn5 / sfn5_top copied from `proto/fpas` (not made). Next block by TNS: the double unit's operand pre-count (q_tag / sb -> u_pkb -> rkb, 6-7 levels; two fits of nine, to -1.126), a zero-cycle structural candidate inside the unit, but it cannot pass G3 while the pipeline fails on every fit. ALM line (chip): about 1,250-1,305 free (194). Earlier state (2026-12-02, 12:45; read sections 190-192 first, then 186-189):** nothing is running. Decided 2026-12-02: slack closes before anything moves on; the FP issue, group D and group F wait; rank the offenders and fix the highest by its structure, measured with the islands, seeds 1-3, H3 on as in v85. **Ranking (190): the single FP unit (S7) first; fix 1 (sfn5 SR, S7 restructured) built, proved and measured (191): S7 gone from the failures, the unit +0.407 on one seed; the pipeline is now the larger miss (-0.444, -0.237, -0.416). Fix 1b (S6's masks, SK) proved, not fitted. The next offender is the operand registers' inputs (192): designed on paper (each group self-contained: own select copies, own en / ot, own MLAB copy for x / xb / y / yb; about +130 ALM in the chip), not built.** The v85 island tree with the current unit is `wt/pZ85s` (copy sfn5 from `proto/fpas` for SK). The FRK bench gap is closed by the `ist` part in `tools/full85.sh`. Earlier state (2026-12-02, 11:15): nothing is running. **v85 (`proto/ipipe85`) passes G1 and G3 at 135 on seed 2 (+0.040 / +0.278, hold +0.134; 187) and is the base. With the FP islands no fit of v84-v87 passes as a whole; the best seed by version -0.501 (v83), -0.351, -0.341, -0.164 (v86n s1), -0.293 (v87n s3). I stopped by the plan's rule and reported (188, 189): the decisions asked for are in 188's list (H3; the seed set; a margin item that moves the floor, the units' second operand register being the instruction's next item).** v86 / v87 are measured variants (one MRU copy back, -85 ALM; the injected wait and the MRU compares), not carried over v85 until a decision. The single unit is `proto/fpas/ppc_fpu_sfn5.sv` (AS, KC, GR), proved by miter against sfn2 (Q0 = 0). Earlier state (2026-12-02, 10:15): v87 (= v86 + the bench's injected wait loaded without F2's hit + the MRU bypass compares from registered addresses; `proto/ipipe87`, H3 out `ipipe87n`) is on the bench (`logs/full87.out`, tb 52 / 52 so far) and its island fits are running (`tools/q86.sh`, `logs/q87.txt`, `fits/probeG87i_s*`, `probeG87ni_s*`; trees `wt/pZ87i`, `wt/pZ87ni`). **v85 (`proto/ipipe85`) passes G1 and G3 at 135 on seed 2 (+0.040 / +0.278, hold +0.134; 187) and is the base; v86 (-85 ALM) does not pass alone (188).** With the FP islands no fit passes as a whole; the best seed moves -0.501 (v83), -0.351, -0.341, -0.164 (v86n s1). The single unit is `proto/fpas/ppc_fpu_sfn5.sv` (AS, KC, GR), proved by miter against sfn2 (Q0 = 0). H3 is held for the author: its cost changes sign with the netlist (186, 187). The map's ALM leaves MLABs out: keep the line with chip figures. Island files only from `tools/mkisl.py`; the probe SDC's island keepers name the unit's entity. Earlier state (2026-12-02, 08:50): v86 alone (H3 on / off) is fitting (`tools/q86.sh`, `fits/probeG86_s*`, `probeG86n_s*`); the sfn5 miter with the kc and group forms is running (`logs/mas5.txt`). **v85 (`proto/ipipe85`: v84 + the replay's start as kept terms) passes G1 and G3 at 135 on seed 2 (+0.040 / +0.278, hold +0.134; 187); it is the base.** With the FP islands no fit passes as a whole: nearest v85n (H3 off) seed 3, the pipeline clean and the single unit 0.252 short on one path. The single unit is now `proto/fpas/ppc_fpu_sfn5.sv` (AS: the amount by two adds; KC: kc a stage early; GR: S4's first group on T1 and T2 apart), each proved by miter against sfn2 (Q0 = 0). H3 on / off changes sign with the netlist (186, 187): held for the author. v86 = v85 with the MRU's early read in two copies, not three (-85 ALM in the chip; bench whole, cycles equal). Island files only from `tools/mkisl.py` (a `patch` of the island diff landed in a debug block once, 187), and the probe SDC's island keepers must name the unit's entity (`sfn5_top`). The map's ALM estimate leaves MLABs out: keep the line with chip figures. Earlier state (2026-12-02, 06:40): the twelve v85 gate fits are queued by `tools/q85.sh` (`logs/q85.txt`; `fits/probeG85g5_s*`, `probeG85ng5_s*`, `probeG85_s*`, `probeG85n_s*`, three at a time through fit140.sh's gate) and the map figures by `tools/pmapq.sh` (`logs/pmap85.txt`); the v85n bench is running (`logs/full85n.out`). **v84 (v83 + the MRU's early read and M2's flush as kept terms) is measured four ways (H3 on / off, alone / with the islands): no variant passes G3 (186); H3 off reads better alone (lean, not a measurement) and level with the islands; H3 stays held for the author. The MRU's two copies cost about 170 ALM (MLABs), not a few.** v85 = v84 + the replay's start from S_RUN as kept terms (bench whole, cycles equal to v84 on all 188 runs). The island fits of v85 carry `ppc_fpu_sfn5` (`proto/fpas`: the single unit's amount as two adds with the op's choice after them; miter 0 mismatches in 21 M results, planted AS / AS2 caught) in place of sfn2. Earlier state (2026-12-02, 04:40): **v83 (`proto/ipipe83`: v82 + the predecode's SPR classes held in shape) is the latest version: bench whole; alone at 135 -0.272 / -0.389 / -0.040 (v82 alone passes on seed 1 of six); with the FP islands its pipeline passes on seed 1 (+0.085) and fails on 2 and 3 (184).** The single FP unit is decided: seven stages, no forward (`ppc_fpu_sfn2`, Q0 = 0); as an island it closes on about one fit in four. The FP units' presence costs the pipeline about 0.4 ns through the synthesis (183); two registers on each operand across the boundary (185); no LogicLock under this licence. H3 (define FM2C takes it out) is the first to go if margin is short. Instruments added: `tools/isl.py`, `fam135p.py`, `fploc.py`, `pathnodes.tcl`, `gsta.sh` (a timing script under the three-job gate), `mkisl.py`. Earlier state (2026-12-01, 23:00): **v82 (`proto/ipipe82`: v65 + H1 the 32 KiB I-cache + H2 the return stack + H3 the store log's merge in one cycle + three margin items) passes G1 and G3 at 135 on seed 1 (+0.114 / +0.206, hold +0.140; 177); it is the base.** The bench is now `proto/ipipe75/tb75.cpp` / `tb75k.cpp` with TB74R (`tools/sim75.sh`, `sim75k.sh`, `full75.sh VER`, `lat75.sh VER`). The single FP unit with the early forward is `proto/fpef/ppc_fpu_sfn3.sv` (173; its third form, kept as `ppc_fpu_sfn3_c.sv`, closes alone at 135 on one seed of three; the island beside v80 is `wt/pZ80f`, `fits/probeG80g_s*`). Earlier state: **H1 is done: v73 (`proto/ipipe73`, v65 + the 32 KiB I-cache) passes G1 and G3 at 135 on seed 1 (+0.029 / +0.016, hold +0.128; 171); it is the base for H2 and H3.** **The goal
(decided 2026-12-01 evening): a closed 135 MHz core, one system clock (7.407 ns), on the current design, base v65.**
G3: in the chip, rest relaxed, CPU paths at 135, setup >= 0 at both slow corners and hold >= +0.05 ns on at least one
of seeds 1-3; all three reported; the full chip at 135 when cheap. The 140 bar is retired; the re-stage is dropped
(165-166). No added cycle against today's core; nothing removed; the ALM line.
- **v65 (`proto/ipipe65`) passes G3 at 135 on seed 2** (+0.069 / +0.231, hold +0.106; `wt/pZ65c`, `fits/probeG135_s1..3`).
  With the FP units as islands beside it (`wt/pZ65frc2`, `fits/probeG135m_s*`) the integer half's own worst is -0.21
  on its best seed (170).
- **135 MHz trees**: the PLL's VCO at 810 MHz (`rtl/pll/pll_0002.v` of `wt/pZ65c135`), `SYS_HZ = 135_000_000`, the
  capture band 2.160 / 1.235 in the SDC; launch `MHZ=135 KEEPDB=1 systemd-run --user --scope -q -p MemoryMax=7G
  tools/prbm.sh TREE NAME SEED 20`. **The bar (6.667 ns) must be read by quartus_map as well as quartus_fit at 135**
  (the last lines of `wt/pZ65frc2/Model3.sdc`): without it the synthesis lets the predecode go to 11 LUTs.
- **Decided 2026-12-02: the single FP unit is the seven-stage reshaped form with NO early forward (`ppc_fpu_sfn2`, Q0 = 0; +2.43 % / +2.14 % on the win-back list). The forward forms of `proto/fpef` are not carried (178, 179). Next: the cost of the FP units' presence to the integer pipeline (section 181 on).**
- (superseded) Decided 2026-12-01 (late): the single FP unit is the seven-stage sfn2 form with the early forward; the +0.84 % / +0.61 % left against today's FP timing is accepted (win-back list). Built after H2's gate row, before H3's report.**
- The order (167, 168): (1) the single FP unit: seven stages close at 135 (`proto/fpisl/ppc_fpu_sfn2.sv`, Q0 = 0:
  +2.43 % / +2.14 %); its early forward is not built (+0.84 % / +0.61 % with it; zero not reachable from what is
  measured: 169); (2) done: 170; then, before the FP issue: **H1, the I-cache at 32 KiB as main's ISB = 1** (v65's is
  16 KiB: +11 to +16 % / +1.4 %; report it with its gate row), H2 a return stack, H3 the store log's merge in one
  cycle (168; `sm3-builds/speed-study/STUDY.md`); then the FP issue (with the FP store slot), group D, group F, each
  closing at 135.
- Measured and not carried on the integer half: v66-v70, v71m, v72, 65g4, pins (147-162). Instruments: `tools/alone.sh`
  (`PATHS=1`, `TAG=`, `XSDC=`, `XSDCF=`, `XFILES=`, `XQSF=`; never edit it while instances wait), `tools/asum.py`,
  `tools/fpsplit.py`, `tools/fpchip.py`, `tools/floor.py`, `tools/row.py`, `tools/g3.sh`, `tools/chipfail.tcl` +
  `tools/chipsum.py`, `tools/pfitx.sh`, `tools/price65.py`. Watch a batch with a monitor on the processes.

**State on 2026-12-01 (read sections 140-141 first):** base is v62 (`proto/ipipe62`); v64's forms are not carried. The floorplan measurement (probeZ62f, RAM sites pinned) did not move G3 and I stopped by the plan's rule. The per-hop analysis (`tools/hops.tcl`, `hopsum.py`, `dist.py`, `loc.tcl`, `locsum.py`, `ramloc.tcl`; kept databases probeZ62t s1, probeZ62f s1-3, probeP48r s1, probeZ62r s2) says the limit is hop count: about three LUT levels a path at 140 in this fabric. Next step, not started: count every family of four or more levels under +0.75 ns on the kept databases, with the ALM its three-level form costs, before any RTL. Nothing is running. Section 142: the tally is done (108 families under +0.25 at 140 on v62's normal fits; lists in logs/famcount_*.txt, tool tools/famcount.py); the per-family forms, their ALM and the cycle question are NOT done, and nothing was built.

Everything is under `sm3-builds/cpu-rebuild/`. Nothing on the board, nothing committed, the main checkout untouched.
Sections are numbered in the order written; the latest are 83-103. The draft study entry is `R-entry.md` (R208).

**Where it stands**
- `proto/ipipe49/ipipe.sv` is the current prototype (v49: multiply and divide, bench tb49.cpp, tools/sim49.sh,
  full49.sh; v48: CR0's zero by cases; v44: the head's load as a coded choice; v45: the decode slimmed;
  v46: the predicted way as a register, zero cycles measured; v47: rlwnm, sraw / srawi, cntlzw, extends, late CR0,
  Rc on the shifts; bench tb47.cpp, tools/sim47.sh, full47.sh): one file, the whole pipeline (F0-F3, queue, RR, EX, M1, M2, WB),
  both caches with fills, cast-out buffers and store log, the MMU as the 603e (BATs, segment registers, two 64-entry
  2-way TLBs, micro-TLBs, software table search), SPRs (SRR0/1, SPRG0-3, MSR, DSISR, DAR, DEC, SDR1, the miss
  registers, BAT writes), exceptions (DSI, ISI, three TLB misses, sc, program for an illegal word, external,
  decrementer), update forms, lmw / stmw, indexed byte / half (v38), addic. and the four carry forms (v39), the
  operand select as a coded choice (v40), group B (v41, rebuilt smaller in v43: two CR ports, BT written under a
  mask, one shared next-CR vector), XER as a register with SO / OV / OE / mcrxr / mfxer / mtxer (v42).
- Bench state: v44 passes the whole round on `tb43.cpp` (section 89), as v43 did (section 87); v45 passes the whole round
  (section 91). All elaborate in Quartus 17. v42 passed on tb42.
- Fit state: v40 closes on three seeds (section 83: +0.211 / +0.024, +0.236 / +0.287, +0.184 / +0.140).
  **v41 fails on all three** (section 85: -0.006, -0.118, -0.338 ns at slow 100 C; routing-bound paths it did not
  touch) and its B was +310 ALM, bigger than today's 262: replaced by v43. v42 is not probed (it carries v41's B).
  **v43 does not close either** (section 88: -0.079 / +0.105; +0.065 / -0.072, hold +0.007; -0.263 / -0.042),
  4,432 ALM mean: B + XER cost about +290 in the chip. The failing family is now the head load (h_v / hp into the
  head's registers, 5-6 levels, 5.2 ns routing).
  **v45** (v44's coded head load + the decode slimmed) closes two seeds of three (section 92).
- The probe tree `wt/probeR` (main 61d5786, old CPU replaced by a stub, wrapper `rtl/cpu/cf_probe.sv`) holds v43 as
  `rtl/cpu/cf_ipipe.sv`. The wrapper now takes v42's `c_xer` port into its mixing register (v41's wrapper is kept as
  `wt/probeR/cf_probe_v41.sv.bak`; versions before v42 need it back).
- Today's figure per group is measured (section 84): A 376, B 262, C 203, D 187, F 358, FP 6,054 (units 4,120),
  everything not yet built 7,397, the built part's equivalent 5,831 (map ALM). Bigger than today on my estimates:
  A, C, D, F (each has a plan to come in at or under today's), FP units (the double unit: decided, section 84).
  B: v41's form was bigger (+338 over v40 fitted, today's B 262); v43-v46's form measures 58-92 ALM in the chip
  with a checked stub (section 96): smaller than today's. A's rest (v47): +62 in synthesis; XER not yet measured.
- Tools added this session: `tools/stubmap.sh` (today's ppc_cpu with a group stubbed), `tools/entcmp.py` (per-entity
  diff of two map reports), `tools/pmap.sh FILE NAME [DEFINES]` (a prototype file alone through Quartus synthesis),
  `wt/mkstubA.py`, `wt/mkstubD.py`, `wt/mkstubFP.py`, `patches/stub/*.diff`, `wt/stubALL`.

**A round, in order** (one Quartus queue and at most two sims of mine at a time; every long job with
run_in_background, never a shell `&`, never a wait loop):
1. New version: copy `proto/ipipeNN` to `proto/ipipeMM`, edit; copy the bench (`proto/ipipe43/tb43.cpp`) if the
   model or generator changes; make `tools/simMM.sh` / `fullMM.sh` by sed from `sim43.sh` / `full43.sh`.
2. `tools/sim43.sh VER TAG 8` for a first look (ROTF 0 and 1; logs/sim_TAG.txt, coverage in logs/cov_TAG.txt).
3. `FAULTS="A_BREAK B_BREAK ..." tools/full43.sh VER`: the round every version must pass:
   52 runs (26 seeds x ROTF 0/1, four injection sets by seed % 4); 12 with wrong BTB targets (`-GBTINJ=1'b1`);
   12 in real mode; 16 with a D-cache eviction every ten cycles; 16 with an I-cache eviction every ten cycles;
   each named planted fault on 16 runs; CWGO_BREAK under D-eviction; TW_BREAK under I-eviction.
4. `tools/elab.sh VER` (Quartus 17 analysis and elaboration; it waits on the lock while a fit runs). Before every fit.
5. `cp proto/ipipeVER/ipipe.sv wt/probeR/rtl/cpu/cf_ipipe.sv`, check `ls fits | grep ZVER` is empty, then
   `for sd in 1 2 3; do tools/prb.sh probeR probeZVER $sd 3; python3 tools/near.py fits/probeZVER_s$sd/probe_worst.txt | head -8; done`
   (about an hour a seed when the queue is shared). ALM: `grep -m1 "ipipe:u_ip| " fits/probeZVER_s1/output_files/Model3.fit.rpt`
   (third column; M10K column 12 reads 78 = 54 of its own + the bench's memories).
6. NOTES section, R-entry section 15's table, this handover.

**Planted faults** (`+define+X`; each must fail some runs, and a new protection gets a new one that is seen to
fail before the feature counts as tested). Current set and where each is caught:
v43: CRLB_BREAK, CBM_BREAK, MTO_BREAK, M0_BREAK (weak: 2 of 16), and v41's CRL_FW_BREAK, MTC_FW_BREAK, CRRD_BREAK,
BCC_BREAK in the new form. v42: SO_BREAK, SOST_BREAK, MTXCA_BREAK, MCRX_BREAK, MCXFW_BREAK, CMPSO_BREAK. v40: NX_BREAK. v39: ME_BREAK, ADDICR_BREAK (weak: 2 of 16).
v38: IRQC_BREAK, HS_BREAK, DM_BREAK, UNPOP_BREAK, PN_BREAK, HZS_BREAK (needs 16 seeds: 6 of 32). v37: SRQ_BREAK.
v36: IRQ_BREAK, TW_BREAK (only under I-eviction stress). v34-35: SV_BREAK, PF_BREAK, CTX_BREAK_D, WAY_BREAK,
TG_BREAK, MMW_BREAK, ILP_BREAK, PU_BREAK2. v33: CWGO_BREAK (only under D-eviction stress, 1-3 of 16). Older ones
are in the file (`grep ifn\?def proto/ipipe43/ipipe.sv`): rerun any whose area a change touches.

**Room and estimate** (ALM in the chip, old CPU out; today's CPU is 13,328)

| version | ALM | probe's worst setup slow 100 / -40 C by seed (ns) |
|---|---|---|
| v23 | 2,814 | closes on five fits |
| v33 | 3,840 | off the line |
| v35 | 3,869 | +0.138 / -0.010; +0.004 / +0.082; -0.940 / -1.006 |
| v37 | 4,024 | +0.242 / +0.199; +0.462 / +0.351; +0.364 / +0.221 |
| v38 | 4,124 | +0.248 / +0.415; +0.257 / +0.435; -0.004 / -0.048 |
| v40 | 4,121 / 4,129 / 4,175 | +0.211 / +0.024; +0.236 / +0.287; +0.184 / +0.140 |
| v41 | 4,459 / 4,439 / 4,470 | -0.006 / +0.003; -0.118 / -0.054; -0.338 / -0.072 |
| v43 | 4,435 / 4,431 / 4,430 | -0.079 / +0.105; +0.065 / -0.072 (hold +0.007); -0.263 / -0.042 |
| v45 | 4,390 / 4,393 / 4,422 | **+0.317 / +0.330; +0.319 / +0.402**; -0.070 / -0.181 (one endpoint) |
| v46 | 4,400 / 4,349 / 4,371 | -0.108 / -0.085; -0.430 / -0.345; -0.168 / -0.191 |
| v47 | 4,432 / 4,460 / 4,424 | -0.143 / +0.074; -0.287 / -0.141; -0.156 / -0.171 |
| v48 | 4,448 / 4,470 / 4,449 | **+0.096 / +0.126; +0.001 / +0.133; +0.018 / +0.279** |

Estimate of the finished CPU (section 84, "today" measured by the stub method, my forms still desk): each group held
to today's figure or lower: built 4,124 + glue 280 + A 376 + B 130 + C 203 + D 187 + F 358 + FP issue 1,330 + FP units
4,515 = **about 11,500 against 13,328, about 1,800 freed** (11,100 with the double unit at today's size). Replace each
line with its measured increment as it is probed (B + XER comes with v43's probe).

**Agreed order of what remains**, with the next concrete step first:
1. Margin is judged on the three-seed spread and in the final full-chip fit; no chasing one seed's worst path unless
   it is structurally deep (5+ levels or a loop). v48 closes all three seeds (section 99). XER is about 29 ALM in the
   chip (section 100); group A's rest about 95 against today's 117. v49 (multiply, divide; section 101) is faster
   than today's on the traces but fails by 3.3-3.9 ns (its DSPs unregistered at the input) and is about 372 ALM
   against today's 259 (section 102): the multiply to be rebuilt with the DSPs registered at both ends, and the
   area measured by piece. v50 (group C, section 103) passes its bench and is not fitted. Then F, D, FP.
2. Group A, the rest (XER v42, the ALU pieces, Rc on the shifts and the late CR0 of the shifts v47 are done):
   multiply (no hold: DSPs in EX, sum in M1 / M2, a WB-class result like lha; mullw.'s CR0 is the first that really
   comes after M1, and a CR0 reader behind it must wait as in today's core) and divide (through the load-miss fix
   path, 35 cycles; count against today's before it goes in, D-48). Section 75 has the hookup notes. Budget: today's
   376 for the whole group (multiply / divide 259, the rest 117); v47's piece +62 in synthesis, XER not measured.
   (2026-11-30) decided: srawi on the rotator (section 97's form, the faster one at ROTF 0); built in v58.
3. Group C (byte-reversed, lwarx / stwcx., cache-block instructions, alignment exception; budget 203), group F with
   it (uncached path, HID0's enables / locks / flash invalidates, write-through, snoop, misaligned split; budget 358).
   Strings and eciwx / ecowx are not in today's core: not built (the rule of section 84).
4. Group D as today's core has it (mfsr / mfsrin / mtsrin, BAT read-back, time base, PVR, HID1 / IABR / EAR as stored
   rows, sync / isync, trap, dcbi's privilege, MSR[IP]; budget 187). Machine check, reset, SMI, trace, the
   breakpoint and the other privilege checks are not in today's core: not built (section 84's list).
5. FP as one group (budget 6,054 for everything FP, decided 2026-11-29): the issue, the 8-stage single unit,
   the per-FPR count, the multi-clock double unit (2,805, latency 12, no thirteenth clock); estimate 5,845.

**Open decisions and standing orders**
- **(2026-11-30) decided:** srawi on the rotator (section 97's form, the faster one at ROTF 0), built in v58 with the
  closure fixes. (It was declined on 2026-11-29.) Where a form costs cycles, the zero-cycle form is taken even if it is a little bigger, as long as its
  group stays within today's total; a cycle-cost option is held for a decision only where no zero-cycle form exists.
- Each version that passes its benches gets a "Bench pass vNN" line in this file (versions, benches, result).
- **(2026-11-29) decided: the double FP unit, option (a).** FP counts as one group under the "no bigger" rule: the
  FP total (issue, FPR file, FPSCR, load / store, units) must stay no bigger than today's 6,054 (section 84). The
  multi-clock double unit (2,805 ALM, latency 12, no thirteenth clock) is accepted inside that total; my estimate
  for the whole is 5,845.
- **(2026-11-29) decided, for group D and every other group: the rebuild matches what today's core does, not
  more.** Where the 603e manual asks for behaviour today's core does not have, it is not added in the rebuild; each
  such gap is written down (NOTES section 84, R-entry) as "not in today's core, not in the rebuild, for later".
  Group D is sized on today's behaviour. Everything today's core does stays (D-58 is about not cutting what exists).
  Section 80 found HID0's cache bits (ICE, DCE, the locks, the flash invalidates, NOOPTI) *are* in today's core
  (ppc_icache / ppc_dcache), so they stay in the rebuild (group F); the gaps are the other items section 80 lists.
- **(2026-11-29) decided: no change may make a group bigger than today's equivalent.** For every remaining group the new form
  must be no bigger than today's equivalent. So, per group, before building: (1) measure today's figure, not the
  line-count proxy of section 79: `tools/stubmap.sh NAME DIR` synthesizes today's ppc_cpu from a scratch copy of
  `maind/rtl/cpu` (61d5786) in which the group is stubbed (decode arms to OP_ILLEGAL **and** the core's own arms and
  predecode-bit uses to constants: Quartus does not prune behind a register by itself), and the figure is
  `stub/base` minus `stub/NAME` in the map's ALM estimate; `wt/stubB` is the example (the CR group). (2) design the
  group no bigger, sharing what is built. (3) where a bigger form is needed for 140 MHz (the double FP unit: 2,805
  against 2,025, today's reaching 119 MHz alone), look for a smaller form that closes; if none, write it up with
  the numbers as held for a decision and **do not build the bigger form until it is decided**. Measured (section 84):
  my estimate is bigger than today's for A (+74), C (+87 after the rule below), D (+183), F (+142) and the FP units
  (+395, the double unit +780); B and the FP issue are smaller. Each of A, C, D, F has a plan in section 84 to come
  in at today's figure or under; the double unit was decided there.
- D-93 (taken): sign-extending loads a stage later (class 3). Option 1 (the predicted way in the RAM's address)
  stays **held** as the fallback; do not build it without a decision.
- D-88: the TLB exactly as the manual; no bigger TLB, no hidden victim TLB.
- D-58: full 603e behaviour; nothing cut because the games do not use it.
- D-48 / "no slower": any change that adds a cycle is first looked at for a zero-cycle form, else held with its
  price, held for a decision. Cycle gains are welcome.
- D-87: no negative slack at any corner. No thirteenth clock for the double FP unit.
- Invalid forms (rA = 0 or rA = rD in an update load; rA in lmw's range) are not generated by the bench and not
  yet set against the manual.

**Things only the notes will tell you**
- The bench's programs are 316 words (words 0x248-0x2FF and 0x344-999 of a page); a seed runs a small part of
  that in loops. A new pattern often does not run at all on eight seeds: put a counter in the model (`g_cov`,
  `g_cov2`) or in the RTL under a COVnn define, and look before trusting a pass. Three planted faults passed
  16 of 16 at first for this reason (DM, HZS, CRRD).
- Model and RTL agreeing is not the same as right: the DSI handler's skip did nothing for six versions, and Rc
  on slw / srw is dropped by both today.
- A random jump target or a random register in LR / r0 that leaves the page ends a run's coverage silently.
  Words that must not be entered from outside are marked `prot[]`; r0 is the bench's scratch (handlers save it,
  except the ISI's, which resumes at a landing slot).
- The model masks unaligned addresses; the bench never makes one (misaligned accesses are group F).
- "Eviction stress" in sections before 73 means D-side only.
- `tools/simx.sh VER TB TAG N "pm pe pwn ipn imn evn edn real"`: evn is the I side, edn the D side.
- Quartus: declarations must precede use (Verilator does not care): elaborate before every fit. `keep` is
  needed where a select's shape matters (v40). An MLAB with a registered read may be built as a block RAM whose
  output register is your pipeline register (v35 seed 3): put a flip-flop after it.
- `tools/prb.sh` deletes the fit's database after the probe; rerun the fit if probe.tcl must be run again.
- The probe measures the prototype's own paths with the old CPU out. It says nothing about the pipeline beside
  the FPU.

## Layout
- `tree/`: dba80c1. `snap/base`: its rtl/cpu. `spk/base_s1`: ppc_cpu alone at 140 MHz, seed 1, the database kept
  (`tools/spk.sh` is area-cpu's with my paths; `tools/census.tcl` + `tools/census.py` the census by mechanism).
- `tools/idec.py` (integer decode), `tools/icensus.py` (cycles by cause and class, dependency distances),
  `tools/imodel.py` (the re-staged pipeline's rules counted on a trace, branch outcomes, direction predictors);
  outputs in `model/`. The traces are review140's (`../review140/trace/*.bin`, 1bf55dd, read in place).
- `proto/ipipe/ipipe.sv` (v1), `proto/ipipe2/ipipe.sv` (v2), `proto/ipipe3/ipipe.sv` (v3): the integer pipeline
  prototype; `proto/ipipe/tb/tb.cpp` its bench (a reference model of the subset, random programs, injected misses and
  faults); `tools/vbuild*.sh`; `proto/fits/<name>`: standalone fits (`tools/pfit.sh`, cpu140's settings; `tools/pw.tcl`
  corners and worst paths; `tools/fam.py` the failing families). `logs/sim_*.txt` the bench runs.

## 1. Where today's CPU fails at 140 MHz, by mechanism
`spk/base_s1` (ppc_cpu of dba80c1 alone, 140 MHz constraint, seed 1): setup -2.852 / -3.293 ns (slow 100 / -40 C), TNS
-7,037 / -5,947, hold +0.121 or more, 100.05 / 95.82 MHz, 13,898 ALM; 7,085 failing endpoints at slow 100 C. It is
area-cpu's base_s1 again (same numbers), kept so the paths can be read. `census.py` takes each failing endpoint's worst
path and the nets it passes through (first match in this order):

| mechanism | endpoints | % | TNS % | worst ns | mean levels | mean route ns |
|---|---|---|---|---|---|---|
| through a hold / advance net (mh_*, m_adv*, m_ok*, qh_*, fh_*, f_en, ex_hold, mem_hold, f_hold, q_pop*, md_start, d_start) | 3,106 | 43.8 | 43.7 | -2.50 | 4.4 | 5.39 |
| through a kill / redirect net | 101 | 1.4 | 2.1 | -2.42 | 5.2 | 5.70 |
| through load-use / FP hazard / scoreboard | 133 | 1.9 | 3.0 | -2.61 | 5.2 | 5.60 |
| D-cache RAM or lookup | 508 | 7.2 | 6.0 | -2.75 | 4.9 | 5.10 |
| I-cache RAM or lookup | 733 | 10.3 | 13.0 | -2.78 | 4.8 | 5.00 |
| translation compares in the core | 22 | 0.3 | 0.6 | -2.42 | 5.9 | 5.17 |
| FPU internal | 703 | 9.9 | 7.5 | -2.44 | 4.2 | 3.82 |
| core <-> FPU (operand select, bypass, results) | 957 | 13.5 | 12.0 | -2.85 | 3.5 | 5.70 |
| queue head decode into EX | 115 | 1.6 | 2.6 | -2.78 | 5.4 | 5.64 |
| muldiv | 98 | 1.4 | 0.5 | -0.47 | 1.0 | 3.49 |
| ALU / forwarding into the operand registers | 65 | 0.9 | 1.6 | -2.85 | 5.4 | 5.86 |
| special registers / commit | 156 | 2.2 | 2.7 | -2.34 | 5.2 | 5.44 |
| other | 388 | 5.5 | 4.7 | -2.46 | 4.7 | 4.80 |

Levels: 0-2 621, 3 1,132, 4 1,458, 5 2,695, 6 945, 7 224, 8-9 10. Mean route 5.17 ns against 2.29 ns of cells: 0.96 ns
a hop. The hold nets are 44% of the failure by endpoint and by TNS, twice R196's what-if figure (23% of the TNS when
every hold and commit came from a register): the what-if counts what the TNS loses, and most of those endpoints have a
second failing path behind the first. The census counts where the worst path goes.

## 2. Where the cycles go (review140's traces, 1bf55dd, warm frames 2-4, busy cycles)
`icensus.py`: Daytona 2 race 4302, 7,167,394 busy cycles for 2,777,988 busy issues; Sega Rally 2 start 5620,
5,437,269 for 1,908,524.

| cause | D2 race % | SR2 start % |
|---|---|---|
| issue | 38.8 | 35.1 |
| FP dependency + FPU busy | 17.2 + 2.9 | 21.4 + 2.5 |
| data wait | 12.7 | 8.6 |
| fetch bubbles | 10.0 | 4.9 |
| I-miss | 8.2 | 3.8 |
| load-use | 4.7 | 2.2 |
| EX held other | 3.0 | 17.0 (13.7 of it a bc held in EX: the I/O polls) |
| hard redirect (its one cycle) | 1.85 | 1.12 |
| muldiv | 0.5 | 3.4 |

Branches (`imodel.py`, outcomes from the retirement pcs):
- Every third conditional branch ends in a hard redirect: D2 86,862 of 259,696 bc (33.4%), SR2 55,652 of 165,819
  (33.6%). The cycles lost behind each (the redirect, the refill and any miss, counted while ID was empty) are 5.0 and
  4.4: 6.10% and 4.53% of the busy frame. All hard redirects together (bclr, rfi, exception entries too): 132,289
  and 61,152 events, 571 k + 132 k and 214 k + 61 k cycles.
- The static rule alone (backward taken, the y bit reversing) would mispredict 40.5% / 37.0% of them; the core's own
  count, with its look-ahead and BTB, is the 33% above.
- A table of 1,024 two-bit counters indexed by the pc (2,048 bits, no tag) leaves 26,231 (10.1%) and 9,609 (5.8%)
  mispredicts. At today's cycles per redirect that is -4.26% and -3.74% of the busy frame (256 counters: -3.91 /
  -3.70; one counter a branch: -4.51 / -3.77; gshare 4,096: -3.59 / -3.93).
- Soft redirects (fetch bubbles with no hard redirect before them): 124,905 events, 283,777 cycles (4.0%) on D2;
  50,838 events, 83,563 cycles (1.5%) on SR2. By the instruction before the bubble: bc 4.3% / 3.35%, b 1.8% / 0.4%,
  bclr 1.3% / 0.4% of the busy frame (hard and soft together).

Calibration of the rigid count (every added bubble a lost cycle, nothing absorbed) against RTL runs on the same core:

| change | rigid count D2 / SR2 | RTL (R196, 1bf55dd) |
|---|---|---|
| load-use 3 (LU2 = 0) | +1.15% / +1.34% | +1.07% / +1.44% |
| one cycle more after every hard redirect (xrh) | +1.85% / +1.12% | +0.81% / +0.68% |

Good for operand waits; redirects are over-counted about twice (a later redirect's target often waits on something
that would have held it anyway). So the predictor's figure above is a ceiling; scaled by xrh's ratio it is about
-1.9% / -2.3%. It needs an RTL run on the replay bench before it is counted on.

What the re-staged integer pipeline's rules cost (rigid count):

| rule | D2 race | SR2 start |
|---|---|---|
| load-use 3 | +1.15 | +1.34 |
| rotate-and-mask a cycle later than add / logical (a "mid" class) | +0.50 | +1.88 |
| shift by register / cntlzw / mfmsr / mfcr results two cycles later | +0.30 | +0.13 |
| a record form's CR0 a cycle later for a bc right behind it (add. / andi. / rlwinm. ; bc: 49,085 / 24,908 pairs) | +0.68 | +0.46 |
| store data taken late (today it waits in ID): recovered | -0.28 | -0.02 |

## 3. The prototype (proto/ipipe*)
What it is: F0-F3 (a stub: an instruction RAM, a predecode register, the program-order distances), a queue, RR, EX,
M1, M2, WB. An integer subset (addi, addis, addic, subfic, add / subf / addc / subfc / adde / subfe / neg, the
logicals and their immediates, rlwinm, rlwimi, cmp / cmpi / cmpl / cmpli, record forms, slw, srw, lbz / lhz / lha /
lwz / lwzx, stb / sth / stw / stwx, b / bl / bc / bclr with CTR, mflr / mfctr / mtlr / mtctr), a four-way D side as
cpu140's dl0 (tag and byte-lane M10Ks, a four-entry micro-TLB), speculative CR / CA / LR / CTR in EX with committed
copies in WB and a restore on a fault, a registered redirect, one hold. Branches are predicted not taken (the stub
has no predictor). No FPU, no interrupts, no MMU beyond the lookup, no update forms, no multiply, no fill (a lookup
that really misses spins: the bench keeps to four mapped pages and injects misses that are replayed).

Proof it works (`tb.cpp`, every retirement's pc, GPR and value against the model; the committed CR / LR / CTR / CA at
the end): v1 40 runs, v2 32 runs, v3 32 runs of 300,000-500,000 retirements, misses injected 1 in 3 to 1 in 15
lookups, faults 1 in 40 to 1 in 300 memory uops, ROTF 1 and 0: all PASS. Planted faults caught: no store-to-load
check, the load's M1 hazard off, no drain after a flush, no CR restore on a fault, no CR forward, no LR / CTR hazard,
no kill of the wrong-path uop, no replay capture, no CTR forward from mtctr (9 of 10, planted in v1; the tenth, the
CTR forward behind a decrementing branch, was not reached by the generator in the seeds I read).

Fits (alone, 5CSEBA6U23I7, seed 1, slow 100 C Fmax; setup slow 100 / -40 C at the constraint):

| version | hold | rotate | constraint | Fmax | setup | failing | ALM |
|---|---|---|---|---|---|---|---|
| v1 | registered (run_q), decided at the end of M1 from the tag compare | in the loop | 165 | 124.1 | -1.999 / -2.038 | 683 | 2,144 |
| v1 | | a cycle later | 165 | 119.6 | -2.299 / -2.554 | 673 | 2,171 |
| v1 | | in the loop | 145 | 127.6 | -0.941 / -1.033 | | 2,157 |
| v1 | | a cycle later | 145 | 117.1 | -1.642 / -1.764 | | 2,194 |
| v2 | one LUT pair after M2's registers (run = run_q & !m2_bad) | in the loop | 165 | 126.3 | -1.858 / -1.714 | 1,812 | 2,410 |
| v2 | | a cycle later | 165 | 135.5 | -1.317 / -1.403 | | 2,403 |
| v2 | | in the loop | 145 | 133.4 | -0.601 / -0.459 | | 2,433 |

v1's failing families at 165 (worst ns, levels): a record form's CR0 from EX's result (op_x -> rotate -> result ->
zero test -> cr_q: -2.00, 7); the tag M10K -> compare -> miss -> run_q and the hold's state (-1.52, 5); the stub's
predecode (-1.45, 7); the ALU loop with the rotate in it (-1.2 to -1.5, 5); M2's way select into the operand registers
(-1.2, 5-6); EX's sum through the replay select into the arrays' address (-1.10, 3 levels, 3.8-4.7 ns of route); the
issue into the queue's and the slot tracker's next state (-0.9, 4-5); the tag M10K -> compare -> m2_hit (-0.92, 3).

v2 took the record forms' CR0 to M1's result register, made the head's hazard a register (both next states of the
slot tracker made ahead), gave the arrays' address an adder of its own with the replay's address chosen in front of
it from a register, the load's value a late place of its own in the operand select, three copies of the operand
registers, a predecode register in the stub, and decided the hold in M2 from registers through two LUTs into every
enable. That last one alone made 1,812 endpoints fail (m2_hit -> m2_bad -> run -> the register file's write and
every stage's enable, -1.6 ns with 5.3 ns of route): my own small pipeline reproduces the core's largest family the
moment the hold is not a register.

v3: the hold a register again, decided at the end of M1, with the compare made shallower: the page comes from the
base register's micro-TLB match made in EX (taken on trust while the displacement stays in the page; a replay
translates its registered EA exactly), so M1 compares four tags against one registered page instead of sixteen tag
and entry pairs. Fits: see the table at the end of this file.

## Wrong turns
- I launched a second queue of fits while my first was still running, so two of my Quartus jobs ran at once for about
  two minutes (three machine-wide with another job's, at the cap, not over it). My first attempt to stop the
  second queue was refused by a safety check (the command also held an `rm -rf`); I stopped it by PID in a plain kill,
  found its quartus_map left behind as an orphan three minutes later and stopped that by PID too after reading its
  working directory.
- My first `quartus_map --analyze_file` of ipipe.sv ran outside quartus.lock (a few seconds).
- v1's first fit stopped in analysis: `ex` was used above its declaration (Verilator accepts it, Quartus 17 does
  not), and I had analysed the file before the edit that did it, not after.
- I expected a pipeline written to the three-to-four level rule to land near 150 MHz on the first fit. It landed at
  120-126.
- `dist` is a SystemVerilog keyword.
- The bench's first generator never put a compare, a record form or an LR / CTR write directly in front of its
  reader, so two planted faults passed until it did.
- v2's hold through two LUTs: I thought one LUT pair on a net from four registers would be cheap. It was the worst
  family of the three versions.

## 4. v3's fits, and what they say
| fit | rotate | constraint | seed | Fmax slow 100 C | setup slow 100 / -40 C at the constraint | at 140 MHz (slow 100 C) | failing | ALM |
|---|---|---|---|---|---|---|---|---|
| ip3_0_150 | a cycle later | 150 | 1 | 147.69 | -0.104 / +0.046 | +0.37 | 2 | 2,302 |
| ip3_0_150_s2 | a cycle later | 150 | 2 | 147.75 | -0.101 / -0.026 | +0.37 | | 2,302 |
| ip3_0_150_s3 | a cycle later | 150 | 3 | 142.92 | -0.330 / -0.237 | +0.15 | | 2,305 |
| ip3_1_150 | in the loop | 150 | 1 | 139.80 | -0.486 / -0.312 | -0.01 | 28 | 2,304 |
| ip3_0_165 | a cycle later | 165 | 1 | 145.01 | -0.835 / -0.738 | +0.25 | 203 | 2,300 |

Hold +0.116 ns or more at every corner in every fit; the fast corners +2.3 ns or more.

- Three rounds took the same pipeline from 117-128 MHz to 143-148 MHz. The step that mattered most was the hold: a
  register fed by a shallow compare (v3) against a register fed by a deep one (v1) or no register (v2).
- At 150 the two endpoints left are M2's way select and M1's result into the operand registers (four levels, 4.3-4.8
  ns of route). At 165 the list is 203 long and its paths are two to five levels with 3.5-4.8 ns of route: run_q into
  the queue's 850 flip-flops (two levels, 4.3 ns), ex_tt into the operand copies (three levels, 4.5 ns), the compare
  into the CR. Depth is no longer what fails; fan-out and distance are.
- So the central claim stands in part: the integer pipeline with forwarding, load-use 3, precise flushes and a
  registered hold closes 140 MHz alone on three seeds (+0.15 to +0.37 ns). It does not have the 1.5 ns a block needs
  before it joins the chip (165-170 MHz alone), and the rotate has to leave the loop to get even this.
- What the next round should change, from the 165 list: the queue in MLAB with only its head in registers; run_q
  copied by stage and by block; ex_tt, the mask and the selects copied per operand; the way select's AND made in M1
  beside the alignment where the hit allows; then the same block inside the chip by review140's probe.

## 5. The cycle ledger against main (percent of the busy frame, Daytona 2 race / Sega Rally 2 start line)
| item | D2 | SR2 | source |
|---|---|---|---|
| load-use 3 | +1.12 | +1.57 | RTL, R204 |
| the single unit at LS 8, no early forward | +3.96 | +3.73 | RTL, R204 |
| two more fetch stages, hard redirects | +1.6 | +1.4 | RTL per stage (R196 xrh), doubled |
| ... soft redirects | +0.3 | +0.3 | est. (R196) |
| a record form's CR0 a cycle late for the bc behind it | +0.68 | +0.46 | trace count |
| shifts by register and the like two cycles later | +0.30 | +0.13 | trace count |
| the hold's resume from a register, a cycle a miss or replay | +1.3 | +0.4 | desk |
| serialising commits a stage later | +0.16 | 0 | desk, R196 |
| **costs** | **+9.4** | **+8.0** | |
| (the rotate a cycle later, if taken) | +0.50 | +1.88 | trace count |
| counters (1,024 x 2 bits) with the two stages, in place of the two redirect lines | -1.0 to -2.2 | -1.9 to -3.2 | trace count; the low end scaled by xrh's RTL / count |
| the FP store's data taken late (store buffer) | -2.0 to -2.9 | -2.0 to -2.9 | model (R201, review140) |
| an integer store's data taken late | -0.28 | -0.02 | trace count |
| **net with counters and the store buffer** | **+2.4 to +4.5** | **+0.5 to +2.7** | |
| net with neither | +9.4 | +8.0 | |

Not in the ledger because I have no number: the double unit's depth at 140 (each stage +0.66% / +1.08%, review140),
store-to-load forwarding (the prototype replays a load one or two places behind a store to its word; fctiwz, stfd,
lwz is that pattern), indexed loads whose page is not the base register's (the sine table's lfsx), the TLB miss
path (D-88), a BTB looked up by the pc itself for the soft redirects (4.0% / 1.5% of the busy frame today).

## Not done
- The front end, the FPU, the MMU proper, a real fill, a store buffer, update forms, multiply, interrupts: none is
  in the prototype. Its front end is a stub and its predictor is "not taken".
- No RTL measurement of the counter table or the store slot on the replay bench; their figures are counts and models.
- The prototype inside the chip. Three seeds of one fit, one seed of the others.
- The planted faults were run against v1 only; v2 and v3 were run against the model, not against planted faults.
- Area of the real core: desk only.
- The kept databases (spk/base_s1/db 95 MB, proto/fits/ip2_1_165/db and ip3_0_165/db 40 MB each) are left for path
  queries; they can go.

## 6. Milestone 1a: the branch-direction table in today's core (D-90), against main a7ff0b1
`main/` is a7ff0b1 by git archive; `wt/dir` the patched tree; `patches/dirn.patch` (against a7ff0b1's rtl/cpu:
ppc_pkg.sv, ppc_core.sv, ppc_cpu.sv; applies with patch -p1). `rep/` is kit's replay bench with a7ff0b1's file list
(m3_sdr_cal added); `tools/rbuild.sh`, `run1.sh`, `rep2.sh`, `repsum.py`, `cpubench.sh`, `hostile.sh`, `d2at.sh`.

What it is (ppc_core DIRN, 0 = off and the default; ppc_cpu takes it from the macro M3_DIRN):
- One M10K of DIRN two-bit entries, read at fetch_pc[11:2] as a request goes out, so the entry is there with the
  word. An entry counts how often that branch went against the static rule (0-3: up on a disagreement, down on an
  agreement). For a conditional bc the predicted direction is the rule's, reversed while the entry is 2 or 3. A table
  of zeros is the static rule exactly.
- The entry rides with the word through the queue (pd_t's new dv, PDW 77 -> 79) into EX. As a conditional bc leaves
  EX its outcome against the rule goes into one flip-flop and the entry is written a cycle later.
- Nothing else changes: the look-ahead still overrides the prediction where it resolves a branch at fetch (and EX's
  check of that stands), the BTB's check uses the same predicted bit, EX resolves every branch as before. b, bclr
  and bcctr are untouched. One-word fetch only.

Cycles (replay bench, warm frames 2-4; "vblank" is the bench's 2.1667 M cycles):

| run | D2 race 4302 | SR2 start 5620 |
|---|---|---|
| main (base), bench clock 130 | 1.0243 (frames 1.0258, 1.0243, 1.0229) | 0.7652 |
| DIRN = 0 in the patched tree | frame rows identical to main, both snapshots | |
| DIRN = 1024, bench clock 130 | 0.9991, 1.9944, 1.0046 (see below) | 0.7406 (**-3.21%**) |
| main, bench clock 120 | 1.0339 | |
| DIRN = 1024, bench clock 120 | 0.9992 (**-3.36%**) | |

- At the bench's 130 MHz Daytona 2's frame goes from 1.026 to 0.999 vblank: it now ends inside one vblank, so the
  game's pacing takes over (the next frame reads 1.99, the one after 1.005) and the three-frame mean means nothing.
  Frame 2 alone is -2.60%. With the bench clock at 120 MHz both builds are over a vblank in every frame and the
  comparison is clean: -3.36%.
- By cause, frame 2 at 130: Daytona 2 redirect cycles 43,634 -> 20,419, fetch bubbles 237,488 -> 167,514; Sega
  Rally 2 20,316 -> 3,769 and 90,564 -> 40,043. Daytona 2 retires about 21,000 more instructions a frame in the busy
  window (it polls its DMA and the Real3D more often while it waits for them), and Sega Rally 2's bc held in EX
  behind its I/O polls grows 11,700 cycles: time that waits on hardware does not shrink.
- Daytona 2's Real3D word stream is main's on every frame (r3dw hashes equal). Sega Rally 2's follows the CPU's
  timing, as in every earlier run that changed it.
- Against my own figures: the rigid count said -4.26% / -3.74%, the scaled one -1.9% / -2.3%. Measured -3.36% /
  -3.21%.

Proof that only timing moves:
- ppc_core and ppc_cpu against the ISS with DIRN = 1024: test_cpu 200 seeds (652,445 instructions, 2,067,961
  cycles), --loops 100, --fpchain 100, --rdy 30 100, test_cpu_sub ISB 0 200 seeds, ISB 1 100: all PASS.
- A hostile predictor (`wt/dirh`: the predicted direction of every conditional bc flipped at random by an LFSR):
  test_cpu 200 seeds and --loops 200 seeds PASS (2,168,763 and 3,089,175 cycles): any table content is safe.
- The replay's built-in checks (a branch resolved at fetch never mispredicted in EX, the LRA target check, the
  step-1 invariant) stayed silent through all runs.

Area and timing, ppc_cpu alone at 140 MHz, seed 1 (`spk/dir_s1` against `spk/base_s1`):

| | setup s100 / s-40 | TNS s100 | failing | ALM | registers | M10K |
|---|---|---|---|---|---|---|
| main | -2.852 / -3.293 | -7,037 | 7,085 | 13,898 | 12,744 | 63 |
| DIRN = 1024 | -3.302 / -3.075 | -7,943 | 7,778 | 13,878 | 12,776 | 64 |

One seed each; main's own three seeds span -3.07 to -3.29 at slow 100 C (R196). The table's own failing paths: EX's
hold into the two flip-flops that take the entry from the queue head (-1.01), the branch outcome into its flip-flop
(-0.59). Nothing of it is near the worst path, and the table's output into the prediction is not in the failing list.

## 7. Milestone 1b: the FP store slot in today's core: not built
I read the store's path through ppc_core and ppc_dcache to place it and did not find a form I could build and prove
in this pass:
- In the core, a parked store has to make its request later on EX's port. Answers come back as bare d_valid pulses in
  request order and are owned by WB then MEM (ans_wb, ans_m); a request from outside the pipeline needs its own place
  in that order, on the nets (d_valid into the holds) that are already the CPU's worst.
- Re-injecting the store as a uop when its data lands avoids that, but the injected uop must not be translated
  again, replaced by an interrupt or retired twice, and it puts another source on EX's operand registers.
- In the D-cache, the store buffer (sb_*) is a one-cycle staging register between the lookup and the write, not a
  place a store can wait: a waiting entry touches the loads' byte forward, the write port's turn-taking, the miss
  holder's merge, single accesses, the snoop's quiet test and d_idle.
- It only pays if later accesses pass the parked store by an address compare (review140: 0.1% without), and that
  compare is on EX's sum.
So its price is still the model's (about -2% on both frames, R201). It belongs in the new D-cache (milestone 4),
where the store buffer is built for it.

### The table in the full chip (140 MHz, dual, release, seed 1; `tools/fit140.sh`, kit's with my paths)
| fit | ALM | LABs | M10K | system setup s100 / sn40 | TNS s100 | least hold | u_core failing / worst |
|---|---|---|---|---|---|---|---|
| mainb_s1 (a7ff0b1) | 41,289 | 4,190 | 536 | -4.293 / -4.271 | -19,177 | -0.497 | 7,220 / -4.293 |
| dirn_s1 (a7ff0b1 + dirn.patch, M3_DIRN=1024) | 41,380 | 4,190 | 537 | -4.878 / -4.689 | -19,740 | -0.284 | 7,062 / -4.878 |

It fits (+91 ALM, +1 M10K). One seed each: the setup difference (0.4-0.6 ns) is inside what seeds of one tree have
shown (R204's fits span 0.7 ns), and both have negative hold on this seed. More seeds of the board build are being
fitted outside this folder (sys140/fits/dirn140_s*). RBF: fits/dirn_s1_7c209c10.rbf (not board-tested, negative hold).

## 8. Milestone 2, first round: the queue in MLAB, the hold in five copies (proto/ipipe4)
v4 is v3 with the queue's entries behind the head in an MLAB (the head a register, loaded on the issue's enable) and
run_q as five registers, one a stage (a Verilator check holds them equal). Cycle for cycle v3 on the bench; 24 runs
of 400,000 retirements with misses and faults injected, all PASS.

| fit | rotate | constraint | Fmax slow 100 C | setup slow 100 / -40 C | failing | ALM |
|---|---|---|---|---|---|---|
| ip4_0_150 | a cycle later | 150 | 147.97 | -0.091 / -0.123 | | 2,048 |
| ip4_0_165 | a cycle later | 165 | 137.12 | -1.232 / -1.288 | 265 | 2,048 |
| ip4_1_165 | in the loop | 165 | 136.54 | -1.263 / -1.140 | | |

- 250 ALM smaller than v3 and no faster: 148.0 MHz at a 150 constraint (v3 147.7), and at 165 it is worse than v3
  (137 against 145), one seed each. run_q into the queue is gone from the list; what is there now is every
  five-level path at once: the base register into the micro-TLB match and the page's select (op_xb -> lk_pa, -1.23),
  the slot values through the operand select (s_m1 / s_wb / m1_res -> op_*, -0.8 to -1.1), M2's way select into the
  operands (-0.9), the compare into the CR (-0.9), the tag M10K into the hold's copies (-0.75, four levels).
- So fan-out was not the whole of it. To pass 150 the five-level stages need a level taken out each:
  the forward selects made a cycle ahead for both next heads and registered (as the hazard already is), so the
  operand select is two levels of AND-OR from registers; the micro-TLB match registered in EX and the page chosen in
  M1 beside the arrays' output; the compare's CR field through its own register. That is the next round (v5).
- The Fmax at a 165 constraint reads 8-11 MHz lower than at 150 on the same RTL (v3: 145.0 / 147.7; v4: 137.1 /
  148.0): the fitter gives up evenly once nothing can close. 150 is the honest constraint until a version passes it.

## 9. Milestone 2, second round: v5 (proto/ipipe5), and why single-cycle stages behind an M10K stop near 148 MHz
v5 = v4 with the forward selects made a cycle ahead for both next heads and registered (fs_*; a Verilator check holds
them equal to the selects made in the cycle), the micro-TLB match registered in EX with the page chosen in M1, and
a compare's CR field written a stage after its result. 24 bench runs of 400,000 retirements, all PASS.

| fit | rotate | constraint | Fmax slow 100 C | setup slow 100 / -40 C | ALM |
|---|---|---|---|---|---|
| ip5_0_150 | a cycle later | 150 | 139.96 | -0.478 / -0.389 | 1,902 |
| ip5_1_150 | in the loop | 150 | 141.98 | -0.376 / -0.425 | 1,904 |
| ip5_0_165 | a cycle later | 165 | 136.52 | -1.264 / -1.337 | 1,882 |

No gain (v3 147.7, v4 148.0 at 150; seeds of one version span 5 MHz), another 150 ALM smaller. The operand select
and the CR are off the list. What is left at 165 is two stages that no select or copy shortens:
- **M1, the hold's decision**: the page (now chosen in M1) or the tag M10K -> a 20-bit compare (three levels) -> no
  way hit -> run's five copies and the hold's state: five levels from registers, four after the M10K (-1.26). With
  the page chosen in EX (v3 / v4) it was four levels after the M10K and -0.75. An unregistered M10K output leaves
  about two levels at 165 MHz; a full tag compare and a decision are four.
- **M2, the load's forward**: the hit vector -> four ways' AND-OR -> the operand registers' last select: four to five
  levels (-0.5 to -0.96).
Also run_a into the head's 170 flip-flops (three levels, 4.3 ns of route, -0.8): the head's load enable wants its
own copy and the head's fields split by use.

Three rounds of the same shape (v3, v4, v5) sit at 137-148 MHz. More of the same will not reach 165. The routes:

| route | what | cycles (rigid count, D2 race / SR2 start) | state |
|---|---|---|---|
| A | a four-stage load: the arrays' outputs registered, compare and decision from registers, way select in a stage of its own (load-use 4) | +1.4% / +1.9% more than load-use 3 (load-use 4 counts +2.52% / +3.26%, load-use 3 +1.15% / +1.34%) | simple; every stage three levels from registers |
| B | load-use 3 kept: M1 registers the predicted (MRU) way's aligned word and the tags; M2 forwards that word with no select in front, and compares tags from registers; a wrong way or a miss is known a stage late, in a register, and is undone: the one uop issued in that cycle is squashed and put back at the queue's head (it is still in EX's register), the slot tracker steps back (a fifth slot), and the load is replayed into WB | 0 on a hit in the predicted way; a replay (3-4 cycles) on a hit in another way (12.7 k a D2 frame, R193: about +2%) or a miss | not built; the hold stays one register |
| C | stay at about 148 MHz alone | 0 | closes 140 alone by 0.4 ns; the chip takes 1.3 ns |

B is today's LU2 idea moved a stage down with every decision registered; its way-miss price needs the MRU's hit
rate measured (the 12.7 k is R193's count on an older core). A is the fallback with a known price.

## 10. The predicted way on main, and the choice between routes A and B
`rep/bench_mru` (the replay bench with six more public signals of ppc_dcache and a counter; `tools/rbuild_mru.sh`;
runs in `rep/runs/mru`, frames and busy times equal to main's): every fresh lookup of a cached load or store in the
busy window, by whether the set's MRU way hits (hp), another way hits (any && !hp), or none. Per frame, a7ff0b1:

| | loads: MRU way / another way / miss | stores: MRU way / another way / miss |
|---|---|---|
| D2 race 4302 (frames 2-4) | 143,000 (90.7%) / 7,700 (4.9%) / 6,950 (4.4%) | 98,500 / 1,480 / 1,690 |
| SR2 start 5620 (frames 2-4) | 122,300 (92.2%) / 4,730 (3.6%) / 5,700 (4.3%) | 80,300 / 2,790 / 1,195 |

Route B's price: a load that hits in another way costs the hold one cycle (its word chosen in WB from the four kept
with it) and the uop taken back one or two more: two to three cycles. Daytona 2: 7,700 x 2-3 = 15-23 k cycles of a
2.22 M frame, +0.7 to +1.0%; Sega Rally 2: 4,730 x 2-3 of 1.66 M, +0.6 to +0.9%. Today's core pays two cycles for
the same event (the other way answers two cycles later), so against main it is nothing to +0.35%. A store needs no
prediction (it writes from WB by the compared way). A miss pays its fill either way.
Route A (load-use 4) counted +1.4% / +1.9% on top of load-use 3. **B.**

## 11. v6 (proto/ipipe6): route B built
- M1: the MRU way's word, aligned (the way from an MLAB of 128 x 2 bits read at the registered EA), and the tag
  compare's first two levels (each way's tag against the page in four groups of five bits) into registers; the four
  raw words kept beside them.
- M2: the registered word is the forward (one AND with "a load" in front of the operand registers' last select);
  the compare finishes in one level; wrong way, miss, an injected miss or a store ahead not yet written make m2_bad.
- As the load leaves M2 with m2_bad: the hold's copies fall (registers), the uop issued in that cycle is not made
  valid in EX and is put back at the head the next cycle (undo_q: the head register reloads from EX's register, the
  head pointer and the slot tracker step back, the hazard register makes it wait one cycle for its selects). Every
  uop pushed is written to the queue's MLAB, so the entry is still there.
- The load, in WB: a wrong way takes one cycle (S_FIX: the word from WB's copy of the four words by the compared
  way); a miss replays the lookup from WB's EA into the same copy (S_WAIT, RDA, RDB, RDC, FIX), then the lookup of the
  uop in M1 is read again.
- A store writes as it leaves WB by the compared way; a load compares its word address with the stores in M2, WB
  and the stage past WB.
- The bench (`proto/ipipe6/tb6.cpp`) adds a turned predicted way (inj_pw) and store-then-load sequences zero to
  three instructions apart. 38 runs of 400,000 retirements (misses 1 in 3-30, faults 1 in 40-300, turned ways 1 in
  3-10, ROTF 0 and 1), all PASS. Planted faults, 8 of 8 caught: no squash, no tracker step back, no word fix, no
  compare with the store past WB (caught only after the generator's store-then-load sequences went in), no pointer
  step back, no wait after the put-back (by the forward-select check), wrong ways not detected, the replay's way not
  taken.

## 12. v6 to v9: route B's fits (alone, slow 100 C Fmax; the rotate a cycle later unless said)
| version | what changed | constraint | Fmax, seeds 1 / 2 / 3 | failing at 165 (seed 1) | ALM |
|---|---|---|---|---|---|
| v6 | route B (section 11) | 150; 165 | 140.0; 136.4 | 61, -1.27 | 2,050 |
| v7 | the sum joins the operand select at the last LUT by a gate made ahead (fsg_*), the logical result beside it, M2's value and the rest in front; the carry-in a register made at issue | 150; 165 | 151.1 / 158.1; 157.7 / 154.1 | 25, -0.28 | 2,148 |
| v8 | WB's four words kept aligned (the wrong-way fix is one AND-OR); the head's register fields in copies for the GPR file; the predicted word aligned by selects made as the lookup's registers load | 165; 170 | 159.1 / 157.1 / 154.8; 149.9 | 16, -0.23 | 2,486 |
| v8 | the rotate in the loop | 165 | 138.9 | | 2,497 |
| v9 | the tag compare in seven groups of three bits (one level after the arrays), the predicted way's own groups, the alignment selects carried to M2 | 165 | 157.4 / 152.9 / 160.0 | 16, -0.29 | 2,273 |

Hold +0.10 ns or more at every corner in every fit. Each version: 38 bench runs of 400,000 retirements with
misses, faults and turned ways injected, all PASS, with its own Verilator checks (selects made ahead against the
selects of the cycle; the sum's gate; the alignment by selects; the predicted way's compare) silent.

- v6 alone moved nothing in Fmax but took the hold and the load's forward off the list (61 failing endpoints at 165
  where v5 had 274); what was left was the adder loop, and v7 took a level out of it: 151-158 MHz.
- v8 and v9 are the same within seeds: 153-160 MHz, mean 157. The 16 paths left at 165 are two to four levels with
  3.5-4.8 ns of route, a different handful each seed (the predicted word's alignment, the logical truth table into an
  operand copy, exc_q into a hold copy, the adder loop at -0.1). Nothing structural is left to cut that I can see;
  what remains is placement.
- So: the integer pipeline with load-use 3 closes 140 MHz alone by 0.6 to 0.9 ns on every seed fitted (v8 / v9, six
  seeds), not by 1.5. With the rotate in the loop it is 139 MHz: the rotate goes a cycle later (+0.50% / +1.88% by
  the count), or its consumers get a path of their own later.
- Cost of route B in the prototype's own terms: a wrong way holds one cycle and takes one uop back.

## 13. v9 inside the full chip (review140's probe method)
`wt/probe`: a7ff0b1 with `rtl/cpu/cf_probe.sv` (proto/ipipe9, the rotate a cycle later, fed from a 128-bit mixing
register, its outputs into kept registers, connected to nothing else) instantiated in Model3.sv as u_cfp, its own
paths limited to 7.143 ns in Model3.sdc. To make room: the CPU with FAST = 0, CVL = 0, BTB = 0, ISB = 0 (the probe
needs 2,178 ALM and 24 M10K). `fits/probe9_s1`: 140 MHz, dual, release, seed 1; `tools/probe.tcl`.

| | |
|---|---|
| chip | 40,822 ALM (97%), 4,191 / 4,191 LABs, 546 M10K; system setup -3.930 / -3.713 ns (TNS -12,197), 14,790 failing endpoints, the CPU core 5,051 of them; least hold +0.078 |
| the probe's own 5,230 endpoints | setup **+0.267 / +0.343 ns** (slow 100 / -40 C), +3.30 / +3.89 fast; hold +0.397 / +0.374 / +0.180 / +0.153; none negative |
| ... their spread at slow 100 C | 26 under +0.5 ns, 322 under +1.0, 984 under +1.5 |

- Alone the same RTL had 0.6 to 0.9 ns at 140 MHz (153-160 MHz over three seeds); in the chip, at 97% and with the
  rest failing by 3.9 ns, it keeps 0.27-0.34 ns. The chip took 0.3 to 0.6 ns, the low end of review140's range for
  rule-built blocks (0.6-1.4 for sfn9 and alu0). One seed.
- The tightest families inside the chip (the 128 endpoints under +0.8 ns: 4.8 levels and 3.9 ns of route on
  average; the fitter spends the slack it has): the stub's predecode (f2_w -> d.*, seven levels, the stub's own),
  the compare into M1's CR value (+0.27), the slot classes into the hazard register (+0.31), exc_q through the flush
  into the head's fields (+0.36), the rotate into M1's result (+0.36), the head's immediate into y (+0.43), the
  probe's reset into WB's words and the slots (+0.44, the probe's own), the logical truth table into the address
  copy (+0.51).
- So the integer pipeline closes 140 MHz inside the full chip on this seed, without the 1.5 ns I had set as the
  standalone margin: 0.6-0.9 ns alone was enough here.

## 14. The rotate-and-mask a cycle later, priced in RTL
`wt/rot` (deleted after the run; the edit is one term in lu_e under the macro M3_ROTL: a consumer one place behind an
OP_RLW producer in EX waits a cycle in ID), a7ff0b1, replay bench, warm frames 2-4: Daytona 2 race 1.0243 -> 1.0310
(**+0.65%**), Sega Rally 2 start 0.7652 -> 0.7807 (**+2.02%**); Daytona 2's Real3D words unchanged. The count had
said +0.50% / +1.88% (the what-if also makes a store wait for a rotated value it stores, which the design does not).
What it buys: the same pipeline fits 157 MHz alone with the rotate a cycle later (v8 / v9, six seeds 153-160) and
138.9 MHz with it in the loop (v8): 12% of the period, against 0.65% / 2.0% of the cycles. With the rotate in the
loop the prototype does not close 140 MHz even alone. Taken: about -10% in seconds net on either frame at the clock
each form closes.

## 15. v9 in the chip, second seed
`fits/probe9_s2` (seed 2; 40,913 ALM, 4,189 LABs, the rest -3.902 / -3.764 ns): the probe's 5,234 endpoints, setup
+0.010 / +0.028 ns (slow 100 / -40 C), hold +0.166 or more, none negative. Seed 1 was +0.267 / +0.343. It closes on
both, with nothing to spare on the second: the fitter stops when a path meets its limit, so +0.01 is "met", not a
measure of what is left. (Finished before the coordinating session's restart at 17:50; its STA ran twice.)

## 16. Step 3, first round: the I-cache front end in the prototype (proto/ipipe10)
v10 = v9 with the stub's instruction RAM replaced by an I-cache lookup built as the D side's:
- F0 the address into four ways' word arrays (33 bits: the word and one predecode bit written at fill), four tag
  arrays, the direction table (one M10K, 1,024 x 2) and the MRU MLAB.
- F1 the MRU way's word, and the tag compare's first level (each way's tag against the registered fetch page in
  seven groups) into registers.
- F2 the compare finished; decode; direction (b taken; bc by the static rule, against it while its entry is 2 or
  3). A word that is not the page's is dropped and fetched again by the way that hit (or after the fill); a branch
  predicted taken sends fetch to its target. Both through one register (fr_*), two bubbles; its fetch waits for room
  in the queue like any other.
- F3 the distances and the push (as the stub's). EX checks the prediction and writes the table a cycle later.
Branch depth is the stub's (F1, F2, F3, queue), which the ledger already charges as two more fetch stages.
No BTB yet (a predicted-taken branch costs two bubbles flat), no fill, one predecode bit of the eight the arrays have room for.

Bench (`proto/ipipe10/tb10.cpp`: each line of the program in a way of its own, the other ways' tags another page;
fetches with the predicted way turned and fetches that miss injected): 38 runs of 400,000 retirements with every
injection, all PASS. Planted faults: 6 of 8 caught; the other two are not faults (the forced way ignored only costs
retries; the predicted-taken redirect on a dropped word is overridden by the drop). Wrong turn: the first version
let the fetch redirect's target be fetched with no room in the queue, which overflowed it during a hold (found by the
model on seed 3 after 146,815 retirements).

| fit | constraint | Fmax slow 100 C | setup slow 100 / -40 C | ALM |
|---|---|---|---|---|
| ip10_0_165 | 165 | 158.3 | -0.255 / -0.334 | 2,455 |
| ip10_0_165_s2 | 165 | 151.5 | -0.541 / -0.597 | 2,449 |
| ip10_0_150 | 150 | 155.3 | +0.229 / +0.296 | 2,463 |

The same band as v9 (153-160): the real lookup in front costs nothing in Fmax. At 165 the failing paths are the D
side's predicted word and M2's value into the operands, none in the front end.

## 17. The miss path on main, clock by clock, and the bench against the board's 23 clocks
`rep/bench_lat` (the replay bench with a probe on every line fill: clocks from the CPU port's request, frames 2 on;
`tools/lat.sh`). Daytona 2 race 4302, a7ff0b1; means over 13,800-22,800 fills:

| clocks from the CPU port's request (m_req) | I fill | D fill |
|---|---|---|
| (before it: the fetch request / the miss's lookup to m_req) | 5.5 | 6.4-6.6 |
| the bus's acknowledge | 5.2 | 5.2-5.5 |
| the bus's request at the memory port | 1.4 | 2.1-2.3 |
| first beat back at the CPU port | 16.8 | 17.3 |
| the cache's answer to the core | 17.8 | 18.3 |

The total's histogram has three peaks (13-14, 16-17 and 19-20 clocks to the answer) and a tail to 60 (a refresh, a
cast-out or another master in front). The "READ on the pins" stamp did not work (the pins' form on the second
SDRAM); left out.

- The bench's SDRAM timing is in clocks, not nanoseconds: at a bench clock of 140 MHz the same table comes out
  (16.8 / 17.3). R192's 17.8 at 130 is this figure.
- The board build turns on what the bench leaves off: Model3.sv sets SDR_CAPCLK, SDR_CAPPIPE, SDR_OPIPE and
  SDR2_CAPX = 1 (sys140's registers on the pins and the capture) and tRCD / tRP from the clock. With those on the
  second SDRAM in the bench (`rep/bench_brd`: CAPCLK, CAPPIPE, OPIPE, CAPX 1, T_RCD = T_RP = 3, 140 MHz): first beat
  20.3 (I) / 20.5 (D) clocks, the answer 21.3 / 21.6, and Daytona 2's frame 1.0315 -> 1.0621 at the same clock:
  **+3.0% of the frame** that the plain bench does not show. The board's 23 is another 2.5 clocks I have not found
  (the first SDRAM's options, the capture setting): by the same slope about +5% in all.
- So the bench's shares understate memory: on the board-like bench data wait is 339 k and I-miss 224 k cycles of
  2.30 M a frame (14.7% and 9.7%) against 310 k and 197 k on the plain one.
- Whose clocks, D fill, board-like: 6.4 before the request and 1.0 after the first beat are the CPU's (the
  D-cache's lookup, its miss decision a cycle later, the port's grant; the answer registered); about 2 are the
  bus's hand-off; about 18.5 are the SDRAM side's (controller dispatch, row, CAS, the three pipeline registers,
  the capture).

## 18. The board-like bench as the standard, and the new baselines
`rep/bench_brd` (`tools/rbuild_brd.sh`, `tools/brd.sh TAG TREE HZ`): the replay bench with both SDRAMs as Model3.sv
builds them at 140 MHz: tRCD = tRP = 3 clocks, the capture register on its own clock with one more behind it
(CAPCLK, CAPPIPE), a register stage on the pins (m3_sdr_opipe, XLAT 1), the second SDRAM's extra capture register
(CAPX 1); rd_lat_sel 2 (CL + 2, the build's default). Numbers from it are "board-like bench"; everything before
this section is "plain bench". Busy time is still in the bench's unit of 2.1667 M cycles (a vblank at 130 MHz); a
vblank at 140 MHz is 1.0769 of that unit.

| board-like bench, warm frames 2-4 | D2 race 4302 | SR2 start 5620 |
|---|---|---|
| main a7ff0b1, bench clock 140 | 1.0643 | 0.7831 |
| afb2e8f with M3_DIRN = 1024 (its rtl/cpu is my wt/dir byte for byte), 140 | 1.0385 (-2.42%) | 0.7591 (-3.06%) |
| main a7ff0b1, bench clock 120 | 1.0720 | 0.7831 |
| afb2e8f with M3_DIRN = 1024, 120 | 1.0402 (-2.97%) | 0.7581 (-3.19%) |

- First beat at the CPU port, both SDRAMs board-like: 20.3 clocks (I fills), 21.0 (D fills); the answer to the core
  a clock later. The contributor's board reads about 23 from request to first beat: I am still about 2 short, and
  their board has one SDRAM (the CPU's RAM shares it with the tile generator and the Real3D), which this dual bench
  does not model. Not found.
- Against the plain bench at the same clock Daytona 2's frame is +3.0 to +3.2% (1.0315 -> 1.0643 at 140): about
  0.9% of the frame for each clock of first-word latency (some 19,000 line fills a frame and the single reads).
  With the board's 23 the plain bench understates memory by about 5%. The plain bench's cycle shares (R192, R193,
  R201, R204 and my sections 2-7) are low on data wait and I-miss by that much.
- At 140 MHz the bench's race frame is 0.988 of a real vblank on main and 0.964 with the table: this scripted frame
  is lighter than the board's curve and collision seconds (1.00-1.01).

## 19. The miss path's CPU-side clocks (board-like bench, 140 MHz, Daytona 2 race, 20,600 D fills)
| part | clocks | |
|---|---|---|
| the miss's lookup to the miss holder | 1 (mean 1.5) | CPU |
| ... to the port's request | 2 for 72% of fills; mean 6.4 | CPU; the other 28% wait behind another transaction on the one port (3-39 clocks, peaks at 18 and 32: a fill or a cast-out in front) |
| the request to the bus's acknowledge | 5.3-5.5 | the bus and the SDRAM port |
| the request to the first beat | 20.3 (I), 21.0 (D) | the bus about 2, the SDRAM side about 18.5, three of them the 140 MHz pipeline registers (17.3 without) |
| the first beat to the cache's answer | 1 | CPU (the answer is a register) |
| the answer to the next uop leaving EX (D) | 1 for 66%; mean 3.7 | CPU; the tail is other waits |
| the answer to ID valid again (I) | 1 for 78%; mean 1.8 | CPU |

So an uncontended D miss is 2 + 21 + 1 + 1 = 25 clocks from its lookup to the pipeline moving, 4 of them the CPU's;
the mean is 29-32 because a quarter of the fills queue on the port. Each clock on every fill is about 0.9% of
Daytona 2's race frame.

## 20. A heavier Daytona 2 frame: d2h_7288
How chosen: cpu140's scripted race (Supermodel, M3PLAY = drive, the same binary and settings; `tools/snap_heavy.sh`,
my own copy of the run folder in `sm/run`) logs each loop's instructions in `sm/d2r_cpu_frames.csv`. Over frames
4250-7360 the median loop is 708 k instructions, the 99th percentile 784 k; 4302 is 749 k. The heaviest sustained
stretch is 7285-7297 (793-797 k a loop, 6% over 4302; two single frames are higher, 7313 at 871 k and 4267 at 855 k,
which I took for one-off events). The snapshot is at frame 7288 (`snap_rep/d2h_7288.snap`, its I/O log
`snap_rep/d2h_io.txt`, the executed-PC list `sm/d2h_dis.txt`), so warm frames 2-4 are 7290-7292. It is still the
scripted race (steering held), not a collision: a real curve or crash would need input injection, not done.
`tools/run1.sh` finds my snapshots first; `tools/brdh.sh` runs it.

| board-like bench, 140 MHz, warm frames 2-4 | d2h_7288 | in vblanks at 140 MHz | 4302 | in vblanks |
|---|---|---|---|---|
| main a7ff0b1 | 1.1320 | 1.051 | 1.0643 | 0.988 |
| with the direction table (M3_DIRN = 1024) | 1.1014 (-2.70%) | 1.023 | 1.0385 (-2.42%) | 0.964 |

No logged read was missing and every frame's Real3D word count is steady (38,312 a frame). On this frame main is 5%
over the vblank and the table leaves it 2.3% over: the board's slow seconds (1.00-1.01) sit between the two frames.
Frame 2 of d2h on main: data wait 393,807 and I-miss 192,270 cycles of 2.45 M (16.1% and 7.8%), FP dependency
412,422 (16.8%), fetch bubbles 265,706 (10.8%).

## 21. The miss path's items, priced by the measured slopes (desk; none built)
Per frame on the board-like bench at 140 MHz: 4302 has about 6,900 D fills and 7,600 I fills, d2h more data wait
(394 k against 339 k). One clock on every line fill is 14,500 cycles: 0.63% of 4302's frame (the measured 0.9% a
clock of SDRAM latency includes the single reads and the second-order waits).

| item | what | 4302 | d2h_7288 | basis |
|---|---|---|---|---|
| the port's queue | 28% of D fills wait behind another transaction, +4.4 clocks a fill on average: the fill ahead of the cast-out's write-back, and I and D fills interleaved by beat instead of whole | up to -1.3% | about the same share | measured wait x fills |
| the answer from the first beat, not a register behind it | one clock a fill | -0.6% | -0.6% | count |
| the request a clock sooner (as the miss is known, not a clock after) | one clock a D fill | -0.3% | -0.3% | count |
| restart: the word into the consumer the cycle it is answered | measured 1 clock for two thirds, the rest other waits | 0 to -0.3% | | measured |
| the SDRAM side, each clock of request-to-first-beat | bus hand-off 2, the three 140 MHz pipeline registers 3 | -0.9% a clock | -0.9% a clock | measured (plain against board-like) |

## 22. The port's queue in today's D-cache: FBW built, worth little; what the misses really wait behind
`wt/fbw` (afb2e8f + `patches/fbw.patch`: ppc_dcache FBW, ppc_cpu from the macro M3_FBW; off by default). With FBW
a line fill that needs no cast-out copy (a clean victim, no merge) goes out ahead of a write-back still pending,
unless it is the pending line itself; with FBW = 0 the logic is the old one term for term.

| board-like bench, 140 MHz, warm frames 2-4 | D2 race 4302 | D2 heavy d2h_7288 | SR2 start 5620 |
|---|---|---|---|
| afb2e8f, M3_DIRN = 1024 | 1.0385 | 1.1014 | 0.7591 |
| ... with M3_FBW | 1.0370 (-0.14%) | 1.0995 (-0.17%) | 0.7587 (-0.05%) |

Daytona 2's Real3D word streams are unchanged on both frames; the D-cache unit bench (tb_dcache against its
reference, FBW = 1, four seeds x 200,000) passes. Not run: the ISS benches of ppc_cpu, a fit. I had priced the
port's queue at up to -1.3%; FBW gets a tenth of it, so I looked at what a D miss that is ready to fill waits
behind (`rep/bench_brd`'s blk counter; afb2e8f with the table, 4302, about three frames):

| a ready D miss waits behind | cycles | a frame, % |
|---|---|---|
| a write-back on the port or pending | 103,577 | about 1.5 |
| the fill before it, still on the port | 41,176 | 0.6 |
| ... its last beats being written into the arrays | 22,804 | 0.3 |
| a cast-out copy | 64 | 0 |
| (the D-cache asking while the I-cache owns the port) | 80,054 | 1.2 |

- The write-back is the largest wait, and FBW does not reach it because the fill that waits nearly always has a
  dirty victim of its own and needs the one cast-out buffer the pending write-back still holds.
- What would reach it: a second cast-out buffer (a line in MLAB), so a fill with a dirty victim starts while the
  first write-back waits, the two write-backs going out when no fill is waiting; ceiling about 1.5% on 4302.
- The I-cache holding the port while the D-cache asks is 1.2% of the frame: whole eight-beat fills in turn. Letting
  the D side's request go out as soon as the I fill's critical word is in (the bus taking a second request while
  the first streams) is the SDRAM side's and the bus's to give.
- FBW alone is not worth a board build (0.05-0.17%).
- The first-beat answer is not built in today's core: the D-cache's answer is a register by the core's protocol
  (d_valid feeds the holds, the CPU's worst family), and taking it from the bus's beat directly would put the SDRAM
  port's valid in front of that family. It stays with the new cache, where the fill's word goes into WB's register.

## 23. The SDRAM side and the bus: one fill clock by clock, and a proposal with a price per clock
(Numbers and a design for the system-timing work; I have edited none of m3_bus, m3_sdr_port, m3_sdr2, m2_sdram.)
Board-like bench, 140 MHz, afb2e8f with the table (`rep/bench_brd`'s dump; `rep/runs/dmp`). A D fill to a row that
is not the open one, clocks from the CPU port's request:

| clock | what |
|---|---|
| 0 | the CPU port's request (m_req) |
| 1 | the bus's request at the second SDRAM's port (m3_bus -> m3_sdr2 -> its controller's port): one clock of hand-off |
| 3 | the bus's acknowledge to the CPU |
| 5 | PRECHARGE on the pins: four clocks from the port's request (the controller's idle / select / dispatch, and the register stage on the pins) |
| 9 | ACTIVATE (tRP of three clocks and the pin stage's alignment: four) |
| 13 | the first READ (tRCD: four); one READ a clock from here, sixteen for the line (two 16-bit halves a word) |
| 22 | the first word valid at the SDRAM's port: nine clocks after its first READ (CAS latency, the second half, the capture register on its own clock, the one behind it, the second SDRAM's extra one) |
| 23 | the first beat at the CPU port (one clock back through the bus); a beat every two clocks, the line's last at 37 |
| 24 | the D-cache's answer to the core |

An I fill whose row is open has its first beat at 15 (no PRECHARGE, no ACTIVATE). The plain bench's three peaks
(13, 16, 19 clocks to the answer) are these three cases: the row open, ACTIVATE only, PRECHARGE and ACTIVATE.

What a ready D miss waits behind, on all three snapshots (cycles in the frames run; the write-back is the largest on
each): 4302 write-back 68,512, the D-cache asking while the I-cache owns the port 53,024; d2h_7288 36,059 and 24,560
(two frames); SR2 5620 68,767 and 24,815.

Proposal, each priced at the measured 0.9% of Daytona 2's race frame for a clock on every fill (0.63% counting
line fills alone); none built, all desk from the timeline above:

| item | clocks a fill | price (4302) | what it needs |
|---|---|---|---|
| A. the bus's hand-off out and back | 2 (clock 0 -> 1, 22 -> 23) | -1.3 to -1.8% | the caches' line fills to RAM given to the second SDRAM's port directly (the cache already knows the address is RAM), beside m3_bus instead of through it |
| B. the controller's dispatch | 1-2 of the 4 from the port's request to the first pin command | -0.6 to -1.8% | port 0 is alone on the second SDRAM: its select stage has nothing to choose between; the command for a waiting request formed in the idle state |
| C. the row | 4 on a fill that pays PRECHARGE and ACTIVATE (about a quarter of them, the 19-clock peak), 4 more than a row hit on the ACTIVATE-only ones | about -0.9% | the row closed when the port has been idle a few clocks (so the next access starts at ACTIVATE), or ACTIVATE started on the request's row as it arrives, before the dispatch |
| D. the three 140 MHz registers (pins, capture, extra capture) | 3 | -0.9% each | they are there for the I/O timing at 140 MHz; each one that a capture phase or a constraint can replace is a clock |
| E. a second request while a fill streams | the wait of one side's miss behind the other side's whole line (16 clocks of READs): 53,024 cycles in four frames of 4302 for the D side alone | -0.6 to -1.2% | the I-cache and the D-cache on a port each of the controller (it tags every CAS with its port already), or the CPU port taking a second line read once the first's critical word is back |

A to C and E together are about -3.5 to -5.5% of Daytona 2's race frame on the board-like bench; D is up to -2.7%
more. The CPU side's own (the second cast-out buffer, the answer from the first beat, the request a clock sooner:
sections 21-22) is about -2.5%.

## 24. Step 3, second round: the I-cache's fill and a BTB in the prototype (proto/ipipe11, ipipe12)
v11 = v10 with:
- **The fill**: a backing memory (an M10K the bench loads; the stand-in for the bus) and a one-line fill unit. A
  fetch whose page is in no way starts it at the missing word (critical word first): the tag and the MRU are written
  at the start, the words come one every two clocks after a first-word delay (6 to 13 clocks, the bench's), each
  written to the arrays from a register. Fetch restarts the cycle the missing word is written (early restart) and
  runs on while the rest of the line streams; a fetch of a word of that line not yet written is dropped and waits
  for it; fetches of other lines hit as usual; a second miss waits for the unit. The I-cache starts empty and the
  bench throws lines out at random (one every 30 to 2,000 cycles).
- **The BTB**: 256 entries in one M10K ({valid, the branch's address bits 15:8, target}), keyed by the word before
  the branch and read with that word's fetch, so its output is a register by the time the branch's own address goes
  out and the next address is the target: no bubble. F2 checks the word (a branch predicted taken to that target);
  a wrong turn redirects and clears the entry; a predicted-taken branch the BTB did not turn costs two bubbles and
  writes its entry. The fetch after a redirect is not predicted.
On the bench's programs (no injections) v11 is 3.5% fewer cycles than v10 (1.578 against 1.635 a uop, seed 1). A
BTB without the address bits was 3.6% slower than none: wrong turns at aliased words.

Proof: 38 runs of 400,000 retirements with the D-side and fetch-side injections and the evictions, all PASS, for
v11 and v12 (v12 is cycle for cycle v11). Planted faults: the unwritten-word check off and the wrong turn left
uncorrected are caught; the BTB used out of sequence and the target not compared are not reachable as faults on this
bench (F2's check covers the first; a branch's target cannot change in a 1,024-word program).

Wrong turns: the D arrays' tag write was not gated by the bench's "instruction side" bit, so the bench's evictions
destroyed D tags and hung every run with them; the I tags' two write sources (the bench and the fill) made Quartus
build the tag arrays from flip-flops (8,043 ALM, 109 MHz) until each array had one registered write port; and I
started a fit queue while the last fit of the one before was still running (two of my jobs for a few minutes).

| fit | constraint | Fmax slow 100 C | setup slow 100 / -40 C | ALM / M10K |
|---|---|---|---|---|
| ip11_0_165, _s2 | 165 | 141.2, 137.5 | -1.020 / -1.107 | 2,516 / 46 |
| ip11_0_150 | 150 | 141.9 | -0.381 / -0.470 | 2,534 |
| ip12_0_165, _s2 (the redirect's target chosen by the prediction, not the outcome; the restart's "word is there" a register made ahead) | 165 | 133.3, 137.1 | -1.442 / -1.617 | 2,499 |
| ip12_0_150 | 150 | 141.0 | -0.424 / -0.565 | 2,507 |

Down from v10's 151-158. What fails is F2: the word -> the decode's branch class and direction -> the target's
30-bit add -> its 30-bit compare with the BTB's target -> the event -> fr_*'s registers and the valid bits (five
levels, -1.0 to -1.4), and the arrays' output into F2's word with the decode retimed onto it. F2 has too much in
one stage. Next round: the prediction from predecode bits stored with the word (is a b, is a bc, always-taken, the
static direction: four of the eight spare bits), so the event is one level from registers; the target's add alone
into fr_pc; the BTB's target checked in F3, a stage later (a wrong turn costs a cycle more, a right one still
nothing).

## 25. Step 3, third round: F2 reworked (proto/ipipe13, ipipe14)
v13: four more predecode bits kept with the word (written at fill: a b; a bc; a bc that is always taken; the static
rule's direction), so F2's prediction is one level from registers (a Verilator check holds it equal to the decode's);
one target adder (the displacement chosen by the stored "a b" bit) into the redirect register; the BTB's turn is
trusted in F2 when the word is a branch predicted taken, and its target is compared with the branch's own in F3 (a
wrong target redirects from there, a cycle later than before, and rewrites the entry). v14: F3's correction of the
BTB entry goes through a register of its own, and a fill that F2 starts is not held back by F3's event (the line is
filled all the same).

Proof, v13 and v14 each: 38 runs of 400,000 retirements with the fills, evictions and every injection, and 8 more
with wrong targets written into the BTB (BTINJ, bench only): 46 of 46 PASS. With F3's check off the wrong targets
fail on every seed (planted in v13).

| fit | constraint | Fmax slow 100 C | setup slow 100 / -40 C | ALM |
|---|---|---|---|---|
| ip13_0_165, _s2 | 165 | 146.6, 146.7 | -0.762 / -0.951 | 2,464 |
| ip13_0_150 | 150 | 145.7 | -0.196 / -0.382 | 2,480 |
| ip14_0_165, _s2 | 165 | 158.4, 147.5 | -0.251 / -0.348; -0.720 / -0.528 | 2,449 |
| ip14_0_150 | 150 | 149.8 | -0.009 / -0.075 | 2,443 |

v14 is back in v10's band (v10: 158.3, 151.5 at 165; 155.3 at 150) with the fill and the BTB in. 46 M10K in the
prototype (the D arrays 20, the I arrays 20 with 37-bit words, the backing memory 4, the BTB and the direction table).

Wrong turn: v13's first fit stopped in elaboration: `d` (F3's uop) was read above its declaration. A file-level
analysis does not catch that; `tools/elab.sh VER` (analysis and elaboration under the lock) now runs before a fit.

Not priced on the replay frames: the fill and the BTB live in the prototype, which runs the bench's programs, not
the games. On those programs the BTB is 3.5% fewer cycles than none. A replay price needs the core.

The board-like bench now takes main 3fbcbc2's SDRAM settings (R212): tRCD = tRP = 2, HITRD on both controllers, the
second SDRAM's extra capture register out. Baselines on it are still to run; the tables in sections 18-23 are with
the earlier settings (tRCD 3, HITRD off, CAPX 1).

## 26. Baselines on main 3fbcbc2's SDRAM settings (R212)
Board-like bench with tRCD = tRP = 2, HITRD on both controllers, the second SDRAM's extra capture register out;
bench clock 140 MHz; main 3fbcbc2 (its rtl/cpu is afb2e8f's byte for byte; M3_DIRN = 1024 as its qsf has it);
`rep/runs/c140`, warm frames 2-4:

| | D2 race 4302 | D2 heavy d2h_7288 | SR2 start 5620 |
|---|---|---|---|
| main 3fbcbc2 | 1.0188 (0.946 of a vblank at 140) | 1.0806 (1.003) | 0.7481 |
| (the earlier settings, afb2e8f with the table) | 1.0385 | 1.1014 | 0.7591 |

The three settings are worth 1.9% / 1.9% / 1.4%. The heavy frame is now 0.3% over a vblank. These are the baselines
from here.

## 27. Step 4, first round: the D-cache's fill, dirty bits and two cast-out buffers (proto/ipipe15)
v15 = v14 with, on the D side:
- The cache starts empty. A lookup that finds the page in no way (after the replayed lookup in WB, as before) is a
  miss: the victim is taken in turn; its tag was caught in the replay's lookup.
- A dirty bit a line (an MLAB a way), set as a store leaves WB, cleared when the line is replaced.
- Two cast-out buffers (eight words each, one MLAB). A dirty victim is copied to a free one through the arrays' read
  port while the hold is down (S_CO, nine clocks, inside the first word's wait in a real system). The buffers are
  written back to the backing memory when no fill is on the bus; a fill does not wait for a write-back that is
  pending, only for one in progress, and for its own line if that line is still in a buffer.
- The fill (S_FS, S_FW): the tag written and the dirty bit cleared at the start; the words from the backing memory
  (the bench's stand-in: a first-word delay of 6-13 clocks, a word every two clocks), critical word first, each
  through a register into the arrays (one write port a lane, shared with the stores, a store first). The critical
  word goes into WB's own copy of the four words as it is written and the hold rises two clocks later (the lookup
  of the uop in M1 read again; the uop in M2 made to replay, its lookup having been made before the line changed).
  The rest of the line streams in with the pipeline running; a lookup of a word of that set not yet written is
  not good and waits for it.
Proof: 38 runs of 400,000 retirements from an empty cache with every injection, all PASS (every load's value
against the model, so a line lost or written back wrong shows). Planted faults: no write-back, a dirty victim not
copied, the dirty bit never set, the unwritten-word check off: caught. Not reached by the bench in eight seeds: the
replay of the uop in M2 after a fill, and the fill waiting for its own line in a cast-out buffer. Wrong turn: the
first version never started a write-back while the hold waited for a free buffer or for its own pending line, and
hung in ten of 38 runs.

| fit | constraint | Fmax slow 100 C | setup slow 100 / -40 C | ALM |
|---|---|---|---|---|
| ip15_0_165, _s2 | 165 | 146.3, 149.6 | -0.775 / -0.572; -0.622 / -0.684 | 2,789 |
| ip15_0_150 | 150 | 150.65 | +0.029 / +0.174 | 2,811 |

In the band (v14: 158.4, 147.5; 149.8), +340 ALM. 66 M10K, 20 of them the two backing memories (the bench's). At
165 the new paths on the list are WB's EA into the replay's address and into WB's copy of the words (four levels).
Not in it yet: the store buffer with store-to-load forwarding and late data (a load one to three places behind a
store to its word still replays), and a stale tag's snoop / invalidation.

## 28. Step 4, second round: a line thrown out on request; the two unreached protections (proto/ipipe16)
v16 = v15 with a request to throw a line of the D-cache out (set and way; what dcbf, dcbi and a snoop need): taken
when no fill runs and the uop about to stand in WB is not a store; the hold falls, the set is read and the line's
tag caught, a dirty line is copied to a cast-out buffer, the tag is cleared, the uop in M2 is made to replay and M1's
lookup is read again an edge after the tag's write. The bench (`proto/ipipe16/tb16.cpp`) asks for evictions at
random, three in four of them in the sets its pointers use, and has runs of four to seven loads and stores to one
set in several pages back to back.
- Wrong turn found by the bench at once: M1's lookup was read again on the same edge the tag was cleared, so it still
  saw the line (stale data after 120,000 retirements); one more state.
- The replay of the uop in M2 after a fill: now reached; with it off, 3 of 16 seeds fail (and after an eviction, 3
  of 6).
- The fill waiting for its own line in a cast-out buffer: not reachable in this design. A pending buffer's
  write-back starts in the first cycle no fill is on the bus, the miss path waits for the fill unit (S_FB) and for a
  write-back in progress (S_FS), and at most one buffer is pending when the bus frees; with the wait taken out,
  14 seeds aimed at it pass. I removed the term and put the invariant in its place as a Verilator check ("a fill
  starts with its line in a cast-out buffer"), silent in every run since.
- An eviction with a store about to stand in WB: 5 of 6 seeds fail with the condition off.
Proof: 52 runs of 400,000 retirements (the 38 with every injection and D evictions one every 6 to 300 cycles, and
14 with evictions alone one every 6 cycles), all PASS.

| fit | constraint | Fmax slow 100 C | setup slow 100 / -40 C | ALM |
|---|---|---|---|---|
| ip16_0_165, _s2 | 165 | 150.8, 143.9 | -0.569 / -0.515; -0.887 / -0.884 | 2,860 |
| ip16_0_150 | 150 | 143.8 | -0.287 / -0.471 | 2,860 |

## 29. Step 4, third round: the store log (proto/ipipe17) and a store's data taken late (proto/ipipe18)
**v17, the store log.** The last three stores to leave WB are kept in registers (word address in the way, the way,
the lanes, the data); the log is emptied whenever a line changes hands (a fill's start, an eviction). A load found
behind a store to its word (the compare in M1 against the stores in M2, WB and the stage past WB, as before) no
longer replays its lookup: with the hold down for two cycles (S_FM1: each entry against WB's word address and way;
S_FM2: the entries' bytes, the latest first, over the word the load's own lookup read, then the alignment) WB has
its word. Before: the wait, the lookup again, the compare and the fix (four or five cycles).
- On the bench's programs (store- and load-heavy) v17 is 7-13% fewer cycles than v16 (seeds 1-3, no injections).
- Proof: 52 runs of 400,000 retirements with every injection and the evictions, all PASS.
- Planted faults: the merge off (8 of 8 seeds fail), the way not compared (6 of 8), the latest-first order turned
  (8 of 8), the lanes ignored (4 of 8). The log not emptied when a line changes hands was not reached in 32 seeds
  until the bench got a directed sequence (a store to one page, a load of a second, a store to a third, the second
  again, one word offset; `proto/ipipe17/tb17.cpp`): then 1 of 16.

| fit | constraint | Fmax slow 100 C | setup slow 100 / -40 C | ALM |
|---|---|---|---|---|
| ip17_0_165, _s2 | 165 | 139.2, 145.7 | -1.125 / -1.140; -0.803 / -0.965 | 2,989 |
| ip17_0_150 | 150 | 156.2 | +0.266 / +0.290 | 2,955 |

**v18, a store's data taken late.** A store no longer waits in RR for the register it stores: if that register's
producer is not ready as the store issues (a load or a shift one or two places ahead, a rotate one place ahead), the
store goes with its address and takes the data as it leaves EX or M1 (from M2's value or M1's result, by where the
producer stood at issue). If the value taken is of a load whose lookup turns out not good in that same cycle, a flag
makes the store take it again from WB's register in the first cycle after the fix. This is the FP store slot's idea
(the store leaves without its data) in the integer prototype's terms; the store log and the D arrays see the data
only at WB.
- Proof: 52 runs of 400,000 retirements on `proto/ipipe18/tb18.cpp` (which adds a value loaded, rotated or shifted
  and stored one or two instructions later), all PASS. Planted faults, each caught on 3 to 4 of 6 seeds: the retake
  from WB off at either stage, the value at EX's exit not taken, M1's result not taken, the value at M1's exit not
  taken.

## 30. v18's fits (2026-11-28, night)

| fit | constraint | Fmax slow 100 C | setup slow 100 / -40 C | hold, worst corner | ALM |
|---|---|---|---|---|---|
| ip18_0_165, _s2 | 165 | 146.1, 146.4 | -0.785 / -1.040; -0.768 / -0.748 | +0.131 | 3,075; 3,085 |
| ip18_0_150 | 150 | 147.1 | -0.132 / -0.122 | +0.132 | 3,056 |

- The late store data did not cost the clock: v17 was 139.2 / 145.7 / 156.2, v18 is 146.1 / 146.4 / 147.1. +90 ALM.
- Worst families at 165 (seed 1, 84 failing endpoints): EX's add into the branch's link/redirect flag (-0.79, 4
  levels), the fetch redirect's count into pc (-0.65), M2's "is a load" into the operand registers' copies (-0.61 to
  -0.38, 3 levels with 4.2-5.0 ns of routing), the tag RAM and the store's address into the replay address (-0.28).
  They are routing, not depth: 2 to 5 LUT levels, 2.6-5.0 ns of interconnect. The block has grown from 2,455 ALM
  (v10) to 3,075 and the fitter spreads it.
- What it means for the chip: v9 was 153-160 alone and closed 140 in the chip by +0.01 to +0.27 ns over two seeds.
  v15-v18 sit at 139-156 alone, median about 146. That is +0.3 ns at 140 alone, less than v9 had, so the in-chip
  probe has to be repeated on this version before the core is built on it. Not done yet (desk statement only).

## 31. Step 5 starts: the memory blocks, the probe for v18, the double unit's price (2026-11-28, night)

**M10K.** ip18's fit shows 66 M10K, but 20 of them are the bench's backing memories (bm 4, dbm 16), which are not the
CPU. The CPU's own: I data 16 (4 ways x 1024 x 37), I tags 4, D data 16 (4 ways x 4 lanes), D tags 4, the dirty bits
4 (128 x 1 a way: Quartus put them in M10K although I meant MLAB), the BTB 1, the direction table 1 = 46. Today's
CPU has 49 (I-cache 19, D-cache 19, core 11: probe9_s2's fit report). So the caches are 46 against 38, +8, and the
core's own memories (today 11) are still to come. To do before the core: the dirty bits into one MLAB or into the
tag word (-4), the BTB and the table as they are. M10K is as binding as ALM here (main 537 / 553), so this is a
study-level figure and goes into the R-entry.

**The probe tree for v18** (`wt/probe18`, on 3fbcbc2; wt/probe deleted): cf_ipipe.sv = proto/ipipe18, cf_probe.sv
with a 160-bit mixing register for the new ports. Room: main is at 41,323 ALM and 537 M10K, the probe needs about
3,100 ALM and 66 M10K (with its bench memories). The old CPU is ballast here, so as for probe9 its single unit, BTB,
conversion port and 32 KiB I-cache are off; new this time, the sound link is off too (SND_DSP = 0: -135 M10K, -690
ALM), because the M10K would not fit otherwise. Expected: about 41,100 ALM (98%), 450 M10K. That is less pressure on
the memory columns than the real chip will have; said with the result.

**The double unit alone at a 150 MHz constraint** (`proto/dfit/dfma_top.sv`: every input from a register, the
injection port from registers, the output registered; 3fbcbc2's ppc_fpu_fma):

| form | Fmax slow 100 C | setup slow 100 / -40 C at 150 | ALM | failing endpoints |
|---|---|---|---|---|
| IT = 1 (main's: the iterative front, one op in three cycles), 12 stages | 119.0 | -1.736 / -1.778 | 2,135 | 175 |
| IT = 0 (the pipelined front), 12 stages | 129.8 | -1.040 / -1.627 | 2,744 | 231 |

- At 140 the unit is 1.26 ns short (IT = 1) or 0.56 / 1.15 ns short (IT = 0, slow 100 / -40 C), before any margin.
  The failing families are in every part: the front's funnel and exponent sums, the 82-bit adds (5.1 ns of carry
  chain in 2 levels), the count's stopper, the normalise shift, the round, the output register. So it is not one
  path; closing 140 with margin by stages is three to four more (15-16), as review140 put it.
- The price of stages (review140's model, plain bench, the old core): +0.66% / +1.08% a stage on the race / the
  start line; 16 stages +2.65% / +4.32%.
- A form that needs no cycles (tried because of the night rule): the unit already takes at most one op in three
  cycles (DS = 3, in main; +0.02% / +0.29% when it went in). With every data register loaded only when its op
  arrives, a stage's inputs stand still for three clocks, so two or three stages can be one path of two or three
  clocks with the registers between them taken out. The latency stays 12; the valid / tag chain stays 12 long. Five
  groups: inputs -> R1 (2 clocks: S1a, S1b), -> R3 (2: S2, S3), -> R4 (2: S4a, S4b), -> R6a (3: S5a, S5b, S6a),
  -> R8 (3: S6b, S7, S8). Timing proxy without new RTL: IT = 0 with P1A = P2 = P4A = P5A = P5 = P6 = P7 = 0 and
  multi-cycle constraints by destination register (`proto/dfit/mc.sdc`), fitted at 150 (`tools/dmq.sh`).
- First run of that proxy (`proto/fits/dfsc_150`): my constraint patterns matched nothing (`*|u|...`; the names are
  `ppc_fpu_fma:u|...`), so the fit was an ordinary one-clock fit of the five-register unit at 150. Wrong turn, but
  the result reads cleanly as each group's own delay:

  | group | worst path, slow 100 C | clocks of 140 it needs |
  |---|---|---|
  | inputs -> R1 (S1a, S1b) | 12.70 ns | 2 (14.29: +1.6 ns) |
  | R1 -> R3 (S2, S3: the DSPs and the product's add) | 12.59 ns | 2 (+1.7) |
  | R3 -> R4 (S4a, S4b: the 163-bit adds) | 12.42 ns | 2 (+1.9) |
  | R4 -> R6a (S5a, S5b, S6a: the counts, the first shift levels) | 13.83 ns (14.18 at -40 C) | 2 (+0.46 / +0.11) or 3 (+7.6) |
  | R6a -> R8 (S6b, S7, S8) | 13.11 ns | 2 (+1.2) |

  72.3 MHz as one clock, 2,898 ALM (the fit was over-constrained, every group pushed alike). So the double unit can
  be **11 clocks at 140 MHz** (2, 2, 2, 3, 2) with 1.2 ns or more in every group, a clock less than today's 12, or
  10 clocks with +0.1 ns (no margin). By review140's linear price a stage less is -0.66% / -1.08%. Needs: every op
  at least three clocks after the one before (two would do for 2-clock groups; main has three), each group's
  register loaded on its own op only, the valid / tag chain as long as the latency, the divider's injection at R4
  under the same spacing. Desk and one fit so far; the fit with the constraints matched is running (dfmc_150).
- The proxy with constraints (`dfmc_150`, the 11-clock plan at a 150 MHz clock; some patterns still unmatched, so
  R1's side-band and the DSP inputs stayed one-clock): 12 failing endpoints, R6a -> R8 in two clocks -1.15 ns at 150
  (so -0.19 at 140): the last group wants three clocks or a rebalance. The 12-clock plan (2, 2, 2, 3, 3) has room
  everywhere.
- A mistake caught on the desk before any result leaned on it: I first held the operands with a select (the
  issue's values in its cycle, a held copy after). In hardware the held copy changes as the second clock starts, so
  that path has one clock, not two. The unit needs operand registers loaded on a double op alone (the new pipeline
  makes its forward selects before the operand registers, so it can load them beside EX's at no cycle; in today's
  core that register is a cycle). ppc_fpu_fast's select stays as a bench stand-in and says so.

**MC built** (`wt/dmc`, a copy of 3fbcbc2: ppc_fpu_fma parameter MC, ppc_fpu_fast MC, fpu_tb_top MC): the valid chain
keeps all its registers; the data registers at R1a, R2, R4a, R5a, R5, R6, R7 become wires; R1, R3, R4, R6a, R8 load
on their own op; the counts' inner register goes; the divider's hand-over waits while R4 has been or will be loaded
within three clocks (front valids in S1b ... S4b, R4's valid, the hand-over's own). A simulation check stops if any
data register loads twice within three clocks. Bench and planted faults: see below when the runs finish.

## 32. v18 inside the chip (2026-11-28, 02:30): it does not close 140

`fits/probe18_s1` (wt/probe18 on 3fbcbc2, dual, release, seed 1; 40,931 ALM 98%, 454 M10K with the sound link off):
the probe's own paths (both ends in u_cfp), from the full report's failing list, since I forgot --keepdb and the
probe script had no database:

| corner | failing endpoints in the probe | worst |
|---|---|---|
| slow 100 C | 71 | -0.596 ns |
| slow -40 C | 30 | -0.719 ns |

Worst families at slow 100 C: exc_q -> run_a / run_c (-0.60 / -0.29), F2's word into the uop's reads-a-register
bits (f2_w -> d.ub / d.ua / d.we / d.us, -0.55 to -0.24), the operand copy into the link's prediction check and the
CR (op_xb -> lk_pv / m1_crv / crl_q, -0.39 to -0.25), the rotate (ex.sh -> m1_res, -0.34), redir_q -> fs_x / h.ra,
M2's load flag into the operand copies, a dirty bit's RAM into the FSM. (About 25 more are the mixing register into
the pipeline, the probe's own wrapper.)

- v9 (integer only, 153-160 MHz alone) closed in the chip by +0.01 to +0.27 ns. v18 (both caches, 146 alone) misses
  by 0.6-0.7 ns. Both say the same thing: the chip takes 12-15 MHz off what the block does alone. So the bar for
  the block alone is about 160 MHz at the 165 constraint, and v15-v18's 139-150 is not enough. The front end and
  the caches have to get back what they took (v10 was 158 / 151) before the core is built on them.
- Wrong turn: I read "146 alone" as close enough and went on to the FPU pricing before running this probe.

## 33. The double unit's MC form on the bench; v19 (2026-11-28, 03:00-04:00)

**MC on tb_fpu** (the core's form: FAST 1, CV 4, DS 3; against the reference model and MPFR; `tools/fpub.sh`):

| build | result |
|---|---|
| MC, 12 clocks, seeds 1-3 x 400,000 | 0 failures (152,317 directed and about 1.11 M checked a seed), latency 12 |
| MC, 11 clocks (P7 = 0), seeds 1-3 | 0 failures (about 1.13 M checked a seed), latency 11 |
| fault: the hand-over's wait off, the check on | stopped by the check ("a register loaded twice within three clocks") |
| fault: the operand hold off | fails (wrong fadd results, seeds 1-2) |
| fault: R6a loaded every cycle | fails (10,457 wrong or unexpected results in seed 1 before I stopped it) |
| fault: the hand-over's wait off with the check off; R1 loaded every cycle; the base form again | running (NOTES below) |

Second fit round (dmc12_150 / dmc11_150): Quartus's register retiming had moved registers into the multi-clock
paths (new registers named Add36, LessThan72 ... that no constraint names), so those fits read 87-92 MHz and mean
nothing. Retiming is now off for the unit (an attribute on the module) and the constraints name every register
group from and to. Wrong turn number three on the constraints; the fit is running again.

**v19** (`proto/ipipe19`), two changes from v18's in-chip misses, neither with a cycle:
- The three "this slot reads a register" bits are decoded as the word is written into the I-cache and kept with it
  (the word is 40 bits now: still four M10K a way). F2 takes them from the RAM's register instead of decoding the
  word (f2_w -> d.ua / d.ub / d.us were -0.55 to -0.24 ns in the chip). A simulation check compares them with the
  word's own decode every fetch.
- The uop behind a faulting one is dropped as it enters M2, so M2's "lookup not good" no longer reads the fault flag
  (exc_q -> the hold's copies was the worst in-chip path, -0.60).
- Proof: 52 of 52 runs of 400,000 retirements (`tools/sim19.sh`: four injection sets in turn, both ROTF). Planted
  faults: a stored bit wrong for add (10 of 12 runs fail); the drop taken out again was NOT caught by results in 12
  runs: a lookup acted on behind a fault changes nothing the program sees, only a bus access it never makes. So the
  rule got a simulation check of its own ("M2's lookup acted on behind a fault"), and with it the fault stops 6 of
  12 runs. Elaboration found a declaration out of order (fixed).

## 34. v18 in the chip again, the old CPU relaxed (`fits/probe18b_s1`, 04:10)

Same tree and seed with the old CPU's own paths given two clocks (it is ballast in this probe; in the chip the new
CPU is in, the fitter's effort goes to the new one). 40,914 ALM, LABs 4,191 / 4,191. The probe's own paths
(`tools/probe.tcl`, the database kept this time):

| corner | worst setup | failing endpoints | worst hold |
|---|---|---|---|
| slow 100 C | -1.067 ns | 62 | +0.315 |
| slow -40 C | -0.814 ns | 53 | +0.261 |
| fast 100 / -40 C | +2.638 / +3.316 | 0 | +0.165 / +0.143 |

Families: the BTB's target check into the fetch redirect (d.tgt -> fr_cnt -1.07, 8 levels; -> fr_pc, fr_fw -0.27 /
-0.20); M2's four hit groups into the dirty bits' write, the replay address and the hold (m2_h4 -> ..., -0.41 to
-0.21, 4-5 levels with 4.6-5.0 ns of routing); a dirty bit's and a tag's RAM into the FSM (-0.21 to -0.13); the
I RAM's address register into f2_w (-0.17).
- So relaxing the old CPU did not help: two fits, -0.6 and -1.1 ns, different families each time. v18 as it is does
  not close 140 in the chip. The list is the work: every family above has to come down by its own change (v19 has
  two of them), then the probe again.
- Wrong turn in the tooling: the multi-cycle unit's third fit round died at elaboration (ALLOW_REGISTER_RETIMING
  is not an entity setting; I had skipped the elaboration step for that file). Now ADV_NETLIST_OPT_ALLOWED
  NEVER_ALLOW, elaborated first.

## 35. v20 (`proto/ipipe20`, 04:40): three more of the in-chip families, no cycle

- **The BTB's target check without the add.** F3 compared the branch's own target (the register after F2's add)
  with the BTB's, 30 bits, then went through the redirect's priorities: d.tgt -> fr_cnt was -1.07 ns in the chip.
  Now F2 decides "pc + displacement == the BTB's target" beside the add, with no carry chain (bit by bit, pc ^ disp
  ^ K must equal the carry that equality so far implies: a LUT a bit and an AND), into a register; F3's event is
  that register and two valids. A simulation check compares it with the old compare every F3.
- **The thrown-out line's set, way and read address** are loaded in S_RUN whenever a request waits, not behind
  M2's "not good" (m2_h4 -> the dirty RAM's address and the replay address were -0.41 / -0.29). Every other path
  loads them again before reading them.
- **The dirty bit through a register**: the victim's set and way are loaded a state earlier (S_RDA, not S_RDC), so
  the bit is read a cycle before S_FB / S_EC use it (the RAM into the FSM's next state was -0.21). A simulation
  check stops if the registered bit is stale where it is used.
- Cycles: identical to v19 and v18 on the bench (seed 1: 855,842; seed 2: 597,351).
- Proof: 52 of 52 runs, and 24 of 24 with wrong BTB targets injected (BTINJ; v19 the same 12 of 12: my first 52
  runs of v19 had not set BTINJ, so the wrong-target path had not been run on it). Planted faults: a wrong target
  that differs in the injected bit let through (8 of 12 runs fail on the PC); the registered dirty bit forced to
  clean in S_FB (10 of 12 fail on a loaded value). Elaborated in Quartus 17.

## 36. The double unit as multi-clock paths, fitted (05:15); v19's fits

`proto/fits/dmc12_150`, `dmc11_150`: wt/dmc's ppc_fpu_fma with MC = 1 in `proto/dfit/dfmc_top.sv` (operand registers
loaded on the op alone), 150 MHz clock, the constraints of `proto/dfit/mc12.sdc` / `mc11.sdc` all matched (only the
DSP-name pattern unmatched: the DSP input registers keep their r1_* names), netlist optimisations off for the unit:

| form | failing endpoints at 150 | worst, slow 100 / -40 C | what fails | ALM |
|---|---|---|---|---|
| 12 clocks (2, 2, 2, 3, 3) | 8 | -0.965 / -1.267 | the operands -> R1's shift-amount copies (r1_shc), two clocks; nothing else | 2,814 |
| 11 clocks (2, 2, 2, 3, 2) | 99 | -3.378 / -3.614 | R6a -> R8 in two clocks (13 levels), and the same r1_shc | 2,810 |

- A two-clock path's slack moves by two periods' difference: 150 -> 140 gives +0.95 ns. So at 140 the 12-clock
  form has one family at -0.01 / -0.31 ns (the alignment's amount from the operands' exponents: R202's lesson, the
  sums as one 3:2 compression and one add, is not in this unit) and everything else at +0.95 ns or better. The
  pipelined unit at the same 12 was 119-130 MHz with 175-231 failing endpoints.
- The 11-clock form does not work as cut: the last group needs its three clocks. So: **latency 12, as today; no
  cycle**. Against the 15-16 stages a pipelined double unit needs at 140 that is 3-4 stages not paid: +2.0 to +2.65%
  (race) / +3.2 to +4.3% (start line) by review140's price a stage.
- Area: 2,814 ALM against main's iterative front at 2,135 (+680) and the pipelined front's 2,744. The five-register
  unit drops about 1,400 flip-flops but keeps the pipelined front's adders and shifter. A study-level number
  (D-87's "area is freed first"): the iterative front's sharing does not carry over as it is (its chunks are the
  three clocks). To do: r1_shc's sums; whether the front's two-clock groups can share adders as IT does.
- Not done: the unit inside the FPU's fit with the divider's real hand-over, the SDC written for the chip
  (Model3.sdc), a fit at 140 with margin after the r1_shc rework.

**v19's fits** (the stored reads-a-register bits, the fault flag out of the hold):

| fit | constraint | Fmax slow 100 C | setup slow 100 / -40 C | ALM |
|---|---|---|---|---|
| ip19_0_165, _s2 | 165 | 146.5, 147.7 | -0.764 / -0.771; -0.711 / -0.688 | 3,104; 3,132 |
| ip19_0_150 | 150 | 150.9 | +0.041 / -0.008 | 3,115 |

A megahertz or so over v18 (146.1, 146.4; 147.1): the worst families moved (the D RAM's address register into
M2's word -0.76, the forward select into the operand registers -0.48, exc_q into the queue head's read addresses
-0.44). Still 10 MHz under where v10 was. v20's fits and its probe are running.
- The rest of MC's bench (§33's open rows): the 12-clock form passes seeds 4-6 as well (six seeds, 0 failures); the
  base form (MC = 0) in my tree passes; the hand-over's wait off with the check off fails from cycle 22 on (results
  with tags nobody issued). R1 loaded every cycle is NOT caught, and cannot be: with the operands standing, R1
  reloads the same value. So R1's load enable is not a protection (it only stops R1 taking a half-settled value in
  the first of its two clocks, which nothing reads); I keep it and do not count it as one.

## 37. v20: fits alone, and in the chip (06:20)

| fit | constraint | Fmax slow 100 C | setup slow 100 / -40 C | ALM |
|---|---|---|---|---|
| ip20_0_165, _s2 | 165 | 144.5, 143.9 | -0.858 / -0.688; -0.890 / -0.931 | 3,085; 3,075 |
| ip20_0_150 | 150 | 146.8 | -0.144 / -0.218 | 3,116 |

Alone it reads no better than v18 / v19 (the worst paths alone are routing between a few registers: fs_y -> op_ya
4 levels with 4.1 ns of interconnect). In the chip it is much better:

`fits/probe20b_s1` (v20 in wt/probe18, the old CPU relaxed as probe18b; 40,971 ALM, LABs 4,191 / 4,191, seed 1):

| corner | worst setup | failing endpoints | worst hold |
|---|---|---|---|
| slow 100 C | -0.178 ns | 16 | +0.384 |
| slow -40 C | -0.162 ns | 18 | +0.369 |
| fast 100 / -40 C | +2.792 / +3.553 | 0 | +0.179 / +0.164 |

(probe18b, same tree and seed with v18: -1.067 / -0.814, 62 / 53.) What is left at slow 100 C: M2's hit groups
into WB's raw word (m2_h4 -> wb_raw, 8 endpoints, -0.16, 3 levels with 5.2 ns of routing), the D RAM into M2's
word (6, -0.14, 5.3 ns of routing), and 2 from the probe's own mixing register (bench inputs).
- Lesson: the block's Fmax alone at a 165 constraint stopped tracking what the chip does once the worst paths
  alone were short routing-bound ones. From here the in-chip probe is the measure, the standalone fit a check.
- Next: wb_raw chosen a cycle later from registers (it is only read in S_FM2); a second seed of this probe; a
  placement region for the block as an experiment.

**v21** (`proto/ipipe21`): WB keeps the four ways' words as read (128 flip-flops) and the hitting one is chosen in
S_FM1 from registers, a cycle before S_FM2 reads it; no cycle (the bench's counts are v20's). 52 of 52, and 12 of
12 with wrong BTB targets; planted fault (way 0's word always) fails 10 of 12 runs. Elaborated. `wt/probe21` is the
probe tree with it.

## 38. The double unit at a 140 MHz clock; v20's probe on a second seed (07:30)

| fit (ppc_fpu_fma MC, 12 clocks, alone, 140 MHz clock) | setup slow 100 / -40 C | fast | hold, worst | failing | ALM |
|---|---|---|---|---|---|
| dmc12_140_s1 | +0.700 / +0.105 | +3.464 / +4.050 | +0.178 | 0 | 2,817 |
| dmc12_140_s2 | -0.015 / -0.509 | +3.422 / +4.056 | +0.139 | 1 (r1_shc) | 2,818 |

It closes 140 alone on one seed of two; the one family is the alignment amount into R1's copies. Not margin yet.

`fits/probe20b_s2` (v20, seed 2): slow 100 C -0.485 ns, 23 endpoints; slow -40 C -0.317, 14; hold +0.120 or better.
Families: the logical op's truth table into the operand registers (ex_tt -> op_ya / op_y, **2 levels with 5.6 ns
of routing**), the operand copy into the compare's CR (5 levels, 4.7 ns of routing), M2's hits into the hold and
the replay flag (7 levels), 11 from the probe's mixing register. With seed 1 (-0.178): v20 is 0.2-0.5 ns short in
the chip, and what is short is distance, not logic: the chip has every LAB in use (4,191 / 4,191) and the block
is placed in what is left. Next: v21 in the chip plain and inside a placement region of its own
(`wt/probe21L`: a floating auto-sized LogicLock region for u_cfp).

**The alignment amount as one chain** (wt/dmc, MC only): sh_raw = esum + sbb - sac as a 3:2 compression and one add.
Quartus 17 rejected two of my forms (`~exp_t'(...)` and `wire exp_t a = ..., b = ...`), found by the constant fold
and the elaboration, not by Verilator; the fold of the accepted form: 42 bits against Python, 0 wrong. tb_fpu: MC
seeds 1-3 and the base form pass (the compressed sum is checked against the plain one every cycle); the planted
fault (the + 1 dropped) fails from the directed cases on. Fits at 140 on two seeds: queued behind the probes.

## 39. v21's probes: the first try did not fit (08:20)

probe21b and probe21L (seed 1) both stopped in the fitter: "requires 4,192 LABs, the device contains 4,191". v21's
128 flip-flops were one LAB too many for the probe chip. The old CPU's load-use-2 word is now off in both probe
trees as well (LU2 = 0, about -215 ALM of ballast); rerun. So v21's probes are not like for like with v20's: the
chip is a little less full.

## 40. v21 in the chip; the placement region; the double unit's sum (09:30)

`fits/probe21b_s1` (v21, the old CPU's LU2 off as well; 40,783 ALM 97%, LABs 4,190 / 4,191, seed 1):

| corner | worst setup | failing endpoints | worst hold |
|---|---|---|---|
| slow 100 C | -1.316 ns | 109 | **-0.083** |
| slow -40 C | -1.364 ns | 66 | **-0.108** |
| fast 100 / -40 C | +2.272 / +2.924 | 0 | +0.013 / -0.013 |

Worse than v20 on the same seed (-0.178), with hold violations inside the probe, for a change of 128 flip-flops and
215 ALM of ballast. Families: the direction table's entry into the redirect pc (f2_dv -> fr_pc, 4 levels, 5.6 ns of
routing), F2's tag groups into the redirect's ready flag, the I RAM into pc_q, the operand copies into the shift's
first stage (3 levels, 6.6 ns of routing). All distance again.

- **The in-chip figure moves by about a nanosecond from fit to fit**: v18 -0.60 and -1.07; v20 -0.18 and -0.49; v21
  -1.32. Five fits, none closes, and the spread between two fits of nearly the same block is as large as what the
  six changes of v19-v21 bought. So I cannot say from these that v20 / v21 are better than v18 in the chip, only
  that none closes 140 there, by 0.2 to 1.3 ns, on paths that are 2-5 levels of logic and 4-6.6 ns of routing. The
  claim of section 12 of the R-entry ("v20 is 0.4-0.9 ns better in the chip") is withdrawn there.
- What this is: a 3,100 ALM block placed into a chip whose every LAB is taken (4,190-4,191 of 4,191). v9 (2,200
  ALM) closed in the same kind of chip by +0.01 to +0.27 ns, i.e. with no margin either.
- **The placement region is not available**: `probe21L` (a floating auto-sized LogicLock region for the probe) gave
  the same fit to the last digit, because Quartus Lite 17 removes LogicLock regions ("Current license file does not
  support LogicLock regions"). Tree and fit deleted. (Side result: two fits of the same tree and seed are
  identical, so the scatter above is the fitter's response to small changes, not run-to-run noise.)

**The double unit's alignment sum as one chain**, refitted at a 140 MHz clock (the fits of §38 overwritten):

| fit | setup slow 100 / -40 C | failing | ALM |
|---|---|---|---|
| dmc12_140_s1 | -0.641 / -0.761 | 16 (operands -> r1_shc 10, -> r1_e0 6) | 2,798 |
| dmc12_140_s2 | -0.024 / -0.637 | 1 (r1_shc) | 2,804 |

No gain: seed 1 went from +0.700 to -0.641 with a shorter path in the RTL. Over four fits the first group
(operands -> R1: the fractions' leading-zero counts, the exponent sums, the amount and its clamps; 9 levels, 6-7
ns of cells, 7-8.7 ns of routing) is +0.70 to -0.64 ns at slow 100 C and +0.11 to -0.76 at -40 C; every other
group passes a 150 MHz clock. So: the multi-clock unit holds 12 clocks and is at 140 MHz alone give or take its
first group, which needs real work (the counts ahead of the unit, in the operand register's cycle, or a third
clock for that group alone, which is a cycle and would be held for a decision).

## 41. The probe with the old CPU taken out (2026-11-28, late morning)

`wt/probeX`: wt/probe21 (v21) with rtl/cpu/ppc_cpu.sv replaced by a stand-in of the same ports (every input into a
mixing register, every output from a register fed by it, so the system around the CPU is kept and nothing is
pruned). Sound link off as in the other probes. Dual, release, 3fbcbc2.

| fit | chip | the probe's own paths: setup slow 100 / -40 C | failing endpoints | hold, worst corner |
|---|---|---|---|---|
| probeX seed 1 | 29,753 ALM (71%), LABs 4,041 / 4,191, 404 M10K | **+0.108 / -0.048** | 0 / 1 | +0.123 |
| probeX seed 2 | 29,881 ALM (71%), LABs 4,061 / 4,191 | **-0.082 / -0.152** | 2 / 5 | +0.122 |

(probe21b, the same block in the full chip, seed 1: -1.316 / -1.364, 109 / 66, hold -0.108.)
- With room the block is at the line: +0.11 to -0.15 ns over two seeds, at most five endpoints short (seed 2: F3's
  valid into the fetch pc, 5 levels with 4.5 ns of routing). Without room it was 0.2 to 1.3 ns short. So room is
  worth about a nanosecond to this block, and room alone does not give margin: the design itself needs another
  half nanosecond or so before "closes at every corner" can be said of it.
- Even at 71% ALM the fitter spread the design over 96% of the LABs, so "room" here is ALM, not empty LABs.
- The rest of the chip on the system clock in these fits is -1.7 to -2.1 ns (the stand-in drives the bus with
  noise; not a figure for anything).

## 42. The double unit's first group reworked within two clocks (PRE)

Each operand's exponent tests (zero, all ones, fraction zero), its count of all-zero 16-bit groups and frB's 53-bit
leading-zero count are made in the cycle that loads the operand register and kept beside it (11 bits an operand;
`wt/dmc/rtl/cpu/ppc_fpu_pre.sv`, ppc_fpu_fma parameter PRE, ports in_ka / in_kb / in_kc). The first two-clock path
no longer starts with the count. No cycle: latency 12 on the bench as before. In the fit wrapper the sources are
registers, the tests and counts sit between them and the operand registers, one clock, timed.
- tb_fpu (the core's form, MC = 1, PRE = 1): seeds 1-3 x 400,000, 0 failures; a check compares the bits with the
  operand at every issue; the planted fault (frC's exponent-zero bit taken from frA's) fails from the directed
  cases on; the base form passes. Elaborated in Quartus 17.
- Fits alone (`proto/fits/dmp12_*`, every multi-clock constraint matched):

| fit | setup slow 100 / -40 C | failing | what | ALM |
|---|---|---|---|---|
| 140 MHz clock, seed 1 | -0.507 / -0.306 | 3 | the divider's hand-over select into R4's stopper bit (take_q -> r4.stop: one clock, 5 levels, 5.3 ns of routing) | 2,814 |
| 140 MHz clock, seed 2 | **+0.470 / +0.037** | 0 | | 2,809 |
| 150 MHz clock, seed 1 | -0.633 / -1.150 | 49 | R3 -> R4's stopper bit (two clocks; +0.32 at 140), the operands -> r1_shc -0.21 (**+0.74 at 140**) | 2,817 |

- The first group is no longer the limit (it was +0.70 to -0.64 at 140 over four fits; now +0.74 by the 150 fit).
  What is left is R4's stopper bit (the denormal cap's place), from the hand-over's select in one clock and from
  R3's exponent in two. One seed of two closes 140 at every corner alone; the other misses by 0.5 ns on three
  endpoints. Six fits at 140 so far, two closed. Not margin. The third clock stays held for a decision; it would not
  help r4.stop's one-clock path anyway. Next for the unit: the stopper bit's place made in R3's group and
  registered with a copy for the hand-over.

## 43. Morning summary, 2026-11-28

What was asked overnight and after: step 4's close-out, then step 5; nothing that adds a cycle without holding it;
then (approved in the morning) the probe with the old CPU out, and the double unit's first group within two clocks.

1. **Step 4 is closed on the bench**: v18 (late store data) fitted 146.1 / 146.4 / 147.1 MHz alone, 3,075 ALM.
2. **The both-caches prototype does not close 140 in the full chip**: five fits (v18, v20, v21), -0.2 to -1.3 ns,
   moving by about a nanosecond between fits; paths of 2-5 levels with 4-6.6 ns of routing; every LAB in use.
   v19-v21's six changes (no cycle, each with a planted fault caught) cannot be shown to have helped there.
3. **With the old CPU taken out it is at the line**: +0.108 / -0.048 ns (seed 1), -0.082 / -0.152 (seed 2), at most
   five endpoints, hold positive. Room is worth about a nanosecond; it does not give margin.
4. **A placement region is not to be had** (Quartus Lite 17 removes LogicLock regions).
5. **The double FP unit keeps latency 12 at 140 without a stage** (multi-clock paths; six seeds of the unit bench,
   0 failures; faults caught). With the counts moved ahead its first group has +0.74 ns; alone at 140 it closes
   every corner on one seed of two (+0.470 / +0.037), the other is -0.5 ns on three endpoints of one bit. About
   2,810 ALM, +670 over main's iterative front. Pipelined it would need 15-16 stages.
6. **M10K**: the prototype's caches and tables are 46 blocks (today's caches 38, the core's own 11); four are dirty
   bits that should cost none.
7. **Step 5 (the core) not started.** I would not build it on a pipeline that is at the line only in an empty chip.

Held for a decision: the double unit's third clock (not taken; latency 13 would be one stage of +0.66% / +1.08%).
Decisions asked: where the room comes from (D-87), since the design needs both room and another half nanosecond.
Not done: everything listed under "Not done" in the R-entry plus the unit inside the FPU's own fit, the SDC for
Model3.sdc, any replay-frame run of the MC unit, the stopper bit's rework, v21 fitted alone.

## 44. After the morning summary: the stopper bit, v22 (2026-11-28, afternoon)

**The double unit's stopper bit** (wt/dmc, MC only): each side's stopper is decoded on its own (the front's from
R3's registers in its two clocks, the hand-over's from the divider's registers) and the hand-over's select comes
last, one LUT from take_q. A check compares it with the old form at every R4 load. tb_fpu (MC = 1, PRE = 1): seeds
1-3, 0 failures; planted fault (the hand-over's stopper one place off) fails on fdiv; the base form passes.

| fit (alone, 140 MHz clock, MC + PRE + this) | setup slow 100 / -40 C | fast | hold, worst | failing at slow 100 | ALM |
|---|---|---|---|---|---|
| dmp12_140_s1 | +0.074 / -0.106 | +3.584 / +4.295 | +0.158 | 0 | 2,822 |
| dmp12_140_s2 | +0.576 / +0.115 | +3.727 / +4.277 | +0.167 | 0 | 2,820 |
| dmp12_140_s3 | +0.221 / -0.369 | +3.781 / +4.226 | +0.167 | 0 | 2,821 |

Slow 100 C closes on all three seeds now; slow -40 C on one (the others -0.11 and -0.37). Nine fits at 140 so far;
three close every corner. Better each round, not margin. Third clock still held.

**v22** (`proto/ipipe22`), the families nearest the line in the no-old-CPU probes, all in the fetch redirect:
- "room for one more fetch" is a function of six bits (the queue's count and three valids): written as a 64-entry
  table, one LUT, where the add and compare were three levels in front of the pc (f3_v -> pc_q was seed 2's only
  failing family).
- the redirect's wait count == 0 is a register (fr_cnt -> pc_q, f1_nf).
- the redirect's pc is loaded without waiting for which event it is (f2_pb -> fr_pc, fr_cnt): F3's wrong BTB target
  always; otherwise, while nothing is pending, F2's pc if its word is not good, else its target. A check stops if
  an F2 event ever happens while a redirect waits (it does not, in 76 runs).
- No cycle: seed 2's count is v21's (597,351).
- Proof: 52 of 52, 24 of 24 with wrong BTB targets. Faults: the pc loaded while a redirect waits fails 12 of 12; the
  zero flag a count late is stopped by its check in the runs with injected waits (it is a bench-only wait).
- **The fetch limit's fault was not caught, and that is a finding**: letting fetch go at a count of five in one
  pattern passed 12 of 12 and ran *faster*. The limit of five was not protecting anything: the queue holds eight and
  its count is three bits, so six (plus one put back by an undo) fits. v23 sets the limit to six with a check on the
  count's overflow; first four seeds: -2.9%, -4.1%, -12.8% cycles on the bench's programs (a gain, not a cost; what
  it is worth on game code only the real core will say). Full runs and the planted fault (seven) are running.

## 45. v22 in the chip with the old CPU out: it closes, both seeds

`fits/probeX22_s1`, `_s2` (v22 in wt/probeX; 29,750 ALM 71%, LABs 4,034-4,059 / 4,191):

| fit | setup slow 100 / -40 C | fast 100 / -40 C | hold, worst corner | failing |
|---|---|---|---|---|
| probeX22 seed 1 | **+0.415 / +0.275** | +3.245 / +3.905 | +0.130 | 0 |
| probeX22 seed 2 | **+0.043 / +0.119** | +3.072 / +3.689 | +0.143 | 0 |

(v21, same tree: +0.108 / -0.048 and -0.082 / -0.152.) First time the pipeline with both caches closes 140 at every
corner inside the chip, on both seeds, with the old CPU out. Margin +0.04 to +0.42 ns: thin. Near the line on seed 2:
the queue head's read address through the GPR read and the forward select (hr_a -> op_xa, +0.04, 4 levels with 4.8
ns of routing), WB's result into the operand copy (+0.13), and about 45 endpoints from the probe's own mixing
register (its reset and events were reductions of it with no register between: now registered in the wrapper).

**v23** (`proto/ipipe23`): the fetch limit at six. 52 of 52, 24 of 24 with wrong BTB targets; the planted fault
(seven) is stopped by the count's overflow check in 10 of 12 runs. Bench cycles against v22 over the same 52 runs:
-3.5% (36.86 M against 38.19 M); the 14 runs with no injections -2.1%; one run +7% (injections fall differently).
Elaborated. Its probes (with the wrapper's registered inputs) are running.

## 46. v23 and v24 in the chip with the old CPU out

`fits/probeX23_s1`, `_s2` (v23: the fetch limit at six; the wrapper's reset and events registered):

| fit | setup slow 100 / -40 C | hold, worst corner | failing | endpoints under +0.45 / +0.25 ns at slow 100 C |
|---|---|---|---|---|
| probeX23 seed 1 | **+0.272 / +0.038** | +0.163 | 0 | 3 / 0 |
| probeX23 seed 2 | **+0.121 / +0.140** | +0.165 | 0 | 16 / 2 |

Closes both seeds again (v22: +0.415 / +0.275, +0.043 / +0.119). Four fits in a row at every corner, +0.04 to +0.42.
Nearest on seed 2: the fault flag into the queue head's read addresses (exc_q -> hr_b, h.rb: +0.12, 4 levels, 4.4
ns of routing).

**v24** (`proto/ipipe24`): the head's own load (its uop and its three read addresses) does not wait for the flush:
on a flush the queue is emptied and the head reloads from the push, so what it holds is not read. Counts and
pointers still take the flush. No cycle: all 52 runs' cycle counts are v23's to the cycle. 52 of 52, 24 of 24 with
wrong BTB targets. This widens a don't-care, it is not a protection; the bench meets a flush together with a head
load more than 100 times in one run (counted). My planted fault for it was vacuous (the pointer I let move on a
flush is reset by the flush anyway) and is not counted. Elaboration: I first declared the new signal below its
use; Quartus took it as an implicit net and passed, so I moved the declaration by hand.

## 47. The prototype route stops here (2026-11-28, a change of direction, decided)

- Last results: v23 with the old CPU out closes 140 at every corner on three seeds (+0.272 / +0.038, +0.121 /
  +0.140, +0.509 / +0.411 ns, slow 100 / -40 C); v22 on two (+0.415 / +0.275, +0.043 / +0.119). v24 passes the
  bench (cycle counts v23's) and was not probed: its probe on main 7593767 (`wt/probeY`) was stopped unfinished when
  the direction changed, as was a constant fold for a one-chain form of the double unit's alignment amount (an
  idea, not built: the raw exponents, frB's inverse and the counts' small sum through two 3:2 levels and one add).
- Decisions received: no thirteenth clock for the double unit; no full CPU rebuild now, no step 5. The work goes to
  today's CPU (rtl/cpu on main 7593767): area freed and timing closed, bit-identical, anything with a cycle written
  up and held. The prototype (`proto/ipipe*`), the double unit's tree (`wt/dmc`), the probe trees and these notes
  stay as the record.
- The double unit, where it stands (for carrying into today's core): MC (five multi-clock paths, latency 12) with
  PRE (the operands' tests and counts ahead) and the stopper decoded by side; unit bench clean with planted faults
  caught; alone at a 140 MHz clock three seeds: slow 100 C +0.074 / +0.576 / +0.221, slow -40 C -0.106 / +0.115 /
  -0.369 (the misses are the operands' exponents -> the alignment amount's copies, 10 levels, 6.8-7.9 ns of cells).

**Correction, same afternoon:** the message that changed the direction was withdrawn ("the rebuild IS the route").
What I had done on it: stopped the v24 probe on 7593767 and the constant fold, both mine, both restarted below;
located main's own fits (sys-timing/fits/cmb5_s1, _s2; area-r3d2/fits/cb1_s1, _s2) without reading them. Nothing
was started on today's core. The heading above ("stops here") stands only as the record of that hour; the
rebuild continues: the stopper bit and the in-room families, step 5 once the pipeline has margin, and the room
question (what the rebuilt core frees, measured).

## 48. The room question: what is measured so far (2026-11-28)

Today's CPU in main's own fit (sys-timing/fits/cmb5_s1, 7593767, the chip at 41,426 ALM / 537 M10K; CPU RTL is the
same in 61d5786), by entity:

| block | ALM | notes |
|---|---|---|
| ppc_cpu, all | 13,328 | 12,656 registers, 64 M10K, 9 DSP |
| ppc_core's own logic | 5,647 | pipeline control, forwarding, MMU, SPRs, exceptions, FP issue: one flat module |
| ALU 195, decode 93, predecode 179, fetch queue 310, BTB 44, GPR file 144, mul/div 249 | 1,214 | |
| I-cache | about 450 | |
| D-cache | 1,148 | |
| FPU (ppc_fpu_fast) | 4,120 | double 2,025, single 1,132, conversions 448, divider 283, frsqrte 219 |
| FP register file, FPSCR, FP load/store, FP misc | 471 | |

The prototype (v23, in the chip, `fits/probeX23_s1`): **2,814 ALM**, 3,852 registers, 46 M10K of its own. It stands
for: the pipeline's control and forwarding for its subset of the integer ISA, the ALU, the queue, the GPR file,
the BTB and direction table, both caches with their fills, the cast-out buffers and the store log, plus bench-only
pieces (the backing-memory FSMs, the injections).

- Like for like there is no measured figure yet. Today's counterparts of what the prototype holds are inside
  7,360 ALM (the core's own 5,647 + the small blocks 1,214 less mul/div 249 + the caches 1,598 ... = 8,210 with
  mul/div), but the core's own 5,647 also holds what the prototype does not have (the MMU and TLB, the SPRs, the
  exceptions, update forms, multiples and strings, the FP side's issue and control, the full decode), and that
  part cannot be split out of a flat module by a report.
- So what the fits say: the caches, front end and integer pipeline of the rebuild are 2,814 ALM against at most
  8,210 for today's whole integer side; the rebuild "frees" 8,210 - 2,814 - (the missing parts, built to the new
  rules). If the missing parts cost what a third of today's own logic does (a guess, about 1,900), the integer
  side frees about 3,500 ALM; if they cost half (2,800), about 2,600. Desk, and it is the number step 5 exists to
  replace with a measurement.
- FPU, measured piece by piece: the double unit as multi-clock paths about 2,820 against 2,025 (+800 by this fit's
  entity figure; +685 against the unit alone); the single unit at eight stages (R202, measured in the CPU) 820
  against 1,205 (-385). Net about +400 for the FPU unless the double unit's front shares adders across its clocks.
- M10K: 46 for the rebuild's caches and tables against 40 for today's caches and BTB (38 + 2); the core's own 14
  on top in both. -4 available from the dirty bits.
- A cheaper measurement than the whole core, proposed: build the missing integer parts one at a time into the
  prototype in the order of their size in today's core (MMU/TLB first), fitting each alone and in the no-old-CPU
  probe, so the room figure firms up as step 5 proceeds instead of at its end.

## 49. v23 on a third seed; v24 on main 61d5786; the double unit's amount from the raw exponents

- `fits/probeX23_s3` (v23, 3fbcbc2, old CPU out): **+0.509 / +0.411** ns, hold +0.164, nothing under +0.45. v23 closes
  every corner on three seeds of three.
- `wt/probeY` is the same probe tree on main 61d5786 (CPU RTL as before; taken with git archive, no clone) with v24.
  The fits started on 7593767 were stopped twice (a rebase, and the withdrawn change of direction) and deleted.

| fit (v24, 61d5786, old CPU out) | setup slow 100 / -40 C | failing endpoints | hold, worst | note |
|---|---|---|---|---|
| probeZ24 seed 1 | -0.045 / -0.077 | 1 / 2 | +0.164 | the I RAM into pc_q (4 levels) |
| probeZ24 seed 2 | **-2.150 / -2.001** | 1 / 1 | +0.123 | one bit: hr_a -> op_x, 4 levels with 6.3 ns of routing; nothing else under +0.45 |

- So v24 on the new main does not close on either seed: one by 0.05-0.08 ns, one by 2.15 ns on a single endpoint
  with every other path of the block more than 0.45 ns clear. That single path is a placement or routing accident
  (one of 32 bits of the same select), but it is a failed fit all the same, and it says what the +0.04 to +0.5 ns
  of the five closing fits already said: the block has no margin, and one unlucky bit takes a fit away. I did not
  keep that fit's database, so I cannot say where the bit was put (wrong turn: prb.sh deletes it).
- Whether v24's change (the head's load without the flush) or the new main moved it, these two fits cannot tell.
- The double unit: the alignment amount now comes straight from the raw exponents (frA's and frC's, frB's inverse,
  the counts' small sum with the constants; two 3:2 levels and one add, where there were three carry chains in a
  row). Constant fold in Quartus 17: 42 bits against Python, 0 wrong. tb_fpu: MC + PRE seeds 1-3 0 failures, MC
  alone and the base form pass, the planted fault (a constant one off) fails. Fits running.

**The double unit with the amount from the raw exponents, fitted alone at a 140 MHz clock** (MC + PRE + stopper):

| seed | setup slow 100 / -40 C | hold, worst | failing | nearest |
|---|---|---|---|---|
| 1 | +0.148 / +0.424 | +0.167 | 0 | frB's count into its register (one clock) +0.15 |
| 2 | +0.850 / +0.613 | +0.147 | 0 | nothing under +0.6 |
| 3 | +0.088 / -0.205 | +0.157 | 0 at slow 100; -40 C TNS -0.806 | the op (r_op) through its decode into the amount, 10 levels |

Two of three close every corner (before this change: one of three). What is left starts at the op, not the
operands: the op's decode (has frC, and so on) sits in front of the sums. So the decode now comes in with the
operands too (eight bits, `fma_dec` in the package, registered beside the operand registers; a check compares it
with the op at every issue). tb_fpu seed 1 passes; more seeds, the planted fault and four fit seeds are running.

## 50. The double unit with the op's decode ahead (2026-11-28, evening)

tb_fpu (MC + PRE): seeds 1-3, 0 failures; the planted fault (has-frC taken as has-frC or convert) fails on fctiw.
Fits alone at a 140 MHz clock, four seeds:

| seed | setup slow 100 / -40 C | hold, worst | what is nearest or short |
|---|---|---|---|
| 1 | -0.106 / -0.111 | +0.160 | frB's 53-bit count between the source and its register: one clock, 7 levels (6 endpoints) |
| 2 | +0.321 / +0.357 | +0.147 | frA's group count into its register |
| 3 | +0.644 / +0.588 | +0.137 | nothing under +0.6 |
| 4 | +0.274 / -0.150 | +0.142 | the same count at -40 C; R3 -> R4's stopper +0.52 |

- **Every multi-clock group is clear now on all four seeds** (the amount's family is gone from the lists; the
  stopper is +0.52 or better). Two seeds close every corner. What is short on the other two is not the unit: it is
  the one-clock path I put in front of it, the 53-bit leading-zero count between the operand's source and its
  register (in the wrapper a bare register in front; in the core a forward select would be in front of it too).
- So the count should not be made in that cycle. Where it belongs, to be built with the core: with the value
  itself. An FP register's 11 bits (exponent zero / all ones, fraction zero, the group count, the 53-bit count)
  written beside its 64 when the value is written, from the producer's last stage, and carried on the forwards.
  Then the operand register's cycle has no logic at all for them. Cost: 32 x 11 bits of MLAB and the count at each
  producer (the units' output register, FP loads). Not built: it is part of the FP register file's design.
- State of the unit for the core: MC (latency 12, no stage), PRE with the op's decode, the stopper by side, the
  amount from the raw exponents; about 2,805 ALM; unit bench clean, every change with a planted fault caught or a
  check; 14 fits at 140 over the five rounds, of which the last round's four are +0.27 to +0.64 ns at slow 100 C
  in every multi-clock group. No thirteenth clock (decided).

## 43b. Morning summary, brought up to date (2026-11-28, evening)

1. Step 4 closed on the bench (v18). Unchanged.
2. In the full chip the prototype does not close 140 (v18-v21, five fits, -0.2 to -1.3 ns). Unchanged.
3. With the old CPU taken out: v21 at the line (+0.11 / -0.15); **v22 and v23 close every corner on five fits of
   five** (+0.04 to +0.51 ns; 3fbcbc2); v24 on main 61d5786 does not (seed 1 -0.05 / -0.08; seed 2 one endpoint at
   -2.15 with everything else +0.45 clear). No margin: one unlucky bit takes a fit away.
4. No placement regions in Quartus Lite. Unchanged.
5. The double FP unit: latency 12 at 140 without a stage, every multi-clock group clear on four seeds; what is
   short is the leading-zero count I put in front of its operand register, which belongs with the FP register's
   value. No thirteenth clock.
6. A free gain found: the fetch limit was five where six fits (v23): -3.5% cycles on the bench's programs.
7. Room (NOTES §48): the rebuild's caches, front end and integer pipeline are 2,814 ALM in the chip against at
   most 8,210 for today's whole integer side; the parts the prototype lacks are unmeasured. FPU about +400 as it
   stands. M10K 46 against 40 for caches and tables.
8. Step 5 not started: the pipeline has no margin yet.

## 51. Step 5 begins: the data MMU in the prototype (v25, 2026-11-28 night)

Decision received: start the MMU/TLB now, exactly as the manual has it (D-58, D-88: no bigger TLB), measure margin
and room together, interleave the nearest families. Cycle gains (the fetch limit) are welcome. **The per-FPR count
(§50) belongs in the core's FP register file design: noted here as a requirement for that file** (11 bits beside
each FPR, written with the value from the producer's last stage, carried on the forwards).

`proto/ipipe25/ipipe.sv`, bench `proto/ipipe25/tb25.cpp`, runner `tools/sim25.sh`. What went in:
- Storage as today's core has it: the 64-entry two-way DTLB as two M10K arrays (63 bits: V, VSID, EA[4-14], RPN, C,
  WIMG, PP), sixteen segment registers in an MLAB, four DBATs' fields in flip-flops, MSR[DR]. Written through a
  bench port for now (standing in for mtsr, mtspr DBATn, tlbld, mtmsr, which come with the SPR and exception work).
- The micro-TLB (four entries) now has valid bits and a "a store may use it" bit (protection allows and C = 1), is
  emptied by any MMU write, and is filled only by the slow lookup, round robin.
- The slow lookup, three held cycles for the uop in WB (after the existing replay finds no usable micro-TLB entry):
  the segment register and the four BAT compares into registers; the two entries' compares into registers; the
  outcome from registers. BAT over page; direct-store segment, protection (table 7-10, supervisor key): DSI; no
  entry: the DTLB miss on load or on store; a store to C = 0: the store miss, behind protection; MSR[DR] = 0: real.
- An exception found there turns the held uop in WB into the exception and raises the same flush a fault found in
  M2 does (the younger uops dropped, the speculative registers back to the committed ones). The retirement carries
  a cause (DSI, load miss, store miss, C).
- A store whose micro-TLB entry does not allow it is treated in M2 as having no entry (the slow path decides).
- Not yet: the instruction side (ITLB, IBATs, MSR[IR]); user mode (Kp, Vp); R; the SPRs the handler reads (DMISS,
  DCMP, HASH1/2, RPA, SRR1's bits) and tlbld's own rules (the way SRR1[WAY] names); tlbie; the vectors.

The bench: the model has the MMU (BATs, segments, both TLB ways) and predicts every exception and its cause; the
pointers go to a pool of eight pages over fifteen segments (one in eight segments with Ks = 1), move across page
edges, and are re-pointed anywhere; r11 stays in two BAT blocks (one read-only). At an exception the bench does what
a handler would through the port (installs the entry in a way of its choice, sets C, sometimes grants write), and
now and then takes a pool page away, or its C, or its write access. Real-mode runs keep the old four pages.
- First runs: 8 of 8 (400,000 retirements each; one run 27 load misses, 8 store misses, 50 C, 345 DSI).
- Wrong turns on the way: the RTL's reset cleared MSR[DR] and the BATs after the bench had set them up under reset
  (everything ran in real mode by accident, and only the exceptions' absence showed it); the bench's own handler
  indexed a way of -1 after its takeaway had removed the entry (order swapped, guarded).
- Full bench (v25): 52 of 52 runs of 400,000 retirements; 16 of 16 with wrong BTB targets; 16 of 16 in real mode.
  Over the 52 runs the model and the RTL agreed on 725,608 DSIs, 10,005 load misses, 6,192 store misses and 13,225
  stores to C = 0. Elaborated in Quartus 17.
- Planted faults, all caught: a store allowed to use a micro-TLB entry that does not permit it (8 of 8 runs fail:
  no exception where the model has a C or a DSI); the micro-TLB not emptied by an MMU write (8 of 8: no exception
  where the page had been taken away); the key ignored (4 of 8: no DSI); the C check off (6 of 8: the store's
  replay never ends, caught as no retirement for 2,000 cycles, or the missing exception).
- Fits (alone at 150, and the no-old-CPU probe on 61d5786, two seeds, databases kept this time) are running.

## 52. v25 fitted: the data MMU's cost and where the margin stands

| fit | result |
|---|---|
| ip25_0_150 (alone, 150 MHz constraint) | 150.65 MHz slow 100 C, +0.029 / -0.083 ns at 150; 3,357 ALM; 70 M10K with the bench's 20 |
| probeZ25 seed 1 (61d5786, old CPU out) | -0.097 / -0.059 ns (2 endpoints: WB's address into the fill word's forward, wb_ea -> wb_dq4, 6 levels); hold +0.151 |
| probeZ25 seed 2 | -0.022 / -0.119 ns (1 / 3 endpoints: the I fill's backing word through the predecode into the write register); hold +0.127 |

- **Room, measured:** the prototype in the chip is 2,985 ALM with the data MMU against 2,814 without (v23): **+171 ALM
  and +4 M10K** for the DTLB's two ways, the segment registers, four DBATs, the slow lookup and the micro-TLB's bits.
  (Alone: 3,357 against v20's 3,116 at the same constraint.)
- **Margin:** unchanged in kind. The MMU's own paths are not in the lists (its nearest, the TLB's RAM into the entry
  register, is +0.34 ns). Both seeds miss by 0.02-0.12 ns on one to three endpoints of the old families; v24 on the
  same main was -0.05 and the one-bit -2.15. So the block sits at the line with the MMU in, as it did without.
- Nearest families now, for the interleaved work: WB's address into the fill-word forward's compare and select
  (6 levels); the D RAM's address register into M2's word (4 levels, 4.1-4.6 ns of routing, both seeds +0.04 /
  +0.11); the queue head's read into the operand register (5 levels); the fill word's predecode (in the core this
  is the bus data's register into the I-cache's write register: a register between costs a clock a fill, so it is
  first to be tried as the predecode written a cycle behind the word).

## 53. The instruction MMU (v26, `proto/ipipe26`, bench `tb26.cpp`, `tools/sim26.sh`)

- The fetch page register (which the bench used to set) is now a one-entry fetch micro-TLB: the page being fetched
  from and its physical page. F1 compares the fetch pc's page with it into a register; a fetch from another page is
  an F2 event that holds the redirect and runs the instruction MMU's lookup (three cycles, as the data side's): four
  IBATs, the segment registers' second copy, the 64-entry two-way ITLB in two M10K; a BAT first; a direct-store or
  no-execute segment or key 1 with PP = 00 is an ISI; no entry is the ITLB miss; MSR[IR] = 0 is real mode.
- An exception found there is fetched as a carrier at the same pc: a uop that does nothing and faults in M2 with the
  cause (ITLB miss or ISI), so it is taken exactly if and when that pc would have executed; a flush from an older
  branch drops it. Nothing is fetched behind it until the flush.
- Any MMU write empties the fetch entry and restarts a lookup in progress.
- The bench: block 0 (reset code, vector, the program's page) through IBAT0; six code pages elsewhere, each the same
  program again (present, absent, one in a no-execute segment); far jumps (lis / ori / mtlr / blr) between them;
  the handler installs a missing code page; a code page is taken away now and then. The model predicts ITLB misses
  and ISIs as it does the data side's.
- Wrong turns: two of my own simulation checks (the stored direction bits, the target's equality) compared fields
  the carrier does not have; the first far-jump rate left most runs in one page and DSI storms kept the rest at the
  vector (rates changed; a counter of retirements in far pages added).
- First runs: 16 of 16. Full runs and five planted faults are running.
- Full bench (v26): 52 of 52 runs of 400,000 retirements, 16 of 16 with wrong BTB targets, 16 of 16 in real mode.
  Agreed over the 52 runs: 7,880 ITLB misses, 155,421 ISIs, 367,505 DSIs, 5,062 load misses, 4,426 store misses,
  8,038 stores to C = 0; 12.6 million retirements in far pages. Elaborated.
- Planted faults caught: the no-execute bit ignored (2 of 12 runs), the page check off (6 of 12), and the data
  side's two again on this version (4 and 6 of 12).
- **One protection the bench cannot reach: the fetch entry emptied (and a lookup restarted) by an MMU write.** Its
  fault passes 12 of 12. With one fetch entry and every exception going to the vector's page, the entry is always
  replaced before a page taken away at exception time is fetched again. I tried to reach it by switching IBAT0
  off at exception time; that failed on the correct RTL too, and rightly: the bench's port changes the MMU "between
  instructions" while the vector's fetch is already in the pipe with the old translation. That is not a bug of
  the pipeline, it is the port being unlike any instruction: on the 603e a change to the translation takes effect
  for fetch at a context-synchronising point (rfi, isync, the exception itself), and what was fetched behind the
  changing instruction must be fetched again. So this protection gets its meaning and its test with the SPR step
  (mtmsr / rfi changing IR, mtsr, tlbie, mtspr IBAT: each flushing what follows it). Until then it is listed as
  NOT exercised; it must not go into the core on this bench's word. (The bench change is taken out again.)

## 54. v27: the fill word's flag (the nearest family of v25's probe)

"The word in the D fill's write register is the one WB waits for" is now a register loaded with that write register
(it was a compare of the write address with WB's address in front of four 32-bit aligned registers and the FSM:
wb_ea -> wb_dq4, 6 levels, the worst path of probeZ25 seed 1). A check compares the flag with the address wherever
it is used. No cycle: 44 of 52 runs have v26's cycle count to the cycle (the other 8 differ because I changed one
of the bench's random choices between the two runs, not because of the RTL: a comparison I should have kept clean).
52 of 52, 12 of 12 with wrong BTB targets. Planted fault: my first (the flag from two of the three address bits)
was vacuous, since the critical word comes first and ends the wait before a second match can matter; the second
(the flag on the next word) fails 2 of 8 runs on a loaded value. Elaborated.

Left for the core's bus interface, not changed here: the I fill's word through the predecode into the write
register (the bench's backing RAM has no output register; the core's bus data arrives in one).

## 55. v26 fitted (both MMUs); v28

| fit | result |
|---|---|
| ip26_0_150 (alone, 150 constraint) | 146.1 MHz; -0.177 / -0.294 ns at 150 (5 endpoints: the D RAM into M2's word -0.18, fr_q -> pc_q -0.08); 3,596 ALM; 74 M10K with the bench's 20 |
| probeZ26 seed 1 (61d5786, old CPU out) | **+0.207 / +0.233** ns, 0 failing, hold +0.124 |
| probeZ26 seed 2 | -0.534 / -0.669 ns, 4 / 8 endpoints: F2's tag groups into the redirect's ready flag (f2_ph -> fr_rdy_q, 7 levels) -0.53; the queue's count into the pc -0.07; hold +0.124 |

- **Room, measured:** the prototype in the chip with both MMUs is **3,134 ALM and 54 M10K of its own** (v25 with the
  data MMU 2,985 / 50; v23 without either 2,814 / 46). The instruction MMU is +149 ALM and +4 M10K; both together
  +320 ALM and +8 M10K.
- **Margin:** one seed closes every corner, the other misses by 0.5-0.7 ns on one family that the page check made
  one level deeper. The MMUs' own lookups are not in the lists.

**v28** (`proto/ipipe28`, on v27): the redirect's "ready" flag made with the ways' "any hit" as the last select
(F2's own word's readiness and the pending redirect's are each formed without it, then chosen). The old
expression stays in simulation and is compared with the new one every cycle. First 8 runs pass with that check
live. Full runs, the planted fault (with and without the check) and three probe seeds are running.
- v28's bench: 52 of 52, 12 of 12 with wrong BTB targets, 8 of 8 in real mode; all 52 cycle counts are v27's.
  The planted fault (the "fill starts" case reported ready) is stopped by the equivalence check in 6 of 6 runs and
  passes 6 of 6 without it, as it should: a wrong "ready" only costs a refetch, so results cannot see it and the
  check is the proof. Elaborated.

## 56. Plan for the SPR and exception step (the bench port's replacement); design notes, nothing built

What it has to hold (603e, PEM chapters 2, 4, 6; today's core is the reference for what the games use):
- State: MSR (the 603e's bits incl. TGPR, IP), SRR0 / SRR1, SPRG0-3, DAR / DSISR, DEC / TB, SDR1, the BATs, the
  segment registers, DMISS / DCMP / HASH1 / HASH2 / IMISS / ICMP / RPA, HID0 / HID1, PVR, XER beyond CA, EAR.
- Entry: the vector by cause; SRR0 / SRR1 (with the miss's CRF0, KEY, I / D and WAY bits); MSR's bits cleared and
  TGPR set for the three TLB misses (GPR0-3 shadowed); DAR / DSISR on a DSI; the miss registers.
- Instructions: mfmsr, mtmsr, mfspr, mtspr, mfsr / mtsr / mfsrin / mtsrin, tlbld / tlbli / tlbie / tlbsync, rfi, sc,
  isync / sync / eieio, mftb.
- External and decrementer interrupts: taken at an instruction boundary through the same flush.

How I mean to fit it to this pipeline, to be measured (D-88: the clocks of a miss are what counts):
1. The committed copy of every such register lives at WB, written there, like c_cr / c_lr today.
2. mfspr of a plain register reads the committed copy in EX with no flush; it waits in RR only while an mtspr to
   any of them is between EX and WB (one "SPR write in flight" bit per pipeline stage, as the hazard bits are).
   So a handler's runs of mfspr cost a cycle each, not a flush each.
3. mtspr to a plain register (SPRG, SRR0 / 1, DAR, DSISR, RPA, the miss registers) commits at WB with no flush.
4. What changes the translation or the mode (mtmsr, rfi, mtsr, mtspr to a BAT or SDR1, tlbie; tlbld / tlbli when
   MSR[IR] or [DR] is on) empties the micro-TLBs and refetches what follows it: the flush already there, to pc + 4
   (rfi: to SRR0). In real mode, where the handlers run, tlbld / tlbli need no refetch: nothing behind them was
   translated. This is where the fetch entry's flush gets its test (§53).
5. Exception entry is the existing flush with the vector chosen by the cause and the registers written on the
   same edge the committed copies are restored.
6. TGPR: the GPR file read and written with one more address bit while MSR[TGPR] is set (the file is 64 deep
   already).
Costs to measure when built: ALM and M10K (room), the probe (margin), and on the bench the clocks from a DTLB
miss's detection to the first handler instruction's retirement, and for a whole install-and-return sequence, to
set against today's core's 58 clocks a miss (R192).

## 57. v28 fitted (both MMUs, the fill word's flag, the ready flag)

| fit | setup slow 100 / -40 C | failing | what is short or nearest | hold |
|---|---|---|---|---|
| ip28_0_150 (alone, 150 constraint) | -0.301 / -0.317 at 150 (143.5 MHz) | 16 | the D RAM into M2's word (13) | |
| probeZ28 seed 1 (61d5786, old CPU out) | -0.215 / -0.209 | 8 / 8 | the D RAM's address register -> M2's word, 4 levels, 4.3 ns of routing | +0.108 |
| probeZ28 seed 2 | +0.155 / -0.054 | 0 / 1 | ITLB RAM into its hit register +0.15 | +0.164 |
| probeZ28 seed 3 | -0.100 / -0.058 | 1 / 1 | the fetch stall behind an exception's carrier into the pc (my v26 gating, 5 levels) | +0.088 |

3,137 ALM in the chip (v26: 3,134), 54 M10K of its own.
- The ready flag's family is gone from the lists (it was -0.53 on v26's seed 2), and the fill word's forward is
  +0.27 or better. The block is still at the line: -0.2 to +0.15 over three seeds.
- What stays at the top in fit after fit is one structure, not a stray path: **the D data RAM's output through
  the predicted way's select and the alignment into M2's word** (4 levels after the block RAM), with M2's word into
  the operand registers right behind it (3 levels, +0.18). That is load-use 3's own loop. Ways to give it room,
  none built, each to be priced before it is taken:
  1. the predicted way as part of the RAM's address (the data as one 4096 x 32 memory in sixteen 4K x 2 blocks:
     no output select at all). Needs the MRU read in EX beside the address add, indexed by the base's bits, and a
     wrong way then costs a second read: a cycle or two on about 3% of loads. Cycles: held until priced.
  2. sign-extending loads (lha, lhax) as a class of their own, a cycle later, so the common word and zero-extended
     loads lose the data-dependent level. A cycle on those loads: held until priced on game code.
  3. the fetch stall's gate (seed 3's path) folded into the fetch-enable table's register instead of in front of it:
     no cycle, small; next.

## 58. The two held options priced (desk, from the replay traces and §10's way counts; nothing built)

Traces: review140's d2r_4302 (Daytona 2 race) and sr2r_5620 (Sega Rally 2 start), warm frames 2-4, today's core's
issue order (`tools/price_slow.py TRACE [kinds]`). Integer loads are 10.3% / 13.1% of busy uops:

| load | D2 race: % of loads | SR2 start: % of loads |
|---|---|---|
| lwz (word) | 64.4 | 83.0 |
| lbz (byte, zero-extended) | 21.3 | 11.7 |
| lhz (half, zero-extended) | 7.9 | 3.5 |
| lha (half, sign-extended) | 3.7 | 1.6 |
| lwbrx / lhbrx (byte-reversed) | 2.5 | 0.06 |
| lmw | 0.12 | 0.00 |

**Option 2, the sign-extending loads a cycle later** (their result from M2 a cycle after the others'):
- A cycle shows only where the load's consumer is within three uops (one or two behind already wait today). Upper
  bound, one cycle each, nothing hiding it: D2 7,157 cycles in three frames = **+0.10%** of busy cycles; SR2 3,883
  = **+0.07%**. (Most lha results are used by the very next uop: 5,900 of 10,624 and 3,162 of 4,036.)
- With the byte-reversed loads in the same slow class (the core will have them; the prototype does not, and their
  reversal is another select level in the same place): **+0.19% / +0.07%**.
- What it buys, my estimate: the alignment's data-dependent level (the fill of the upper bits from the word's own
  sign bit) leaves the RAM -> way select -> alignment -> M2 register path for 96-98% of loads: one LUT level and
  its route, 0.4-0.6 ns on the path that was -0.21 ns in probeZ28 seed 1. Estimate only; the fit would say.
- Area: about nothing (a class bit; the slow class's extend is the same logic a register later).

**Option 1, the predicted way as part of the RAM's address** (one 4096 x 32 data memory, no output select):
- Its cycle cost is the wrong-way load needing a second read. §10's counts (a7ff0b1, per frame): a load that hits in
  another way than the MRU's is 4.9% of loads on D2 (7,700 a frame) and 3.6% on SR2 (4,730). Today's prototype pays
  two to three cycles for it; one or two more for the second read is 7,700-15,400 cycles of a 2.22 M frame =
  **+0.35% to +0.69%** (D2) and 4,730-9,460 of 1.66 M = **+0.28% to +0.57%** (SR2).
- It also puts the MRU's read (an MLAB, by the address's set bits) between EX's 12-bit address add and the RAM's
  address register. Indexing it by the base register's bits instead would avoid that but mispredicts whenever
  the displacement changes the set, which struct accesses do all the time: not an option. So EX gets a new path
  (add -> MLAB -> RAM address, my estimate 4.0-4.5 ns of 7.14): a risk that only a fit prices.
- What it buys, my estimate: the way select's level and its route out of the same path, 0.5-0.8 ns, and about
  100-150 ALM back (the four ways' words are no longer carried through M2 and WB: 384 flip-flops).
- It also changes more: the wrong-way fix and the store log's merge read the RAM again instead of choosing among
  kept words.

**Read together:** option 2 is five to seven times cheaper in cycles for about the same slack, touches one class
bit, and carries no new path. Option 1 costs more cycles, adds a path of its own in EX, and is a larger change; its
area is its only clear advantage. If one is to be taken, option 2 first, measured in the probe; option 1 only if
option 2's slack turns out not to be there. Both stay held.

## 59. v29 (the fetch stall as one register) and the SPR step's first increment, designed

**v29** (`proto/ipipe29`): "nothing is fetched behind an exception's carrier" is one register set as the carrier's
fetch goes, where it was two registers and a valid in front of the fetch enable (xf_stall_q -> pc_q was probeZ28
seed 3's failing path). The old form stays in simulation and is compared every cycle. Bench results below.

**SPR and exception step, increment 1 (design; not built yet).** The smallest piece that replaces the bench's "after
an exception carry on at 0x100" with the real thing and gives the fetch entry's flush its test:
- State: MSR with IR, DR, EE, PR, RI and IP as real bits (the rest as storage), SRR0, SRR1, SPRG0-3; committed at WB.
- Entry: the vector by cause (0x200 for the bench's injected fault, 0x300 DSI, 0x400 ISI, 0x1000 / 0x1100 / 0x1200
  the three TLB misses), SRR0 = the faulting pc, SRR1 = MSR's saved bits, MSR's IR / DR / EE / PR cleared: handlers
  run in real mode, as on the part.
- Instructions: rfi (MSR from SRR1, pc from SRR0, a refetch, both micro-TLBs emptied), mfmsr, mtmsr (refetch,
  micro-TLBs emptied), mfspr / mtspr for SRR0, SRR1, SPRG0-3 by §56's rule (no flush; mfspr waits for an mtspr in
  flight).
- The bench: the backing image becomes two pages. Even physical pages hold the program with handlers at 0x200 (rfi:
  try again), 0x300 (SRR0 + 4, rfi: skip the store or load) and 0x400 (SRR0 to a block of page 0, rfi); odd
  physical pages hold the three TLB-miss handlers at 0x000 / 0x100 / 0x200 (rfi after the bench's port has
  installed the entry; tlbld / tlbli themselves in increment 2). The model fetches by the physical page's parity,
  so it has to translate the pc as the RTL does; reset goes to 0x100 as on the part.
- The fetch entry's flush is then reachable: a handler in real mode at EA page P, rfi into translated code on the
  same EA page number with a different physical page behind it (odd / even), and the stale entry fetches the wrong
  image. Its planted fault must fail before this increment counts.
- Increment 2: tlbld / tlbli / tlbie with the miss registers (IMISS, ICMP, DMISS, DCMP, HASH1/2, RPA, SRR1's WAY and
  KEY bits, TGPR), mtsr / mfsr, the BATs and SDR1 by mtspr: the bench port goes. Increment 3: the decrementer and the
  external interrupt, sc, the program exception; DAR / DSISR.
- Measured with each: ALM / M10K, the probe, and the clocks of a miss from detection to the retry's retirement.
- v29's bench: 52 of 52, 12 of 12 with wrong BTB targets; all 52 cycle counts are v28's; elaborated. The stall's
  fault (never set, the comparison off) passes 8 of 8: the stall is not a protection of any result (the carrier
  retires and flushes either way; fetches behind it are in the same untranslatable page and reach no bus). It only
  saves repeated lookups. So it is proven here by the comparison with its old form, and it could be taken out
  altogether if its path shows in a probe again. Not probed yet (the Quartus slot goes to the SPR step's first fit).

## 60. SPR increment 1 built (v30, `proto/ipipe30`, bench `tb30.cpp`, `tools/sim30.sh`)

As designed in §59:
- MSR, SRR0, SRR1, SPRG0-3 committed at WB; IR = MSR[5] and DR = MSR[4] drive both MMUs (the bench port's MSR write
  is gone; reset is real mode at 0x100 and the reset code turns translation on with mtmsr).
- Exception entry: the vector by cause (0x200 the bench's injected fault, 0x300 DSI, 0x400 ISI, 0x1000 / 0x1100 /
  0x1200 the TLB misses), SRR0 = the pc, SRR1 = MSR, MSR's IR / DR / EE / PR / RI cleared. The target is a register
  loaded with the flush's own (the vector's select is not in front of the fetch address).
- rfi and mtmsr retire and then everything behind them is fetched again through the same flush (rfi to SRR0, with
  an mtsrr0 still in WB seen; mtmsr to pc + 4); MSR changes on that edge; both micro-TLBs are emptied by every such
  event.
- mfspr / mfmsr read in M1 as "late" results (like a load's, no hold of their own): the writers ahead in M2 and WB
  first, then the committed register. mtspr commits at WB. No flush for either.
- The bench: two images (the RTL's backing memory reads the second for physical page 1 only); the program on the
  first with its handlers: 0x200 rfi; 0x300 skips the instruction, keeps SRR0 / SRR1 in SPRG2 / 3 over a real-mode
  load from one of the pool's pages (so a nested injected fault is survivable) and r0 in SPRG0; 0x400 sets SRR0
  to a block of page 0; the second image is rfi everywhere (the TLB misses return after the port's install).
  Program code now also writes and reads SPRGs back to back, reads MSR, and does mfmsr / mtmsr.
- The two reachability set-ups for the micro-TLBs' flush on a change of MSR: one far code page is EA page 1 of
  block 0, whose real-mode twin is the handlers' page (different image); one pool page is a low page that the DSI
  handler reads in real mode and the program reads translated to another physical page.
- First runs: 8 of 8.
- Seen on the way, not a bug but a caution: with the MMUs in, the bench's cycles a uop went from about 1.1-1.7 to
  2.1 and some runs time identically with the rotate in or out of the loop. The bench's page mix (four pointers
  over eight pages and more, moving, a one-entry fetch entry and a four-entry data micro-TLB, about ten cycles a
  refill) makes micro-TLB refills dominate, which game code does not do at that rate. In real mode the two
  rotate settings differ as before (167,210 against 165,788 cycles on one seed). The bench's cycle counts are for
  equality between versions, not for speed; the refill's clocks and rate must be measured on game code (the
  core's RPE / RPX exist because they mattered there).
- Full runs and five planted faults (the fetch entry kept over a change of MSR, the data micro-TLB kept, the M2
  writer not seen by mfspr, rfi's target without the mtsrr0 in WB, mtmsr without its refetch) are running.
- v30's first full bench: 52 of 52, 12 of 12 with wrong BTB targets, 12 of 12 in real mode; the fetch entry kept
  over a change of MSR failed 2 of 12 runs, the data micro-TLB kept 4 of 12, the M2 writer unseen 2 of 12. Two
  faults passed 12 of 12, so the bench did not reach them: rfi's target without the mtsrr0 in WB (no handler had
  mtsrr0 right in front of rfi) and mtmsr without its refetch (the program's mtmsr wrote MSR's own value back, and
  the reset code's is followed by nothing that tells real from translated).
- The bench extended for both: the ISI's handler is now lis / ori / mtsrr0 / rfi (r0 is free there); and the program
  has a protected sequence that turns MSR[DR] off, loads from an address, turns it on again and loads from the
  same address (real, then translated to another physical page).
- On the extended bench: 52 of 52 and 12 of 12 again. Planted faults: rfi's target 8 of 12 runs fail; mtmsr without
  its refetch 2 of 12; the data micro-TLB kept 6 of 12; the M2 writer unseen 2 of 12; **the fetch entry kept over
  a change of MSR 5 of 40** (0 of the first 12: the generator's change moved the seeds; 20 seeds run). So the
  protection §53 could not reach is now exercised: a real-mode handler on page 1, rfi into translated code on page
  1, and the stale entry fetches the handlers' image. Elaborated.
- Still on the bench port until increment 2: the micro-TLBs emptied by a write to the MMU's contents (tlbld, mtsr,
  mtspr BAT). The fetch side of that (§53) stays listed as not exercised.

## 61. v29 in the chip (both MMUs, the stall as one register; 61d5786, old CPU out)

| fit | setup slow 100 / -40 C | failing | hold | nearest at slow 100 C |
|---|---|---|---|---|
| probeZ29 seed 1 | +0.020 / -0.081 | 0 / 1 | +0.194 | the hold into the store-data-late flags (run_a -> s_l1..3, 6 levels) +0.02; the I fill's predecode +0.09 |
| probeZ29 seed 2 | +0.191 / +0.103 | 0 / 0 | +0.115 | the same flags +0.19; M2's word into the operands +0.29 |
| probeZ29 seed 3 | +0.052 / -0.023 | 0 / 1 | +0.366 | F2's word into the uop's write flag and immediate (7 levels) +0.05 |

All three close slow 100 C and one closes every corner; the other two miss -40 C by 0.02-0.08 ns on one endpoint.
v28 was -0.215 / +0.155 / -0.100 on the same seeds: the stall's path is gone (the old register is now unread,
as Quartus notes) and the D RAM's path happened not to be worst in these three. Still the line, not margin.

## 62. Option 2 taken (2026-11-28, decided): the sign-extending loads a stage later (v31, on v30)

Decision: yes to option 2 (lha / lhax, and the byte-reversed loads if they share the level), a cycle later as a
class; option 1 stays held as the fallback.
- `proto/ipipe31`: lha is a class of its own (3): its result is ready from WB, not M2. M1's word is zero-extended
  always (the sign's fill no longer waits for the data in front of M2's register); the sign is filled as the value
  goes into WB's register. The wrong-way fix and the store log's merge already produced the sign-extended word in WB.
  A store never takes such a load's data late: it waits for it as any consumer does. (The prototype has only lha
  of this class; lhax and the byte-reversed loads go in with the core's full decode.)
- First 8 runs pass. Full runs, two planted faults (a consumer allowed to take the value from M2; a store taking it
  late), the cycle comparison with v30 and the probes of v30 and v31 on two seeds each are running.
- v31's first full bench (tb30): 52 of 52, 12 of 12 with wrong BTB targets, 12 of 12 in real mode. The first fault
  (a consumer may take the value from M2) failed only 1 of 12 runs and the second (a store takes it late) none: the
  bench had too few sign-extending loads feeding the next instructions, and my second fault left one of the two
  hazard terms in place. Bench strengthened (`proto/ipipe31/tb31.cpp`, `tools/sim31.sh`): lha among the loads that
  are stored one or two instructions later, and lha followed by a use of its value one to three instructions on.
- **A failure on the strengthened bench that was the bench's, not the pipeline's** (v30, one run of 52: a load
  returned a stale low half). Traced with the model's access log: the program was running with MSR[DR] off. A blr
  through a random LR had landed on an mtmsr of a protected sequence with anything in r0. Model and RTL agree on
  that too; what breaks is the bench's memory: real-mode data at a page beyond the four backing pages is one
  storage behind two cache tags, which nothing on a real memory map can produce. The bench now ends such a run at
  that access and counts it apart ("ended early"). Recorded because for an hour it looked like a store lost by
  v30.
- v31 on the final bench (tb31, with lha followed by a use, or by a word store read back at once): 52 of 52, 12 of 12
  with wrong BTB targets (one ended early at a wild MSR), 16 of 16 in real mode; v30 on the same bench 52 of 52 and
  16 of 16. Elaborated.
- Planted faults: a consumer allowed to take a sign-extending load's value from M2 fails 2 of 16 runs (a result
  with the upper half not filled); a store allowed to leave RR ahead of such data is stopped by a new check in 2
  of 16 ("a store issued ahead of a sign-extending load's data"). Getting the second caught took three bench
  rounds: my first fault left one hazard term in, then the bench simply had no such store in the runs I looked at
  (counted: none in 200,000 retirements), until the pattern was made common.
- **Cycle cost on the bench**, v31 against v30, the same programs: translated +0.37% over 52 runs (59.05 M against
  58.84 M cycles), +0.11% on the 14 with no injections; real mode +0.22% over 16 runs, +0.82% on the 4 with no
  injections. The bench's programs have a sign-extending load about every fiftieth uop and use it at once half
  the time, several times what the game traces show (0.38% / 0.21% of uops), so this is above what §58 bounds for
  the games (+0.10% / +0.07%; +0.19% / +0.07% with the byte-reversed loads). The game figure needs the core.

## 63. v30 and v31 in the chip (61d5786, old CPU out, two seeds each)

| fit | setup slow 100 / -40 C | failing | hold | worst or nearest |
|---|---|---|---|---|
| probeZ30 seed 1 (v30: SPR increment 1) | +0.056 / +0.059 | 0 | +0.254 | the hold into the store-data flags +0.06 |
| probeZ30 seed 2 | -0.799 / -0.904 | 17 / 17 | +0.241 | the fetch redirect: fr_q -> f1_nf -0.80, -> pc_q -0.36; F2's tag groups -> fr_cnt -0.34 |
| probeZ31 seed 1 (v31: option 2 on v30) | +0.064 / +0.020 | 0 | +0.228 | the segment register's copy into the exception's target (the vector's choice) +0.06 |
| probeZ31 seed 2 | +0.141 / -0.003 | 0 / 1 | +0.289 | f1_v -> pc_q +0.14 |

In the chip: v30 3,356 ALM (v28 / v29: 3,137), v31 3,369; 53 M10K of the block's own (the bench's second image
takes four more of the 77 shown).
- **Room:** SPR increment 1 (MSR, SRR0 / 1, SPRG0-3, the vectors, rfi, mtmsr / mfmsr, mfspr / mtspr with their
  bypass) is **+219 ALM**. Option 2 is +13.
- **Option 2's slack, measured on the path it was for** (the D RAM's output into M2's word), from each fit's path
  list:

| fit | RAM -> M2's word: worst slack, levels | M2's word -> the operand registers |
|---|---|---|
| v29 seeds 1 / 2 / 3 | +0.63 / +0.67 / +0.61 ns, 4 levels | +1.08 / +0.29 / +0.91 |
| v30 seeds 1 / 2 | +0.36 ns, 4 levels / +0.63 | +0.65 / +0.73 |
| v31 seeds 1 / 2 | **+0.74 / +1.20 ns, 3 levels** | +0.73 / +0.96 |

  One level gone, as designed, and +0.4 to +0.6 ns on that path against v30 on the same seeds: what §58 estimated
  (0.4-0.6). On these four fits that path was not the worst one, so the block's worst slack did not move by that
  amount; what it does is take load-use 3's loop off the top of the list (v28 seed 1: -0.21 there).
- **Margin** is still the line: v31 +0.06 / +0.02 and +0.14 / -0.003; v30's seed 2 lost 0.8 ns on the fetch
  redirect family (the redirect pending flag into the fill's "not written yet" and the pc), which v22 / v28
  shortened but which the page check and the carrier's logic have lengthened again. That family is next.

## 64. v32: the fetch-redirect family (zero cycles), on v31

`proto/ipipe32`: the three candidates for the next fetch address (the flush's target, the pending redirect's pc,
the sequential pc) each have their own incrementer and their own "this word of the line being filled is not
written yet" flag, made ahead of the choice between them (one shared incrementer and one compare sat behind the
choice: fr_q -> f1_nf -0.80 ns and fr_q -> pc_q -0.36 in probeZ30 seed 2). The bench's injected fetch wait is
loaded by the injection alone (it sat behind the ways' hit). The old forms stay in simulation and are compared
every cycle. 52 of 52, 12 of 12 with wrong BTB targets (one ended early), 12 of 12 in real mode. Planted fault (the
pending redirect's flag forced off): 7 of 12 runs stopped by the comparison. Elaborated; probes on three seeds are
running.

## 65. SPR increment 2 (v33, `proto/ipipe33`, bench `tb33.cpp`, `tools/sim33.sh`): the bench port is gone

As the part and as today's core has it (ppc_core's entry and commit were the reference):
- Entry masks: SRR1 = MSR & 0x0000FF73, plus for a TLB miss CR0 (the committed one), KEY, I, WAY and store (table
  4-17); MSR's cleared bits 0x0006EF33; MSR[TGPR] set by the three TLB misses. rfi: MSR = (SRR1 & 0x0000FF73) |
  MSR[16].
- DMISS / DCMP, IMISS / ICMP at a miss's entry; HASH1 / HASH2 from SDR1 and the miss last taken; RPA; SDR1.
- TGPR: the register file's sixth address bit for GPR0-3, made as the queue's head loads (a register beside the
  read addresses, not in front of the file) and at the write.
- tlbld / tlbli: the entry (V and VSID from the compare register, EA[4-14] from the operand, RPA) into the way
  SRR1[WAY] names; the replacement order then points at the other way. WAY at a miss is the replacement order's, or
  for a store to C = 0 the way that hit. tlbie: both ways of the set in both TLBs. mtsr: both copies. The BATs'
  halves by mtspr.
- Every write to the MMU's contents retires and then refetches what follows (as mtmsr): the flush that empties
  the micro-TLBs. That is the simple form; see the clocks below.
- mfspr of the new registers reads like the others (late class, the writers ahead seen); HASH1 / 2 are read-only.
- The bench has no port any more: the program's set-up code invalidates the 32 sets with tlbie, loads the sixteen
  segment registers, IBAT0, two DBATs and SDR1, turns translation on, and the three TLB-miss handlers are code on
  the shadow registers (they read SRR1, the compare register and both hashes into a shadow register, build RPA
  from the miss address by a fixed rule, tlbld / tlbli, rfi). The program now and then does tlbie on a pointer's
  page. The model executes all of it as instructions; there is nothing left that the bench "does for" the program.
- First runs: 12 of 12.

**Clocks of a TLB miss, first measurement** (bench, the runs with no injections; the handler here is 15
instructions with no loads; the games' is longer and reads the page table):

| | clocks |
|---|---|
| from the retirement before the faulting instruction to the exception's retirement | 11.6 - 13.1 |
| from there to the retried instruction's retirement, the handler warm | 70 - 81 (ITLB 58 - 59) |
| the same with the handler's lines not in the I-cache | 98 - 137 |

So about 85-95 clocks a data miss as built, against today's core's 58 with the games' longer handler: **worse, and
by a lot**. Where they go, by the design (not yet measured piece by piece): the entry's flush and refetch about
6; the fetch micro-TLB's lookup for the handler's page about 8 (emptied by the entry's change of MSR); 15
instructions with four late-class reads about 14; tlbld's refetch about 6 and another fetch lookup about 8 (it
emptied the micro-TLBs); rfi's refetch about 6 and a third fetch lookup about 8; the retried access's slow
lookup and replay about 15.
What takes most of that out, each a reduction (none a protection removed), to be built and measured next:
1. tlbld / tlbli / mtsr in real mode retire without the refetch (nothing behind them was translated); only the
   micro-TLB of their own side is emptied. About -14.
2. The fetch entry at an exception's entry is loaded directly with the vector's page as itself (real mode), not
   looked up. About -8.
3. The fetch entry the interrupted code was using is kept aside over the handler and put back by rfi if SRR0 is on
   its page and nothing wrote the instruction side's MMU in between (a data miss's handler does not). About -8.
4. tlbld loads the data micro-TLB with the page it has just written (it has the EA and the entry), so the retry
   does not go through the slow lookup. The micro-TLB's other entries still go, so no page the TLB has lost stays
   reachable (D-88: no hidden victim). About -10.
That would be about 35-45 clocks for this handler. The game's handler on today's core is the comparison that
counts; it needs the core.

## 66. A real bug found by the bench in v33, and fixed

v33's first full run: 50 of 52. Two runs (seed 17, both rotate settings) retired an instruction where the model
takes an ITLB miss. Reproduced with the model's and the RTL's ITLB printed: the instruction before was a tlbie on
its own code page's set. The tlbie's flush, the fetch entry's emptying and the refetch were in the flush's cycle,
but the TLB write itself was at the uop's leaving WB, and an eviction request's hold (injected by the bench) had
put that several cycles later: the refetch's lookup read the entry before it was invalidated. Fix: the MMU write
is done in the flush's own cycle, held or not (as MSR's is). Seed 17 passes; the old form is kept as a planted
fault (CWGO_BREAK). This would have been a wrong-translation bug in the core, visible only when a hold falls
exactly on a tlbie / tlbli / mtsr / BAT write; the plain runs (no injections) could never have shown it.

First fault results on v33 (before the fix, six seeds each): the way from SRR1 ignored 8 of 12 runs fail; TGPR not
applied to the write 12 of 12; the replacement order not updated 8 of 12; the store-to-C = 0 way wrong 2 of 12;
MMU writes without their refetch 2 of 12; the fetch entry kept over a change of MSR 1 of 12; the data micro-TLB
kept 8 of 12; mtmsr without its refetch 2 of 12. Four older faults passed 12 of 12 on this bench's six seeds (the
M2 writer unseen by mfspr, rfi's target, the two of the slow load class): rerunning on 18 seeds.
- v33 after the fix, on the final bench (tb33 with the SPRG read-back and the sign-extending load's use made
  common again): 52 of 52, 12 of 12 with wrong BTB targets, 12 of 12 in real mode. Agreed over the 52: about 61,500
  load misses, 34,200 store misses, 3,450 stores to C = 0, 15,400 ITLB misses, 139,400 ISIs, 33,500 DSIs, all
  through the real handlers. Elaborated.
- Planted faults on v33, all caught: the way from SRR1 ignored (8 of 12 runs), TGPR not applied to the write (12
  of 12), the replacement order not updated (8 of 12), the store-to-C = 0 way (2 of 12), MMU writes without their
  refetch (2 of 12), the MMU write at the uop's leaving WB (the bug above: 2 of 36), the fetch entry kept over a
  change of MSR (1 of 12), the data micro-TLB kept (8 of 12), mtmsr without its refetch (2 of 12), rfi's target
  without the mtsrr0 in WB (6 of 36), the M2 writer unseen by mfspr (4 of 16), a store ahead of a sign-extending
  load's data (2 of 36), a consumer taking that load from M2 (2 of 16, in real-mode runs: in translated runs the
  micro-TLB's refills hide the timing it needs).
- With the port gone, §53's last unexercised item (the micro-TLBs emptied by a write to the MMU's contents) is now
  exercised as "MMU writes without their refetch": the flush is what empties them.
- Clocks of a miss on the final bench (no-injection runs, 21,314 misses timed): 13.3 to the exception, 67.1 from it
  to the retry.

## 67. v32 in the chip (61d5786, old CPU out, three seeds)

| fit | setup slow 100 / -40 C | failing | hold | worst or nearest |
|---|---|---|---|---|
| probeZ32 seed 1 | -0.290 / -0.132 | 2 / 2 | +0.359 | mflr's select into the operand copy (h.ylr -> op_ya, 5 levels, 4.8 ns of routing) -0.29; WB's result into the same copy -0.15 |
| probeZ32 seed 2 | -0.020 / -0.106 | 1 / 3 | +0.083 | the operand copy into the compare's CR (6 levels) -0.02 |
| probeZ32 seed 3 | +0.034 / -0.140 | 0 / 1 | +0.356 | the hold into the store-data flags +0.03 |

3,456 ALM in the chip (v31: 3,369; the three incrementers and flags are +87).
- The fetch-redirect family is gone from all three lists (it was -0.80 in v30's seed 2). What is at the line now
  is RR's operand select (the queue head's operands into the 12-bit copies EX's address add reads) and the
  compare's CR, each on one seed, by 0.02-0.29 ns. Still the line.
- Wrong turn in the tooling again: I launched v33's probes with a shell `&` instead of the background runner;
  stopped by process ID within the minute, folder cleared, relaunched.

## 68. v34: the four reductions of a TLB miss's clocks (`proto/ipipe34`, bench `tb34.cpp`, `tools/sim34.sh`)

Built as listed in §65; the switch V34_OFF gives v33's behaviour in the same file for the comparison.
1. A write to the MMU's contents (tlbld, tlbli, tlbie, mtsr, a BAT, SDR1, a miss register) retires without the
   refetch when MSR[IR] and MSR[DR] are both off; it writes as it leaves WB. In translated code it keeps the refetch
   and writes in the flush's cycle (§66).
2. At an exception's entry the fetch entry is loaded with the vector's page as itself.
3. The fetch entry the interrupted code was using is kept aside at the entry and put back by rfi when rfi returns
   to that page with MSR[IR] on. Any write to the instruction side's MMU (tlbli, tlbie, mtsr, an IBAT) or mtmsr
   drops it. A nested entry (already in real mode) leaves it alone. (The core must add MSR[PR] to the match: the key
   depends on it. The prototype is supervisor only.)
4. tlbld for the page of the DTLB miss last taken (and only that page) leaves its translation ready, with "a store
   may use it" from PP, the segment's key and C; rfi to translated code puts it into the data micro-TLB's first
   entry and empties the others. Any other write to the data side's MMU, or the next entry, drops it. No page the
   TLB has lost stays reachable (D-88).
- The bench: the injected fault's handler now, in half the programs, does a tlbie of the page it returns to (so a
  kept fetch entry would be stale).
- First runs: 12 of 12, and the clocks from a miss's exception to the retried instruction's retirement are
  **32-40** (v33: 67-81) on the same kind of run. Full runs, the comparison with V34_OFF and the planted faults
  (the kept entry not dropped by an instruction-side write; the entry at the vector with the old physical page;
  the ready page ignoring C; and v33's, again) are running.
- v34's full bench: 52 of 52, 12 of 12 with wrong BTB targets, 12 of 12 in real mode; with V34_OFF 52 of 52.
  Elaborated.
- **Clocks of a TLB miss** (the 14 runs with no injections, 29,228 misses timed, the same programs both ways):

| | v33's form (V34_OFF) | v34 |
|---|---|---|
| from the retirement before the faulting instruction to the exception's retirement | 12.9 | 12.8 |
| from the exception to the retried instruction's retirement | 69.0 | **32.9** |
| the whole miss | about 82 | **about 46** |

  The bench's handler is 15 instructions (four of them reads I added for checking) with no loads. Today's core is
  58 clocks a miss with the games' handler, which is longer and reads the page table (R192). So: from clearly
  worse to probably about level or better; the like-for-like figure needs the games' handler, i.e. the core. Over
  all 52 runs the bench's cycles fall 7.7% (79.9 M against 86.5 M).
- Planted faults on v34: the kept fetch entry not dropped by an instruction-side write fails 4 of 16 runs (an ITLB
  miss not taken); the vector's entry with the old physical page 16 of 16; the ready page ignoring C 6 of 16 (a
  store to C = 0 not trapped); and v33's again: SRR1's way 12 of 16, TGPR 16 of 16, the replacement order 12 of 16,
  the C = 0 way 8 of 16, the fetch entry over a change of MSR 2 of 16, the data micro-TLB 12 of 16, mtmsr's refetch
  4 of 16, rfi's target 2 of 16, the M2 writer 4 of 16. Two passed on these seeds and are being rerun harder: MMU
  writes without their refetch in translated code (16 of 16 pass on 8 seeds; it failed 2 of 12 on v33's bench) and
  the write-at-leaving-WB bug of §66 (36 of 36 pass: it needs a hold exactly there; a run type with an eviction
  every 40 cycles is being added for it).
- The two reruns: MMU writes without their refetch in translated code fail 4 of 40 runs (an ITLB miss and a store
  miss not taken). The write-at-leaving-WB bug needed a run type of its own (`tools/simx.sh`: an eviction request
  every ten cycles, no other injection): there the correct RTL passes 24 of 24 and the old form fails 1 of 24 (the
  ITLB miss after a tlbie of the code's own set, again). At one request in 40 cycles it passed 16 of 16: the window
  is a hold of six cycles or more that starts exactly as the tlbie reaches WB, on a tlbie that hits its own code
  page's set. That run type stays in the set from here on.

## 69. v33 in the chip (61d5786, old CPU out, three seeds): 3,840 ALM, and off the line again

| fit | setup slow 100 / -40 C | failing | hold | worst |
|---|---|---|---|---|
| probeZ33 seed 1 | -0.226 / -0.643 | 3 / 6 | +0.279 | the I fill's backing RAM through the predecode into the write register (5 levels) |
| probeZ33 seed 2 | -0.545 / -0.622 | 28 / 13 | +0.203 | the same -0.55; the DTLB's RAM into its hit register -0.34; the I RAM into F2's word -0.27; F2's word into the uop's write flag -0.20 |
| probeZ33 seed 3 | -0.254 / -0.749 | 6 / 7 | +0.295 | the same fill path -0.25; the segment register's copy into the replay's wait count -0.12 |

**Room:** 3,840 ALM in the chip (v32: 3,456): SPR increment 2 (the miss registers, HASH1 / 2, RPA, SDR1, TGPR, tlbld /
tlbli / tlbie, mtsr, the BATs by mtspr, the replacement order) is **+384 ALM**. M10K unchanged (53 own).
- The decode grew (the SPR numbers' compare sits in the three copies of the decode: F2's, the fill's predecode and
  the simulation's check), and the fill's predecode path, which was +0.05 to +0.27, is now the worst in all three.
  In the core that path starts at the bus's data register; in the bench it starts at a block RAM's bare output.
- Next round (v35, on v34), none with a pipeline cycle: the bench's fill memory gets the output register the bus
  has; the TLBs' RAM outputs get a register (the data side's read address stands for cycles before it is used;
  the fetch side's read can start from F1's pc a cycle before the event); the uop's write flag is not gated by
  "illegal" in F2 (the flag travels and cancels the write later).

## 70. v35 (`proto/ipipe35`, on v34; the bench is tb34)

Three changes aimed at v33's worst paths, none with a pipeline cycle:
- The bench's I-fill memory has the output register the bus's data has in the core; the fill's write registers are
  a stage behind accordingly (a fill is one clock longer: the bench's memory model, not the pipeline).
- The TLBs' block RAMs have their outputs registered. The data side's read address is WB's, which stands for
  cycles before the lookup uses it. The fetch side's read now starts from F1's pc (the page register follows F1
  while no lookup runs), so the registered output is there when the old unregistered one was: still three cycles.
- An SPR number the prototype does not have is not "illegal" in F2 any more (mfspr reads 0 and mtspr does nothing,
  as the bench's model has it): the SPR number's compare sat in front of the uop's write flag. The program
  exception for it comes with increment 3, from a flag that travels with the uop.
- 52 of 52, 12 of 12 with wrong BTB targets, 12 of 12 in real mode, 16 of 16 with an eviction request every ten
  cycles. Clocks of a miss unchanged (12.8 + 32.9); the bench's total cycles +0.01% (the fill's clock). Elaborated.
- Planted faults: the fetch side's page register a cycle late fails 8 of 12 runs; and again on this version the
  ready page ignoring C (4 of 12), the data micro-TLB over a change of MSR (8 of 12), SRR1's way (8 of 12), a
  stored predecode bit wrong (4 of 12). (The kept fetch entry's fault passed these six seeds; it failed on seed 7
  of v34's eight.)
- Probes on three seeds are in the queue behind other fits.

## 71. SPR increment 3 (v36, `proto/ipipe36`, bench `tb36.cpp`, `tools/sim36.sh`)

- External interrupt (a level pin) and decrementer (DEC counts a tick pin; passing zero is remembered until its
  exception is taken): with MSR[EE] on, the interrupt is taken in place of the uop in M2, which has committed
  nothing; SRR0 is that uop; vectors 0x500 / 0x900; the external one first. sc: vector 0xC00, SRR0 the next
  instruction. The program exception (vector 0x700, SRR1's "illegal" bit) for a word the decode does not know and
  for an SPR number that is not there (a flag that travels with the uop; it is not in front of the write flag).
  DSISR (protection or direct-store, store) and DAR at a DSI; both and DEC by mfspr / mtspr. The retirement's cause
  is four bits now.
- The bench: the set-up code moved into the second image (run in real mode at 0x1400) and ends with rfi into the
  program with EE and translation on; vectors 0x500 (rfi), 0x700 (SRR1 read, the word skipped), 0x900 (DEC set
  again), 0xC00 (rfi) in the first image, the program's blocks from 0xD00; the program has sc, illegal words and
  missing SPRs; the pins are driven by the bench (the external one held until taken); the model takes an
  interrupt where the pipeline reports one and refuses it if its own MSR[EE] is off.
- Found on the way, all the bench's, none the pipeline's:
  1. **The DSI handler's "skip" never skipped.** Since v30 it had "addi r0, r0, 4", which is li r0, 4: every DSI
     returned to address 4 and slid into the set-up again. Model and RTL agreed, so nothing failed. With the new
     layout address 4 leads into translated copies of handler code, and an rfi there taken by an interrupt returns
     to itself for ever: one run had 92% of its retirements at one rfi. The two skip handlers now add through r1.
  2. A blr before any bl went to address 0 the same way: LR is set in the set-up now. And LR is no longer loaded
     from a random register (only CTR is).
  3. **The bench's I-eviction port could swallow a fill's tag write** (both used one write register, the bench's
     first): the fill's words then sat under the victim's old tag. Harmless while every page read the same; with
     two images one run fetched a miss handler's word at the injected fault's vector. The fill's tag has priority
     now (the old order is kept as a planted fault).
- Not understood yet, and said so: some runs still spend most of their time in a loop that passes through handler
  tails as ordinary translated code (seen by a histogram of retired offsets; no failure, model and RTL agree). The
  counts of sc / program / DSI in those runs are zero. Coverage is uneven until that is found.
- First runs: 12 of 12 (one run 2,021 sc, another 14,639 program exceptions; 400-600 external and 400-2,500
  decrementer interrupts a run). Full runs and planted faults are running.
- v36's full bench: 52 of 52, 12 of 12 with wrong BTB targets, 12 of 12 in real mode, 16 of 16 with an eviction
  request every ten cycles. Agreed over the 52: 29,727 sc, 69,367 program exceptions, 33,867 external and 69,260
  decrementer interrupts, 64,779 DSIs (DSISR and DAR read by the handler), 316,044 ISIs, 10,101 load misses, 8,760
  stores to C = 0, 948 ITLB misses, 110 store misses with no entry (that kind has become rare on this bench's
  layout: to be raised again). Elaborated.
- Planted faults on v36: an interrupt taken with MSR[EE] off 16 of 16 runs; the bench port's tag write before the
  fill's 1 of 16; and again the kept fetch entry 2 of 16, the ready page ignoring C 4 of 16, the data micro-TLB over
  a change of MSR 4 of 16, SRR1's way 6 of 16, TGPR 16 of 16, MMU writes without their refetch 4 of 16.

## 72. v35 in the chip (61d5786, old CPU out, three seeds)

| fit | setup slow 100 / -40 C | failing | hold | worst or nearest |
|---|---|---|---|---|
| probeZ35 seed 1 | +0.138 / -0.010 | 0 / 1 | +0.244 | M2's hit groups into the eviction's flag +0.14 |
| probeZ35 seed 2 | +0.004 / +0.082 | 0 / 0 | +0.276 | M2's result and the queue head's read into the operand registers +0.00 |
| probeZ35 seed 3 | -0.940 / -1.006 | 103 / 124 | **-0.046 / -0.070** | a block RAM's output into the exception's target, cause and WB's flags (4 levels) -0.94 |

3,869 ALM in the chip (v33: 3,840; v34's reductions and v35's registers together +29), 54 M10K of its own.
- v33's three worst families are gone from all three lists (the fill's predecode, the TLB's RAM into its hit
  register, F2's word into the write flag). Seeds 1 and 2 are at the line again, seed 2 at every corner.
- Seed 3 is a new one, and it has hold violations inside the probe: the segment registers' memory. It is declared
  an MLAB with a registered read; in this fit Quartus built it as a block RAM whose output register *is* my t_srq
  register, and the slow lookup's outcome (the key, the direct-store bit -> fault -> the vector, the cause, WB's
  flags) hangs on that RAM's clock-to-output across the chip. Fix for the next round (no cycle: WB's address stands
  for cycles before the lookup): one more flip-flop after the segment register's read on both sides, so the
  outcome and the compares start at a flip-flop whatever the memory is built from.
- v36 (increment 3) is not probed yet; it goes in with that fix as v37.

## 73. v37 (`proto/ipipe37`), the bench's loop found (`tb37.cpp`, `tools/sim37.sh`, `tools/full37.sh`)

- v37 = v36 + one more flip-flop after each segment-register read (`t_srq_m`, `i_srq_m`), section 72's fix. No
  cycle: WB's address (and F1's page) stand for cycles before the lookup uses the value. Planted fault SRQ_BREAK
  (one stage more still: the value arrives after the lookup has used it): fails 16 of 16 runs.
- **The loop of section 71 was the bench's, and older than v36.** Two faults:
  1. The ISI handler resumed at one fixed place, so a run fell into "that block -> the same far jump -> ISI" for
     most of its length. The handler now resumes at one of sixteen landing slots in turn (a count in SPRG3).
  2. **Far-jump targets ran off the page.** The target word was `base + R(500)` (later `R(600)`) with the base at
     word 0x340 / 0x380 of a 1,024-word page: `v << 2` carried into the page number, so the jump went to another
     page at an offset *below* the blocks, slid through nops into handler code run as ordinary code, and `prot[]`
     was read past its end. tb36 and earlier had it (tb33's 0x1C0 + R(600) only just). Seen in a trace as
     `lis r0,0; ori r0,0x3280; mtlr; blr` landing at 0x3280. Model and RTL agreed throughout, so nothing failed:
     it cost coverage, not correctness. Targets are now inside the blocks.
  The blocks are now words 0x248-0x2FF and 0x344-999 (316 words; they had shrunk to 104 on the way), the landing
  slots at 0x304-0x343 behind sc's vector.
- v37's full bench: 52 of 52, 12 of 12 with wrong BTB targets, 12 of 12 in real mode, 16 of 16 with a D-cache
  eviction request every ten cycles. Agreed over the 52: 157,057 DSIs, 52,994 load misses, **69,569 store misses
  with no entry (v36's bench: 110)**, 32,410 stores to C = 0, 5,539 ITLB misses, 50,828 ISIs, 126,573 sc, 82,508
  program exceptions, 23,848 external and 54,703 decrementer interrupts, 6,461 injected faults.
- Planted faults on v37, runs failing of 16: the segment register a stage late 16; an interrupt with MSR[EE] off
  16; the kept fetch entry 6; the ready page ignoring C 12; the data micro-TLB over a change of MSR 10; SRR1's way
  12; TGPR 16; MMU writes without their refetch 8; the MMU write at leaving WB (CWGO) 1 of 16 under D-eviction
  stress. **The bench port's tag write ahead of the fill's (TW_BREAK) is not caught by tb37's standard sets or
  under D-eviction stress (0 of 16 each; v36's bench caught it once in 16)**. With an I-cache eviction request
  every ten cycles (what I had been calling "eviction stress" drives only the D side) it fails 12 of 16, and the
  clean design passes 16 of 16 there. That run type is in the standard queue from here (`tools/full38.sh`).
- For the record, from the system-timing side: Quartus 17 Lite's OPTIMIZATION_MODE "AGGRESSIVE PERFORMANCE" gave a
  bit-identical RBF to "HIGH PERFORMANCE EFFORT" on main (seed 1). It is no lever.

## 74. Update forms, lmw / stmw, the indexed byte and half forms (v38, `proto/ipipe38`, `tb38.cpp`, `tools/sim38.sh`, `full38.sh`, `cov38.sh`)

- As today's core (ppc_decode.sv, ppc_regfile.sv: one write port, two-result instructions cracked), but the crack
  is at the queue's head, not in front of the queue: the fetch side has no stall to give, and one entry a word
  keeps the fetch limit's count true. A cracked entry stays at the head while its uops issue; the next step's uop
  is made from the head's registers (`hs`):
  - update forms (lwzu lbzu lhzu lhau stwu stbu sthu and the seven indexed ones): the access, then "rA = the same
    sum" as a fast-class uop. Two issue slots, as today's core.
  - lmw / stmw: a word a uop; the register number and the offset count (+1, +4).
  - Every producer is one uop further back at each step, so the distance tags shift left. The push's history of
    the last four destinations takes a cracked entry as what it will issue (an update form's rD then rA; lmw's
    last four registers; stmw's as four uops that write nothing).
  - stmw's later steps read rS+1 .. rS+3 from producers the history still names: three more compares at the push,
    kept in the entry (`dm`, 9 bits) already shifted. From the fifth step on every older producer has left WB.
    No cycle: the alternative (stmw waits for the pipeline to drain) was up to four.
  - The hazard and the forward selects for "the next step of the same entry" are a fourth case beside stay / next
    entry / straight from the push (`hz_step`, and `fs_*` from `hs`).
  - An undo that takes back a step that was not its entry's last leaves the head pointer and the count alone.
  - **An interrupt is not taken between an instruction's uops** (`!m2.cont`): taken there it would return to the
    instruction and make its access a second time, which a device register would notice. Worst added latency of
    an interrupt: an lmw / stmw's remaining words. A fault inside lmw / stmw restarts the instruction (603e).
  - lbzx lhzx lhax stbx sthx went in with them (decode only).
- Invalid forms (rA = 0 or rA = rD in an update load; rA in lmw's range): the uops do what they do (rA written
  after rD; lmw's later words read rA again). The bench does not generate them. To be set against the manual's
  "invalid" and written down when the core's decode is fixed.
- The model: an update form is two retirements, lmw / stmw one a word; a fault at word n leaves the earlier words
  done; an interrupt reported between an instruction's uops fails the run. Coverage is counted in the model
  (`logs/cov_*.txt`): over the 52 runs 288,530 update loads, 49,266 update stores (129,115 of both indexed),
  567,626 lmw words, 1,022,320 stmw words, 282,789 lmw / stmw completed, 223,838 indexed byte / half accesses.
- First bench passed 12 of 12 at once, and two planted faults then passed 16 of 16 with it: stmw's later steps
  forwarding (DM_BREAK) and the step's hold (HZS_BREAK). Counters in the RTL (COV38) showed why: stmw's first
  store usually waits for its line, and by then the producers have left the pipeline. Directed patterns added
  (the line brought in by a store first; producers just ahead; the words read back by lmw; a sign-extending load
  stored by a later step). The step's hold turns out to be needed in exactly one case: a later stmw step whose
  data is a sign-extending load's (class 3), which is not taken late.
- v38's full bench: 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction stress, 16 of 16
  I-eviction stress. Elaborated in Quartus.
- Planted faults, runs failing: an interrupt between uops 12 of 16; tags not shifted 8 of 16; the head pointer
  moved back on every undo 12 of 16; a cracked entry counted as one uop in the history 14 of 16; stmw's later
  registers from the register file 7 of 16; no hold for a step 6 of 32 (three seeds, by the model's compare and
  by the store's assertion); CWGO 1 of 16 (D-eviction stress); TW 7 of 16 (I-eviction stress).

## 75. What the prototype's integer and system side still lacks (read off v38's decode, 2026-11-28)

My list of "remaining integer pieces" (update forms, lmw / stmw, multiply / divide, mfsr / mtsrin / BAT read-back /
time base) was short. Read off the decode's case labels against the 603e's instruction set, what is **in** is:
addi addis addic subfic cmpi cmpli ori oris xori xoris andi. andis. rlwinm rlwimi; add subf addc subfc adde subfe
neg cmp cmpl and andc or orc xor nor nand eqv slw srw; the loads and stores of byte / half / word with their update
and indexed forms, lha, lmw, stmw; b bc bclr sc rfi; mfspr / mtspr for LR CTR SRR0/1 SPRG0-3 DSISR DAR DEC SDR1 the
miss registers and the BATs (write), mfmsr mtmsr mtsr tlbld tlbli tlbie.

**Not in yet**, grouped as the increments I would build them in:
- A. ALU: addic. (13); rlwnm; addme addze subfme subfze; extsb extsh; cntlzw; sraw srawi; **Rc on slw / srw** (the
  decode drops the bit, and so does the model: agreed and wrong); mulli mullw mulhw mulhwu; divw divwu; **XER as a
  register** (SO, OV, the string count; only CA exists), the OE forms (778 is decoded as plain add), CR0's SO bit,
  mcrxr, mfxer / mtxer. A design point sits here: a record form on a late or WB-class result (slw., mullw.) needs
  CR0 written a stage or two later than today's M1, and a conditional branch behind it must wait for that.
- B. CR and branches: bcctr; the eight CR logicals; mcrf; mfcr; mtcrf.
- C. Memory: lwbrx lhbrx stwbrx sthbrx; lwarx / stwcx.; lswi lswx stswi stswx; dcbz dcbf dcbst dcbt dcbtst dcbi
  icbi; the alignment exception; eciwx / ecowx.
- D. System: mfsr mfsrin mtsrin; BAT read-back; TBL / TBU and mftb; PVR HID0 HID1 IABR EAR; sync isync eieio
  tlbsync; tw twi (the trap); MSR[PR] and the privileged-instruction program exception; MSR[IP]; machine check,
  system reset, SMI, trace (SE / BE), the IABR breakpoint, RI, POW.
- E. FP issue (the 8-stage single unit, the multi-clock double unit, the per-FPR count in the FP register file),
  FP unavailable, the FP loads and stores.

Multiply and divide, as I would hook them up (not built):
- multiply without a hold: EX's operand registers into the DSPs (gated by the uop's flag, as ppc_muldiv.sv's
  note on register packing), partial products registered into M1, summed into a register in M2, the word chosen
  into wb_res: a WB-class result like lha. Today's unit holds EX three cycles; this holds nothing and the
  dependent waits three. A cycle gain, to be measured.
- divide through the load-miss fix path: started as it enters EX on ppc_muldiv's divider, the uop marked "not
  good" as it leaves M2, a state waiting for the divider, the quotient written into wb_res. 35 cycles as today;
  the exact count against today's to be measured before it goes in (D-48).

## 76. v37 in the chip (61d5786, old CPU out, three seeds): closes on all three

| fit | probe's own worst setup, slow 100 / -40 C (ns) | hold worst (ns) | nearest family |
|---|---|---|---|
| probeZ37 seed 1 | **+0.242 / +0.199** | +0.165 | the push's register number into the head's hazard flag (5 levels) +0.24 |
| probeZ37 seed 2 | **+0.462 / +0.351** | +0.164 | nothing under 0.45 at 100 C |
| probeZ37 seed 3 | **+0.364 / +0.221** | +0.153 | F2's word into the SPR index (7 levels) +0.36; the segment register into the exception's target +0.42 |

4,024 ALM in the chip (v35: 3,869; increment 3 and the two extra registers +155), 78 M10K with the bench's
memories (54 of its own, unchanged). No path of the probe fails on any seed at any corner, and the hold violation
of probeZ35 seed 3 is gone: the segment registers' read now ends at a flip-flop whatever the memory is built from.
This is the first version since v23 to clear the line on three seeds out of three, and it carries the whole MMU,
the SPRs and the exceptions that v23 did not have. The margin is 0.2-0.46 ns, with the old CPU out: it says
nothing yet about the pipeline with the FPU and the rest of the integer set beside it.

## 77. v39 (`proto/ipipe39`, `tb39.cpp`, `tools/sim39.sh`, `full39.sh`): addic., addze, addme, subfze, subfme

Decode only (the adder already has the carry in and the inverted x; y is the immediate field forced to 0 or -1).
Bench: 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction; 158,782
of the five executed over the 52. Planted: addme's -1 as 0 fails 12 of 16; addic. without its CR0 2 of 16 (CR is
compared at the end of a run and through branches and SRR1; a weak catch, noted); and again stmw's later registers
8 of 16, an interrupt between uops 12 of 16, CWGO 1 of 16, TW 9 of 16. Not elaborated in Quartus yet (the probe
queue holds the lock) and not probed.

## 78. v38 in the chip (61d5786, old CPU out, three seeds): two close, the third misses by 0.004 / 0.048 ns

| fit | probe's own worst setup, slow 100 / -40 C (ns) | hold worst (ns) | nearest family |
|---|---|---|---|
| probeZ38 seed 1 | **+0.248 / +0.415** | +0.267 | M2's way compare into the hold (5 levels) +0.25 |
| probeZ38 seed 2 | **+0.257 / +0.435** | +0.361 | MSR into the replay flag and the hold +0.26 |
| probeZ38 seed 3 | **-0.004 / -0.048** (1 / 3 endpoints) | +0.086 | the head's rB number -> the register file's read -> EX's y operand registers (5 levels, 4.43 ns routing) -0.00, +0.02, +0.04 |

4,124 ALM in the chip (v37: 4,024; the cracked forms +100), 78 M10K with the bench's memories (54 of its own).
- The failing path is not one v38 changed (the steps touch the rS number, not rB); it is the register-file read
  loop that has sat at +0.2 to +0.3 in every probe since v24. v38's extra case in the head's load and in the
  selects made ahead did not show in the lists; the fit moved.
- So: at the line again. The next zero-cycle candidates on that loop, not built: the operand's three copies
  (op_y, op_ya, op_yb) each with its own copy of the read (they already share one MLAB read); the immediate and
  LR / CTR folded into the register copy a stage ahead so pre_y is one level less.
- v39 elaborates; it is not probed.

## 79. Desk estimate: the finished CPU's ALM against today's 13,328 (2026-11-29; nothing built or fitted for it)

What can and cannot be read from main's fits (sys-timing/fits/cmb5_s1; `fits/mainb_s1` agrees within 2%):
today's CPU is 13,328 ALM = ppc_core's own flat logic 5,647 + ALU 195 + decode 93 + predecode 179 + fetch queue
310 + BTB 44 + GPR file 144 + mul/div 249 + I-cache about 450 + D-cache 1,148 + FPU 4,120 + FP register file,
FPSCR, FP load/store and misc 471 + about 280 of top-level glue. The missing groups B, C, D and the FP issue all
live inside the flat 5,647, which no report splits, and ppc_core has **no switch that compiles an instruction
group out** (its parameters select timing forms: LU2, RPE, FAST, DS, ...). So "what today's core spends" on a
group is an entity figure where one exists and otherwise a proxy: non-comment lines of ppc_core.sv that name the
function, scaled by the one calibration I have (today's MMU: 219 such lines; the prototype's MMU and table search
measured about 700 ALM, so about 3.2 ALM a line). That proxy is weak and is marked so.

| line | today's core | prototype's form | confidence |
|---|---|---|---|
| built so far (v38 / v39: caches, front end, pipeline, MMU, SPRs, exceptions, cracked forms) | inside 5,647 + 2,812 | **4,124 measured** (includes about 100 of bench-only logic, lacks the real bus port: taken as a wash, +/-100) | high (fit) |
| A. ALU rest: rlwnm, extsb/h, cntlzw, sraw/srawi, late Rc, multiply, divide, XER + OE + SO | ALU 195 and mul/div 249 are entities; XER about 150 by proxy (46 lines) | about 450: multiply 130, divide 130, XER / OV / SO in speculative and committed copies 60, sraw 60, late CR0 40, cntlzw 35, extsb/h and rlwnm 30 | medium (+/-150) |
| B. bcctr, CR logicals, mcrf, mfcr, mtcrf | about 75 by proxy (24 lines) | about 130: three 32:1 bit selects and the insert 55, mtcrf's masks 25, bcctr's target 20, mcrf and mfcr 30 | medium (+/-50) |
| C. byte-reversed, lwarx / stwcx., strings, cache-block instructions, alignment, eciwx / ecowx | about 310 by proxy (98 lines) | about 460: strings as head steps with the byte count 150, dcbz 80, the other cache-block instructions through the eviction path 60, alignment and its DSISR 60, byte-reverse 50, reservation 40, eciwx / ecowx 20 | low (+/-200) |
| D. mfsr / mtsrin, BAT read-back, time base, HID0 / HID1 / IABR / EAR, sync, trap, MSR[PR], MSR[IP], machine check, reset, SMI, trace | about 130 by proxy (40 lines) | about 600: HID0's cache enable / lock / invalidate behaviour 150, BAT read-back mux 110, HID / IABR / EAR registers and read 50, time base 45, machine check / reset / SMI / trace / breakpoint 80, trap 25, the rest 140 | low (+/-250): the proxy says today's is far smaller, so either mine is high or today's core does less here than the manual |
| FP issue and hookup: FPR file with the per-FPR count, FPSCR, FP load / store conversion, three 64-bit operand forwards, the port schedule, FP unavailable, enabled exceptions, CR1 | 471 in entities + about 780 by proxy (243 lines) = about 1,250 | about 1,330: the 471 reused as it is (+15 for the count) and about 850 of issue, forwarding and schedule | low to medium (+/-400) |
| FP units | 4,120 measured | about 4,515: double 2,805 for 2,025 (measured alone, four seeds), single 820 for 1,205 (R202, measured), conversions, divider, frsqrte unchanged | medium-high (+/-150) |
| top-level glue | about 280 | about 280 | medium (+/-100) |
| **total** | **13,328** | **about 11,900** | |

- Finished integer and system side (first five lines): about 5,760 ALM, against today's at most 8,210 less its FP
  issue share. Like for like with the FP issue: about 7,090 against 8,930.
- The whole CPU: about 11,900 against 13,328, **about 1,400 ALM freed**. Adding the lines' ranges straight gives
  10,500 to 13,300 (2,800 freed to nothing freed); taken as independent, about 11,900 +/- 600. My section 48
  figure (2,200 to 3,100 freed) rested on "the missing parts cost a third to a half of today's own logic" and on
  a missing list that was too short; this replaces it and is lower.
- Where the estimate is softest, in order: D (HID0's cache-off and lock behaviour is the single largest unknown:
  it is a bypass path through both caches), the FP issue's 64-bit forwards, C's strings.
- What would firm it cheaply: each group's increment is measured by the next probe anyway (the cracked forms were
  +100, the MMU and table search about 700, interrupts and the program exception +155); B and A's small pieces
  first gives three more calibration points before the large uncertain ones.
- M10K: unchanged from section 48 (the rebuild's caches and tables 46 for today's 40; nothing in A-D or the FP
  issue needs block RAM). DSP: the multiply's as today (the pipelined form uses the same DSPs).

## 80. HID0's cache bits against the manual, and what that does to section 79 (desk, 2026-11-29)

The manual (MPC603EUM rev 1, table 2-2, 3.1.3, 3.2.3; `sm3-builds/refs/MPC603EUM_rev1_1997.txt` lines 3800-3880,
5895-6035):
- ICE / DCE are **cleared at power-on: both caches start disabled**. Disabled: "the cache tag state bits are
  ignored, and all accesses are propagated to the bus as single-beat transactions". No snooping with the data
  cache disabled; dcbz / dcbf / dcbst / dcbi are *not* affected by DCE.
- ILOCK / DLOCK: hits served normally, "cache misses are treated as cache-inhibited accesses".
- ICFI / DCFI: flash invalidate by setting and clearing the bit.
- NOOPTI: the touch instructions become no-ops. DOZE / NAP / SLEEP / DPM with MSR[POW]; EMCP (machine check pin).

Today's core has ICE, DCE, ILOCK, DLOCK, ICFI, DCFI and NOOPTI, as the manual: the bits are flip-flops in ppc_core
(lines 5202-5232) and the behaviour is in **ppc_icache / ppc_dcache**, not in the flat core: single accesses for
I = 1, for a disabled cache and for a miss under the lock, never touching the arrays; a 128-cycle tag sweep for
the flash invalidate; no snoop with DCE = 0; write-through for W = 1. I did not check that today's cache-block
instructions ignore DCE. So on HID0's cache bits I found no gap in today's core.

What today's core does omit against the manual, found while looking (candidates for D-58's record; each read off
main 61d5786's ppc_core.sv / ppc_decode.sv, none tested):
- the string instructions lswi lswx stswi stswx: not in the decode, so they take the program exception;
- eciwx / ecowx and EAR: not in the decode;
- privilege checks other than dcbi's (mtmsr, mfmsr, the supervisor SPRs, rfi, the TLB instructions in user mode):
  the file's own "not yet here" note; MSR[LE]: the same note;
- machine check (0x200), system reset as an exception (0x100) and SMI (0x1400), trace (0xD00, MSR[SE] / [BE]), the
  instruction address breakpoint (0x1300, IABR): no vector for any of them in the core;
- DOZE / NAP / SLEEP / MSR[POW]; HID1 (no reference found).
The study's R31 "still to do" list already names most of these; strings and eciwx / ecowx are not on it.

What this changes in section 79. My D line carried 150 ALM for "HID0's cache-off and lock behaviour". It is not a
system-register cost; it is part of a group I had not listed at all, **F: what the prototype's caches lack on the
bus side**, all of which today's cache entities (450 + 1,148) contain:
- the single-beat uncached path on both sides (I = 1 pages, caches disabled as they are at reset, a miss under the
  lock), with the D side's lanes: about 150;
- the flash-invalidate sweeps (the bench writes the prototype's tags through a port today): about 40; the locks 10;
- write-through (W = 1): about 20;
- the snoop port (study D-41): about 120;
- **misaligned accesses split across a word boundary** (today's core does this in EX; the prototype's model
  masks the address and the bench never generates one): about 150.
F is about 500 ALM (low confidence, +/- 200). D falls to about 450.

| line | section 79 | now |
|---|---|---|
| D. system | 600 | 450 |
| F. caches' bus side and misaligned accesses | not listed | 500 |
| total | about 11,900 | **about 12,250** against 13,328: about 1,100 ALM freed |

Straight sum of the ranges: 10,650 to 13,850, that is 2,700 freed to 500 *more* than today; as independent lines
about 12,250 +/- 650. The measured part is still 4,124 of it.

## 81. v40 (`proto/ipipe40`, bench tb39): the operand select as a coded four-way choice (zero cycles)

- The read loop at the line in probeZ38 seed 3 was: the head's register number -> a kept LUT -> the MLAB read ->
  "pre" (one LUT) -> the select with EX's sum, EX's logic result and M2's value (two LUTs) -> the operand
  registers: five levels, 4.4 ns of routing. The sources are one-hot, so the AND-OR is a choice: a two-bit code
  made from the registered select flags (0 the others, 1 the register file, 2 EX's sum, 3 EX's logic / rotate
  result) picks among four words in one LUT6. The file's word, the sum and the logic result each pass one LUT;
  the others (M2's value, M1's and WB's registers, the immediate, LR, CTR) are gathered first, as before.
  `keep` on the code and on the gathered word, or Quartus rebuilds the old shape.
- A check in simulation that the choice equals the AND-OR at every issue (it holds: one-hot).
- Bench (tb39): 52 of 52, 12 of 12, 12 of 12, 16 of 16 D-eviction, 16 of 16 I-eviction. Planted (the logic
  result left out of the x operand): 16 of 16 fail. Elaborated. Probe running on three seeds.

## 82. Group B (v41, `proto/ipipe41`, `tb41.cpp`, `tools/sim41.sh`, `full41.sh`): CR logicals, mcrf, mfcr, mtcrf, bcctr

- The eight CR logicals and mcrf read the fields of BA, BB and BT through three copies of the branch's field
  port (the speculative CR, M1's field write, the compare one ahead through crl_q, a record form two ahead
  through crl2_q) and write BT's field the compare's way: as the uop leaves M1, forwarded to the next uop by
  crl_q. So "cmp; cror; bc" runs with no stall, like "cmp; bc". Behind a record form that writes a field they
  read, they wait the cycle a branch on CR0 waits.
- mtcrf: the mask travels in the immediate; the fields are written as it leaves M1 (and committed from WB under
  the same mask). A reader one or two behind gets the fields from registers as it enters EX (mtcrf's operand
  register while it is in EX, M1's copy after): no stall and nothing new in EX's branch path.
- mfcr: read in M1 like an SPR (every older CR writer has left M1 by then): a late-class result, no stall.
- bcctr: blr's path with CTR as the target.
- CR0's SO bit and the compare's SO are still zero: XER is group A.
- v41's bench: 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction.
  Over the 52: 328,396 CR logicals, 23,408 mcrf, 130,792 mfcr, 32,228 mtcrf, 131,691 bcctr.
- Planted faults, runs failing of 16: BB's and BT's fields without the compare's forward 4; mtcrf in EX not
  forwarded 2; a CR logical not waiting behind a record form 6 (0 of 16 on the first bench: a counter in the
  RTL showed the case ran twice in six runs; the generator now makes it on purpose); bcctr to LR 10; CWGO 1; TW 11.
- Not elaborated in Quartus yet (the probe queue holds the lock), not probed.

## 83. v40 in the chip (61d5786, old CPU out, three seeds): closes on all three

| fit | probe's own worst setup, slow 100 / -40 C (ns) | hold worst (ns) | nearest family |
|---|---|---|---|
| probeZ40 seed 1 | **+0.211 / +0.024** | +0.157 | an M10K's output (ram_block1a0) into the fetch pc (5 levels) +0.21; M2's valid into the hold +0.24 |
| probeZ40 seed 2 | **+0.236 / +0.287** | +0.135 | exc_q into the store-data stage flags s_l1-s_l3 (6 levels) +0.24 |
| probeZ40 seed 3 | **+0.184 / +0.140** | +0.161 | the queue count into fr_c0 (3 levels, 5.2 ns routing) +0.18; M1's SPR number into M2's result +0.20 |

4,121 / 4,129 / 4,175 ALM in the chip (v38: 4,124; v39 and v40 add nothing measurable), 78 M10K with the bench's
memories. Seed 3 was refitted (the first was killed with the session that started it). The read loop of probeZ38
seed 3 is gone from the lists on all three seeds: the coded choice did what it was for, at no cycle and no area. The
margin is 0.02-0.29 ns at the worse corner; the -40 C corner of seed 1 is the thinnest (+0.024).

## 84. Today's figure per group, measured (stub method, 2026-11-29; `tools/stubmap.sh`, `wt/stub*`, `stub/*`)

Method (handover): today's ppc_cpu (maind 61d5786, `spk/tmpl`'s top, m3_system's parameters) through Quartus 17
analysis and synthesis, once whole and once per group with the group stubbed: its decode arms to OP_ILLEGAL, its rows
of the predecode table (`ppc_pdec.sv`) removed so the words still take the program exception, and the core's arms,
flags and predecode-bit uses for it set to constants (Quartus does not prune behind a registered op field). The figure
is the map's "ALMs needed" estimate, whole minus stubbed. Edits: `wt/mkstubA.py`, `wt/mkstubD.py`, `wt/mkstubFP.py`
(exact-match edit lists that refuse to run on a miss), `patches/stub/*.diff` for B, C, F (hand edits).
Per-entity check (`tools/entcmp.py base stub`): entities outside a group's reach move by 1-15 ALUTs with no
register change (synthesis noise, about +/- 8 ALM a figure). Calibration against the fit: the map's whole is 13,228
against the fitted 13,328 (main's cmb5_s1); the multiply / divide stub removes 259 against the fitted entity's 249.

| stub | what is taken out | ALM | ALUT | registers | today's figure (ALM) |
|---|---|---|---|---|---|
| base | nothing | 13,228 | 19,681 | 12,063 | |
| A | multiply, divide; sraw / srawi, cntlzw, extsb / extsh, rlwnm, Rc on the shifts; XER's SO and OV, the OE forms, mcrxr, mfxer / mtxer (XER kept as CA alone) | 12,852 | 18,995 | 11,591 | **376** (multiply / divide alone 259, 3 DSP; the rest 117) |
| B | bcctr, the CR logicals, mcrf, mfcr, mtcrf (`wt/stubB`) | 12,966 | 19,388 | 11,968 | **262** |
| C | lwbrx lhbrx stwbrx sthbrx, lwarx / stwcx. and the D-cache's reservation kill, dcbt dcbtst dcbst dcbf dcbz dcbi icbi, the alignment exception | 13,025 | 19,312 | 11,934 | **203** |
| D | mfsr / mfsrin / mtsrin (mtsr kept), BAT read-back, the time base and mftb, PVR's read, HID1 / IABR / EAR rows, sync / isync / eieio / tlbsync, tw / twi, dcbi's privilege check, MSR[IP]'s vector prefix | 13,041 | 19,440 | 11,869 | **187** (time base and trap alone 138) |
| F | the single-beat uncached path on both sides, HID0's cache enables, locks, flash invalidates and NOOPTI, write-through, the snoop port, the misaligned split | 12,870 | 19,071 | 11,760 | **358** (the misaligned split alone 160; the caches' side 198) |
| FP | every FP instruction (issue, forwarding, FPR file, FPSCR, FP load / store, the units) | 7,174 | 10,524 | 5,936 | **6,054**, 6 DSP: units 4,120 (fitted entity) + FPR file, FPSCR, load / store conversion, misc 470 (fitted entities) + the flat core's FP issue about 1,464 |
| ALL | all of the above at once (`wt/stubALL`: stubCF + B's patch + the three scripts) | 5,831 | 8,292 | 4,721 | 7,397 (the sum of the lines is 7,440: they add, within 43) |

What the stubs found about today's core, item by item (read off the RTL while stubbing; line numbers maind's):
- Present in today's core, so the rebuild must have them (D-58): every item in the table. Some are cheaper than I
  had thought: HID1, IABR and EAR are only rows of the SPR MLAB (stored, read back, no behaviour); BAT read-back is a
  second copy of the BATs in the same MLAB (about 32 ALM with mfsr's third copy of the segment registers); eieio and
  tlbsync are no-ops; sync waits for the D-cache to be idle; isync is a redirect to the next word; MSR[IP] is only the
  vector prefix; the privilege check is dcbi's alone.
- **Not in today's core, and so not in the rebuild, for later** (the rule decided 2026-11-29): the string instructions
  (lswi lswx stswi stswx: not decoded, program exception); eciwx / ecowx (not decoded; EAR has no behaviour); every
  privilege check other than dcbi's (mtmsr, mfmsr, rfi, the supervisor SPRs, the TLB and segment instructions in user
  mode); MSR[LE]; machine check (0x200) and MSR[ME]; system reset as an exception (0x100); SMI (0x1400); trace (0xD00,
  MSR[SE] / [BE]); the instruction address breakpoint (0x1300) from IABR; DOZE / NAP / SLEEP and MSR[POW]; HID1's
  behaviour. (`ex_isync` is assigned and never read in today's core: dead, not a gap.)

The estimate of sections 79-80 against these figures (desk lines mine, "today" now measured):

| group | today, measured (map ALM) | my form, estimate | bigger? | what I will do |
|---|---|---|---|---|
| built so far (caches, front end, pipeline, MMU, SPRs, exceptions, cracked forms) | 5,831 (ALL, glue included) | 4,124 measured (v38 fit) | no: about 1,700 smaller | |
| A | 376 | 450 | **yes, +74** | multiply and divide as today's unit (the divider as it is, the multiply's DSPs fed from EX's operand registers with the sum in M1 / M2): about today's 259. The rest held to today's 117: today's ALU forms reused (sraw's fill as a mask on the right rotation, the four-level count tree, the extends in the logical level), SO and OV as two bits beside CA in the copies CA already has, the late CR0 sharing the record form's path. Target 376 or less. |
| B | 262 | v41's form +310 in the chip (section 85): bigger; v43's about 11-39 by the stub method (section 87) | v41 yes, v43 no | rebuilt as today's shape in v43 |
| C | 203 | 460; 290 with the strings (150) and eciwx / ecowx (20) out under the rule | **yes, +87** | the cache-block instructions on v16's line-thrown-out path (built); dcbz on the fill's write port with zeros; the byte reverse in the load's class-3 select (D-93) and the store's lane select; the reservation a flag and a line address as today. Target 203 or less. |
| D | 187 | 450; 370 with machine check, reset, SMI, trace, breakpoint (80) out | **yes, +183** | today's forms: HID1, IABR, EAR and the BAT copy as rows of the SPR MLAB the prototype already has (my 110 for a BAT read mux and 50 for registers were flip-flop forms), the time base as today's counter, the trap's compare on EX's compare. Target 187 or less. |
| F | 358 | 500 | **yes, +142** | the misaligned split as steps of the head's crack (the crack is built; today's split is in EX, 160); the uncached path, locks, flash invalidates, write-through and snoop held to today's 198 by taking today's state machines' shape. Target 358 or less. |
| FP issue | 1,934 (1,464 flat + 470 entities) | 1,330 | no: about 600 smaller | |
| FP units | 4,120 (fitted) | 4,515: double 2,805 for 2,025, single 820 for 1,205 | **yes, +395** (the double unit +780) | held for a decision, not built: below (decided since: option a) |

- The total on these figures: with every group held to today's figure or my estimate where lower, 4,124 + about
  280 glue + A 376 + B 130 + C 203 + D 187 + F 358 + FP issue 1,330 + FP units 4,515 = **about 11,500 against
  13,328, about 1,800 freed**; with the double unit at today's size, about 11,100.
- **The double FP unit (held for a decision; decided since, see below).** The 140 MHz form measured alone is 2,805 ALM against today's 2,025
  (today's reaches 119 MHz alone). FP as a whole (issue + units) is still smaller than today's, 5,845 against 6,054,
  because the single unit (820 for 1,205) and the issue (1,330 for 1,934) give back more than the double unit takes;
  but the units line alone is bigger by about 395, and the double unit by itself by about 780. A smaller form that
  closes is not in hand: sections 31-38, 42 and 50 tried the multi-clock form (12 clocks; a thirteenth is ruled
  out), the first group's rework inside two clocks and the op's decode ahead. The options: (a) count FP as
  one group (issue + units no bigger than today's: it is smaller); (b) hold the double unit at today's form and clock
  and find another way for it to meet 140 (none measured); (c) keep looking for a smaller double unit before FP is
  built. I do not build the 2,805 form until it is decided.

## 85. v41 in the chip (61d5786, old CPU out, three seeds): B is bigger than today's and the line is lost

| fit | probe's own worst setup, slow 100 / -40 C (ns) | hold worst (ns) | failing endpoints | nearest family |
|---|---|---|---|---|
| probeZ41 seed 1 | **-0.006 / +0.003** | +0.107 | 1 / 0 | run_a -> hr_s (3 levels, 4.33 ns routing) -0.01; op_yb -> crl_q (6 levels) +0.09 |
| probeZ41 seed 2 | **-0.118 / -0.054** | +0.148 | 2 / 1 | m2_v -> run_e (5 levels, 5.37 ns routing) -0.12; op_yb -> m1_crv / crl_q +0.09 |
| probeZ41 seed 3 | **-0.338 / -0.072** | +0.113 | 32 / 1 | m2.st -> exc_tgt_q (3 levels, 4.95 ns routing) -0.34; undo_q -> h_v -0.10 |

4,459 / 4,439 / 4,470 ALM (v40: 4,121 / 4,129 / 4,175): **group B in v41's form is about +310 ALM in the chip**
(+363 in synthesis of the prototype alone, `tools/pmap.sh`), against today's 262 (section 84) and my estimate of
130. So v41 broke the "no bigger" rule, and the margin went with the area: the failing paths are short (3-5 levels)
and mostly routing, in families v41 did not touch, the same picture as v38 seed 3. The CR logical's own path
(op_yb -> crl_q / m1_crv, 5-6 levels) sits at +0.09 on two seeds.
Where B's area went, by synthesis of v41 with one piece removed at a time (`obj/bx`, `logs/bx.txt`; the map's noise
is about +/- 35 ALM): mtcrf's forward inside each of the three field ports about 118 ALM, mtcrf altogether 163; the
BB and BT field ports 88; mfcr nothing measurable; the rest about 110. Today's core reads two CR *bits* (BA, BB),
writes one bit under a mask and forwards by kind, with no BT field read and no per-port mtcrf merge: v43 (section
87) takes that shape.

## 86. v42 (`proto/ipipe42`, `tb42.cpp`, `tools/sim42.sh`, `full42.sh`): XER as a register, group A's first piece

- What today's core does (ppc_core.sv's XER update, ppc_alu.sv's sum_ov, the XO forms in ppc_decode.sv), and v42 now
  does: the eleven OE forms (addo subfo addco subfco addeo subfeo addzeo addmeo subfzeo subfmeo nego, xo + 512) set OV
  to the sum's signed overflow and SO |= OV; a record form writes CR0's SO = XER[SO] after the instruction (an Rc = 1
  OE form its own new SO); every compare its field's SO; mcrxr copies XER[0-3] to the field and clears them; mfxer /
  mtxer read and write SO, OV, CA and the count (mask 0xE000007F). mullwo / divwo / divwuo come with multiply /
  divide. v41 decoded 778 as add and had SO = 0, in the RTL and the model alike.
- SO, OV and the count sit beside CA: speculative copies written as the uop leaves EX, committed copies at WB, the
  speculative ones put back on a flush. The value EX writes ({SO, OV, CA}) rides to WB where CA rode (two more bits a
  stage); mtxer's count through wb_y.
- Every older writer has left EX by the time a uop is in EX or M1, so each reader takes the speculative copy and
  nothing waits: a compare in EX, a record form in M1, mcrxr in EX, mfxer in M1 (SPR index 36 on the SPR read port,
  beside mfcr's 35). Zero cycles; no hazard added.
- mcrxr is a compare with the mcf bit: its field goes the compare's way (crl_q to the next uop, M1's write), so
  "mcrxr; bc" runs as "cmp; bc". mtxer has a bit of its own, not spw: the SPR port's M2 / WB bypass would hand mfxer
  the unmasked word.
- The carry in behind mtxer / mcrxr: the alternative to EX's sum (mtxer's bit, mcrxr's zero, the speculative CA) is
  made from registers and kept, so sum[32] still passes one LUT into ex_cin_q. The XER value likewise: what does not
  wait for the sum is pre-muxed, so sum[31] and sum[32] pass one LUT into the registers.
- Size, Quartus 17 synthesis of the prototype alone against v41's: registers 5,301 -> 5,335 (+34); ALUTs 5,958 ->
  5,945 and the ALM estimate 4,701 -> 4,643, both inside the map's noise (the two flags packed into existing fields
  read 4,696 / 6,003, so I kept plain bits). The queue's MLAB is 216 bits wide (214 before), still eleven MLABs.
  Today's group A outside multiply / divide is 117 (section 84): XER's part is a few tens at most. Not probed yet.
- Bench: OV in the model from the exact signed sum, not the adder's sign rule; the committed XER (new port c_xer)
  compared at every retirement and at the end. A new generator block (7 in 50) makes overflowing OE forms, mcrxr and
  mtxer with their readers at once or one later; OE on 1 in 4 of the general XO forms; the general bc tests SO bits.
- My first generator ran almost none of it: overflow in 2 of 8 seeds, mtxer -> carry reader in 3. Counters in the
  model (COV3) and in the RTL (COV42) showed it; made more frequent and reweighted.
- v42's bench: 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction.
  Over the 52: 432,658 OE forms (30,369 overflowing, in 30 runs), 239,555 record forms and 133,463 compares with SO
  set, 189,525 mcrxr, 240,046 mfxer, 398,591 mtxer, 228,393 bc on an SO bit (78,199 on a set bit), 128,372 carry
  readers right behind mtxer / mcrxr. In the RTL: a carry reader issued behind mtxer in EX in 40 runs, behind mcrxr in
  27, a record form in M1 with SO not yet committed in 43.
- Planted faults, runs failing of 16: a record form's SO from the committed copy (SO_BREAK) 10; SO not sticky (SOST)
  12; mtxer's CA not forwarded (MTXCA) 8 (2 on the first bench); mcrxr not clearing (MCRX) 16; mcrxr's clear not
  forwarded (MCXFW) 4; a compare's SO from the committed copy (CMPSO) 6; addic. without CR0 6 (0 until addic. was put
  among the record forms); CWGO 4; TW 7. ME_BREAK and CRL_FW_BREAK were rerun on an intermediate bench only (14 and 2
  of 16; v41 had CRL_FW 4).
- Elaborated in Quartus 17. Not probed: the probe wrapper `wt/probeR/rtl/cpu/cf_probe.sv` has to take the new c_xer
  port into its mixing register first, as c_ca is.

## 87. v43 (`proto/ipipe43`, `tb43.cpp`, `tools/sim43.sh`, `full43.sh`): group B rebuilt smaller (on v42)

- v41's form of B was too big for the rule (section 85). I now do it the way today's core does: two ports, not three
  fields. BA is read as a field (the branch's port, and mcrf's source), BB as one bit. BT is never read: a CR logical
  writes its bit alone, under a 4-bit mask that rides to WB, and c_cr is committed under it.
- One "next CR" vector, made once from registers: mtcrf in EX (op_yb) over M1's field or bit write over cr_q, one
  6-input LUT a bit. It feeds both ports and is cr_q's own next value. mtcrf writes cr_q as it leaves EX, like mtlr,
  so nothing of it is merged in M1. A record form's CR0 yields to mtcrf in EX on field 0.
- The writer one ahead comes from crl_q by kind: a compare, mcrxr or mcrf gives its field; a CR logical its bit (crl_q
  holds it four times). BA's field takes it bit by bit, so a CR logical ahead overrides only its own bit. A record
  form two ahead still comes through crl2_q.
- Zero cycles: "cmp; cror; bc", "mtcrf; bc" and "mtcrf; cror" run with no stall. One wait is gone: a CR logical whose
  BT alone is in CR0 no longer waits behind a record form, since BT is not read (a cycle gain, not measured).
- Timing shape kept: every select from registers, nothing new after the adder or the comparator, ex_crv as deep as in
  v41.
- Size (Quartus 17 synthesis of the prototype alone), ALM / ALUT / registers: v40 4,338 / 5,565 / 5,235; v41 4,701 /
  5,958 / 5,301; v42 4,643 / 5,945 / 5,335; **v43 4,555 / 5,859 / 5,341** (88 below v42, 146 below v41).
- B by the stub method (the method behind today's 262): v43 with B stubbed is 4,544 / 5,800 / 5,288, so B is about
  11-39 ALM, 43-59 ALUTs, 53 registers (inside the map's noise); v42 stubbed the same way gives B in v41's form about
  127. The stubbed copies sit 178-206 above v40: that is XER and whatever v41 / v42 added outside what the stub
  removes, not yet attributed. The probe gives the in-chip figure.
- Bench (tb43): the committed CR checked at every retirement; mtcrf right after andi. and after a CR logical (mostly
  on BT's field), mcrf of BT's field after a CR logical, branches on another bit of BT's field, crnor bt,bt,bt to flip
  BT before its reader.
- My first counters lied: CRL_FW_BREAK passed 16 of 16 while "BB's bit from the writer ahead" counted over 100 a run,
  because one loop forwarded the same value every pass. The counters now count forwards that change the value; with
  BT flipped before its reader the fault fails 10 of 16.
- v43's bench: 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction.
  Over the 52: 448,189 CR logicals, 62,376 mcrf, 154,495 mfcr, 186,860 mtcrf, 150,247 bcctr. In the RTL (COV43) every
  case ran: a forward that changed BA's field in 48 runs, BB's bit in 38, the merge changing what was read in 44,
  mtcrf in EX and M1's write on one field in 18, CR0 in M1 under mtcrf in EX in 16, mcrf behind a CR logical writing
  its source in 17.
- Planted faults, runs failing of 16: CRL_FW (BB's bit without the forward) 10; MTC_FW (mtcrf in EX not seen) 4;
  CRRD 4; BCC 6; SO 16; MTXCA 6; new: CRLB (a CR logical's bit forwarded as its field) 6, CBM (M1 writes a CR
  logical's whole field) 12, MTO (M1's write over mtcrf in EX) 6, M0 (CR0 over mtcrf in EX on field 0) 2 (weak);
  CWGO 2 (0 of 16 on the bench before the last change, 5 of 48 on seeds 1-48); TW 6.
- Elaborated in Quartus 17. Probe running on three seeds (`tools/q43.sh`, `logs/q43.txt`, `fits/probeZ43_s*`).

## 88. v43 in the chip (61d5786, old CPU out, three seeds): smaller in synthesis, hardly smaller in the chip, still off the line

| fit | probe's own worst setup, slow 100 / -40 C (ns) | hold worst (ns) | failing endpoints | nearest family |
|---|---|---|---|---|
| probeZ43 seed 1 | **-0.079 / +0.105** | +0.111 | 2 / 0 | h_v -> h_v, h_v -> qm_ne (5-6 levels, 4.9-5.2 ns routing) |
| probeZ43 seed 2 | **+0.065 / -0.072** | **+0.007** (-40 C) | 0 / 2 | hp -> hz_q (6 levels) +0.07 |
| probeZ43 seed 3 | **-0.263 / -0.042** | +0.129 | 15 / 6 | h_v -> the head's uop registers h.ld / h.cls / h.g_add / h.we / h.imm (5 levels, 5.1-5.3 ns routing) |

- 4,435 / 4,431 / 4,430 ALM (v40: mean 4,142; v41: mean 4,456). **B in today's shape plus XER cost about +290 ALM in
  the chip.** Synthesis of the prototype alone had said v43 is 146 below v41; in the chip it is 25 below. The stub
  method put v43's B at 11-39 and left 178-206 between the B-stubbed v43 and v40 unattributed: that part is real and
  is the larger share. My guess, not measured: the uop's new fields (crl, mcf, mtc, bcc, dm, oe, mtx) carried in the
  queue's MLAB and in every stage's copy of the uop, the head's crack and hazard terms v41 added, and the three decode
  copies. Against today's figures (B 262; XER is a part of A's 117) B + XER is not bigger than today's B + XER, but
  the split between them is not measured and I do not count this as shown.
- The margin is not back: the failing paths on all three seeds now run from the queue head's valid (h_v) and its
  number (hp) into the head's own registers and the hazard (5-6 levels, about 5.2 ns of routing, 1.4 ns of cells).
  That is the head-load family; v41 and v43 widened what the head loads. Seed 2's hold margin at -40 C is +0.007 ns.
- Next, before group A goes on: attribute the 180-200 (a pmap of v43 with the new uop fields removed one at a time,
  and the queue's width), then make the head load lighter without a cycle (the head's registers loaded from fewer
  sources; the uop fields that only M1 / WB use kept out of the head's copy and read by index, as the GPR file's).

- (2026-11-29, after section 88) The double FP unit: decided, option (a) of section 84. FP is one group under the rule,
  held to today's 6,054 in total; the double unit's 2,805 is accepted inside it.

## 89. v44 (`proto/ipipe44`, bench tb43): the queue head's load as a coded choice (zero cycles)

- v43's failing family on all three seeds was the head's own load: h_v (and hp) -> the head's uop register (h.ld,
  h.cls, h.g_add, h.we, h.imm ...; 5-6 levels, about 5.2 ns of routing). The head is a whole uop (216 bits) loaded by
  priority from four sources (EX's uop on an undo, the next step of a cracked entry, the next entry x1 from the MLAB,
  the push) or kept, and every bit carried its own copy of the priority behind issue_d's fan-out.
- v44, as v40 did for the operand select: a three-bit code (0 keep, 1 undo, 2 step, 3 next entry, 4 push) made once
  from registers, in four `keep` copies, each choosing a quarter of the head; the GPR-file copies of rA / rB / rS and
  their TGPR bits follow the same codes. qn == 0 is !h_v (both are made from qn_n), which takes the count's compare
  out of the code: five inputs over issue_d.
- A check in simulation that the coded load equals the priority it replaces at every cycle, and that h_v == (qn != 0).
- Bench (tb43): 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction.
  Planted, runs failing of 16: HL_BREAK (new: every other cycle the push behind the last entry is not loaded) 16, by
  the check; HS 12; UNPOP 14; DM 10; HZS 4; CWGO 2; TW 6.
- Synthesis alone 4,642 ALM / 5,947 ALUT / 5,345 registers (v43 4,555 / 5,859 / 5,341): within what I now know the
  map's noise to be (section 90). Elaborated in Quartus 17. Not probed by itself: v45 carries it (section 91).

## 90. Where v41-v43's +290 ALM went: fitted, not synthesized (probeZ43b / probeZ43c, seed 1)

(Withdrawn as a measurement of B and XER in section 95: the same stub removed nothing from v41.)

Synthesis of the prototype alone cannot attribute pieces of this size: taking XER out of v43-without-B *raised* the
map's estimate (4,544 -> 4,594 ALM, 5,800 -> 5,877 ALUTs). So the stubbed copies were fitted in the chip instead
(`proto/attr43/b.sv`, `bx.sv`: v43 with `BX_NOALL`, B's decode outputs made illegal and its arms constant; `bx` also
XER's), seed 1, against v40 and v43 on the same seed:

| fit (seed 1) | ALM | ALUTs | registers |
|---|---|---|---|
| v40 | 4,121 | 5,515 | 5,542 |
| v41 | 4,459 | 5,919 | 5,588 |
| v43 | 4,435 | 5,882 | 5,682 |
| v43, B stubbed | 4,414 | 5,860 | 5,669 |
| v43, B and XER stubbed | 4,388 | 5,805 | 5,607 |

- In the chip **B in v43's form is about 21 ALM and XER about 26**: both small, as the stub method had said for B.
- **About 267 ALM (290 ALUTs, 65 registers) are neither.** The only RTL v41-v43 changed outside B's and XER's logic
  is the decode, which exists in three copies (d2 at the queue, pd2 at the I-cache's fill, cd2): v41 gave every
  copy the CR logicals' truth table as a constant select into the 32-bit immediate and mtcrf's FXM as another
  source of it; v42 the OE arms. The immediate is a wide mux in each copy. The stubs keep the decode's compares and
  muxes (they only override its outputs), so this is where I put the 267: by elimination, not measured.
- The rule's lesson again: a decode copy is cheap only while each field has one source. v45 (section 91) takes the
  two new immediate sources out.

## 91. v45 (`proto/ipipe45`, bench tb43): the decode slimmed (on v44)

- The CR logicals' truth table is the word's own bits 9:6 (xo[8:5]: crand 1000, crandc 0100, creqv 1001, crnand
  0111, crnor 0001, cror 1110, crorc 1101, crxor 0110, exactly v41's table), and the decode's default immediate
  (simm) already holds them: EX reads ex.imm[9:6]; the constant select into the immediate is gone from all three
  copies.
- mtcrf's FXM (bits 19:12) is in the default fields already: bi = bits 20:16, sh = bits 15:11, so FXM = {bi[3:0],
  sh[4:1]} (`fxm()`); its source into the immediate is gone from all three copies. The legal-word test is unchanged.
- Bench (tb43): 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction.
  Planted, runs failing of 16: CRL_FW 10, MTC_FW 4, CRRD 4, BCC 6, CRLB 6, CBM 12, MTO 6, M0 2, HL 16; CWGO 2; TW 6.
- Synthesis alone 4,604 ALM / 5,885 ALUT / 5,345 registers (v44 4,642 / 5,947 / 5,345). Elaborated in Quartus 17.
  Probed: section 92.

## 92. v45 in the chip (61d5786, old CPU out, three seeds): two seeds close with +0.32, the third misses by 0.07 / 0.18

| fit | probe's own worst setup, slow 100 / -40 C (ns) | hold worst (ns) | failing endpoints | nearest family |
|---|---|---|---|---|
| probeZ45 seed 1 | **+0.317 / +0.330** | +0.126 | 0 | M1's SPR number into M2's result (5 levels) +0.32 |
| probeZ45 seed 2 | **+0.319 / +0.402** | +0.109 | 0 | exc_q into the store-data stage flags (6 levels) +0.32 |
| probeZ45 seed 3 | **-0.070 / -0.181** | +0.154 | 1 / 1 | lk_uh -> m2_ph (the micro-TLB's hit -> the page -> the tag groups -> the predicted way's choice, 4 levels, 4.2 ns routing) -0.07 |

- 4,390 / 4,393 / 4,422 ALM (v43: mean 4,432; v40: mean 4,142). The head's coded load (v44) and the decode's two
  immediate sources out (v45) took the head-load family off all three lists and gave two seeds their best margin since
  v37 (+0.32 / +0.33 and +0.32 / +0.40). Seed 3's one endpoint is on the D side's lookup, which v41-v45 did not touch:
  of the micro-TLB's hit paths only the one through the predicted way's 4:1 (m2_ph <= m1_h4[pw]) misses; the same
  hits into m2_h4 have +0.6.
- Area: v45 is about 30 below v43, not the 200 I had put on the decode (section 90). So about 260 ALM over v40
  remain, of which B 21 and XER 26 (section 90): **about 210 ALM still unattributed**. The fitted ALM of one
  design moves by +/- 27 between seeds (v40), so this is not noise.
- Next (none built):
  1. Seed 3's path, zero cycles: read the MRU way with the lookup's own address as the lookup registers load (pw as a
     register, lk_pw), with WB's MRU write of that cycle forwarded in front of it, so M1 has no MLAB read and no
     select in front of m2_ph. While M1 is held the register keeps its value where today's read follows later writes:
     a wrong way is still caught and replayed, so only the prediction can differ, and only under a hold.
  2. The 210 ALM: fit a v40 with v41-v45's decode alone added (no datapath), and a v45 with the queue's MLAB width
     back to v40's, seed 1 each, against v40 seed 1 (4,121).

## 93. v46 (`proto/ipipe46`, `tb46.cpp`, `tools/sim46.sh`, `full46.sh`): the predicted way as a register (on v45)

- Seed 3 of v45 missed on lk_uh -> m2_ph: M1 read the MRU MLAB with the lookup's address and chose the predicted
  way's tag groups (and word) by it. v46 reads the MRU way as the lookup's registers load, from the lookup's own
  address (ram_a), with WB's MRU write of that cycle forwarded in front of it (`lk_pw`); M1 has no MLAB read and no
  select from it in front of the way's word and groups.
- Unheld this is the value M1 used to read. Held, it does not follow later MRU writes; but M1 is only held with WB
  held too (one hold), and the MRU is written only as a load or store leaves WB, so I expected no difference.
- **Measured (the condition for keeping it):** the same 52 runs (26 seeds x ROTF 0/1, tb46) with v46's form and
  with v45's (`+define+V45PW`, the old read kept in the file for this): 61,596,959 cycles both, **+0 cycles, 0 of 52
  runs differing**; wrong-way replays 110,401 both, of 2,111,466 loads looked up both (counted in the RTL: a load
  whose predicted way missed while another way hit). Zero cycles: kept.
- The bench calls the model's final() now, so the RTL's counters can print totals (`COVPW` in logs/cov_*).
- Planted: PWF_BREAK (WB's MRU write not forwarded) cannot fail a run (a wrong way is caught and replayed): it
  passes 16 of 16, and shows in the counters instead: 16,728 wrong ways against v46's 16,781 on the same 16 runs, 2
  runs of 16 with other cycle counts (-3,141 cycles over the 16; the stale way happened to be luckier there). So the
  forward is what makes v46 exactly v45's prediction, as measured above.
- v46's round (tb46): 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16
  I-eviction; HL 16, CRL_FW 10, CBM 12, CWGO 2, TW 6 of 16 failing. Elaborated in Quartus 17. Probe: section 94.

## 94. v46 in the chip (three seeds): all three miss, on different short paths; the spread is the finding

| fit | probe's own worst setup, slow 100 / -40 C (ns) | hold worst (ns) | failing endpoints | nearest family |
|---|---|---|---|---|
| probeZ46 seed 1 | **-0.108 / -0.085** | +0.159 | 3 / 4 | hz_q -> h_v (5 levels, 5.5 ns routing) |
| probeZ46 seed 2 | **-0.430 / -0.345** | +0.130 | 9 / 4 | wb_res -> op_xb (2 levels, 5.5 ns routing); m2_res -> op_x; hr_a -> op_x |
| probeZ46 seed 3 | **-0.168 / -0.191** | +0.082 | 8 / 4 | f2_dv -> fr_rdy_q (5 levels); t_srq -> exc_tgt_q; an M10K into wb_dq4 |

- 4,400 / 4,349 / 4,371 ALM (v45: 4,390 / 4,393 / 4,422). The path v46 was for (lk_uh -> m2_ph) is gone from every
  list; and every seed now misses somewhere else, by 0.1-0.4 ns, on paths of two to five levels with 4.4-5.8 ns of
  routing, none of which v46 changed.
- So the margin at this size is a placement lottery of about +/- 0.4 ns between seeds and between near-identical
  netlists: v45 had +0.32 / +0.32 / -0.07, v46 one path shorter has -0.11 / -0.43 / -0.17. Chasing one seed's worst
  path with a zero-cycle change does not move the result; I stop doing that.
- What does move it, on the record of sections 37-45, 63-78: area and congestion (the chip at 75% with the old CPU
  out, the prototype at 4,370-4,430 of which about 210 are still unattributed, section 92) and the long-route
  families (operand registers fed from WB / M2 across the pipeline). Next, in order: find the 210 (fits of the
  stubbed bisect, section 92 item 2); then look at the operand forward's placement (op_x / op_xb fed from wb_res,
  m2_res: two to three levels, 5.5-5.8 ns of routing) rather than its logic.
- v46 is kept (zero cycles measured, one level fewer on a real path); the comparison of v45 and v46 in the chip is
  inside the spread.

## 95. The 210 ALM: the stub fits do not measure what I said they did (2026-11-29, afternoon)

Two more fits, seed 1, to place the ALM v41-v46 added over v40 (4,121):

| fit (seed 1) | what is stubbed | ALM | ALUTs | registers |
|---|---|---|---|---|
| v41 | nothing | 4,459 | 5,919 | 5,588 |
| v41, B stubbed (`proto/attr43/b41.sv`: the decode's B outputs made illegal in all three copies, crrd as v40's) | B | 4,454 | 5,997 | 5,614 |
| v46 | nothing | 4,400 | | |
| v46, B stubbed at the decode and at the queue's read (`b46.sv`: x1's crl / mtc / bcc / mcf forced to 0) | B | 4,424 | 5,917 | 5,587 |

- Stubbing B removes **nothing measurable** from v41 (-5 ALM, +78 ALUTs) or from v46 (+24 ALM, against a seed spread
  of +/- 27). And v41 is +338 over v40, with B the only RTL difference outside the decode.
- So section 90's "B about 21, XER about 26 in the chip" does not stand: a stub that leaves 300 ALM of a 300-ALM change
  in place is not removing that change. Either the B logic still sees non-constant controls through a memory
  (the decode's fields reach the queue from pd2, which is written with the word into the I-cache's arrays: a stub
  that overrides the decode's outputs leaves the arrays' bits unknown to Quartus), or the cost is not where the stub
  cuts. I have not settled which. Section 90's numbers, and my report of them, are withdrawn as a measurement of B.
- What stands: v40 -> v41 is +338 ALM fitted (B alone, three field ports), v41 -> v43 -24 (B in today's shape, plus
  XER), v43 -> v45 -30 (the decode slimmed), v45 -> v46 -10 (inside the spread). B + XER as built cost about +230 to
  +260 over v40 in the chip. Against today's B (262) plus XER's part of A (inside A's 117), that is not shown to be
  bigger, and not shown to be smaller for B by itself.
- How to measure B properly next: stub it at the source of every copy of its controls, the I-cache's predecode bits
  included (force the fields at pd2's read, as section 84's FP stub forced them at the fetch queue's read in today's
  core), and check with a register count that the B registers (crl_q's users, ex_cbm, m1_cbm, the next-CR vector's
  inputs) are gone in the stubbed fit's netlist before trusting the ALM.

## 96. Group B measured with a stub that is checked to reach it (probeZ46c, seed 1)

- Why section 95's stubs removed nothing: the uop's fields loop. The head h is loaded from EX's register on an undo
  (ex <= h, h <= ex), keeps its own value, and makes the cracked step from itself (hs = h). With every outside source
  of crl / mtc / bcc / mcf constant, the h <-> ex pair still holds them and Quartus does not prove a register loop
  stays at zero. The decode's own register d had them "Stuck at GND"; h, ex, m1 ... did not.
- The stub (`proto/attr43/b46.sv`): B's decode outputs illegal in all three copies, and B's four fields forced to
  zero at every source of the head: x1 (the queue's read), EX's uop on the undo, the kept head, the cracked step.
  Checked in the synthesis report's "Registers Removed During Synthesis" before fitting: d.crl / mtc / bcc, h.crl /
  mtc / bcc, ex.crl / mtc / bcc, m1.mtc, m2.mtc, wb.mtc stuck at GND, m1_cbm / m2_cbm stuck at VCC, exq_b, cfb,
  cfw2_b lost fanout. Synthesis: v46 4,594 / 5,883 / 5,340, the stub 4,536 / 5,838 / 5,286 (ALM / ALUT / registers).
- Fitted, seed 1: v46 4,400 ALM, 5,822 ALUTs, 5,637 registers; the stub 4,308, 5,767, 5,644. **Group B in v43-v46's
  form is about 55 ALUTs and 58-92 ALM** (the ALM difference includes packing: ALMs unavailable 129 against 102),
  **against today's 262**: smaller by about 170-200. The stub's own probe: +0.005 / +0.114 ns.
- So of v46's +279 over v40 (seed 1), B is 58-92; the rest, about 190-220, is XER (v42, not yet measured by a checked
  stub), v44's coded head load (four copies of a 216-bit choice), and whatever else v41-v46 changed. Next to
  measure: XER with the same kind of stub (its oe / mtx fields forced at every source), then v44's load against v43's.
- The rule for every stub from here: force a field at every source of the register that holds it (the head's loop
  included), and check the removed-register list before the fit.

## 97. v47 (`proto/ipipe47`, `tb47.cpp`, `tools/sim47.sh`, `full47.sh`): group A's rest except multiply and divide (on v46)

- What is in: rlwnm, sraw / srawi with CA, cntlzw, extsb / extsh, each with its record form, and Rc on slw / srw (up
  to v46 the decode dropped that Rc and so did the model; both fixed). No field added to the uop: sx / sz on a uop
  that is not a load mark the extends (sz 0 / 1) and cntlzw (sz 2), and slow with sx marks sraw / srawi.
- The rotator takes its amount from y. rlwnm reads rB; rlwinm, rlwimi and srawi put their SH in y's low five bits
  through one 5-bit term in the head's y choice (`ot_y`), so no new 32-bit source goes into the forward.
- Classes against today's core, which forwards all of these from EX, priced on the replay traces (rigid count, % of
  the busy frame, Daytona 2 race / Sega Rally 2 start; `tools/price47.py`, `model/price47.txt`):
  - extsb / extsh: fast (the logical level passes x and the sign replaces it above the byte or half). 0 / 0.
  - rlwnm: the rotate's class. 0 / 0 (no consumer at distance 1 on either trace).
  - cntlzw: today's four-level tree, in the rotate's class. ROTF 0: +0.001 / 0.
  - sraw / srawi: late, on the shift's two steps with the sign shifted in (a fill bit, no level added). sraw 0 / 0;
    **srawi +0.065 / +0.071** (3,012 / 2,442 consumers delayed).
  - Total +0.066 / +0.071, inside section 5's "shift by register / cntlzw ... +0.30 / +0.13", which already counted
    srawi and cntlzw as late, so not a new cycle against the re-staging already taken; but it is a cycle against today's
    core for those 3,012 / 2,442 consumers. Held option, not built: srawi on the rotator (a right rotation with the
    sign under the inverted mask, as today's core does): +0.023 / +0.026 at ROTF 0, 0 at ROTF 1, about 40-60 ALM (a
    32-bit mask source and -SH in the decode, a second lost-bits mask). Held for a decision with these numbers; (2026-11-29) decided: declined; (2026-11-30) decided: srawi on the rotator (built in v58).
- sraw's CA is today's form, from the operand registers into XER's speculative copy; too deep for the next uop's
  carry-in in the same cycle, so a carry reader issued right behind takes it from ca_q in EX (`cin = ex_sca ? ca_q :
  ex_cin_q`, three registers in the LUT that already feeds the carry-in). Zero cycles.
- The late CR0 needs no later write: the shift's second step is made in M1 from M1's registers, so slw. / srw. / sraw.
  / srawi. get CR0 there (`m1_rv`) in the cycle add. does, with the same one-cycle wait for a reader behind. Zero
  cycles over v46; one LUT in front of M1's zero test. The first CR0 that really comes late will be mullw.'s.
- Size, Quartus 17 map, ALM / ALUT / registers, ROTF 0 (the chip's): v46 4,590 / 5,888 / 5,341; v47 4,652 / 6,008 /
  5,343; v47 with the piece taken out (`proto/attr43/a47.sv`, `tools/mka47.py`) 4,590 / 5,880 / 5,341: **+62 ALM in
  synthesis** (ROTF 1: +71). The stub's removed-register list differs from v46's only by m1_sgn (stuck at GND);
  ex_sca is removed at elaboration. With XER (v42, not yet measured) group A outside multiply / divide is at about
  today's 117. The in-chip figure comes with the probe (v47 against v46, the stub being v46's netlist).
- Bench (tb47): the model does every new op and the shifts' Rc; a new generator block (5 in 50) makes sraw by small
  and large amounts, srawi with addze and independent carry readers right behind, cntlzw of zero and small values,
  sign-set extends used at once, rlwnm with its amount just made, late record forms with every CR0 reader behind.
- v47's round: 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction.
  Over the 52: 164,325 sraw, 111,273 srawi, 92,027 cntlzw, 181,151 rlwnm, 104,416 extends, 239,489 late record forms,
  86,340 carry readers right behind sraw / srawi. RTL (COV47): a CR0 reader behind a late record form with the value
  changed in 36 runs; a carry reader behind sraw with the carry changed in 20; mfcr right behind one in 8 (thinnest).
- Planted, runs failing of 16: new LCR 12, SCA 4 (2 on the first bench), EXF 6 (4), CLZC 4 (only ROTF 0 runs can
  fail), RC 12; rerun CRRD 10, SO 12, HL 16, MTXCA 10, MCXFW 8, NX 16, M0 2, CWGO 1, TW 7.
- Elaborated in Quartus 17. Probed: section 98.

## 98. v47 in the chip (three seeds); v48: CR0's zero by cases

| fit | probe's own worst setup, slow 100 / -40 C (ns) | hold worst (ns) | nearest families |
|---|---|---|---|
| probeZ47 seed 1 | -0.143 / +0.074 | +0.155 | t_srq -> exc_tgt_q (4 levels); exc_q -> h_v (5 levels, 5.5 ns routing) |
| probeZ47 seed 2 | -0.287 / -0.141 | +0.123 | fsg_x -> op_xb (3 levels); hp -> hz_q (7 levels) +0.14 |
| probeZ47 seed 3 | -0.156 / -0.171 | +0.149 | **hp -> hz_q (7 levels) -0.16; m1_shc -> cr_q (7 levels) -0.08**; msr_q -> exc_tgt_q |

- 4,432 / 4,460 / 4,424 ALM, 5,906 ALUTs (v46: mean 4,373, 5,822 ALUTs on seed 1): **group A's rest is about +66
  ALM in the chip** (+84 ALUTs), the same as synthesis's +62 against a stub whose netlist is v46's. With today's 117
  for this part of A and XER still to measure, A's rest is inside the budget only if XER is under about 50.
- On the three-seed spread v47 misses everywhere by 0.07-0.29 ns. Two of the paths are structurally deep, which is
  where I work now (the rule: no chasing a seed's short worst path): hp -> hz_q (the head's number into the hazard,
  7 levels; on the lists since v43) and m1_shc -> cr_q (7 levels: v47's late CR0, the shift's second step in front
  of a 32-bit zero test).
- v48 (`proto/ipipe48`, bench tb47) for the second: CR0's zero by cases from M1's registers, the halves' zero tests in
  parallel with the step's choice (`m1_zh`, `m1_zl`, `m1_zq`; then shc / sdir / the sign pick), so the zero test no
  longer waits for the step. A check in simulation that it equals the value's own zero test at every record form;
  planted fault fails 2 of 16 by that check (ZL_BREAK, the halves exchanged; my first ZL_BREAK, sraw's fill left
  out, could not fail: the first step already fills the top half with the sign, so the !sign term is redundant).
  v48's round (tb47): 52 of 52, 12 of 12, 12 of 12, 16 of 16 D-eviction, 16 of 16 I-eviction; LCR 12, RC 12, SCA 4,
  CWGO 1, TW 7 of 16 failing. Elaborated. Probed: section 99.

## 99. v48 in the chip (61d5786, old CPU out, three seeds): closes on all three

| fit | probe's own worst setup, slow 100 / -40 C (ns) | hold worst (ns) | nearest families |
|---|---|---|---|
| probeZ48 seed 1 | **+0.096 / +0.126** | +0.164 | exc_q -> il_pg (4 levels) +0.10; fs_x -> op_xb (2 levels) +0.14 |
| probeZ48 seed 2 | **+0.001 / +0.133** | +0.163 | run_e -> wb_dq4 (4 levels) +0.00; m2_word -> op_yb +0.05; m2_h4 -> run_e (6 levels) +0.09 |
| probeZ48 seed 3 | **+0.018 / +0.279** | +0.061 | exc_q -> pf_pg / pf_pa (4 levels) +0.02 |

- 4,448 / 4,470 / 4,449 ALM (v47: 4,432 / 4,460 / 4,424; inside the spread). No path of the probe fails on any seed at
  any corner; hold positive everywhere (thinnest +0.061 at fast -40 C, seed 3).
- The two deep paths of section 98: m1_shc -> cr_q is gone from the lists (v48's change); hp -> hz_q (7 levels) is
  not under 0.45 on any seed this time, so it was the spread there, but it stays a 7-level path to watch.
- The margin is thin (+0.001 to +0.096 at slow 100 C): the first version since v40 to close three seeds out of
  three, carrying B, XER and group A's rest. It says nothing yet about multiply / divide, C, F, D or the FP issue,
  each of which adds area to a chip whose spread is +/- 0.4 ns.

## 100. XER measured with a checked stub (probeZ48x, seed 1)

- The stub (`proto/attr43/x48.sv`): oe and mtx zero in all three decode copies, mcrxr and mfxer illegal, oe / mtx /
  mcrxr's mcf forced to zero at every source of the head (x1, the undo, the keep, the step), and the loop so_q ->
  m1_xv ... wb_xv -> c_so -> so_q cut (only CA left in the speculative and committed copies). Removed-register check
  in synthesis: so_q, ov_q, c_so, c_ov, c_cnt stuck at GND, cnt_q never read, h.mtx / ex.mtx stuck with h.oe / ex.oe
  merged into them. Synthesis (ROTF default): v48 4,682 / 6,043 / 5,343, the stub 4,570 / 5,945 / 5,309.
- Fitted, seed 1: v48 4,448 ALM / 5,921 ALUTs / 5,645 registers; the stub 4,420 / 5,864 / 5,540. **XER is about 29
  ALM, 57 ALUTs and 105 registers in the chip** (112 ALM in synthesis: the map over-counts small pieces).
- Group A outside multiply / divide is then XER about 29 + v47's piece about 66 = **about 95 against today's 117**.

## 101. v49 (`proto/ipipe49`, `tb49.cpp`, `tools/sim49.sh`, `full49.sh`): multiply and divide (on v48)

- What is in: mulli, mullw, mulhw, mulhwu, divw, divwu, their record forms, and mullwo, divwo, divwuo (OV, SO sticky, as
  v42's OE forms). mulhw / mulhwu with the OE bit run as plain mulhw / mulhwu, as today's decode has them. Divide by zero
  and 0x80000000 / -1 give today's results (ppc_muldiv.sv, D-17): divw by zero 0 for a non-negative dividend and -1 for
  a negative one, 0x80000000 / -1 gives -1, divwu by zero 0, each with OV.
- Today's counts, read off ppc_muldiv.sv / ppc_core.sv (EX holds on md_wait = ex_is_md && !md_ready) and measured on
  ppc_muldiv alone (Verilator, start to done): a multiply is done in its third EX cycle, a divide in its 36th, a divide
  by zero or 0x80000000 / -1 in its fourth; the result goes out with EX's result, so a dependent enters EX the cycle
  after. v49's measured with a directed loop (`tblat.cpp`, `tools/lat49.sh`, ROTF 0; iteration of a 7-uop loop, the
  add / add baseline 7 cycles; `logs/lat49.txt`):

| op | today: in EX (held) | today: dependent / independent uop behind | v49: dependent, loop (+ over the add) | v49: independent, loop |
|---|---|---|---|---|
| mullw, mulli, mulhw | 3 (2) | +2 / +2 | 9 (+2): from M2, as today | 7 (+0) |
| mullw. then mfcr; mullwo then mfxer | 3 (2) | +2 | 9 (+2): serializes until M2 | |
| divw | 36 (35) | +35 / +35 | 42 (+35) | 41 (+34); 40 (+33) with the dependent third |
| divw. then mfcr | 36 (35) | +35 | 42 (+35): serializes until WB | |
| divw by zero | 4 (3) | +3 / +3 | 10 (+3): quotient in its M2 cycle, no hold | 7 (+0) |
| divw then divwu | 72 (70) | +70 | 77 (+70) | |

  Nothing is slower to its dependents or blocks longer than today; the plain multiplies and divides block less.
- Price on the replay traces (`tools/price49.py`, `model/price49.txt`; rigid, % of the busy frame, Daytona 2 race /
  Sega Rally 2 start): multiply -0.066 / -0.610 (two held cycles gone a multiply, dependents at distance 1-2 charged);
  divide -0.002 / -0.055 (the uops behind going ahead, the taken-back third charged); together **-0.068 / -0.665**.
  The traces: mulli 3,058 / 9,666, mullw 693 / 10,170, mullw. 6 / 57, mulhw(u) 0 / 228, divw(u) 633 / 4,080, divw.
  33 / 0, no OE forms. Serializing the record forms gives up 12 / 114 cycles they could have gained.
- Not built, the fallback if the fit says M1's sum does not close: the product summed into a 64-bit register in M2 and
  the word chosen into WB (class 3, section 75's first plan). A dependent at distance 1-2 then waits a cycle more than
  today: still -0.029 / -0.513 against today, but +0.037 / +0.097 against the form built, and slower than today for
  those dependents, so held for a decision if it comes to that.
- The multiply: today's 33 x 33 signed product on the DSPs, fed from EX's rotate / compare operand copies through the
  uop's own field as a gate (today's note: so the fitter cannot pack the operand registers into the DSPs' inputs). The
  product register is M1's (`m1_pp`, at the DSP outputs: the partial products), summed in M1 and the word chosen as an
  AND-OR into M2's register (a multiply's own EX value is zero). mullwo's high word goes to M2 in m2_y (unused by a
  multiply) and OV is made there. Uop fields: md (1 multiply, 2 divide; sz picks the word / the sign), lrc / loe (the
  record / OE form, made late; rc / oe stay zero): four bits, the queue's MLAB 220 bits.
- The divide: today's divider, the divide half of ppc_muldiv.sv copied into the prototype's file as `ipdiv`, logic
  unchanged (the ports only: the start is the caller's, the sign an input, its busy / last-cycle / quotient / special
  flag given out). Started as the divide leaves EX. In M2, if the divider has finished (res_q) or finishes in this cycle
  (the special cases), the quotient goes into WB's register with the uop; otherwise the hold falls as for a lookup that
  is not good (`m2_dw`), the uop issued then is taken back, and the divide waits in WB (S_DIV) until the divider's last
  cycle, whose quotient (d_res) goes into wb_res as the hold rises. A second divide is not issued while one is in EX
  or M1 (`hz_dv_*`), so the divider is never started under one that owns it.
- Kills: a multiply in flight has no state outside the pipeline's registers. A killed divide leaves the divider running
  unread and the next divide starts it again (today's divider restarts on start); today's core lets the killed one
  finish and holds the next (md_drop), here nothing waits. Divides went into the external interrupt's and the
  decrementer's handlers (SRR0 / SRR0) so that one follows a killed one with other operands.
- Record and OE forms serialize: slot 0 a serializer (`s_ser`), nothing issues behind it while it is not ready by its
  class (a multiply in M2, a divide in WB). So the late CR0 (from M2's or WB's register) and OV / SO are written with no
  younger writer in flight, and the reader issued in that very cycle takes CR0 from crl2_q (ex_cfw2 / cfw2_b, as behind a
  record form in M1). That is today's timing exactly: today the next instruction enters EX when the multiply or divide
  leaves, and takes CR0 from MEM.
- Size, Quartus 17 map, ROTF default (ALM / ALUT / registers / DSP): v48 4,682 / 6,043 / 5,343 / 0; **v49 4,901 /
  6,455 / 5,637 / 3** (two "two independent 18x18", one "sum of two 18x18"; the divider's entity 249 ALUTs, 204
  registers); the stub `proto/attr43/m49.sv` (`tools/mkm49.py`: the decode arms out in all three copies, md / lrc /
  loe forced to zero at x1, EX's uop on the undo, the kept head and the cracked step) 4,716 / 6,018 / 5,343 / 0.
  Removed-register check on the stub: d / h / ex / m1 / m2 / wb .md, .lrc, .loe stuck at GND or merged into them,
  s_ser stuck at GND, m1_pp lost fanout, every register of ipdiv:u_dv gone (stuck or lost fanout); registers 5,343 and
  memory ALUTs 483 are v48's exactly (v49 487: the queue's four bits). So **multiply and divide are +219 ALM over v48
  (+185 over the stub; the stub's ALUTs 25 under v48's and its ALM 34 over, map noise), 3 DSP, against today's 259 ALM,
  3 DSP**. The fit says what it is in the chip.
- Timing to watch in the fit: M1's DSP outputs -> the 66-bit sum -> one LUT -> m2_res (and -> m2_y); the divider's
  d_q -> negate -> two LUTs -> wb_res (S_DIV's last cycle; today's had it into d_res_q); m2_dw into run_n and the undo
  (from the divider's registers); x1.md into hz_q, beside hp -> hz_q (7 levels, on the watch list).
- Bench (tb49): the model does every new op; a new generator block (12 in 50) makes multiplies and divides with operands
  near the edges, divides by zero and 0x80000000 / -1 with the quotient used at once, uses at once, one or two later and
  as store data, two divides close together, record forms with every CR0 reader behind, OE forms with every SO / OV
  reader behind, a load / store / branch right ahead (kills), a branch that turns each time round over a record form
  onto a CR0 reader (its wrong path), chains.
- The first bench missed two of the new cases: LKV (a killed record form's late CR0 written) and DCL (a quotient taken
  from M2) passed 16 of 16. DCL needs a special case's -1 used at once (its 0 is M2's own 0); LKV a record form on a
  wrong path with a CR0 reader on the right one, which a loop's learned branch does not give. Both patterns added.
- v49's round: 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction. Over
  the 52 (model): mullw 163,220, mulhw 102,582, mulhwu 103,882, mulli 60,125, divw 276,100, divwu 260,467, by zero
  99,030 (40 runs), 0x80000000 / -1 6,932 (10 runs), OE forms 124,543 (OV set 26,616 in 32 runs), record forms 345,754,
  CR0 readers right behind one 116,461. RTL (COV49, runs of 52 where not zero): a product from M2 48; a store's data
  from it late 8 (thinnest); a divide waiting 52; a quotient made in M2's cycle 43; made before M2 22; a divide killed
  in flight 48; a multiply killed 45; a divide held behind a divide 28; one taken back 29; a CR0 reader issued as a late
  CR0 is written, the value changed, 46 (behind a divide's, from WB, 32); a late OV set 32; a divide started over a killed one's divider 44; a
  divide in EX in a flush's cycle 50; an SO reader as a divide's OV is written 18.
- Planted, runs failing of 16: SER (no serialization) 12; DVS (a divide issued behind one in flight) 4, all by the
  check that a divide in M2 never meets its divider's first cycle; LCF (the late CR0 not forwarded) 10; LKV 14; KDV
  (today's rule, no start while the divider runs) 16; MCL (the product from M1) 14; DCL 8; LOV (mullwo's OV without the
  high word) 8; DSP (a quotient made in M2's cycle taken from the register) 12; XSO (the late OV not written
  speculatively) 4; rerun LCR 10, SO 14, HL 16, CWGO 2, TW 8.
- Elaborated in Quartus 17. Probed: section 102.

Bench pass v49 (2026-11-29): `proto/ipipe49/ipipe.sv` (multiply and divide on v48) on `proto/ipipe49/tb49.cpp`, `tools/full49.sh 49`: 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction; Quartus 17 analysis and elaboration successful.

## 102. v49 in the chip (three seeds) and its stub: the multiply as built fails by 3.3-3.9 ns and is over budget

| fit | probe's own worst setup, slow 100 / -40 C (ns) | failing endpoints | ALM | ALUTs | registers |
|---|---|---|---|---|---|
| probeZ49 seed 1 | -3.926 / -4.156 | 1,464 / 1,021 | 4,816 | 6,552 | 5,863 |
| probeZ49 seed 2 | -3.396 / -3.679 | 1,038 / 769 | 4,835 | 6,552 | 5,890 |
| probeZ49 seed 3 | -3.304 / -3.677 | 1,208 / 963 | 4,816 | 6,552 | 5,847 |
| probeZ49m (stub) seed 1 | +0.296 / +0.313 (hold -0.078 at slow -40 C) | 0 | 4,444 | 5,956 | 5,659 |

- The worst family on all three seeds is ex.md -> m1_pp: 3 levels, 6.3-6.9 ns of cells. The operands reach the DSPs
  through a gate (the uop's own field, kept from today's note so the fitter cannot pack the operand registers into
  the DSPs' inputs), so the DSPs' input registers are empty and the whole 18 x 18 multiply sits in EX's cycle. The
  next families (op_xb -> m1_res, hr_b / h.rot -> op_yb, op_yb -> crl_q: 4-7 levels with 6-7 ns of routing) are the
  operand registers pulled toward the DSP column.
- Area: **multiply and divide are about 372 ALM (596 ALUTs, 204 registers) in the chip against today's 259**: over.
  Synthesis had said +219 (map noise again on small pieces, in the other direction this time).
- So v49's form is neither closed nor within budget. What it needs, not built: the DSPs registered at both ends (an
  operand copy loaded at issue with nothing after it, so that it can go into the DSP's input registers; today's
  "gate" note is for today's core, where EX's operand registers feed the ALU too); then the multiply sits between
  the DSP's own registers. For the area, the divider's and the 66-bit sum's shares are to be measured before a
  smaller form is chosen. The bench results stand; the form changes.

## 103. v50 (`proto/ipipe50`, `tb50.cpp`, `tools/sim50.sh`, `full50.sh`, `lat50.sh`, `price50.py`): group C as today's core has it (on v49)

- What is in, and only that (strings and eciwx / ecowx are not in today's core and are not built): lwbrx, lhbrx, stwbrx,
  sthbrx; lwarx / stwcx.; dcbt, dcbtst, dcbst, dcbf, dcbi (in user mode the privileged program exception, SRR1[13]), dcbz
  (to a W or I page with MSR[DR] the alignment exception), icbi; the alignment exception (0x600) for lwarx / stwcx. and
  lmw / stmw not word-aligned and for dcbz to W / I, DSISR and DAR as today's core sets them (table 4-14 from the word's
  bits; lmw / stmw DAR = EA + 4, today's, citing 4.5.6.2).
- dcbi's privilege check is in section 84's group D (187), not C; it came with dcbi's decode here (d2 reads MSR[PR]:
  every MSR change refetches) and is inside v50's figure.
- No field added to the uop: on a load or a store, srn's four bits (mtsr's segment number, read by no other uop) carry
  group C's marks: [0] byte-reversed, [1] lwarx / stwcx., [3:2] the cache op (loads: 1 touch, 2 dcbst, 3 dcbf; stores:
  1 dcbz, 2 dcbi); icbi is a uop that is neither, srn[2]. Everything reads them through six functions (u_rv, u_lr,
  u_sc, u_cb, u_ic, u_pv). The queue's MLAB stays 220 bits.
- Byte-reversed loads: class 2, as lwz (today's core has them at lwz's latency, LU2_AL). M1's byte selects now choose
  byte 0 and byte 1 from any byte of the way's word and the upper half from bits 31:16 or {7:0, 15:8}; a byte load's
  byte 1 is zeroed in M2's gate (a gate a byte, as the load's gate was: no level) instead of in M1. WB's paths (the wrong
  way's fix, the replay, the fill's word, the store log's merge) align as v49 and a byte-reversed load leaving them takes
  one more held cycle, S_BRV, which reverses wb_res. The first form put the reverse into all ten aligners of those
  paths: 108 ALM in synthesis for a case that is 114 loads a frame on Daytona 2 (today's data waits of lwbrx / lhbrx)
  and none on Sega Rally 2.
- Byte-reversed stores: the lane select (sdal) has the reverse as two more choices on lanes 0-2 (lane 3's byte is the
  byte store's), in both places a store's lanes are made (M1 -> M2, and the retake of late data at M2 -> WB). The data
  is taken late as any store's.
- The reservation: a flag, speculative (res_s, written as lwarx / stwcx. leave EX; stwcx. reads it in EX) and committed
  (c_res, at WB; res_s goes back to it on a flush), as XER's bits. Set by lwarx, cleared by stwcx. whether it stores or
  not, by nothing else (today's res_q). stwcx.'s CR0 = {0, 0, reservation, SO} is a compare's field (cmp on the store
  uop, field 0), made in EX and forwarded from crl_q to a reader right behind; without the reservation the uop leaves EX
  with its store dropped (no lookup, no translation, no store), as today's st_ok. The snoop (group F) will hook up as
  today's res_kill / rv_kill: the lwarx's physical line (its page from the micro-TLB entry it hit, carried to WB) kept
  beside c_res, and a snooped write to that line clearing both copies. Nothing reads the line before then, so it is not
  built.
- The alignment exception: lwarx / stwcx. / lmw / stmw's from M1's EA bits into a register (m2_alg) that takes the
  lookup's place and faults in M2 as the other exceptions; dcbz's in WB once its lookup is good and its page is
  translated (DSI and the TLB misses first, as in today's core, where the replay finds the WIMG on its refetch), the
  same way as a translation fault. DSISR from fields WB carries anyway (rD / rS from wb_rd, rA from bi, the form's seven
  bits from srn / ld), DAR from one adder shared with the DSI's.
- Page attributes for dcbz and the touch rule: each micro-TLB entry, each DBAT and the prepared tlbld entry carry W | I
  and W | I | G (real mode: WIMG 0011, as today's d_wimg_x). A touch is nothing for W / I / G, or when its translation
  faults (today's tnop: a TLB miss included); HID0's enables and locks are group F.
- The cache ops in WB, on what is built: dcbst / dcbf / dcbi of a line that is there take v16's line-thrown-out path
  (S_EA .. S_EI), by kind: dcbf copies a modified line out and clears the tag, dcbst copies it and keeps the tag (the
  line clean), dcbi clears the tag without a copy; of a line that is not there they do nothing. A touch that misses
  starts the fill and WB does not wait for its word (S_FW leaves at once, the rest streams as after a miss's word).
  dcbz takes the fill's path with zeros (dfl_z: no first-word wait, nothing read), the line dirty from S_FS; a line that
  is there is zeroed in its own way with nothing cast out, a miss casts a modified victim out first. icbi writes the
  four tags of its set (EA[20-26], not translated) through the I-cache's tag port in a cycle the fill does not start
  (S_IC), one write for the four ways.
- A real bug found by the bench (seed 20, set 0): dcbf of a line whose dcbz zeros were still streaming copied it out
  before its last word, and memory got the old word back. A line is now thrown out on a cache op only with the fill unit
  free, as the bench's request always was (EVF_BREAK puts the old form back).
- A wrong turn of my own: the bench's model at first wrote no register for group C's loads (its early return skipped the
  common tail), and the first failure looked like a byte-reverse bug; the model's word watch (`argv[11]` in tb50) showed
  memory never had the value.
- Classes and blocking against today's core, measured on v50 with a directed loop (`tblat.cpp`, `tools/lat50.sh`, ROTF 0,
  a 7-uop loop, the add / add baseline 7 cycles; the line and its page brought in before the loop; `logs/lat50.txt`), and
  today's read off ppc_core.sv / ppc_dcache.sv (desk):

| op (loop) | v50: cycles (+ over the add) | today's core |
|---|---|---|
| lwz, its dependent | 9 (+2) | lwz's |
| lwbrx / lhbrx / lwarx, its dependent | 9 (+2), class 2 | as lwz (LU2_AL; lwarx a plain load but for RPX) |
| lwz, stw / stwbrx of it at once | 7 (+0), data taken late | as stw |
| cmpwi, beq / lwarx, stwcx., bne | 7 (+0) / 7 (+0): CR0 in EX, forwarded | CR0 in EX (cr_n) |
| dcbt of a line that is there | 7 (+0) | 0 (an answer at the lookup) |
| dcbf (clean) then dcbt (a miss: the fill) | 48 (+41; the dcbf waits for the touch's fill to end) | posted; the next cache op waits for quiet (the fill) |
| dcbz of a line that is there | 26 (+19) | answered once quiet, ZU's eight writes behind (the next waits for them) |
| dcbst of a clean line that is there | 21 (+14) | answered once quiet, nothing to do |
| dcbi of a line that is not there | 15 (+8) | answered once quiet |
| stw, dcbf of the modified line | 65 (+58; the store misses again and dcbf waits for its fill) | quiet after the store buffer; the copy and the write-back behind (the next store waits for them) |
| stw, dcbst of the modified line | 30 (+23) | as dcbf, the line kept |
| icbi | 11 (+4) | MEM held until icbi_ack (the fetch idle; two writes with ISB) |
- None of the cache-block ops is in either replay trace (busy frames: Daytona 2 race lwbrx 7,206, stwbrx 23,194; Sega
  Rally 2 start lwbrx 150, stwbrx 3,828; no lwarx, stwcx., dcb*, icbi), so their held cycles price at 0 / 0 on the traces.
  The byte-reversed loads cost a cycle only where they leave WB's paths (S_BRV): 114 / 0 such loads a frame (today's data
  waits of lwbrx / lhbrx, `tools/price50.py`, `model/price50.txt`): +0.0016 % / 0 of the busy frame. For the record, class 3
  (D-93's option 2 for them) would have been +0.062 % / 0 (4,414 / 0 readers at distance 1-3) for the same area as class 2
  in synthesis (5,075 against 5,070 for the two forms without WB's paths): not taken.
- Held for a decision:
  1. The cache-block ops hold the pipeline for their work (the table: +8 to +58 cycles a loop), where today's core
     answers them at the lookup once its D-cache is quiet and does the work behind. Price on the traces 0 / 0. A
     zero-cycle form would need the miss machinery to run without the hold (its own read slots on the arrays, a queue
     for the request): not designed, and not inside group C's 203.
  2. S_BRV: one cycle on WB's paths for a byte-reversed load (+0.0016 % / 0), against the reverse in WB's ten aligners
     (zero cycles, 108 ALM in synthesis; kept behind the define BRV_WB10).
- Size, Quartus 17 map, ROTF default (ALM / ALUT / registers / DSP; `tools/pmap.sh`, `logs/pm_final.txt`):

| build | ALM | ALUT | registers |
|---|---|---|---|
| v49 | 4,901 | 6,455 | 5,637 |
| v50 | 5,077 | 6,783 | 5,693 |
| the stub `proto/attr43/c50.sv` (`tools/mkc50.py`) | 4,858 | 6,409 | 5,637 |
| v50 with BRV_WB10 | 5,137 | 6,780 | 5,691 |

  So **group C is +176 ALM over v49 and +219 over its stub, against today's 203** (+328 / +374 ALUTs, +56 registers, no
  DSP, the same M10Ks: the two DTLB arrays read 62 bits for 59, inside the two blocks each already takes). The stub has
  v49's registers exactly (5,637) and its removed-register list differs from v49's only by group C's own (dfl_z, zh_q,
  tw_all, m2_alg, ev_k's three states, all stuck or without fanout; `tools/rmreg.py`); its ALM estimate is 43 under v49's
  and its ALUTs 46 under, the map's noise on a netlist that is v49's (section 101's stub came out 34 over v48's). Which
  of the two baselines the chip agrees with is for the fit to say; on the stub's, group C is 16 over.
- The stub: v50 adds no field, so it forces no field at the head's sources: the six functions are constant zero there,
  which makes every use of a mark at every stage constant (srn stays live for mtsr, as in v49); the decode arms go in
  all three copies; and what does not hang off a mark goes by hand (lmw / stmw's alignment test, the cause-11 arms of
  the vector, DSISR and DAR's adder, S_IC and S_BRV in the state type, M1's select codes and M2's byte-1 gate put back
  to v49's form, the touch's own predicted-way register).
- Per piece, each taken out alone (maps on the way; earlier forms where said): the byte reverse 166 in its first form
  (the ten aligners: 108 of it) and 58 without WB's paths, S_BRV's swap on top of that; the cache ops with icbi 75 (icbi alone 13, the page attributes
  for dcbz and the touch rule 21); the reservation 17; the alignment exception 58 before DSISR / DAR were made from
  fields WB has anyway (no field carried to WB for them) and DAR's adder was shared with the DSI's (that alone -16); the decode arms 20. The store's
  reverse after the lane select, in WB's register, measured 5 under the lane-select form (not taken: inside the noise).
- Bench (tb50): the model does every op as the 603e manual and today's core have it (above), including the reservation's
  rules, the alignment exception with DSISR / DAR (read back by its handler at 0x600, so every value is checked), dcbi
  in user mode (SRR1[13], read back by the program exception's handler), and dcbi's discard from the RTL's memory image
  (`dbg_ci`, Verilator only). The DTLB miss's handler makes pages I (EA bits 16, 17) or W (18, 19), DBAT0 is now and then
  I or W; the decrementer's body moved to 0x800 to give 0x600 to the alignment handler; the external interrupt's handler
  now touches a line in real mode and does icbi of the line it returns to. A group C block (10 in 50) has byte-reversed
  loads (behind a store to their word too), byte-reversed stores of a value just loaded, lwarx / stwcx. pairs, lone and
  repeated stwcx., the misaligned forms, the killed reservation (stwcx.; misaligned lwarx; stwcx.), dcbz then reads /
  stores, dcbz through W / I pages, stores then dcbst / dcbf / dcbi, dcbz then dcbX at once at dcbz's own word, touches
  (of a line, of anywhere, after dcbf, of a W / I page), icbi, dcbi in user mode; the v38 block's lmw / stmw are now and
  then misaligned. `tools/dbg50.sh` runs one seed with its whole output (the last 400 retirements on a value's failure,
  and a model word watch with argv[11]); `tools/cov50.py` sums COV50 / COV6.
- The bench needed four rounds before every new planted fault could fail on the round's 16 runs: a seed runs a small part
  of its program, and ALG (lmw / stmw), DZW, EVF, ICB, TWG first passed 16 of 16 for want of their case on seeds 1-8
  (counted: none of the case ran). The patterns above came from that.
- v50's round (final tb50): 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16
  I-eviction; BRV_WB10 16 of 16. Over the 52 (RTL, COV50, runs not zero): a byte-reversed load's value from M2 12, through
  WB's paths (S_BRV) 36, a byte-reversed store's data taken late 36; stwcx. right behind lwarx 14, with an lwarx still in
  flight 26, without the reservation 48, a CR0 reader right behind stwcx. 30, the reservation restored by a flush and
  changed 44; alignment: lwarx / stwcx. 50, lmw / stmw 48, dcbz to W / I 49; dcbz of a resident line 35, allocating 28,
  casting a modified victim out 6 (15 times: thinnest); dcbf / dcbst / dcbi of a modified line 33 / 30 / 29; a touch's
  fill 8, of W / I / G 50, faulting 9; icbi 52, icbi waiting for a fill's tag write 5 (5 times); dcbi in user mode 24.
- Planted, runs failing of 16: ALG (lmw / stmw not caught) 14; B1Z (byte 1 of a byte load not zeroed) 8; BRL (lhbrx's
  byte 1) 9; BRX (S_BRV off) 12; BRS (sthbrx's lanes) 6; BRF (the retaken data not reversed) 2; RSV (stwcx. reads the
  committed flag) 10; RSF (the flag not restored on a flush) 14; STF (a failed stwcx. stores) 4; SCX (stwcx.'s CR0 not
  forwarded) 2; DSR (DAR without + 4) 14; DZW (dcbz to W / I zeroes) 15; DZ (dcbz fills from memory) 3; DZH (dcbz of a
  resident line in the victim's way) 10; DZD (dcbz's line left clean) 0, 4 of 52 on 26 seeds; CBI (dcbi copies out) 9;
  EVF (no wait for the fill unit) 1, 3 of 52; TCH (a touch's fault taken) 2; TWG (the touch rule off) 16, by the check;
  ICB (icbi clears one way) 16, by the check; PRV (dcbi's privilege off) 6; rerun SER 16, LCR 8, HL 16, TW 16 (I-eviction).
  CWGO (D-eviction): 0 of 16 on this bench (1-3 of 16 before), 1 of 52 on 52 seeds: weak as it always was.
- Elaborated in Quartus 17 (`logs/elab50.txt`). Not fitted.

Bench pass v50 (2026-11-29): `proto/ipipe50/ipipe.sv` (group C on v49) on the final `proto/ipipe50/tb50.cpp`, `tools/full50.sh 50`: 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction (`logs/full50.txt`, `logs/sim_v50*.txt`); Quartus 17 analysis and elaboration successful (`logs/elab50.txt`).

- (2026-11-30) decided: the cache-block instructions hold the pipeline (+8 to +58 cycles each, 0 % on the traces); for
  later: a zero-cycle form if area allows. (2026-11-30) decided: S_BRV's one cycle on WB's slow path for byte-reversed
  loads (+0.0016 %); BRV_WB10 not taken. No RTL change for either; v57's forms stand.
- v50 is not fitted yet. Held for a decision (section 103): the cache-block instructions hold the pipeline for their
  work (0 / 0 % on the traces, +8 to +58 cycles a loop against today's answer-at-lookup); S_BRV costs +0.0016 % / 0,
  its zero-cycle form (BRV_WB10, +60 ALM in synthesis) would put group C further over today's 203 (+176 over v49,
  +219 over its stub, in synthesis: the fit decides).

Bench pass v51 (2026-11-29): `proto/ipipe51/ipipe.sv` (the multiply between the DSPs' own registers, on v50) on `proto/ipipe51/tb51.cpp`, `tools/full51.sh 51`: 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction (`logs/full51_r1.txt`, `logs/sim_v51*.txt`); cycle counts equal to v50's on six seeds (`logs/sim_cyc50.txt`, `logs/sim_cyc51.txt`); latency loops equal to v49's (`logs/lat51.txt`); planted faults MPS and MSX (new) and the multiply / divide set all fail; Quartus 17 analysis and elaboration successful (`logs/elab51.txt`).

## 104. v51 (`proto/ipipe51`, `tb51.cpp`, `tools/sim51.sh`, `full51.sh`, `lat51.sh`): the multiply between the DSPs' own registers (on v50)

- Why: v49's multiply fails 140 by 3.3-3.9 ns in the chip (section 102): its operands reached the DSPs through a gate
  (the uop's own field, from today's note), so the DSPs' input registers were empty and the whole 33 x 33 multiply sat
  in EX's cycle.
- What changes: the operands get copies of their own, loaded at issue from the operand choice (nx_x / nx_y, as EX's
  operand registers are) with nothing after them, so they can be the DSPs' input registers; the products go straight
  into M1's registers, the DSPs' output registers. The 33 x 33 product is four 18 x 18 ones of the halves (x = xh * 2^16
  + xl, xh 17 bits signed by the multiply's kind, its sign bit made at issue so that it is a register too): xl * yl,
  xh * yl + xl * yh (a DSP's sum of two), xh * yh; summed in M1 into 64 bits and the word chosen into M2's register as
  v49 did. Each input register is one DSP's (dont_merge: the two copies of xl and of yl are not shared). No cycle added:
  the product is in M1's registers at the same edge as before. v49's gates (mxg / myg), its operand muxes (mma / mmb)
  and its m1_pp register are gone; the sum is now combinational in M1 (m1_pp a wire), as the v49 sum after the DSPs was.
- Behaviour: cycle for cycle v50's. Six seeds of v50 and v51 on the same bench retire 400,000 uops in the same cycle
  counts (4,747,941 / 3,565,848 / 2,531,785 / 4,976,768 / 1,581,403 / 1,395,137). Latency loops (`tools/lat51.sh`):
  mullw / mulli / mulhw / mulhwu / mullw. / mullwo with a dependent reader 9 cycles, independent 7, a product stored 7,
  against v49's 9 / 7 / 7: zero added cycles.
- Bench (`tools/full51.sh 51`): 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of
  16 I-eviction. Coverage (cov49 / cov50) as v50's: mullw 103,982 in 52 runs, mulhw 56,943 in 44, mulhwu 46,002 in 50,
  mulli 24,728 in 36, divw 1,287,582 in 52, divwu 138,546 in 52, record forms 170,216 in 52.
- Planted faults (failing runs of 16): SER 16, DVS 2 (both by the divider's assertion), LCF 14, LKV 13, KDV 16, MCL 14,
  DCL 6, LOV 4, DSP 8, XSO 6, LCR 8, HL 16 (assertion), TW 16 (I-eviction); new: MPS 10 (the middle sum's sign not
  extended), MSX 10 (the high halves' sign made for mulhwu too). CWGO 0 of 16 as in v50 (it fails only on 52-run
  checks).
- Size, Quartus 17 map (ALM / ALUT / registers / DSP): v50 5,077 / 6,783 / 5,693 / 3; **v51 5,020 / 6,708 / 5,868 / 3**
  (two "two independent 18x18", one "sum of two 18x18"). Stubs from v51: `proto/attr43/m51.sv` (`tools/mkm51.py`,
  multiply and divide out, as mkm49) 4,879 / 6,321 / 5,399; `proto/attr43/d51.sv` (`tools/mkd51.py`, the divide alone
  out: md's high bit forced to zero at every source, ipdiv:u_dv gone) 4,838 / 6,423 / 5,656; `obj/p51_nosum.sv` (m1_pp
  = xl * yl alone) 4,976 / 6,643 / 5,695.
  - Multiply and divide, map: v51 141 ALM (387 ALUTs, 469 registers) against v50's 198 (462, 294).
  - The divider (v51 - d51): 285 ALUTs, 212 registers (its entity 247 / 204): the largest piece.
  - The multiply (d51 - m51): 102 ALUTs, 257 registers; of the registers about 240 are the operand copies (136, after
    the stuck bits) and the DSPs' output registers, which the fitter should put into the DSPs (the map does not pack
    DSP registers: none in "Registers Packed Into Inferred Megafunctions").
  - The 64-bit sum (v51 - p51nosum): 65 ALUTs (the 173 registers are the two DSPs that lose their fanout with it).
  - The ALM estimates do not add up (d51 41 under m51 with more logic): map noise on small pieces, about +-40.
- Not decided here: a smaller divider form (it must keep today's cycles, D-48) waits for the chip's numbers; the map
  cannot settle a 376 ALM group budget when it reads 185 for what the chip says is 372.

Bench pass v52 (2026-11-29): `proto/ipipe52/ipipe.sv` (three of v51's fitted paths shortened, on v51) on `proto/ipipe52/tb52.cpp`, `tools/full52.sh 52`: 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction (`logs/full52_r1.txt`, `logs/sim_v52*.txt`); every one of the 108 runs retires in v51's cycle count; latency loops, all 34 patterns, equal to v51's (`logs/lat51a.txt`, `logs/lat52.txt`); planted faults SPM, DWQ, WBP (new) and the multiply / divide set all fail; Quartus 17 analysis and elaboration successful (`logs/elab52.txt`).

## 105. v51 in the chip (seed 1, with both stubs); v52: three of its paths shortened (on v51)

| fit (140 MHz, dual, release, seed 1) | probe's own worst setup, slow 100 / -40 C (ns) | failing endpoints | hold worst (ns) | probe ALM | ALUTs | registers |
|---|---|---|---|---|---|---|
| probeZ51 (v51) | -0.698 / -0.556 | 22 / 24 | +0.064 | 4,975 | 6,725 | 6,005 |
| probeZ51m (v51, multiply and divide out) | -0.164 / -0.010 | 5 / 2 | +0.163 | 4,582 | 6,235 | 5,743 |
| probeZ50c (v50, group C out: v49's netlist) | -3.580 / -3.529 | 1,289 / 1,011 | +0.161 | 4,792 | 6,563 | 5,855 |

- The DSPs' registers are packed, both ends: every operand copy's live bit (16-18 of each of the eight) is a DSP input
  register, and all of m1_pll / m1_pmd / m1_phh (34 / 37 / 32 bits) are DSP output registers (two "two independent
  18x18", one "sum of two 18x18"). Inside the DSPs +3.98 ns. v49's ex.md -> m1_pp (-3.2 to -3.9) is gone.
- The multiply's own paths (`tools/pz51.tcl`, slow 100 / -40 C): DSP outputs -> the 64-bit sum -> m2_res +0.464 /
  +0.276, -> m2_y +1.056 / +0.804; issue -> the DSP inputs (hr_a -> the register file -> nx_x -> mp_a3) -0.029 /
  +0.395, 5.2 ns of it routing to the DSP column. The divider: d_cnt -> fin_now -> dv_end -> run_c -0.113 / -0.106;
  the quotient -> wb_res +0.734 / +0.669; into the divider +0.363.
- What multiply and divide cost elsewhere (passing in probeZ51m, failing with them in, in v49 too): wb.sprn -> spr_rd
  -> m2_res -0.698 (6 LUTs: the product's OR into m2_res pulls m2_res toward the DSPs; +0.71 in probeZ51m); run_e ->
  wb_res -0.442 (4 LUTs: the quotient one more writer); msr_q -> irq_take -> m2_dw -> run_c -0.244. The rest, 0.03-0.29
  ns, are v48 / v50 families in a fuller probe (m2_ld -> op_y, f2_h7 -> S_FIX, op_ya -> lk_pw, hr_a -> op_x, exc_q ->
  ex_crf_q, lk_uh -> m2_ph). probeZ51m's own two (op_xb -> m1_res, 7 levels; exc_q -> qn) say group C alone misses
  140 by a little on this seed.
- Area in the chip: multiply and divide 393 ALM (Z51 - Z51m; v49 372; today's 259), the divider entity 164 of it (276
  ALUTs, 264 registers); group C 137 (Z51m - probeZ49m 4,444; today's 203). The probeZ50c stub is v49's netlist to 24
  ALM (4,792 against probeZ49's 4,816).
- (2026-11-29) decided: the target is 140 MHz closed, setup and hold positive at every corner on seeds 1 to 3; a
  version that misses it has failed whatever its area or bench. Area is the second check.
- v52 (`proto/ipipe52`, `tb52.cpp`, `tools/sim52.sh`, `full52.sh`, `lat52.sh`), the same cycles and values as v51:
  1. M2's register: `m1.sprd ? spr_rd : (m1_rv | m1_mw)` in place of `(m1.sprd ? spr_rd : m1_rv) | m1_mw` (no uop is
     both a multiply and an SPR read: asserted; planted SPM marks mfmsr a multiply and the assertion fires).
  2. The divider's "running and not finishing this cycle" (busy && !fin_now) made from the next state as a register
     (`going`): m2_dw and dv_end read it in place of busy, the count compare and the special flag (asserted equal every
     cycle; planted DWQ, a step early, fails 16 of 16).
  3. wb_res's WB-side writers (the fill's word, the reverse, the quotient, the fix path's way) chosen first into
     wb_sl (kept), M2's value last on the hold. The WB writers act only while the hold is down (asserted), so the
     order is v51's either way; planted WBP (the hold up through S_DIV) fails 16 of 16.
- Bench: 52 / 12 / 12 / 16 / 16 pass; every one of the 108 runs retires in v51's cycle count; latency loops, 34
  patterns (the divide ones put back into tblat from v49's: divw dependent 42, independent 41, divw. 42, divw then divwu
  77, by zero 10, two between 40), equal to v51's and v49's. Map 5,088 / 6,748 / 5,869 (v51 5,020 / 6,708 / 5,868).

Bench pass v53 (2026-11-29): `proto/ipipe53/ipipe.sv` (eight more fitted paths shortened, on v52) on `proto/ipipe53/tb53.cpp`, `tools/full53.sh 53`: 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction (`logs/full53_r1.txt`, `logs/sim_v53*.txt`); every one of the 108 runs retires in v52's cycle count; latency loops, all 34 patterns, equal to v52's (`logs/lat53.txt`); planted faults MPF, RFW, WMK, SPQ, ICX, EXK, DLD, RZ (new) and the earlier set all fail; Quartus 17 analysis and elaboration successful (`logs/elab53.txt`).

## 106. v52 in the chip (three seeds); v53: eight more of the fitted paths shortened (on v52)

| fit (140 MHz, dual, release) | probe's own worst setup, slow 100 / -40 C (ns) | failing endpoints | hold, slow 100 / -40 / fast 100 / -40 (ns) | probe ALM |
|---|---|---|---|---|
| probeZ52 seed 1 | -0.618 / -0.443 | 73 / 23 | **-0.015 / -0.040** / +0.043 / +0.016 | 5,001 |
| probeZ52 seed 2 | -0.979 / -0.929 | 94 / 62 | +0.260 / +0.246 / +0.143 / +0.126 | 5,001 |
| probeZ52 seed 3 | -0.409 / -0.445 | 56 / 36 | +0.116 / +0.106 / +0.114 / +0.067 | 4,984 |

Fast-corner setup +2.58 to +2.66 on all three. Each fit in its own 7 GB scope, seeds 1 and 2 together, 3 after.

- v52's three targets are off the lists or nearly: run_e -> wb_res and the divider's count -> run_c are gone on all
  three seeds; the multiply's sum -> m2_res is +0.47 to +0.65 (slow 100) and +0.30 to +0.47 (slow -40); the quotient
  -> wb_res +0.24 to +0.71. wb.sprn / m1.sprn -> spr_rd -> m2_res is still -0.15 / -0.26 / -0.26.
- The worst family on seeds 1 and 2 is now the operands into the DSPs' input registers (`tools/pz51.tcl`): -0.368
  (hr_b -> mp_b3), -0.712 (ex.slow -> mp_a1), -0.172 (ex.sx -> mp_b2) at slow 100. The operand choice feeds EX's
  operand registers and the DSP column at once, and is pulled between them; ex.slow -> op_xb (-0.98, seed 2) is the
  same choice. So v51's form (the copies as the DSPs' own input registers) costs at the input what it saved inside.
- Into the divider: ex_v / exc_q -> flush -> the start -> d_x / d_y's enable, -0.336 (seed 1), -0.150 (seed 3).
- Hold, seed 1: wb_rd straight into the register file's MLAB write-address registers (mem_s), -0.015 / -0.040 at the
  slow corners.
- The rest, 0.05-0.55 ns, differ by seed: the table walk's fault (wb.st / t_srq / t_e -> wb_st, wb_we, exc_tgt_q,
  -0.27 to -0.55, seeds 1 and 2); m2_res / m2_ld -> the operands; wb_res -> c_cr (-0.40 seed 3, -0.16 seed 2: the
  quotient's zero); m2_res -> crl2_q (the product's zero); exc_q -> exq_b / ex_crf_q; f2_h7 -> st_q (S_FS, S_EI; icbi's
  S_IC exit is f2_fill's only way into the state register); last_i_q -> m2_res (the SPR read); m2.cont -> run_e;
  rp_on_q / op_ya -> lk_pw; hr_a -> op_x / op_xb (the register file's read).
- v53 (`proto/ipipe53`, `tb53.cpp`, `tools/sim53.sh`, `full53.sh`, `lat53.sh`), the same cycles and values as v52. Each
  change has an assertion (Verilator) and a planted fault seen to fail (failing runs of 16):
  1. The multiply's operand copies in the fabric beside EX's registers, each through a LUT of its own (keep) into its
     DSP, which is then registered at its output only (M1's registers). Asserted equal to EX's operands for a
     multiply in EX; MPF (a low bit lost on the way) 16.
  2. The register file's write address through a LUT of its own (the delay the hold wants). RFW (its low bit lost) 16:
     a buffer has no behaviour to assert beyond the bench's.
  3. M2's word gate a register per bit (m2_wm, copies of m2_ld / m2_lb1) in place of m2_ld into all 32 bits. Asserted
     equal to the flags; WMK (byte 0 gated as byte 1) 16.
  4. The SPR bypass compares (M2's and WB's writer against M1's reader) made a cycle early as registers: the stages
     move together on the one hold. Asserted equal to the live compares; SPQ (WB's from the wrong pair) 16.
  5. icbi leaves S_IC without the fill's start: S_IC is always followed by S_ICX, which is S_IC again if the fill
     took the tag port (ic_blk, a register; a fill cannot start two cycles running) and S_FIX otherwise. Asserted: no
     fill in S_ICX's write, and S_ICX only with icbi in WB; ICX (no write in the second cycle) 2, by the icbi check.
  6. EX's extend mask and cntlzw gate as registers loaded with EX's uop. Asserted equal to the functions of ex's
     fields; EXK (extsh's byte 1 gated as extsb's) 2.
  7. The divider's operands loaded on a valid divide in EX without the flush (load split from start): they are read
     only in a run's first cycle, and a divide in EX is never behind one in that cycle (the divide's hazard). Asserted;
     DLD (loaded from an EX uop that is not valid) 10, by the assertion.
  8. A divide's late CR0 zero from the divider's own register made beside res_q (d_special ? d_spec == 0 : d_q == 0,
     -q being zero when q is). Asserted equal to wb_res == 0 whenever it is taken (the hold moving); RZ (the special
     result's zero not taken) 2.
- Bench: 52 / 12 / 12 / 16 / 16 pass; every one of the 108 runs retires in v52's cycle count (so v51's and v50's);
  latency loops, 34 patterns, equal to v52's. v52's SPM, DWQ, WBP and the multiply / divide set fail as before.
  Map 5,169 / 6,935 / 5,937 (v52 5,088 / 6,748 / 5,869: the operand buffers are 144 LUTs).
- Not changed in v53 (seen on one or two seeds only, each needing more than a register moved): the table walk's
  fault into WB's registers; the product's zero into crl2_q; exc_q -> exq_b / ex_crf_q; m2.cont -> run_e; the MRU read
  into lk_pw; the register file's read into the operands.

### 106a. Before v53's fits: what the DSP costs unregistered at its input

- Read from a fit of its own (`obj/dspt/dspt.sv` in `proto/fits/dspt`, 140 MHz, seed 1: fabric registers, a LUT each
  (keep), the DSP registered at its output only, one 18 x 18 and one sum of two; `dt.tcl` there): the DSP cell from
  its unregistered input to its output register is **3.32-3.71 ns at slow 100 C and 3.48-3.89 ns at slow -40 C** (the
  sum of two's second pair the longest); the LUT in front 0.48-0.73. With the short routes of a design of its own the
  slack is +2.07 / +2.08.
- In the chip the route from beside EX's registers to the DSP column is what probeZ51 / probeZ52 show for the last
  hop of the operand choice, about 1.9-2.2 ns (nx_x -> mp_a3: 2.18 ns with the DSP's input setup), against 0.6-0.8
  here. **Expected slack of mp -> LUT -> DSP -> m1_p* in probeZ53: about +0.1 to +0.5 ns at slow 100 C, a little less
  at -40 C**; it fails if the fitter puts the copies more than about 0.5 ns of routing further from the column than
  EX's operand choice is now. v49's -3.3 to -3.9 is not this path: there the gate, the DSP unregistered at both ends,
  the 66-bit sum and the m1_pp register were all in the one cycle (6.3-6.9 ns of cells).
- (2026-11-29) decided: v53's fits are probeZ53 seeds 1 and 2 and probeZ53b seed 1 (v53 with change 1 taken back:
  the copies straight into the DSPs as their input registers, v52's form, the other seven changes in;
  `proto/ipipe53b`, the keep attribute alone differs, so v53's bench stands for it), to separate the DSP's form from
  the rest.

## 107. Why v51-v53 do not close: the failing families against v48 (placement, not depth)

- Method (`tools/cls107.py`, `logs/cls107.txt`): every family (from register -> to register, as `tools/fam.py` groups
  them) with a negative path in probeZ52 s1-3 or probeZ53 s1-2, against the same family in probeZ48 s1-3 (the v48
  fits that closed; their `probe_worst.txt` lists every probe path under +1.5 ns at slow 100 C, with its levels,
  routing and cells) and in probeZ51m (v50 + v51 with multiply and divide out). Each failing path's negative slack is
  summed by class over the five fits (TNS, slow 100 C).
- Classes: "old, same levels" = the family is in v48 with the same logic levels (it was positive there); "more levels"
  = in v48 with fewer; "new registers" = one end is a register v48 does not have (the operand copies, the divider);
  "v48 >= +1.5 or not a path" = old registers at both ends, not under +1.5 in any v48 fit: either a v48 path with
  that much room or logic added since (group C, the multiply / divide's late CR0 / XER, the walk's alignment fault).

| class | negative slack summed, five fits (ns) | share |
|---|---|---|
| old, fewer levels | -0.50 | 0.5% |
| old, same levels, slower cells | -3.50 | 3.8% |
| old, more levels | -7.03 | 7.7% |
| new registers | -12.41 | 13.6% |
| v48 >= +1.5 or not a path | -25.31 | 27.8% |
| old, same levels, longer routes | -42.38 | 46.5% |
| all | -91.13 | 100% |

- **Old paths with the same levels: 50.3% of the negative slack** (46.5% with longer routes, 3.8% with the routes
  as long and slower cells). Over the 35 "longer routes" families the routing is +0.93 ns on average against v48 (+0.15
  to +2.02), the cells +0.03: the same logic, placed further apart. "New registers" (13.6%) are the same operand
  logic into new sinks (the copies, the divider's operand registers): placement too. "More levels" is 7.7%
  (redir_q -> h_v 4 -> 6, ex_v -> exq_b 5 -> 6, t_srq -> wb_st 4 -> 5, f2_w -> d.we 6 -> 7, wb.sprn -> m2_res 5 -> 6).
  The 27.8% not under +1.5 in v48 is 38 families, 9 of them present in probeZ51m (group C's own paths).
- Placement (`tools/ploc.tcl`, `tools/ploc.py`: every probe register's X / Y in the kept databases): the probe sits
  in X 1-50, Y 60-80 (probeZ53 s2: Y 32-55), 50 columns wide and 20 rows high. The multiply's three DSPs are in the
  DSP column X = 20 in every fit (the device's columns used: X 20, 32, 54, 86), and EX's operand registers, the
  register file's MLABs and M2 sit on that column (operands X 19.5-22.6, MLABs 20.4-23.4); the head (hr_*, h) is
  at X 34-39, the fetch at X 45, exc_tgt_q at X 35, WB's result at X 10, the divider at X 8-16. So the pipeline is
  laid out across about 35 columns, fetch -> head -> register file / EX -> M2 -> WB from right to left, and every
  stage-to-stage family crosses 10-15 of them: hr_a -> op_x (head at X 36, MLABs at X 21) is the register file read
  with 4.5-4.8 ns of routing. With the copies in the fabric (probeZ53) the copies sit with EX's operands (X 22.4, sd
  3.8); in probeZ53b they are in the DSPs (X 20) and the layout is otherwise the same. v48's placement is not
  readable (its databases were deleted), so the pull of the DSP column on EX is inferred, not measured.

Every failing family, worst per fit (Z52 s1 / s2 / s3, Z53 s1 / s2), its levels / routing / cells now, v48's best
of three, probeZ51m, and its class:

| family | worst in Z52 s1/s2/s3, Z53 s1/s2 (ns) | levels / route / cells now | v48 best of 3 (slack, levels, route, cells) | Z51m | class |
|---|---|---|---|---|---|
| wb.st -> exc_tgt_q | -0.27 / - / - / - / -0.77 | 4 / 4.54 / 2.67 | +0.49, 4, 3.89, 2.06 | - | old, same levels, longer routes |
| wb.srn -> exc_tgt_q | - / - / - / -0.33 / - | 4 / 4.98 / 1.83 | none under +1.5 | +0.36 | v48 >= +1.5 or not a path |
| rl_h4 -> rpl_ea_q | - / - / - / - / -0.27 | 4 / 4.21 / 2.91 | none under +1.5 | - | v48 >= +1.5 or not a path |
| t_e -> exc_tgt_q | - / -0.41 / - / - / - | 4 / 4.34 / 2.63 | none under +1.5 | - | v48 >= +1.5 or not a path |
| redir_q -> d_div | - / - / - / -0.14 / - | 3 / 4.49 / 2.06 | none under +1.5 | - | new registers |
| wb.st -> xv | - / - / - / - / -0.28 | 4 / 4.60 / 2.13 | +1.06, 4, 3.09, 2.32 | - | old, same levels, longer routes |
| hr_a -> op_xb | -0.10 / -0.21 / -0.25 / -0.39 / - | 4 / 4.53 / 2.26 | +0.35, 4, 4.19, 1.85 | +0.61 | old, same levels, longer routes |
| hr_a -> op_x | - / -0.14 / -0.10 / -0.58 / - | 4 / 4.83 / 2.16 | +0.29, 4, 4.86, 1.68 | +0.62 | old, same levels, slower cells |
| exc_q -> il_pg | -0.16 / - / - / - / - | 4 / 5.33 / 1.73 | +0.10, 4, 4.02, 2.69 | +0.57 | old, same levels, longer routes |
| wb_res -> c_cr | - / -0.16 / -0.40 / - / - | 5 / 4.67 / 2.17 | none under +1.5 | - | v48 >= +1.5 or not a path |
| t_srq -> t_e | - / -0.18 / - / - / - | 3 / 4.17 / 2.43 | +0.41, 3, 3.71, 2.26 | +0.81 | old, same levels, longer routes |
| m1.sprn -> m2_res | -0.15 / -0.05 / -0.26 / -0.12 / -0.01 | 6 / 4.56 / 2.15 | +0.69, 6, 4.20, 1.94 | +0.71 | old, same levels, longer routes |
| redir_q -> h_v | - / - / - / -0.70 / - | 6 / 4.88 / 2.70 | +1.25, 4, 4.30, 1.33 | - | old, more levels |
| dt0_r -> t_e | - / - / - / - / -0.28 | 3 / 4.83 / 1.87 | +0.67, 3, 3.38, 2.33 | - | old, same levels, longer routes |
| m2_res -> op_yb | -0.62 / - / - / - / - | 3 / 5.67 / 1.79 | +1.12, 3, 4.08, 1.63 | +0.61 | old, same levels, longer routes |
| hr_a -> mp_a1 | -0.21 / -0.41 / - / -0.06 / - | 4 / 5.79 / 1.31 | none under +1.5 | - | new registers |
| t_srq -> wb_st | - / -0.55 / - / - / - | 5 / 4.74 / 2.22 | +1.14, 4, 3.82, 1.78 | - | old, more levels |
| ex.slow -> op_xb | - / -0.98 / - / - / - | 4 / 4.92 / 2.53 | +0.89, 4, 2.94, 2.59 | - | old, same levels, longer routes |
| ex_v -> exq_b | -0.40 / - / - / -0.51 / - | 6 / 5.08 / 2.25 | +0.24, 5, 4.07, 2.53 | - | old, more levels |
| ram_block1a0 -> pc_q | - / - / - / -0.22 / - | 5 / 2.41 / 2.74 | +0.62, 5, 2.55, 1.77 | +1.27 | old, same levels, slower cells |
| last_i_q -> m2_res | - / - / -0.41 / - / - | 5 / 4.09 / 2.76 | +1.50, 5, 3.42, 1.94 | - | old, same levels, longer routes |
| hr_a -> mp_a0 | - / -0.43 / - / -0.22 / - | 4 / 5.79 / 1.32 | none under +1.5 | - | new registers |
| ex.slow -> mp_a1 | - / -0.71 / - / - / - | 4 / 5.20 / 2.29 | none under +1.5 | - | new registers |
| ex.slow -> mp_a3 | - / -0.69 / - / - / - | 4 / 5.20 / 2.26 | none under +1.5 | - | new registers |
| ex_v -> d_y | -0.34 / - / - / - / - | 3 / 5.51 / 1.26 | none under +1.5 | - | new registers |
| m2_h4 -> st_q.S_EI | - / - / - / - / -0.33 | 7 / 3.92 / 2.86 | none under +1.5 | - | v48 >= +1.5 or not a path |
| wb.st -> wb_st | -0.41 / - / - / - / -0.22 | 5 / 5.79 / 1.47 | +1.49, 5, 3.77, 1.56 | - | old, same levels, longer routes |
| hr_a -> mp_a2 | - / -0.27 / - / -0.22 / - | 4 / 5.72 / 1.23 | none under +1.5 | - | new registers |
| f2_w -> d.we | - / - / - / - / -0.61 | 7 / 4.37 / 2.72 | +0.46, 6, 3.21, 3.21 | +0.75 | old, more levels |
| m2_res -> crl2_q | - / - / -0.30 / - / - | 6 / 4.01 / 2.80 | none under +1.5 | - | v48 >= +1.5 or not a path |
| wb.sprn -> m2_res | - / -0.26 / - / - / - | 6 / 4.51 / 2.22 | +0.40, 5, 4.06, 2.36 | - | old, more levels |
| m2_word -> op_x | - / - / - / - / -0.29 | 3 / 5.43 / 1.42 | +0.57, 3, 4.04, 1.80 | +1.25 | old, same levels, longer routes |
| m2_ph -> run_e | - / - / - / -0.52 / - | 5 / 4.67 / 2.38 | none under +1.5 | - | v48 >= +1.5 or not a path |
| t_e -> xv | - / -0.08 / - / - / - | 3 / 3.89 / 2.68 | none under +1.5 | - | v48 >= +1.5 or not a path |
| hr_b -> mp_b2 | -0.31 / -0.15 / - / - / - | 4 / 5.09 / 1.96 | none under +1.5 | - | new registers |
| m2_word -> op_xb | - / - / - / - / -0.31 | 3 / 5.43 / 1.43 | +0.35, 3, 4.25, 1.80 | +1.26 | old, same levels, longer routes |
| hr_b -> op_yb | -0.34 / -0.12 / - / - / - | 4 / 4.56 / 2.25 | +0.81, 4, 3.81, 2.29 | +0.39 | old, same levels, longer routes |
| hr_b -> mp_b3 | -0.37 / -0.07 / - / - / - | 4 / 5.07 / 2.06 | none under +1.5 | - | new registers |
| rl_h4 -> g_w_3_.dty_0__bypass | - / - / - / - / -0.18 | 4 / 3.80 / 2.81 | none under +1.5 | +1.19 | v48 >= +1.5 or not a path |
| m1_crw -> exq_b | - / - / - / - / -0.43 | 6 / 4.37 / 2.90 | none under +1.5 | - | v48 >= +1.5 or not a path |
| hr_a -> mp_a3 | - / -0.23 / - / -0.06 / - | 4 / 5.17 / 1.75 | none under +1.5 | - | new registers |
| m2_word -> mp_a1 | - / - / - / - / -0.30 | 3 / 5.43 / 1.43 | none under +1.5 | - | new registers |
| wb.st -> wb_we | -0.41 / - / - / - / - | 5 / 5.79 / 1.47 | +1.23, 4, 3.67, 1.92 | - | old, more levels |
| exc_q -> exq_b | - / - / -0.41 / - / - | 6 / 5.05 / 2.13 | +0.39, 6, 4.25, 2.21 | +0.54 | old, same levels, longer routes |
| m2_h4 -> st_q.S_FS | - / - / - / - / -0.38 | 7 / 3.78 / 3.06 | none under +1.5 | - | v48 >= +1.5 or not a path |
| rl_h4 -> g_w_2_.dty_0__bypass | - / - / - / - / -0.18 | 4 / 3.80 / 2.81 | none under +1.5 | +1.20 | v48 >= +1.5 or not a path |
| m2_ldp -> rp_on_q | -0.19 / - / - / - / - | 5 / 4.76 / 1.97 | none under +1.5 | - | v48 >= +1.5 or not a path |
| dfw_we -> wb_dq4 | - / - / - / - / -0.34 | 5 / 4.89 / 2.00 | +0.91, 3, 4.08, 1.87 | - | old, more levels |
| f2_h7 -> st_q.S_FS | - / -0.17 / - / - / - | 7 / 4.33 / 2.34 | none under +1.5 | - | v48 >= +1.5 or not a path |
| m2_res -> mp_b3 | -0.34 / - / - / - / - | 3 / 6.05 / 1.42 | none under +1.5 | - | new registers |
| ex.sx -> mp_b2 | - / - / -0.17 / - / - | 4 / 5.19 / 2.14 | none under +1.5 | - | new registers |
| rl_h4 -> g_w_1_.dty_0__bypass | - / - / - / - / -0.12 | 5 / 3.58 / 2.98 | none under +1.5 | +1.19 | v48 >= +1.5 or not a path |
| f2_h7 -> st_q.S_EI | - / -0.15 / -0.09 / - / - | 7 / 4.33 / 2.32 | none under +1.5 | - | v48 >= +1.5 or not a path |
| m2_res -> op_ya | - / - / -0.31 / - / - | 4 / 5.72 / 1.46 | +0.29, 3, 4.90, 1.69 | +0.84 | old, more levels |
| ex.sx -> op_y | - / - / -0.20 / - / - | 4 / 4.94 / 2.14 | none under +1.5 | - | v48 >= +1.5 or not a path |
| exc_q -> d_y | - / - / -0.15 / - / - | 3 / 5.27 / 1.25 | none under +1.5 | - | new registers |
| m2.cont -> run_e | - / -0.29 / - / - / - | 4 / 4.81 / 2.02 | none under +1.5 | - | v48 >= +1.5 or not a path |
| m2_res -> mp_b2 | -0.23 / - / -0.06 / - / - | 3 / 5.85 / 1.51 | none under +1.5 | - | new registers |
| rdaddr_reg -> f2_w | - / - / - / - / -0.28 | 4 / 4.93 / 1.87 | +0.39, 3, 4.67, 1.36 | +1.07 | old, more levels |
| m2_res -> op_y | -0.18 / - / -0.09 / - / - | 3 / 5.29 / 1.73 | +0.29, 3, 4.90, 1.70 | +0.59 | old, same levels, longer routes |
| rp_on_q -> lk_pw | - / -0.16 / - / - / - | 4 / 3.76 / 3.25 | none under +1.5 | +0.94 | v48 >= +1.5 or not a path |
| m2_y -> so_q | - / - / - / - / -0.13 | 6 / 3.66 / 3.35 | none under +1.5 | - | v48 >= +1.5 or not a path |
| op_xb -> m1_res | - / - / - / -0.25 / - | 4 / 4.57 / 2.18 | +0.23, 4, 4.42, 1.88 | -0.16 | old, same levels, longer routes |
| ex.slow -> op_yb | - / -0.25 / - / - / - | 4 / 4.70 / 2.04 | +1.21, 4, 2.87, 2.40 | - | old, same levels, longer routes |
| op_ya -> lk_pw | - / - / -0.03 / -0.12 / - | 4 / 3.95 / 2.71 | none under +1.5 | - | v48 >= +1.5 or not a path |
| dcmp_q -> m2_res | - / - / - / -0.24 / - | 5 / 3.99 / 2.72 | +1.22, 5, 3.72, 1.50 | +0.42 | old, same levels, longer routes |
| ex_v -> ov_q | - / - / - / -0.24 / - | 5 / 4.88 / 2.21 | none under +1.5 | - | v48 >= +1.5 or not a path |
| m2_ld -> op_yb | - / -0.23 / - / - / - | 3 / 5.21 / 1.87 | +0.42, 3, 5.25, 1.21 | +0.33 | old, same levels, slower cells |
| wb_y -> pf_pg | -0.06 / - / - / - / - | 4 / 3.78 / 2.69 | +0.42, 3, 4.35, 2.03 | +0.82 | old, more levels |
| hr_s -> op_s | -0.01 / - / -0.08 / - / - | 4 / 5.13 / 1.30 | +0.68, 4, 4.59, 1.19 | +0.90 | old, same levels, longer routes |
| op_yb -> crl_q | - / - / - / -0.18 / - | 5 / 3.94 / 2.75 | +0.13, 6, 3.65, 3.10 | +0.60 | old, fewer levels |
| rl_h4 -> g_w_0_.dty_0__bypass | - / - / - / - / -0.11 | 4 / 3.73 / 2.82 | none under +1.5 | +1.19 | v48 >= +1.5 or not a path |
| exc_q -> cr_q | - / - / - / - / -0.21 | 5 / 5.43 / 1.64 | +0.89, 4, 4.54, 1.40 | +0.96 | old, more levels |
| ex_tt -> op_yb | - / - / - / -0.11 / - | 3 / 4.83 / 1.77 | +1.07, 3, 3.64, 1.77 | +1.40 | old, same levels, longer routes |
| fs_x -> op_xb | - / - / -0.03 / -0.16 / - | 3 / 4.71 / 1.94 | +0.14, 2, 4.53, 1.74 | +1.04 | old, more levels |
| wb.srn -> wb_st | - / - / - / -0.20 / - | 5 / 5.35 / 1.28 | none under +1.5 | +0.67 | v48 >= +1.5 or not a path |
| m2_word -> mp_b2 | -0.19 / - / - / - / - | 3 / 5.97 / 1.31 | none under +1.5 | - | new registers |
| rpl_ea_q -> lk_wok | - / - / - / -0.17 / - | 5 / 4.89 / 2.13 | none under +1.5 | +0.56 | v48 >= +1.5 or not a path |
| wb_v -> ram_block1a0 | - / - / - / -0.17 / - | 2 / 4.99 / 2.54 | +0.51, 3, 4.48, 2.31 | - | old, fewer levels |
| wb_exc -> pf_v | - / - / - / -0.08 / - | 5 / 5.08 / 1.50 | none under +1.5 | - | v48 >= +1.5 or not a path |
| hr_b -> Add59 | - / -0.15 / - / - / - | 5 / 5.60 / 1.31 | none under +1.5 | - | v48 >= +1.5 or not a path |
| m2_ld -> op_xb | -0.15 / - / - / - / - | 3 / 5.18 / 1.84 | +0.21, 3, 4.56, 1.71 | - | old, same levels, longer routes |
| icmp_q -> m2_res | - / - / - / -0.14 / - | 5 / 3.94 / 2.67 | +0.48, 5, 3.50, 2.47 | - | old, same levels, longer routes |
| wb_ea -> wb_dq4 | - / - / -0.14 / - / - | 4 / 5.00 / 2.04 | +1.12, 3, 4.05, 1.70 | - | old, more levels |
| fs_y -> mp_b2 | -0.14 / - / - / - / - | 4 / 5.16 / 1.73 | none under +1.5 | - | new registers |
| wb.st -> xk | - / - / - / - / -0.14 | 4 / 4.46 / 2.13 | +1.32, 4, 2.83, 2.31 | - | old, same levels, longer routes |
| exc_q -> s_l3 | -0.13 / - / - / - / - | 6 / 4.57 / 2.42 | +0.88, 6, 3.42, 2.55 | +0.82 | old, same levels, longer routes |
| m2_h4 -> ev_k.01 | - / - / - / - / -0.13 | 7 / 4.08 / 2.49 | none under +1.5 | - | new registers |
| r_rst -> wb_dq4 | -0.04 / - / -0.05 / - / - | 4 / 5.09 / 1.86 | +0.57, 4, 4.47, 1.45 | +0.46 | old, same levels, longer routes |
| h.uimm -> mp_b2 | - / - / -0.12 / - / - | 5 / 4.53 / 2.27 | none under +1.5 | - | new registers |
| hr_a -> op_xa | - / -0.12 / - / - / - | 5 / 4.95 / 1.61 | +0.46, 4, 4.11, 1.89 | +0.56 | old, more levels |
| m2_res -> op_xb | - / - / - / - / -0.12 | 3 / 4.90 / 2.11 | +0.95, 3, 4.00, 1.90 | +0.54 | old, same levels, longer routes |
| run_e -> ram_block1a0 | - / -0.08 / - / - / - | 3 / 5.22 / 1.41 | +0.27, 2, 4.81, 1.61 | +0.66 | old, more levels |
| hr_b -> op_y | - / -0.11 / - / - / - | 4 / 4.38 / 2.20 | +0.82, 4, 4.05, 2.05 | +0.82 | old, same levels, longer routes |
| ex_tt -> op_y | - / - / - / -0.11 / - | 3 / 4.84 / 1.78 | +0.45, 3, 3.91, 2.12 | +0.67 | old, same levels, longer routes |
| m2_h4 -> run_a | -0.10 / - / - / - / - | 5 / 4.10 / 2.58 | +0.52, 6, 3.68, 2.28 | +0.58 | old, fewer levels |
| hp -> hz_q | - / -0.10 / - / - / - | 7 / 4.07 / 2.89 | none under +1.5 | - | v48 >= +1.5 or not a path |
| msr_q -> ev_m | - / - / -0.09 / - / - | 6 / 4.21 / 2.33 | none under +1.5 | - | v48 >= +1.5 or not a path |
| ex.sx -> op_yb | - / - / -0.08 / - / - | 4 / 4.20 / 2.38 | none under +1.5 | - | v48 >= +1.5 or not a path |
| m2_word -> mp_a3 | - / - / - / - / -0.08 | 4 / 5.49 / 1.15 | none under +1.5 | - | new registers |
| op_x -> op_y | - / - / -0.07 / - / - | 2 / 3.84 / 2.71 | +1.03, 2, 2.89, 2.59 | +0.53 | old, same levels, longer routes |
| ex.slow -> mp_b3 | - / -0.04 / - / - / - | 4 / 4.71 / 2.10 | none under +1.5 | - | new registers |
| f2_w -> d.sz | - / - / - / - / -0.07 | 6 / 3.67 / 2.86 | +1.35, 6, 3.73, 1.82 | - | old, same levels, slower cells |
| ex.slow -> mp_b2 | - / -0.07 / - / - / - | 4 / 5.07 / 1.76 | none under +1.5 | - | new registers |
| m2_ld -> mp_b0 | - / -0.06 / - / - / - | 3 / 5.59 / 1.59 | none under +1.5 | - | new registers |
| op_y -> op_x | -0.06 / - / - / - / - | 3 / 5.39 / 1.53 | +1.41, 2, 3.03, 2.43 | - | old, more levels |
| ex_v -> so_q | - / - / - / -0.03 / - | 6 / 5.23 / 1.64 | none under +1.5 | - | v48 >= +1.5 or not a path |
| ex.slow -> op_x | - / -0.06 / - / - / - | 4 / 4.35 / 2.19 | +0.99, 4, 2.81, 2.67 | - | old, same levels, longer routes |
| exc_q -> ex_crf_q | - / - / -0.05 / - / - | 6 / 5.13 / 1.69 | +0.29, 6, 4.47, 2.09 | +0.34 | old, same levels, longer routes |
| op_yb -> m1_res | - / -0.05 / - / - / - | 4 / 4.23 / 2.32 | +0.56, 4, 4.01, 1.94 | +0.80 | old, same levels, longer routes |
| fs_y -> op_ya | -0.05 / - / - / - / - | 5 / 4.04 / 2.48 | +0.40, 5, 4.11, 1.96 | - | old, same levels, slower cells |
| f2_h7 -> st_q.S_CO | -0.04 / - / - / - / - | 6 / 3.71 / 2.81 | none under +1.5 | +0.93 | v48 >= +1.5 or not a path |
| hp -> hr_a | - / - / -0.04 / - / - | 3 / 4.63 / 1.80 | +1.23, 3, 3.49, 2.12 | - | old, same levels, longer routes |
| du_pg -> lk_pv | - / - / - / -0.04 / - | 6 / 3.91 / 3.01 | +0.73, 5, 3.88, 2.24 | - | old, more levels |
| f2_h7 -> st_q.S_DIV | -0.03 / - / - / - / - | 6 / 3.70 / 2.81 | none under +1.5 | - | v48 >= +1.5 or not a path |
| m2_res -> mp_b0 | - / - / - / -0.03 / - | 3 / 5.19 / 1.34 | none under +1.5 | - | new registers |
| op_y -> mp_b0 | - / -0.02 / - / - / - | 3 / 5.25 / 1.54 | none under +1.5 | - | new registers |
| ex_cfw2 -> crl_q | - / -0.02 / - / - / - | 5 / 3.87 / 3.02 | none under +1.5 | - | v48 >= +1.5 or not a path |
| pd_rd -> hz_q | - / - / - / - / -0.02 | 6 / 3.87 / 2.72 | none under +1.5 | - | v48 >= +1.5 or not a path |
| wb_res -> mp_b2 | - / - / -0.02 / - / - | 3 / 5.80 / 1.31 | none under +1.5 | - | new registers |
| ex.sx -> mp_a3 | - / - / -0.02 / - / - | 4 / 5.12 / 2.05 | none under +1.5 | - | new registers |
| wb.ld -> wb_res | - / -0.02 / - / - / - | 4 / 4.93 / 2.02 | none under +1.5 | - | v48 >= +1.5 or not a path |
| h.rot -> op_ya | -0.01 / - / - / - / - | 5 / 4.15 / 2.36 | +0.68, 5, 3.57, 2.24 | +0.53 | old, same levels, longer routes |
| redir_tgt_q -> f1_nf | - / - / - / - / -0.01 | 4 / 4.23 / 2.28 | none under +1.5 | - | v48 >= +1.5 or not a path |
| m2_res -> mp_b1 | - / - / - / -0.01 / - | 3 / 5.18 / 1.34 | none under +1.5 | - | new registers |
| h.ylr -> mp_b0 | - / - / -0.01 / - / - | 3 / 5.31 / 1.36 | none under +1.5 | - | new registers |
| m2_word -> op_yb | - / - / - / -0.01 / - | 3 / 4.83 / 1.64 | +0.05, 3, 4.86, 1.52 | - | old, same levels, slower cells |
| ram_block1a0 -> m2_word | - / - / - / - / -0.01 | 1 / 3.74 / 2.13 | +0.52, 2, 3.01, 1.87 | +1.09 | old, fewer levels |
| ex.sx -> mp_b3 | - / - / -0.01 / - / - | 4 / 5.11 / 2.05 | none under +1.5 | - | new registers |
| wb.st -> wb_x.10 | - / - / - / - / -0.01 | 5 / 4.32 / 2.15 | none under +1.5 | - | v48 >= +1.5 or not a path |

- Measurement-only fits priced (not run; each about 20-25 minutes, about 5.7 GB, one Quartus slot):
  1. probeZ53L: v53 with the multiply's three DSPs location-assigned to DSP_X32_Y71 / Y73 / Y75 (free in probeZ53 s1;
     X 32 is the column beside the head and the probe's centre of mass, X 26.7), or the probe in a LogicLock region
     about 40 x 25 around X 10-50, Y 56-80 that takes those DSPs in. Two fits for both.
  2. The multiply in the fabric (multstyle "logic"): about 1,100-1,400 ALM more for the 33 x 33 (the probe from 76% to
     about 79% of the chip), its own one-cycle path several ns short, so it changes the fill as much as the pull.
     probeZ51m (multiply and divide out, -0.16 / -0.01 at seed 1) is already the no-pull case; a v53 with the DSPs alone
     taken out (the divider kept, the products forced to zero) would separate the DSP pull from the divider for one fit.
- (2026-11-29) held for a decision: the v54 items (the divider's data enables, WB's state choice, the walk's fault,
  exq_b) are not built; `proto/ipipe54` has the first of them in it, not benched. Logic depth is 7.7% of the
  failing slack; placement (old paths, same levels, routes +0.9 ns) at least half.

## 108. Three measurement-only fits of v53 (seed 1 each): the DSPs moved, a LogicLock region, the DSPs out

| fit (140 MHz, dual, release, seed 1) | setup slow 100 / -40 (ns) | failing endpoints | negative slack summed, slow 100 | hold slow 100 / -40 / fast 100 / -40 | probe ALM |
|---|---|---|---|---|---|
| probeZ53 (v53, for the comparison) | -0.703 / -0.580 | 126 / 49 | -21.49 | +0.398 / +0.350 / +0.178 / +0.160 | 5,040 |
| probeZ53L: the three DSPs at DSP_X32_Y71 / 73 / 75 | -0.728 / -0.850 | 128 / 70 | -20.68 | +0.307 / +0.315 / +0.177 / +0.153 | 5,035 |
| probeZ53R: a LogicLock region X10-50, Y56-80 | **not applied**: identical to probeZ53 (the same RBF) | | | | |
| probeZ53n: the products forced to zero (no DSP; the copies and the sum go with them; the divider kept) | -0.339 / -0.112 | 17 / 6 | -1.36 | +0.328 / +0.304 / +0.174 / +0.155 | 4,898 |

Fast-corner setup +2.58 to +2.78 in all. The trees are copies of `wt/pZ53` (`wt/pZ53L`, `wt/pZ53R`: assignments added
to the tree's own Model3.qsf only) and of `wt/probeR` with `proto/ipipe53n` (`wt/pZ53n`).

- probeZ53R: the region (34 LAB columns x 25 rows, about 8,500 ALM and 125 M10K sites against the probe's 5,210 ALM
  with its wrapper and 78 M10K, about 61%) was removed by the fitter: "Current license file does not support LogicLock
  regions" (Quartus Prime Lite 17.0). A region is not available on this Quartus; only single-node location
  assignments are.
- probeZ53L: the assignment held (the three DSPs at X 32). The pipeline followed them and laid itself out the other
  way round: EX's operands X 31.6, the register file X 28.9, M2 X 36.3, WB X 43.2, the divider X 44.5, the head X 14.0,
  the fetch X 9.8 (probeZ53: EX 22.6, the file 22.5, M2 17.1, WB 9.8, the divider 15.7, the head 36.6, the fetch 45.2).
  The spread is the same (about 35 columns fetch to WB) and so is the result (-0.73 / -0.85; the old families 34 of 41
  at or above zero against 31 of 41). So EX does go where the DSPs are, but moving them moves the whole layout with it
  and gains nothing.
- probeZ53n: without the DSPs the layout is probeZ53's (EX X 23.0, the file 22.4, the head 35.6, the fetch 45.8, WB
  11.6, the divider 14.3), so the column at X 20 was not what put EX there. Yet the failing slack falls from -21.5 to
  -1.4 ns and from 126 to 17 endpoints, and the section-107 "old path, same levels" families recover: 38 of 41 at or
  above zero, their negative slack from -5.97 to -0.47 ns (`tools/cmp107.py`, `logs/cmp107.txt`). What goes with the
  products is the copies (136 registers and their 144 LUTs beside EX's operand registers), the 64-bit sum and the
  product's join into M2's register: about 140 ALM in the middle of EX / M2, and the operand choice's fan-out to the
  copies. So the cost of the multiply is not the DSP column's position; it is the multiply's own logic and nets in
  EX's neighbourhood, which lengthen EX's and M2's other paths.
- What still fails without them (probeZ53n): hr_a -> op_xb -0.34 (the register file's read, 4 levels), op_yb ->
  crl_q -0.30 (6 levels), wb.ld -> wb_st -0.16, op_x -> op_y -0.12; nine more at -0.04 to -0.01. v53's other seven
  changes and the divider are in it: v53 without the multiply's products is -0.34 / -0.11 (probeZ51m, v51 with
  multiply and divide both out, was -0.16 / -0.01).
- (2026-11-29) held for a decision: what to do with the multiply's placement cost. One seed each: the spread between
  seeds is up to 0.5 ns (probeZ52), so probeZ53L against probeZ53 is within it; probeZ53n against probeZ53 is not.

## 109. v54 (`proto/ipipe54`, `tb54.cpp`, `tools/sim54.sh`, `full54.sh`, `lat54.sh`): the multiply's logic beside EX / M2 made smaller (on v53)

- Why: probeZ53n (section 108) put the 140 MHz cost in the multiply's own logic and nets around EX / M2, not in the
  DSP column's position.
- 1. No operand copies. The DSPs take EX's own operand registers (op_xb / op_yb, the rotate / compare / divide
     copies), each operand bit through one LUT of its own (keep) shared by the DSPs that take that bit (16 + 18 for x,
     the same for y), so the fitter cannot pack op_xb / op_yb into the DSPs' input registers. That is today's reason for
     its gate (ppc_muldiv.sv: when the fitter packed a copy of the operand registers into the DSPs, the forwarding mux
     in front ended in the DSP column, 1.3 to 1.7 ns away, which is v52's failure); it was not for the sign or for power.
     The high halves' sign bits are two registers made at issue (sx_q, sy_q). v53's 136 copy registers and 144 LUTs go.
     Asserted: the whole 33 x 33 product in M1 equals the product of EX's operands of the cycle before, and the sign
     registers equal the operands' signs; planted KXB (y's bit 16 lost on the way to its DSP) fails 16 of 16, MSX 12.
  2. The 64-bit sum into the DSPs: not taken. What Quartus 17 builds from RTL (`obj/dspt/dspt2.sv`, fits of their own
     in `proto/fits/dspt2_0..2`, the DSP Block Details read): the whole product as one expression, two "two independent
     18x18" and one "sum of two 18x18", the sum in the fabric (as v49 / v51); the four products written out with the
     sum, one block becomes "Independent 18x18 plus 36" (one 36-bit addend folded into a DSP, before its output
     register only); three 27 x 27 with the middle shift put into the operands, four blocks (two "Independent 27x27"),
     the sum still in the fabric. "Dedicated Output Adder Chain" and "Accumulator" are "no" in every form: Quartus 17
     does not infer the chainout from these. An addend folded into a DSP has to arrive in EX's cycle, before the output
     register, which puts the sum back into EX's cycle. The sum is +0.31 to +0.76 ns in probeZ53; it stays in M1's
     fabric. The low word earlier for mullw gains no cycle (the product's readers take it from M2 either way).
  3. The product's word joins M2's register by the last LUT: M2's other sources (an SPR read or M1's value) are
     chosen first and kept as their own LUTs (m2_oth), then OR-ed with the product's word and its kind's select. The
     same value as v52's (a multiply reads no SPR: asserted, SPM fails 6 of 16); planted PJL (the word left out) 16.
  4. The four that fail without the multiply (hr_a -> op_xb: the register file's read; op_yb -> crl_q: the compare's
     carry chain into the CR field's choice; wb.ld -> wb_st; op_x -> op_y: EX's logic result forwarded): none is a
     register move with the same cycles, so none is changed.
- Map (ALM / ALUT / registers): v53 5,169 / 6,935 / 5,937; v54 with 1 alone 5,119 / 6,860 / 5,801 (-50 ALM, -75
  ALUTs, -136 registers); v54 (1 and 3) **5,090 / 6,845 / 5,801** (3: -29 ALM, -15 ALUTs, inside the map's noise but not
  bigger). Kept both.
- Bench: 52 / 12 / 12 / 16 / 16 pass; every one of the 108 runs retires in v53's cycle count; latency loops, 34
  patterns, equal to v53's. The earlier planted faults fail as before (MPF's site is gone with the copies).

Bench pass v54 (2026-11-30): `proto/ipipe54/ipipe.sv` (the multiply's copies gone, its product joining M2 last, on v53) on `proto/ipipe54/tb54.cpp`, `tools/full54.sh 54`: 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction (`logs/full54_r1.txt`, `logs/sim_v54*.txt`); every one of the 108 runs retires in v53's cycle count; latency loops, all 34 patterns, equal to v53's (`logs/lat54.txt`); planted faults KXB, PJL (new) and the earlier set fail; Quartus 17 analysis and elaboration successful (`logs/elab54.txt`).

## 110. v54 in the chip (three seeds): the multiply's paths close; the walk's fault into WB's registers is left

| fit (140 MHz, dual, release) | setup slow 100 / -40 (ns) | failing endpoints | negative slack summed, slow 100 | hold slow 100 / -40 / fast 100 / -40 | probe ALM |
|---|---|---|---|---|---|
| probeZ54 seed 1 | -0.331 / -0.104 | 38 / 18 | -6.28 | +0.283 / +0.262 / +0.157 / +0.135 | 5,009 |
| probeZ54 seed 2 | -0.363 / -0.441 | 43 / 23 | -5.35 | +0.361 / +0.318 / +0.177 / +0.163 | 5,027 |
| probeZ54 seed 3 | -0.403 / -0.346 | 82 / 51 | -15.49 | +0.313 / +0.268 / +0.178 / +0.149 | 5,026 |

Fast-corner setup +2.66 to +2.78. Against v53 (probeZ53 s1 / s2: -0.703 / -0.773, 126 / 138 endpoints, -21.5 at s1) and
v52 (-0.62 / -0.98 / -0.41): the worst is down by about half on every seed, the failing slack by two thirds to three
quarters.

- The multiply's own paths, all positive on all three seeds (slow 100 / -40): op_xb -> LUT -> DSP -> m1_p* +0.77 /
  +0.85, +0.67 / +0.88, +0.70 / +0.72; the DSPs' outputs -> the sum -> m2_res +1.01 / +0.79, +0.99 / +0.63, +0.48 /
  +0.20; -> m2_y +0.65 to +1.13. The divider: out +0.24 to +1.00, in +0.10 to +1.19.
- Section 107's 41 "old path, same levels" families: 41, 37 and 36 of 41 at or above zero (probeZ53 s1 31, probeZ53n
  38), their negative slack 0.00 / -0.96 / -2.30 ns (`tools/cmp107.py`).
- Where the failing slack is now (`tools/att54.py` and the split below, by the registers at each end): **none of it
  on a path with a multiply register at either end**. The WB fault and table walk into WB's registers (t_srq / t_e /
  wb.st / wb.srn / m2_v / msr_q -> exc_tgt_q, wb_st, wb_we, xv, du_*, wb_x) is 81%, 19% and 67%. The four that fail
  without the multiply (hr_a -> op_xb / op_x, op_x(b) -> crl_q, wb.ld -> wb_st, op_x -> op_y) are 0%, 21% and 3%. The
  flush (exc_q / redir_q) into the issue and the CR read is 0-8%; the D-cache way / hit (m2_h4, lk_*) 0-7%; the rest
  (hz_q -> the forward selects, fm_m -> wb_res, the fetch's MLAB reads, S_DIV -> run_a) 19-52%. Against probeZ53n's
  own families (one seed, so the match by family is weak): 3%, 3% and 4% fail there too.
- Placement: the stages as before (seed 2 EX X 20.5, head 36.7, fetch 43.7, WB 10.2); seeds 1 and 3 were placed in the
  rows 33-62 instead of 60-80, with the DSPs at X 20 Y 45-51 and the head and the fetch on the same side as EX.
- (2026-11-30) held for a decision: the next target. The walk's fault into WB's registers is the largest share on two
  seeds of three (one 4-level family into 30 exc_tgt_q bits at -0.40 on seed 3).

## 111. v55 (`proto/ipipe55`, `tb55.cpp`, `tools/sim55.sh`, `full55.sh`, `lat55.sh`): the walk's fault into WB's registers from registers (on v54)

- The paths (probeZ54, `tools/pzpath3.tcl`): t_srq (the segment registers' MLAB with its output register) -> t_cause /
  t_fault_c (3 LUTs) -> the fault's enable (t_fault || r_alg) -> wb_st / wb_x -> exc_tgt_q's 30 bits, -0.11 (seed 1) /
  -0.40 (seed 3); wb.st -> t_fault_c -> du_pa / du_w / du_wi, -0.15; msr_q -> r_alg -> the enable -> xv / xk, -0.24
  (seed 3); m2_v -> irq_take -> m2_fault -> exc_tgt_q, -0.23 (seed 1).
- 1. S_TC's outcome (t_fault_c, t_cause, t_pa, t_wok, t_at) registered every cycle and read in S_TC from the registers
     made in S_TB's cycle (t_fq, t_cq, t_paq, t_wokq, t_atq). Every input of t_fault_c is a register loaded every
     cycle from WB's address, the arrays and the BATs: S_TA is entered only from S_RDC, WB's address is held from the
     cycle WB took the uop (S_RUN, S_WAIT, S_RDA, S_RDB, S_RDC first: at least six cycles before S_TB, against the three
     the arrays' pipeline needs), and only older uops write the arrays or the BATs. So S_TB's outcome is S_TC's.
     Asserted in S_TC; planted TFQ (the cause's low bit lost) fails 16 of 16.
  2. dcbz's alignment fault (r_alg) from a register made with rl_* in S_RDB (ralg_q: the same AND of the lookup's
     flags, msr_dr and wb_dz), S_RDC being entered only from S_RDB or staying in itself. Asserted in S_RDC; planted RAQ
     (an injected miss not looked at) fails 11 of 16.
  3. The fault's cause and vector into wb_cause / exc_tgt_q from t_cq.
- Not changed: m2_v -> irq_take -> m2_fault -> exc_tgt_q (the interrupt's take is from msr_q, int_q and dec_pend, each
  written in its own places, so a register made a cycle early would need all three's next values); the "other"
  group (hz_q -> the forward selects, fm_m -> wb_res, S_DIV -> run_a: the last is 6.2 ns of routing with 0.6 of cells)
  and the flush into the issue and the CR read: none was cheap with the same cycles.
- Bench: 52 / 12 / 12 / 16 / 16 pass; every one of the 108 runs retires in v54's cycle count; latency loops, 34
  patterns, equal to v54's. The walk's and group C's planted faults fail as before (TCH 2, C0_MMU 15, S1 15, ALG 14,
  DZW 15, TWG 16). MMU_BREAK3 (the segment key taken as 0) passes 16 of 16 on v55 and on v54 alike (it failed in v25):
  the bench rarely makes a page whose rights differ by the key; an older weakness, not v55's, left as it is.
- Map 5,105 / 6,844 / 5,828 (v54 5,090 / 6,845 / 5,801).

Bench pass v55 (2026-11-30): `proto/ipipe55/ipipe.sv` (the walk's fault from registers made a cycle early, on v54) on `proto/ipipe55/tb55.cpp`, `tools/full55.sh 55`: 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction (`logs/full55_r1.txt`, `logs/sim_v55*.txt`); every one of the 108 runs retires in v54's cycle count; latency loops, all 34 patterns, equal to v54's (`logs/lat55.txt`); planted faults TFQ, RAQ (new) and the earlier set fail (MMU_BREAK3 passes, as on v54); Quartus 17 analysis and elaboration successful (`logs/elab55.txt`).

## 112. v55 in the chip (three seeds)

| fit (140 MHz, dual, release) | setup slow 100 / -40 (ns) | failing endpoints | negative slack summed, slow 100 | hold slow 100 / -40 / fast 100 / -40 | probe ALM |
|---|---|---|---|---|---|
| probeZ55 seed 1 | -0.227 / -0.402 | 9 / 3 | -0.89 | +0.361 / +0.353 / +0.156 / +0.138 | 5,027 |
| probeZ55 seed 2 | -0.480 / -0.476 | 77 / 63 | -12.12 | +0.175 / +0.141 / +0.123 / +0.079 | 5,010 |
| probeZ55 seed 3 | -0.557 / -0.440 | 21 / 12 | -3.24 | +0.419 / +0.366 / +0.178 / +0.164 | 5,060 |

Fast-corner setup +2.74 to +2.82. Against v54 (-0.331 / -0.363 / -0.403; -6.28 / -5.35 / -15.49 summed): the summed slack
falls on seeds 1 and 3, rises on seed 2; the worst is better on seed 1 and worse on 2 and 3, by less than the spread
between seeds.

- The walk's fault into WB's registers: 0.00 / -3.71 / 0.00 ns summed (v54 -5.08 / -1.02 / -10.43); what is left on
  seed 2 is t_srq -> t_e (S_TB's entry compare into its register, 25 endpoints at -0.34), not the fault.
- The multiply and divide, slow 100 / -40: the DSPs' inputs -> outputs +0.44 to +0.81; the outputs -> m2_res +0.43
  to +0.88; the divider +0.11 to +0.73; into it +0.16 to +0.56: all positive on all three.
- Section 107's 41 old families: 39, 36 and 38 at or above zero (-0.18 / -4.25 / -0.98 ns).
- What fails now, by seed: seed 1 m2_h4 -> run_e / run_a (-0.23), hr_a -> op_x (-0.16), d.ra -> hz_q (7 levels,
  -0.14); seed 2 op_yb -> ca_q (7 levels, -0.48), lk_sz -> wb_dq4 (10 at -0.44), wb_res -> op_y / op_yb (-0.37), t_srq
  -> t_e, op_x(b) / op_yb -> crl_q / m1_crv; seed 3 m2_y -> crl2_q / ov_q / so_q (the multiply's late CR0 and OV from
  M2's high word, 6 levels, -0.56), op_xa -> lk_pw, hr_a -> op_xb / op_x.

## 113. The bench's key gap (tb55k), two older gaps found by it, and v56 (on v55): MSR[PR]'s key, the ISI's SRR1 bits

- MMU_BREAK3 (the segment key forced to 0) passed on tb55 because every page the DTLB handler made was PP = 10 or 11,
  whose rights do not depend on the key. `proto/ipipe55/tb55k.cpp` (and its v56 copy `proto/ipipe56/tb56k.cpp`): the
  DTLB handler clears PP's high bit where EA bits 13 and 12 are both set (PP = 00 / 01), the ITLB handler does the same
  for code pages, Ks and Kp are each set in half the segments. With it MMU_BREAK3 fails 16 of 16.
- The manuals (sm3-builds/refs): PEM (MPCFPE32B rev 1) 7.5.4 "Page Memory Protection": "For supervisor accesses
  (MSR[PR] = 0), the Ks bit is used and Kp is ignored; for user accesses (MSR[PR] = 1), the Kp bit is used and Ks is
  ignored. That is, key = (Kp & MSR[PR]) | (Ks & !MSR[PR])", and table 7-17: key 0 R/W for PP 00, 01, 10, read only
  for 11; key 1 no access for 00, read only for 01 and 11, R/W for 10. PEM 6.4.4 table 6-10 (ISI): SRR1[3] "set if the
  fetch access occurs to a direct-store segment (SR[T] = 1), to a no-execute segment (N bit set in segment
  descriptor), or to guarded memory when MSR[IR] = 1"; SRR1[4] "set if a memory access is not permitted by the page or
  IBAT protection mechanism"; "only one of bits 1, 3, and 4 can be set". 603e manual 4.5.4: an ISI for "an attempt ...
  to fetch an instruction from guarded memory when MSR[IR] = 1". 603e table 4-17 (the TLB miss exceptions): SRR1[12]
  "KEY. Key for TLB miss (SR[Ks] or SR[Kp], depending on whether the access is a user or supervisor access)". The
  DSI's DSISR bits (4 protection, 5 direct-store, 6 store) were already as the PEM's table.
- Two gaps tb55k found in v55, both older than v55: **the key ignored MSR[PR]** (Ks always: the data walk, the fetch's
  lookup, the TLB misses' SRR1[KEY] and the prefill since v25 / v26 / v34, "supervisor only here"), and **the ISI's
  SRR1[3] / SRR1[4] were never set, and a fetch from guarded memory was no ISI at all** (since v26). Both are today's
  core's behaviour (ppc_core.sv in main: i_key, sl_key; i_s3 / i_s4, ifl_s34 into SRR1). Before tb55k nothing in the
  bench read SRR1 after an ISI, and no load or store ran in user state.
- v56 (`proto/ipipe56`, `tb56.cpp` = tb55, `tb56k.cpp`, `tools/sim56.sh`, `sim56k.sh`, `full56.sh`, `lat56.sh`):
  1. The key is msr_q[14] ? Kp : Ks in the data walk (t_dkey), the fetch's lookup (i_key), SRR1[KEY] of both TLB
     misses, and the prefill for the retry (with SRR1[PR], the state the rfi returns to). MSR changes only at a
     context sync (rfi, an exception, mtmsr), which already empties both micro-TLBs; the two entries that cross one
     (the prefill, put in at the rfi, and the kept I-side entry, put back at the rfi) carry the state they were made
     for (pf_pr, sv_pr) and go back only into that state. Today's core tags each micro-TLB entry with PR instead
     (du_pr, iu_pr); here the emptying at the sync does it, the two crossing entries tagged. Asserted: no valid
     micro-TLB entry made in the other state.
  2. The ISI's SRR1[3] (T or N segment, a guarded IBAT or PTE) and SRR1[4] (PP or IBAT PP denying the fetch), carried
     with the exception's carrier into WB; a fetch from guarded memory is now an ISI. Where both a protection and G
     apply, SRR1[4] alone (the PEM: only one of 1, 3, 4); today's core sets both there, the one place it differs.
  - Planted: PRK (the key without MSR[PR]) fails 10 of 16 on tb56k with TBK_UK / TBK_ISI; ISB (SRR1[4] left out)
     fails 2 of 16 (a protected code page is fetched in six of 52 runs, a guarded one in two: thin, but seen).
- Bench: tb56 (tb55's programs) 52 / 12 / 12 / 16 / 16 pass, every one of the 108 runs in v55's cycle count, latency
  loops equal; tb56k with TBK_UK and TBK_ISI 52 of 52. tb56k's coverage over the 52: data accesses to PP 00 / 01
  pages 77,379 / 83,822 under key 0 and 117,346 / 108,266 under key 1 (reads / writes); 53,139 page accesses in user
  state, 22,521 of them where Kp's answer differs from Ks's (in 33 runs); 3,816 ISIs from a protected code page (6
  runs), 834 from a guarded one (2 runs). MMU faults on tb56k: MMU_BREAK3 16, MMU_BREAK1 8, C0_MMU 10, S1 10,
  IMMU_BREAK3 16 of 16 fail. IMMU_BREAK1 (the no-execute segment not looked at) passes on tb55, tb55k and tb56k alike
  (it failed in v26): the no-execute page is fetched too rarely now; an older weakness, left as it is.
- Map 5,097 / 6,842 / 5,836 (v55 5,105 / 6,844 / 5,828).
- Not built, and held for a decision: the BATs' Vs / Vp. The prototype's BATs take Vs alone (valid in supervisor
  state); today's core takes Vp in user state (bat_vs / bat_vp). Doing it changes tb55's own runs (its user-state
  window fetches from IBAT0, which has Vp = 0), so v55's cycle counts on tb55 would not hold.
- mtmsr in user state (the bench's way out of it) is executed by both the RTL and the model; the 603e makes it a
  privileged program exception (group D's privilege checks, not built).

Bench pass v56 (2026-11-30): `proto/ipipe56/ipipe.sv` (MSR[PR]'s key, the ISI's SRR1 bits and guarded fetch, on v55) on `proto/ipipe56/tb56.cpp`, `tools/full56.sh 56`: 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction, every one of the 108 runs in v55's cycle count, latency loops equal (`logs/lat56.txt`); on `proto/ipipe56/tb56k.cpp` with TBK_UK and TBK_ISI 52 of 52 (`logs/sim_v56k_both26.txt`); planted PRK and ISB (new) fail, the MMU set fails except IMMU_BREAK1 (as on v55); Quartus 17 analysis and elaboration successful (`logs/elab56.txt`).

## 114. v56 in the chip (three seeds)

| fit (140 MHz, dual, release) | setup slow 100 / -40 (ns) | failing endpoints | negative slack summed, slow 100 | hold slow 100 / -40 / fast 100 / -40 | probe ALM |
|---|---|---|---|---|---|
| probeZ56 seed 1 | -0.617 / -0.537 | 172 / 81 | -30.48 | +0.360 / +0.355 / +0.177 / +0.143 | 5,016 |
| probeZ56 seed 2 | -0.333 / -0.341 | 12 / 6 | -1.44 | +0.383 / +0.351 / +0.177 / +0.163 | 5,000 |
| probeZ56 seed 3 | -0.528 / -0.427 | 29 / 23 | -5.19 | +0.392 / +0.316 / +0.178 / +0.163 | 5,009 |

Fast-corner setup +2.57 to +2.93. v56's own change (MSR[PR]'s key, the ISI's bits) is a few LUTs in the walk and the
fetch's lookup; the spread between seeds (-1.4 to -30.5 ns summed) is larger than any change between v54 and v56.

- The multiply: DSP -> m2_res +0.58 to +1.01; into the DSPs -0.20 / -0.05 on seed 1 (op_xb -> the LUT -> the DSP), +0.91
  to +1.12 on 2 and 3; the divider +0.25 to +1.01, into it -0.21 / +0.03 on seed 1.
- Section 107's old families: 33, 39, 40 of 41 at or above zero.
- What fails, by seed: seed 1 run_e -> wb_dq4 (12 at -0.62: WB's four ways' words, whose WB-side writers come after
  M2's), m2_h4 -> run_e, m2_res -> op_ya, op_xb -> crl_q, t_fq -> exc_tgt_q (46 at -0.38: the walk's fault from its
  register into the vector, 5 ns of routing), dt0_r -> t_e (v57's split); seed 2 run_a -> ht_s / hr_s / s_l2 / hz_q / fs_*
  (the hold's copy into the head's registers, -0.06 to -0.33); seed 3 run_a -> s_l1..3 (-0.53), hr_b -> op_ya, redir_q ->
  exq_b, f2_v -> il_pg.

## 115. v57 (`proto/ipipe57`, `tb57.cpp`, `tb57k.cpp`, `tools/sim57.sh`, `sim57k.sh`, `full57.sh`, `lat57.sh`; on v56)

- (2026-11-30) decided: the BATs' Vs / Vp are built (today's core has them); the ISI with both a protection and G sets
  SRR1[4] alone (the PEM's "only one", kept against today's core, which sets both); mtmsr in user state stays recorded
  for later (today's core has no privilege check but dcbi's either, ppc_core.sv line 75).
- 1. The BATs' Vs and Vp (PEM 7.4: "BAT_entry_valid = (Vs & !MSR[PR]) | (Vp & MSR[PR])"; table 7-8: Vs "Supervisor mode
     valid bit", Vp "User mode valid bit"), for the four IBATs and the four DBATs, as today's core (bat_vs / bat_vp).
     Planted VPB (Vs in user state too) fails 8 of 16 on tb57k.
     The bench: tb55-56's programs set IBAT0 and the DBATs with Vs alone, and their user-state window (the dcbi test)
     fetched from block 0 through IBAT0 only because the RTL and the model both ignored Vp. What the program means is
     a block usable in both states: tb57 sets Vs and Vp (upper BAT word 3, not 2). With that, **every one of tb57's 108
     runs retires in v56's cycle count**: no run changes, since the window only fetches and the block is now valid for
     it as before. tb57k sets IBAT0's and each DBAT's Vp at random, and its user-state block uses r11 (a BAT's block) too,
     so user-state fetches and accesses outside a valid BAT go through the page tables.
  2. The bench's thin spots. tb57k's far jumps were never made: the generator's plain-instruction path (its "k" cases,
     where the far jump is) is reached only when no block type is chosen, 3 instructions of 100 since v50 added group C's
     blocks, and over 26 seeds no program made one (`far jumps made 0`). So no fetch went through the page tables at all
     in tb55k / tb56k, and the ISIs counted there were from BAT protection or a guarded BAT, or none. tb57k, with
     TBK_ISI: a far jump block of its own (3 block numbers of 50), its targets in turn the protected, guarded and
     no-execute pages and the others; and the ISI handler's landing slots 1-3 (the ones actually taken: the slot count
     in SPRG3 runs 1 to 3, other handlers keep SRR1 there) jump on to the no-execute, protected and guarded pages, so
     each ISI leads to the next kind. Over tb57k's 52 runs: 1,103,761 fetches through the page tables, 107,875 ISIs
     from protection, 98,247 from guarded memory, 93,919 from a no-execute segment, all in 52 runs; user-state accesses
     131,306 (32 runs), 11,058 of them where Kp's answer differs from Ks's (15 runs). Planted ISB (SRR1[4] lost) now
     fails 16 of 16 (v56: 2), IMMU_BREAK1 (the no-execute segment not looked at) 16 of 16 (v56: 0), PRK 8 of 16.
  3. The walk's entry compare in two registers (t_c0 / t_c1 with the entries' low parts, then the hit and the entry):
     every input is held from WB's first cycle on and S_TA is at least four cycles later, so t_hit / t_e are final in
     S_TB as before. Asserted against the compare of the inputs in S_TB and S_TC; planted TEP (the compares made only in
     S_TB) fails 16 of 16.
  4. The replay's words (S_RDB) aligned by WB's own select (wb_al) in place of the replayed lookup's (lk_sz, lk_bo,
     lk_sx): the replay is WB's uop's lookup (asserted equal in S_RDB). Planted RAL (aligned as a word) fails 13 of 16.
  5. mullwo's OV from six group flags made in M1 beside the product (each group of bits 63..31 all ones / all zeros):
     OV = not all ones and not all zeros, one LUT in M2 in place of the 32-bit compare's four. Asserted equal to the
     compare for every multiply with OE in M2; planted OVG (the lowest group's all-zeros flag lost) fails 4 of 16.
  6. `cf_regfile` (in ipipe.sv): the rebuild's copy of tree/rtl/cpu/ppc_regfile.sv, main's file left alone. The 32 GPRs
     in three MLAB copies 32 deep and the four TGPR shadows (603e 5.5.2.1) in flip-flops. A shadow read goes through
     the "others" choice beside WB's register (ot_xw, ot_yw, ot_sw: registers only), so the MLAB's word goes into the
     operand choice without the 64-deep file's half mux (hr_a -> op_x / op_xb failed on all three probeZ55 seeds).
     Checked against a 64-entry copy in the bench (every read port, every written entry); planted SHR (the shadows
     read from the MLABs' GPR0-3) fails 16 of 16.
  - Not changed: op_yb -> ca_q (sraw's carry: the shifted-out bits' OR from EX's operand registers, 7 levels; a mask made
    at issue would hang 32 LUTs on nx_y's low six bits, the operand choice's own path). From probeZ56, for later:
    run_e -> wb_dq4 (WB's four ways' words: the WB-side writers ahead of M2's, as v52 did for wb_res), t_fq ->
    exc_tgt_q (the walk's fault into the vector), run_a -> the head's registers.
- Bench: tb57 52 / 12 / 12 / 16 / 16 pass, every one of the 108 runs in v56's cycle count, latency loops equal; tb57k with
  TBK_UK and TBK_ISI 52 of 52. Planted (fails of 16): TEP 16, RAL 13, OVG 4, SHR 16, VPB 8, ISB 16, IMMU_BREAK1 16,
  PRK 8; the earlier set as before (LOV 4, XSO 6, MPS 16, KXB 16, TFQ 16, RAQ 11, S1 15, TG 16, HL 16; on tb57k
  MMU_BREAK3 16, MMU_BREAK1 8, C0_MMU 12, IMMU_BREAK3 16).
- Map 5,160 / 6,945 / 6,040 (v56 5,097 / 6,842 / 5,836): cf_regfile 117 ALUTs and 128 registers (the shadows and their
  three 4:1 reads), the walk's second register 58, the OV flags 12.
- ISI SRR1 with both protection and G: PEM 6.4.4 table 6-10, SRR1[3] "Set if the fetch access occurs to a direct-store
  segment (SR[T] = 1), to a no-execute segment (N bit set in segment descriptor), or to guarded memory when MSR[IR] =
  1"; SRR1[4] "Set if a memory access is not permitted by the page or IBAT protection mechanism"; "Note that only one of
  bits 1, 3, and 4 can be set." Neither the PEM nor the 603e manual (4.5.4) orders them; I take protection (bit 4) first.
  Today's core sets both (i_s3 = sb_any ? sb_g : ..., i_s4 = sb_any ? sb_pp == 0 : ...): a recorded difference.

Bench pass v57 (2026-11-30): `proto/ipipe57/ipipe.sv` (BAT Vp, the walk's two-register compare, the replay's select, mullwo's OV flags, cf_regfile, on v56) on `proto/ipipe57/tb57.cpp`, `tools/full57.sh 57`: 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction, every one of the 108 runs in v56's cycle count, latency loops equal (`logs/lat57.txt`); on `proto/ipipe57/tb57k.cpp` with TBK_UK and TBK_ISI 52 of 52 (`logs/sim_v57k_both26.txt`); planted TEP, RAL, OVG, SHR, VPB (new) and ISB, IMMU_BREAK1, PRK fail; Quartus 17 analysis and elaboration successful (`logs/elab57.txt`).

## 116. v57 in the chip (three seeds), and v54-v57 side by side: inside the seeds' spread

| fit (140 MHz, dual, release) | setup slow 100 / -40 (ns) | failing endpoints | negative slack summed, slow 100 | hold slow 100 / -40 / fast 100 / -40 | probe ALM |
|---|---|---|---|---|---|
| probeZ57 seed 1 | -0.765 / -0.634 | 98 / 68 | -16.26 | +0.411 / +0.367 / +0.178 / +0.163 | 5,033 |
| probeZ57 seed 2 | -0.522 / -0.295 | 21 / 14 | -4.13 | +0.386 / +0.355 / +0.177 / +0.162 | 5,033 |
| probeZ57 seed 3 | -0.397 / -0.294 | 20 / 12 | -2.54 | +0.358 / +0.339 / +0.178 / +0.164 | 5,008 |

Fast-corner setup +2.42 to +2.59. The multiply: DSP -> m2_res +0.15 / -0.12 (seed 1), +0.45 / +0.26, +0.83 / +0.57; into
the DSPs +0.25 to +0.77; the divider +0.01 to +0.95. v57's targets: t_srq / dt0_r -> t_e, lk_sz -> wb_dq4, m2_y ->
crl2_q / ov_q are off the lists on all three seeds; hr_a -> op_xb is left on seed 3 only (-0.15, 3 levels where it was 4).
What fails now: seed 1 run_a -> h_v / h.dm / s_l3 / qm_ne (the hold's copy into the head, -0.33 to -0.77), wb.ld ->
the dirty bits' bypass (-0.61), m2_res -> op_xa; seed 2 exc_q -> h_v (-0.52), m2_h4 -> run_c / run_d / run_e; seed 3 m2_v
-> run_c / run_a / run_e (-0.40), h.ylr -> op_ya, m1.sprn -> m2_res.

v54 to v57 on the same three seeds (`fits/probeZ5[4-7]_s*/probe.txt`, `probe_worst.txt`):

| version | seed 1: worst 100 / -40, summed (endpoints) | seed 2 | seed 3 | worst of three | summed, three seeds | hold, worst |
|---|---|---|---|---|---|---|
| v54 | -0.331 / -0.104, -6.28 (38) | -0.363 / -0.441, -5.35 (43) | -0.403 / -0.346, -15.49 (82) | -0.441 | -27.12 | +0.135 |
| v55 | -0.227 / -0.402, -0.89 (9) | -0.480 / -0.476, -12.12 (77) | -0.557 / -0.440, -3.23 (21) | -0.557 | -16.25 | +0.079 |
| v56 | -0.617 / -0.537, -30.49 (172) | -0.333 / -0.341, -1.44 (12) | -0.528 / -0.427, -5.19 (29) | -0.617 | -37.12 | +0.143 |
| v57 | -0.765 / -0.634, -16.26 (98) | -0.522 / -0.295, -4.13 (21) | -0.397 / -0.294, -2.54 (20) | -0.765 | -22.93 | +0.162 |

- Not converging. Each round removes the families it aims at (they do not come back), but the worst slack stays at
  -0.4 to -0.8 ns and the summed slack wanders between -16 and -37 ns over three seeds, with no trend: the same seed
  moves by more between two versions (seed 1: -0.89 to -30.49 summed from v55 to v56, a change of a few LUTs in the
  walk) than the rounds move the total. The failing families are a different set on every seed and every version, and
  since v54 they are mostly the core's own pipeline paths (the hold's copies into the head, M2's way / hit into the
  hold, the operand choice), not anything the rounds added.
- (2026-11-30) held for a decision: the next step. v58 not started.

## 117. The integer half to close at 140 first: every failing family over v54-v57 (twelve fits) and probeZ53n

- (2026-11-30) decided: no new group goes on until a version closes setup and hold at every corner on all three
  seeds. Groups F, D and FP wait. The method changes: every path family that fails in two or more of the twelve fits
  (probeZ54-57, seeds 1-3), or is under +0.3 ns in most of them, is fixed together, not the worst one per seed.
- `tools/tally58.py`, `logs/tally58.txt`: 182 families fail (slow 100 C) in at least one of the twelve fits or in
  probeZ53n; 34 fail in two or more; 10 are under +0.3 ns in seven or more. The slow -40 C lists of the four versions
  were not kept (only each corner's worst), so the tally is slow 100 C's; the worst corner was slow 100 C in 9 of the
  12 fits. The selected families (fail in two or more, or under +0.3 in seven or more):

| family | fails in (of 12) | under +0.3 in (of 12) | worst slack, levels, routing / cells | probeZ53n | v48 best (under +1.5) | summed negative, 12 fits |
|---|---|---|---|---|---|---|
| hr_a -> op_xb | 8 | 12 | -0.34, 4, 4.79 / 2.01 | -0.34 | +0.35 (4 lv) | -2.17 |
| op_xb -> crl_q | 5 | 7 | -0.50, 5, 4.31 / 2.67 | - | +0.43 (5 lv) | -1.78 |
| run_e -> wb_dq4 | 4 | 6 | -0.62, 4, 5.15 / 2.01 | +0.34 | +0.00 (4 lv) | -3.35 |
| m2_h4 -> run_e | 4 | 4 | -0.54, 5, 4.61 / 2.38 | -0.01 | +0.09 (6 lv) | -1.18 |
| m2_res -> op_ya | 4 | 5 | -0.53, 3, 5.35 / 1.74 | +0.46 | +0.29 (3 lv) | -0.58 |
| op_xb -> m1_res | 4 | 10 | -0.24, 6, 4.36 / 2.78 | +0.12 | +0.23 (4 lv) | -0.88 |
| redir_q -> exq_b | 3 | 3 | -0.33, 6, 5.36 / 1.83 | - | +1.08 (6 lv) | -0.62 |
| last_i_q -> m2_res | 3 | 3 | -0.27, 6, 3.82 / 3.28 | - | +1.50 (5 lv) | -0.57 |
| redir_q -> ex_crf_q | 3 | 3 | -0.23, 6, 4.06 / 2.97 | +0.76 | not under +1.5 | -0.36 |
| exc_q -> exq_b | 3 | 6 | -0.23, 6, 4.25 / 2.78 | - | +0.39 (6 lv) | -0.31 |
| m2_res -> op_yb | 3 | 8 | -0.17, 3, 4.69 / 1.95 | +0.78 | +1.12 (3 lv) | -0.43 |
| hr_a -> op_x | 3 | 7 | -0.16, 4, 4.52 / 2.05 | +0.25 | +0.29 (4 lv) | -0.49 |
| wb_res -> op_ya | 3 | 6 | -0.15, 3, 4.82 / 2.17 | +0.64 | +0.75 (3 lv) | -0.35 |
| run_a -> h_v | 2 | 2 | -0.77, 5, 5.92 / 1.43 | - | +0.17 (5 lv) | -1.82 |
| run_a -> s_l3 | 2 | 4 | -0.55, 6, 4.89 / 2.23 | - | +0.29 (6 lv) | -1.01 |
| exc_q -> h_v | 2 | 3 | -0.52, 5, 6.20 / 1.21 | - | +1.12 (6 lv) | -0.76 |
| run_a -> s_l2 | 2 | 3 | -0.48, 6, 5.13 / 1.75 | - | +0.44 (6 lv) | -0.71 |
| t_srq -> exc_tgt_q | 2 | 2 | -0.40, 4, 4.72 / 2.10 | - | +0.98 (4 lv) | -8.38 |
| hr_b -> op_ya | 2 | 5 | -0.38, 4, 5.48 / 1.78 | - | +0.57 (4 lv) | -0.40 |
| m2_v -> st_q.S_EI | 2 | 2 | -0.35, 6, 3.55 / 3.37 | - | not under +1.5 | -0.94 |
| t_srq -> t_e | 2 | 4 | -0.34, 6, 4.21 / 2.93 | - | +0.41 (3 lv) | -4.08 |
| lk_uh -> m2_h4 | 2 | 3 | -0.30, 3, 4.63 / 2.16 | +0.27 | +0.77 (3 lv) | -0.59 |
| wb_res -> op_yb | 2 | 5 | -0.30, 4, 5.03 / 1.69 | +0.43 | +0.44 (4 lv) | -1.38 |
| m1.sprn -> m2_res | 2 | 10 | -0.25, 5, 4.70 / 2.04 | +0.64 | +0.69 (6 lv) | -0.54 |
| ram_block1a0 -> pc_q | 2 | 4 | -0.25, 5, 2.72 / 2.02 | +1.41 | +0.62 (5 lv) | -1.37 |
| hr_b -> op_yb | 2 | 8 | -0.22, 4, 5.10 / 1.96 | +0.63 | +0.81 (4 lv) | -0.32 |
| m2_word -> op_ya | 2 | 2 | -0.20, 4, 5.27 / 1.81 | +0.79 | +0.50 (4 lv) | -0.32 |
| fm_m -> wb_res | 2 | 3 | -0.18, 5, 4.02 / 3.05 | +0.56 | +0.88 (5 lv) | -0.45 |
| run_a -> hr_s | 2 | 4 | -0.18, 4, 4.20 / 2.53 | - | +1.07 (4 lv) | -0.69 |
| run_a -> hz_q | 2 | 2 | -0.17, 5, 4.84 / 1.93 | - | not under +1.5 | -0.42 |
| run_a -> fs_s | 2 | 3 | -0.13, 6, 4.77 / 1.78 | - | +0.86 (5 lv) | -0.46 |
| m2_res -> op_y | 2 | 5 | -0.10, 3, 5.14 / 1.50 | +0.79 | +0.29 (3 lv) | -0.25 |
| fs_x -> op_xb | 2 | 5 | -0.09, 3, 4.95 / 1.60 | - | +0.14 (2 lv) | -0.22 |
| lk_uh -> rl_h4 | 2 | 2 | -0.07, 3, 4.79 / 1.77 | +0.32 | +0.79 (3 lv) | -0.10 |
| wb_v -> ram_block1a0 | 1 | 7 | -0.33, 4, 5.31 / 2.42 | - | +0.51 (3 lv) | -1.01 |
| hr_a -> op_xa | 1 | 7 | -0.21, 4, 3.98 / 2.70 | +0.12 | +0.46 (4 lv) | -0.21 |
| f2_w -> d.we | 1 | 7 | -0.02, 7, 3.89 / 2.65 | +0.57 | +0.46 (6 lv) | -0.02 |

## 118. v58 (`proto/ipipe58`, `tb58.cpp`, `tb58k.cpp`, `tools/sim58.sh`, `sim58k.sh`, `full58.sh`, `lat58.sh`; on v57)

The closure changes, each zero cycles, the same values (asserted), a planted fault each (failing runs of 16); the
families of section 117 each one is for:

| change | families (section 117) | planted, fails |
|---|---|---|
| 1. The operand choice again as a LUT of its own for each group of EX's operand registers: op_x / op_y, op_xb / op_yb (the rotator, the compare, the divider, the DSPs' LUTs, sx_q / sy_q), op_xa / op_ya (the address) | hr_a -> op_xb / op_x / op_xa; hr_b -> op_yb / op_ya; m2_res -> op_ya / op_yb / op_y; wb_res -> op_ya / op_yb; m2_word -> op_ya; fs_x -> op_xb | NXD 16 |
| 2. A copy of the hold for the head's own load (run_ah: issue_d, the coded load, the queue's pointer) and its issue a LUT of its own; run_a left to the slots and the hazards | run_a -> h_v / hr_s / ht_s / qm_ne / h.dm; run_a -> s_l1..3 / fs_s / hz_q (fewer loads on run_a) | RAH 12 |
| 3. The walk's fault enables a cycle ahead (ft_q from S_TB, fa_q from S_RDB: S_TC always follows S_TB, r_alg is taken in S_RDC's first cycle) | t_srq / t_fq -> exc_tgt_q | FTQ 16 |
| 4. A plain compare's field joined last (crv_o: the CR logical's bit, mcrf, mcrxr, stwcx.'s field, kept; then LT / GT / EQ by one LUT) | op_xb -> crl_q (and m1_crv) | CRJ 16 |
| 5. The flush a register of its own (flq, set wherever redir_q or exc_q is) | exc_q / redir_q -> exq_b / ex_crf_q / h_v / qn | FLQ 16 |
| 6. wb_dq4's WB-side writers (the replay's four ways, a fill's word) chosen first and kept, M2's four ways last on the hold | run_e -> wb_dq4, lk_sz -> wb_dq4 | DQS 13 |

With none of the six changing a cycle, v58 with srawi taken back (`NO_SRAWI_ROT`) retires every one of tb58's 52 runs
and tb58k's 52 (TBK_UK, TBK_ISI) in v57's cycle counts.

Not changed, with what a form would cost (stopped on, not built):
- op_xb -> m1_res (4 fits failing, under +0.3 in 10): EX's own ALU / rotate / cntlzw into M1's register, 4-6 levels.
  No zero-cycle form found. Taking the rotate and cntlzw out of EX's cycle (made in M1 from EX's operand copies, the
  rotate's class late) costs a cycle for their consumers at EX distance 2 (rlwinm alone has 82,032 + 21,764 in the D2
  trace's busy frame; not priced).
- m2_h4 -> run_c / run_d / run_e (4 fits): M2's way / hit into the hold (m2_bad -> run_n -> the copies). A form with the
  hold made a cycle later costs a cycle on every lookup that is not good (misses, wrong ways, a load behind a store);
  not priced, not built.
- m1.sprn / last_i_q -> m2_res (5 fits together, under +0.3 in 10): the SPR read in M1. A zero-cycle form needs the
  SPR chosen in EX, a third bypass (the writer in WB as the reader leaves EX), and DEC, SRR0 / SRR1, DSISR / DAR, the
  hashes, CR and XER, which change without an mtspr, taken apart. Possible, not cheap; not built.
- lk_uh -> m2_h4 / rl_h4 (4 fits together): the micro-TLB's page into the D-cache's tag compare in M1. None found;
  a cycle on every load otherwise.
- ram_block1a0 -> pc_q, f2_w -> d.we (the fetch's BTB / RAM read into the PC, the decode): the front end; m2_v ->
  st_q.S_EI, fm_m -> wb_res, wb_v -> the D-cache's write enable (WB's slow paths and the store's commit). Not looked at
  closely enough this round to say.

srawi on the rotator ((2026-11-30) decided; section 97's form): srawi is x rotated left by 32 - SH (y's low five bits:
the decode puts -SH in sh) under the mask SH..31, the sign under the rest (rot with sx), its CA from the bits the mask
leaves (the mask's complement reversed: bit i is mask bit 31 - i); the rotate's class (mid at ROTF 0) where it was late.
The extends and cntlzw are now sx without rot. Asserted against the arithmetic shift (value and CA) for every one in EX;
planted SRR (the sign not filled in). On the replay traces (`tools/price58.py`, `model/price58.txt`, rigid count):
srawi's added wait falls from +0.065 % to +0.023 % of the D2 frame (4,673 cycles over 3,012 consumers to 1,661 over
1,661) and from +0.071 % to +0.026 % of Sega Rally 2's (3,862 to 1,420 cycles). Map: v58 5,172 / 7,038 / 6,044, v58
without it 5,149 / 6,990 / 6,044: srawi on the rotator +23 ALM, +48 ALUTs; the six closure changes against v57 (5,160 /
6,945 / 6,040) -11 ALM (inside the map's noise), +45 ALUTs, +4 registers.
- The bench's srawi had a sign-varied value only one time in three, and in tb57's first eight seeds no srawi site ever
  saw a negative value that loses bits (SRR, the sign not filled in, passed 16 of 16; so did SCA, sraw / srawi's carry
  reader, which failed 4 in v47). tb58 / tb58k give every srawi a sign-varied value: SRR then fails 6 of 16, SCA 3.
  Over tb58's 52 runs 43,660 srawi, 34,700 sraw / srawi setting CA. The six closure changes' identity check above was
  run on tb57's programs (tb58 before this change).
- Bench: tb58 52 / 12 / 12 / 16 / 16 pass, tb58k (TBK_UK, TBK_ISI) 52 of 52; latency loops, 34 patterns, equal to
  v57's; planted NXD 16, RAH 12, FTQ 16, CRJ 16, FLQ 16, DQS 13, SRR 6, SCA 3, and RC 10, TEP 16, RAL 13, SHR 16, TFQ 16,
  HL 16. Quartus 17 analysis and elaboration successful.

Bench pass v58 (2026-11-30): `proto/ipipe58/ipipe.sv` (the closure round's six changes and srawi on the rotator, on v57) on `proto/ipipe58/tb58.cpp`, `tools/full58.sh 58`: 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16 D-eviction, 16 of 16 I-eviction (`logs/full58_r2.txt`); on `proto/ipipe58/tb58k.cpp` with TBK_UK and TBK_ISI 52 of 52; with srawi taken back (NO_SRAWI_ROT), tb57's and tb57k's programs in v57's cycle counts (`logs/sim_v58n.txt`, `logs/sim_v58kn.txt`); latency loops equal; planted NXD, RAH, FTQ, CRJ, FLQ, DQS, SRR (new) fail; Quartus 17 analysis and elaboration successful (`logs/elab58.txt`).

## 119. v58 in the chip (three seeds); the tally's open rows; the four loops' zero-cycle forms in area

| fit (140 MHz, dual, release) | setup slow 100 / -40 (ns) | failing endpoints | negative slack summed, slow 100 / -40 | hold slow 100 / -40 / fast 100 / -40 | probe ALM |
|---|---|---|---|---|---|
| probeZ58 seed 1 | -0.624 / -0.752 | 57 / 43 | -9.45 / -8.26 | +0.420 / +0.313 / +0.178 / +0.163 | 5,126 |
| probeZ58 seed 2 | -0.585 / -0.409 | 40 / 29 | -6.73 / -5.79 | +0.369 / +0.375 / +0.177 / +0.163 | 5,088 |
| probeZ58 seed 3 | -0.297 / -0.248 | 32 / 22 | -3.13 / -2.47 | +0.392 / +0.362 / +0.178 / +0.164 | 5,094 |

Fast-corner setup +2.66 to +3.57. Chip 76-77 % ALM, 417 M10K, 80 DSP. v58 does not close: the gate (section 117)
stays shut.

| version | seed 1: worst 100 / -40, summed (endpoints) | seed 2 | seed 3 | worst of three | summed, three seeds | hold, worst |
|---|---|---|---|---|---|---|
| v54 | -0.331 / -0.104, -6.28 (38) | -0.363 / -0.441, -5.35 (43) | -0.403 / -0.346, -15.49 (82) | -0.441 | -27.12 | +0.135 |
| v55 | -0.227 / -0.402, -0.89 (9) | -0.480 / -0.476, -12.12 (77) | -0.557 / -0.440, -3.23 (21) | -0.557 | -16.25 | +0.079 |
| v56 | -0.617 / -0.537, -30.49 (172) | -0.333 / -0.341, -1.44 (12) | -0.528 / -0.427, -5.19 (29) | -0.617 | -37.12 | +0.143 |
| v57 | -0.765 / -0.634, -16.26 (98) | -0.522 / -0.295, -4.13 (21) | -0.397 / -0.294, -2.54 (20) | -0.765 | -22.93 | +0.162 |
| v58 | -0.624 / -0.752, -9.45 (57) | -0.585 / -0.409, -6.73 (40) | -0.297 / -0.248, -3.13 (32) | -0.752 | -19.31 | +0.163 |

- Summed slack is the lowest of the five versions (-19.3 ns), the worst is not (-0.75 ns at slow -40, seed 1).
- The multiply (`tools/pz51.tcl`): into the DSPs +0.53 to +0.76, DSP -> m2_res +0.45 to +1.22, the divider -0.28 / -0.10
  (seed 1: d_run -> wb_res, 5.2 ns of routing), +0.18 / +0.28, -0.04 / +0.16. Section 107's old families
  (`tools/cmp107.py`): 35, 36, 40 of 41 at or above zero. `tools/att54.py`: of the summed slack, 41 / 56 / 79 % is in
  families that pass in probeZ53n (the multiply's placement pressure), the rest not listed there (seed placement).
- Each selected family of section 117 against the +0.5 ns aim, slow 100 and slow -40 (`tools/fam58.py`,
  `tools/pz40.tcl`, `logs/fam58.txt`): 14 of 37 at or above +0.5 in every fit and corner (all of them now above +1.5:
  redir_q / exc_q -> exq_b / ex_crf_q / h_v, the hold's copies into the head, t_srq -> t_e / exc_tgt_q, m2_v ->
  st_q.S_EI, wb_res -> op_ya); 23 under it somewhere, 13 negative somewhere. Worst: op_xb -> crl_q -0.75 (seed 1, -40),
  op_xb -> m1_res -0.37, hr_b -> op_yb -0.33, fm_m -> wb_res -0.28, wb_res -> op_yb -0.24, run_e -> wb_dq4 -0.17,
  m1.sprn -> m2_res -0.16. v58's targets: m2_h4 -> run_e +0.49 or better (was -0.54), lk_uh -> m2_h4 +0.45 or better,
  ram_block1a0 -> pc_q +0.43 or better.
- New on the lists in v58: ht_a -> op_xb -0.58 (seed 2, 3 levels, 5.4 ns routing), f2_w -> d.imm (12 endpoints, -0.34,
  7 levels), msr_q -> run_a / run_e (-0.51 / -0.30: MSR[EE] into the interrupt's hold), sh -> op_xa (-0.56), op_xb ->
  ca_q (-0.43), icmp_q / wb_exc -> m2_res, op_xa / op_ya -> lk_pw / lk_nf, d_run -> wb_res. Placement moved them; none is
  a path v58 lengthened.
- Kept databases: probeZ53n, probeZ56 s1-3, probeZ57 s1-3, probeZ58 s1-3.

The five open rows of section 118 (slow 100 C point by point, `tools/pzpath5.tcl` on probeZ56 s1 / s3, probeZ57 s1;
`tools/pzcone.tcl`): each has a zero-cycle form; none built.
- ram_block1a0 -> pc_q (-0.19 / +0.41 / +0.64; v58 +0.43 to +0.61): the BTB's unregistered M10K output, bt_take (the
  8-bit tag compare and the registers' terms, 3 LUTs), then two LUTs into pc_q with 0.9-1.2 ns on the last hop (bt_take
  fans out to 30 bits). Form: bt_take's register-only terms (flush, fr_q, fen, seq_q) as one register, the compare in
  four keep copies, each joined into its slice of pc_q's last LUT. A few LUTs.
- f2_w -> d.we (+0.20 / +0.41 / +0.004; v58 -0.01): d.we falls out of the decode's case through 7 LUTs. Form: d.we as
  its own flat function of the opcode and XO fields (keep), asserted equal to the case's. Some 20-40 ALUTs. (f2_w ->
  d.imm, new in v58 at -0.34 on 12 endpoints, has the same shape.)
- m2_v -> st_q.S_EI (-0.35 / +1.42 / +1.77; v58 above +1.5): the state register's S_EI bit has the whole state machine's
  inputs in its fan-in (m2_h4, int_q, msr_q, dec_pend, m2_*: `pzcone.txt`, probeZ56 s1), though S_EI is entered only from
  S_EC and from S_CO's last word. Form: the state register as hand-written one-hot registers, each with only its own
  entries (S_EI: S_EC with the victim valid and clean or dcbi, or S_CO done with ev_m), asserted equal to the enum.
- fm_m -> wb_res (+0.40 / -0.03 / +0.07; v58 -0.28): the store log's merge (a three-deep byte priority) then the
  aligner, wb_sl and wb_res. Form: each byte's choice (the word read or one of three logged stores) made in S_FM1 as a
  2-bit register, so S_FM2's merge is one 4:1 LUT a bit. 8 registers. The store log does not change between S_FM1 and
  S_FM2 (st_go needs the hold up).
- wb_v -> the D RAM's write enable / data (+0.29 / +0.89 / +0.04; v58 +0.03 to +0.36, and wb_v -> lutrama -0.21, wb.st ->
  ram_block -0.19 on seed 1): st_go is one LUT from registers, the rest is routing to sixteen RAM blocks (1.4-2.0 ns
  per hop). Form: st_go's registers in four dont_merge copies, one per way. About 12 registers.

The four loops with no cheap form (section 118) in today's core, `rtl/cpu/ppc_core.sv` / `ppc_dcache.sv`, in main's
latest 140 MHz fit (`sys140/fits/dirn140_s3`: the core at 99 % ALM, system clock setup -4.03 / -3.89 ns; families
from the slow 100 C failing list, worst path per endpoint):
- EX's result into the next stage's register (op_xb -> m1_res): EX computes every result (ppc_alu.sv) into m.result.
  op_x -> m.result -2.13, op_y -> m.result -2.05, op_x -> m.req -3.23, op_x -> op_c -3.48.
- The D lookup into the hold (m2_h4 -> run_*): the cache registers the request (R), compares a registered physical tag
  in the next cycle (L) and answers with a register, d_valid_q, which comes into MEM's hold at the last level (R140).
  So the compare never reaches the hold in one cycle; it costs a cycle on every load instead (a load's consumer enters
  EX three cycles after it). The compare itself fails: tag RAM -> d_idle_q -3.71, -> x_ph -2.47, -> sb_way -1.66, x_ph ->
  d_rdata -2.80, EX's address -> d_valid_q -3.38.
- The SPR read (m1.sprn / last_i_q -> m2_res): read in ID / EX from forwarded values (id_spr_v, id_mfv, ex_mfv) with a
  bypass from MEM (m.sprv). m.valid -> ex_mfv -2.90, u_q.h0 -> ex_mfv -2.79, imiss_q -> ex_mfv -2.57, cr_q -> ex_mfv
  -2.50, ex_u.op -> m.sprv -2.97 (33 endpoints), m.sprv -> m.result -0.96.
- The page into the tag compare (lk_uh -> m2_h4): EX translates beside the adder into the cache's request register,
  the compare is in the next cycle: op_x -> r_a -3.79 (28 endpoints), op_x -> r_wimg -3.54.
- Today's core closes none of the four at 140 MHz. Its way (each step's work in a cycle of its own) is the cycle form.

(2026-11-30) The cycle forms are not an option; for each of the four loops a zero-cycle form that spends area, built on
copies of v58 (`proto/ipipe58a`, `58b`, `58e`, `58c`; all four together less B2 in `proto/ipipe58d`), checked against
v58 by assertions on tb58 (eight seeds, ROTF 0 and 1: 16 of 16 pass, cycle counts equal to v58's on every run) and
mapped in Quartus 17 at the probe's ROTF 0 (`tools/pmapp.sh`; v58 itself 5,199 ALM, 7,082 ALUTs, 6,044 registers):

| form | loop | ALM / ALUTs / registers against v58 | planted fault (fails of 8) | what moves |
|---|---|---|---|---|
| A, `ipipe58a` | op_xb -> m1_res | +17 / +5 / +32 | MRS 4 (R0 only: at ROTF 1 the class is empty) | M1's result in two registers, the rotate's class (rotate, srawi, cntlzw) and the fast class, OR-ed where read |
| B, `ipipe58b` | m2_h4 -> run_*, lk_uh -> m2_h4 / rl_h4 | +48 / +72 / -52 | PEB 8 | every way's tag against every micro-TLB entry's page (16 compares), the entry chosen last by its 2-bit number; the per-way hit a register in M2 |
| B2, `ipipe58e` | the same two | -9 / -13 / -34 | PAQ 8 | the page chosen as the lookup's registers load (lk_paq), the groups' AND made in M1; the per-way hit a register in M2 |
| C, `ipipe58c` | m1.sprn / last_i_q -> m2_res | +47 / +85 / +73 | SPB 0 (see below) | the SPR read chosen as the reader leaves EX, with WB's writer leaving at that edge taken over; CR, XER, DEC and HASH1 / HASH2 (own registers) read in M1 from registers, every select a register made a cycle early |
| A + B + C, `ipipe58d` | | +127 / +197 / +53 | | |

Expected slack, from the worst paths in probeZ56 / 57 / 58 (`tools/pzpath6.tcl`, `pzpath7.tcl`), at about 0.5-0.8 ns a
level:
- A: cntlzw's path (7 cells, -0.24 / -0.20 / -0.02) loses two of the three class-OR levels: about +1.0 ns; the rotate's
  (4 cells, -0.37 in v58 seed 1) loses one: about +0.5 ns. Each reader of m1_res takes one more input: ot_x / ot_y /
  ot_s stay one LUT a bit; the zero flags (m1_res -> cr_q +0.52 to +0.95, 6-7 cells) may take one more level.
- B: m2_h4 -> run_* (6 cells, -0.15 to -0.54) loses hit's two levels: about +1.0 to +1.5 ns; lk_uh -> m2_h4 (3 cells,
  -0.23 to +1.29) goes to one level. But the tag RAM -> m2_h4 path (one level today, +0.72 to +1.23) gets two more
  (a whole 20-bit compare, then the entry's select), and the predicted way's (+0.86 to +1.68) three: those land near
  zero.
- B2: the same gain in M2; the tag RAM -> m2_hw path gets one level (+0.72 to +1.23 today), and op_xb -> lk_paq gets the
  page's AND-OR after the micro-TLB compare: op_xb -> lk_uh is +0.37 to +0.69 today (5-6 cells), op_xb -> lk_wok -0.21
  to +0.39 (7-8 cells). It moves the loop onto op_xb's side; it saves area.
- C: M1's read goes from five levels behind m1.sprn (fan-out 1.4 ns on the first hop) to two (an AND-OR of eight sources
  from registers), then m2_oth and m2_res: about +0.5 to +1.0 ns; last_i_q -> hash -> m2_res (6 cells, -0.27) is gone
  (HASH from registers made from the next values: 3 levels). The EX side (ex.sprn -> the case -> the bypass -> m1_spc,
  4 levels) has +1.57 to +2.66 today on ex.sprn's paths.
- Bench gap, form C: SPB (WB's writer at the EX edge left out) passes 8 of 8. Counted (`COV58C`, four seeds): no reader
  ever left EX as WB's writer of its SPR left (an mtspr three ahead of the mfspr); M2's and WB's bypasses in M1 a few
  times. The form needs that pattern in tb58 before it can be trusted.
- Not priced in cycles (none of the forms costs one).
- (2026-11-30) held for a decision: which forms go into v59. A and C are local; B and B2 each move one to two levels
  onto a neighbour that has +0.4 to +1.2 ns today, so only a fit tells.
- (2026-11-30) decided: v59 = v58 + form A + form B2 + form C + the five rows' zero-cycle forms (the BTB's take joined
  last into pc_q in keep copies, flat d.we / d.imm decodes, one-hot WB state registers, the store log's byte choices
  registered in S_FM1, st_go copies per way). Measured in the map (ROTF 0, against v58's 5,199 ALM / 7,082 ALUTs /
  6,044 registers): A +17 / +5 / +32, B2 -9 / -13 / -34, C +47 / +85 / +73; v59 in section 120. Form C counts only with
  its planted fault failing on a bench that has an mtspr one to four ahead of its mfspr (tb59).

## 120. v59 (`proto/ipipe59`, `tb59.cpp`, `tb59k.cpp`, `tools/sim59.sh`, `sim59k.sh`, `full59.sh`, `lat59.sh`; on v58)

The bench first (tb59 / tb59k): an SPR written, d - 1 independent instructions, the SPR read, d = 1 to 4 (the writer in
EX, M1, M2 or WB as the reader leaves EX), for every class the read made in EX touches: the SPRGs, SRR0 / SRR1, DSISR /
DAR (now and then another of them read), DEC (its read value taken from the pipeline: the model has no clock), XER
(mtxer / mfxer), CR (mtcrf / mfcr), RPA, and the hashes' inputs (DMISS, DCMP, IMISS, ICMP, SDR1 written with its own
value) read back or through HASH1 / HASH2. v33's SPRG block is folded in (its d = 1, 2). About 1 block in 6, 17-20 per
program; over tb59's 52 runs the reader in EX as WB's writer of its SPR leaves (COV59C) 92 times counted, M2's bypass
91, WB's 85 (each counter prints at 1 and 100). SPB (that bypass left out) now fails 14 of 16 (it passed 8 of 8 on
tb58).

Two v58 faults found by these blocks (v58 on tb59: the same failures, same retirements), both fixed in v59 at zero
cycles:
- RPA through a bypass: an mfspr RPA one or two behind its mtspr got the bits RPA drops (20-23, 29): the M2 / WB bypass
  passed the mtspr's value unformatted (4 of tb59's 26 seeds, both ROTF, and at least 2 of tb59k's). Fix: the bypassed
  value masked for RPA.
  Planted RPB (v58's bypass) fails 8 of 16.
- HASH1 / HASH2 behind a write of their inputs: in real mode an mtspr DMISS / DCMP / IMISS / ICMP / SDR1 refetches
  nothing (m2_sync needs IR or DR), and an mfspr HASH1 one or two behind it read the hash of the old value (3 of 12
  real-mode runs). Fix: the hash's inputs with an older mtspr still in M2 or WB taken over (and in M1 when the stages
  move, for the registered hash of form C). Planted HIN fails 4 of 16 on the real-mode bench and 12 of 16 with the hash
  blocks biased to DMISS / DCMP (`-DTB59H`).
- The cycle reference for tb59 is `proto/ipipe58r` (v58 with these two fixes only; 52 of 52 on tb59 and tb59k, 12 of
  12 real mode and wrong BTB targets).

v59 = v58 + forms A, B2 and C (section 119) + the five rows' forms, each with an assertion against v58's form and a
planted fault (fails of 16, tb59 eight seeds, ROTF 0 and 1):
- A, M1's result in two registers by class: m1_res = m1_rr | m1_rf. MRS (the rotate's class left out) 8 (all at ROTF 0;
  at ROTF 1 the class is empty).
- B2, the page chosen as the lookup's registers load (lk_paq) and the per-way hit made in M1 (m2_hw, m2_okq, rl_hw);
  asserted equal to v58's group compares and lk_paq to lk_pa. PAQ (entry 3's page never taken) 15.
- C, the SPR read made in EX (m1_spc, the class one-hot m1_kg, byp2_q / bypw_q, rpk_q, HASH in hn1 / hn2 registers);
  asserted equal to the M1 read whenever it is taken into M2. SPB 14 (16 in the full round), RPB 8, HIN 4 / 12 (above).
- BTB -> pc_q: the take's register terms (bt_g) and four keep copies of the tag compare, each joined last into its quarter
  of pc_q; asserted equal to v58's pc_q choice. BTK (one copy against the wrong tag) 16. (A copy of the top quarter
  first: 0 of 16, because the top six bits of target and pc are equal in the bench's pages.)
- d.we / d.imm as flat decodes (opcode set, op 31's XO set; d.imm's kind one-hot then an AND-OR); asserted equal to the
  case's on every word decoded. DWE (lmw left out) 14, DIM (the link value a word off) 16. (subfme's -1 left out first: 6.)
- The WB state machine as one-hot registers (sh_q, each state's entries in sh_n; the case dispatched on sh_q, st_q kept
  for the check only); asserted sh_q == 1 << st_q. SHQ (S_CO's way into S_EI left out) 12.
- The store log's byte choices made in S_FM1 (fb_sel, 8 registers); asserted equal to v58's merge in S_FM2. FBS (the
  store's lanes not looked at) 9. (The oldest store first: 0 of 16, two logged stores on one byte being rare.)
- st_go per way (run_w, wbv_w, wbs_w, dont_merge copies); asserted equal to st_go, and the hold copies' check includes
  run_w. STW (way 3's copy not cleared by the walk's fault) 16.

Map (Quartus 17, ROTF 0, `tools/pmapp.sh`): v59 5,453 ALM, 7,432 ALUTs, 6,133 registers; v58 5,199 / 7,082 / 6,044: +254
/ +350 / +89. By parts: A + B2 + C 5,300 / 7,221 / 6,115 (+101 / +139 / +71); with the BTB copies, the flat decodes, the
byte choices and the st_go copies 5,380 / 7,330 / 6,132 (+80 / +109 / +17); the one-hot state +13 / +13 / +1; the RPA
and HASH fixes +60 / +89 / +1 (the hash's inputs muxed three ways ahead of hn1 / hn2).

Bench pass v59 (2026-11-30): `proto/ipipe59/ipipe.sv` on `proto/ipipe59/tb59.cpp`, `tools/full59.sh 59`
(`logs/full59_r3.txt`): tb59 52 of 52, tb59k (TBK_UK, TBK_ISI) 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real
mode, 16 of 16 D-eviction, 16 of 16 I-eviction; real mode with TB59H 16 of 16; cycle counts equal to v58r's on every
run (tb59 52, tb59k 52, real 12, BTB 12); latency loops (`tools/lat59.sh`, 34 patterns) equal to v58's; planted MRS 8,
PAQ 15, SPB 16, RPB 8, HIN 4 (12 with TB59H, real mode), DWE 14, DIM 16, BTK 16, FBS 9, STW 16, SHQ 12. Quartus 17
analysis and elaboration successful.

Fit plan: probeZ59 seeds 1-3 from `wt/pZ59` (wt/pZ58 with cf_ipipe.sv = proto/ipipe59/ipipe.sv; `fits/probeZ59_s*` are
free), `KEEPDB=1 tools/prb.sh pZ59 probeZ59 N 30`, each in its own 7 GB scope, seeds 1 and 2 together, seed 3 when one
finishes. Held until the go.

- (2026-11-30) decided: v59's +254 ALM over v58 accepted for timing; for later, an area pass to return and reduce it.
  Measured (Quartus 17 map, ROTF 0; ALM / ALUTs / registers against v58's 5,199 / 7,082 / 6,044): forms A + B2 + C
  +101 / +139 / +71; the five path forms (the BTB's keep copies, the flat d.we / d.imm, the store log's byte choices,
  the st_go copies) +80 / +109 / +17; the one-hot WB state +13 / +13 / +1; the RPA and HASH fixes +60 / +89 / +1, nearly
  all of it the HASH takeover (five 32-bit inputs, each muxed from M1's, M2's and WB's writer ahead of hn1 / hn2).
  Likely to come back cheaper (not built): the HASH takeover after the last_i select and on the bits the hash reads only
  (one EA's 16, one compare value's 19, SDR1's 25, instead of five whole words); the BTB's four keep copies, and the
  st_go copies a way, cut to what the fits show is needed; d.imm's flat form for the late kinds only (the link value's
  incrementer and the masks may be duplicated against the case); and form C's HASH registers merged with the fix's
  takeover (both make the hash ahead).

## 121. v59 in the chip (three seeds)

| fit (140 MHz, dual, release) | setup slow 100 / -40 (ns) | failing endpoints | negative slack summed, slow 100 / -40 | hold slow 100 / -40 / fast 100 / -40 | probe ALM |
|---|---|---|---|---|---|
| probeZ59 seed 1 | -0.667 / -0.480 | 63 / 38 | -11.13 / -7.06 | +0.182 / +0.130 / +0.146 / +0.095 | 5,279 |
| probeZ59 seed 2 | -0.726 / -0.451 | 71 / 52 | -19.31 / -11.42 | +0.316 / +0.333 / +0.177 / +0.161 | 5,269 |
| probeZ59 seed 3 | -0.439 / -0.306 | 43 / 30 | -8.73 / -3.14 | +0.391 / +0.341 / +0.178 / +0.145 | 5,279 |

Fast-corner setup +2.48 to +3.41. Chip 77 % ALM, 417 M10K, 80 DSP. Hold positive everywhere, but seed 1's fell to +0.095
(fast -40) from v58's +0.163. v59 does not close; the gate stays shut.

| version | seed 1: worst 100 / -40, summed (endpoints) | seed 2 | seed 3 | worst of three | summed, three seeds | hold, worst |
|---|---|---|---|---|---|---|
| v54 | -0.331 / -0.104, -6.28 (38) | -0.363 / -0.441, -5.35 (43) | -0.403 / -0.346, -15.49 (82) | -0.441 | -27.12 | +0.135 |
| v55 | -0.227 / -0.402, -0.89 (9) | -0.480 / -0.476, -12.12 (77) | -0.557 / -0.440, -3.23 (21) | -0.557 | -16.25 | +0.079 |
| v56 | -0.617 / -0.537, -30.49 (172) | -0.333 / -0.341, -1.44 (12) | -0.528 / -0.427, -5.19 (29) | -0.617 | -37.12 | +0.143 |
| v57 | -0.765 / -0.634, -16.26 (98) | -0.522 / -0.295, -4.13 (21) | -0.397 / -0.294, -2.54 (20) | -0.765 | -22.93 | +0.162 |
| v58 | -0.624 / -0.752, -9.45 (57) | -0.585 / -0.409, -6.73 (40) | -0.297 / -0.248, -3.13 (32) | -0.752 | -19.31 | +0.163 |
| v59 | -0.667 / -0.480, -11.13 (63) | -0.726 / -0.451, -19.31 (71) | -0.439 / -0.306, -8.73 (43) | -0.726 | -39.17 | +0.095 |

- The multiply (`pz51.tcl`): into the DSPs +0.45 to +0.75, DSP -> m2_res +0.31 to +1.03, the divider +0.28 / +0.16, -0.16 /
  -0.02, +0.16 / +0.15. `cmp107.py`: 37, 35, 38 of 41. `att54.py`: 65 / 85 / 90 % of the summed slack is in families not
  listed in probeZ53n (seed placement), 33 / 11 / 11 % the multiply's.
- What the forms did (`tools/pzpath9.tcl`, slow 100, seeds 1 / 2 / 3):
  - The loops they were for: m2_hw -> run_* +0.01 / +0.22 / +0.11 (v58 m2_h4 -> run_e -0.54 at worst, >+0.49 in v58's
    own fits); M1's SPR read (m1_kg / m1_spc / byp*_q -> m2_res) +0.26 to +0.65 (m1.sprn -> m2_res was -0.16 to -0.25);
    last_i_q -> m2_res gone; f2_w -> d.we +1.71 to +2.29 (was +0.004 to -0.01); fb_sel -> wb_res +0.33 to +0.95 (fm_m
    -> wb_res was -0.28); the store's array enables +0.07 to +0.54; BTB -> pc_q +0.17 to +0.53; the one-hot state's
    entries (-> sh_q) +0.15 to +0.63, m2_v -> st_q.S_EI gone.
  - Not as designed: op_xb -> m1_rr -0.54 / +0.45 / +0.20 (seed 1: 7 levels, op_xb -> cntlzw's tree -> three LUTs of
    rcv_ = rotv | clzv -> m1_rr: the rotate's mask and sign terms and cntlzw still share the last LUTs; cntlzw needs a
    register of its own for the split to work); f2_w -> d.imm +0.30 / +0.39 / +0.32 (6-8 cells: the flat form gained
    little on d.imm).
  - Where the forms moved the slack, as section 119 expected: op_xb -> lk_paq -0.10 / -0.51 / -0.34 (12 endpoints on
    seed 2: the micro-TLB compare then the page's AND-OR, 5-7 levels); the tag RAM -> m2_hw -0.13 / +0.83 / +0.47 and
    -> m2_okq +0.10 / +0.68 / +0.32; the HASH takeover into hn1 / hn2 -0.18 (wb_v), -0.41 (m2.sprn, 7 levels), -0.06
    (wb.sprn); sh_q[S_FM2] -> wb_res -0.49 / -0.13 / -0.20 (v58's st_q.S_FM2 -> wb_res family, renamed).
- The tally's families against +0.5 ns (`tools/fam58.py`, now following v59's renamed registers; `logs/fam59.txt`): 18
  of 37 at or above +0.5 in every fit and corner (v58: 14), 19 under it somewhere, 12 negative somewhere (v58: 13).
  Worst: op_xb -> crl_q -0.60, op_xb -> m1_res (m1_rr) -0.54, lk_uh -> m2_h4 (now op_xb -> lk_paq) -0.51, hr_b -> op_yb
  -0.45, m2_res -> op_y / op_yb -0.43 / -0.41, hr_a -> op_xb -0.40.
- New on the lists: dec_pend -> run_c / run_w (-0.73 / -0.57, seed 2: the decrementer's interrupt into the hold copies,
  now ten of them), m2_pv -> run_ah (-0.53), msr_q -> sh (-0.51), flq -> qm_ne / h_v (-0.67 / -0.57, seed 1), r_rst ->
  pc_q (22 endpoints, -0.34, seed 3), crl2_q -> crl_q (-0.34), m2_word -> op_x (-0.44).
- Not converging: v59 removes the families it was built for, but the worst of three stays at -0.73 ns and the summed
  slack doubled (-39.2 against -19.3), most of it placement of paths v59 did not touch (att54: 65-90 % not listed in
  probeZ53n). The probe grew by about 150-190 ALM in the chip (5,269-5,279 against 5,088-5,126).
- Kept databases: probeZ53n, probeZ57 s1-3, probeZ58 s1-3, probeZ59 s1-3.

## 122. Design note (no RTL): the operand / forward network and the hold network

(2026-11-30) decided: no more path-by-path rounds. The CPU closes 140 MHz with zero added cycles and no clock split;
the fix is structural. This note comes before any RTL; nothing is built until it is read and agreed.

### (a) Measured: where the failing slack is

`tools/net122.py`, `logs/net122.txt`; slow 100 C paths from probe_worst.txt (slow -40 C where the list was kept).
Forward network = an operand register's D side (op_x / op_y / op_s / op_xa / op_ya / op_xb / op_yb) or a path out of
an operand register into EX's consumers. Hold network = a path into or out of a hold copy (run_*), or into the head's
registers (h_v, qm_ne, h.*, s_l*, hr_*, fs_s, hz_q) and the TGPR shadows' write (sh).

| fit | forward: slack (endpoints) | hold | rest | total | slow -40 C: forward / hold / rest |
|---|---|---|---|---|---|
| probeZ57 seed 1 | -3.41 (21) | -6.73 (21) | -6.13 (56) | -16.26 | - |
| probeZ57 seed 2 | -2.16 (15) | -1.96 (6) | 0.00 (0) | -4.13 | - |
| probeZ57 seed 3 | -1.21 (9) | -0.79 (6) | -0.55 (5) | -2.54 | - |
| probeZ58 seed 1 | -6.24 (36) | -0.87 (5) | -2.34 (16) | -9.45 | -5.54 / -0.45 / -2.27 |
| probeZ58 seed 2 | -2.27 (13) | -0.88 (7) | -3.58 (20) | -6.74 | -1.33 / -0.16 / -4.30 |
| probeZ58 seed 3 | -0.26 (2) | -2.08 (18) | -0.78 (12) | -3.13 | -0.10 / -0.20 / -2.17 |
| probeZ59 seed 1 | -5.77 (32) | -1.85 (5) | -3.51 (26) | -11.13 | -4.13 / -0.76 / -2.17 |
| probeZ59 seed 2 | -9.97 (36) | -6.69 (16) | -2.65 (19) | -19.31 | -8.00 / -2.54 / -0.88 |
| probeZ59 seed 3 | -2.26 (13) | -0.39 (2) | -6.08 (28) | -8.73 | -1.19 / -0.19 / -1.76 |
| nine fits | -33.55 (177, 41 %) | -22.23 (86, 27 %) | -25.62 (182, 31 %) | -81.41 | -20.29 / -4.30 / -13.54 |

- Forward, largest summed: op_xb -> lk_paq -5.91, op_xb -> crl_q -2.06, op_xb -> ca_q -1.71, fs_x -> op_xb -1.53,
  hr_a -> op_xb -1.50, m2_res -> op_yb -1.47, m2_res -> op_y -1.30, op_xb -> m1_res -1.30, ht_a -> op_xb -1.28.
- Hold: run_a -> h.dm -3.13, dec_pend -> run_w -2.22, flq -> h_v -2.06, run_e -> wb_dq4 -1.79, flq -> qm_ne -1.54,
  run_a -> h_v -1.52, msr_q -> sh -1.41, dec_pend -> run_c -0.73, m2_h4 -> run_d -0.72.
- Rest: one-offs by seed: r_rst -> pc_q -5.34 (probeZ59 seed 3 only), f2_w -> d.imm -3.66, m2_exc / dec_pend ->
  exc_tgt_q, exc_q -> dmiss_q, the SPR read and the WB choosers (sh_q / wb.ld -> wb_res). M2's result choice (m1.sprn /
  m1.slow -> m2_res) is the forward network's producer side; counted in rest.
- The two networks hold 68 % of the failing slack over nine fits (64 % at slow -40 C over the six fits with that list).

The same families in v48 (probeZ48, which closed: worst +0.001 to +0.096 ns at slow 100 C; the pipeline 4,448-4,470 ALM
in the chip) against v59 (5,269-5,279 ALM), worst of three seeds, slow 100 C:

| family | v48: slack, levels, routing ns | v59 |
|---|---|---|
| hr_a -> op_xb | +0.35, 4, 4.2 | -0.40, 4, 4.5 |
| m2_res -> op_y | +0.29, 3, 4.9 | -0.43, 4, 5.0 |
| fs_x -> op_xb | +0.14, 2, 4.5 | -0.22, 4, 4.8 |
| m2_word -> op_ya / op_xb | +0.50, 4, 5.1 | -0.22, 3, 5.7 |
| op_xb -> crl_q | +0.43, 5, 3.8 | -0.60, 5, 4.5 |
| op_xb -> ca_q | +0.72, 6, 3.5 | -0.40, 6, 4.2 |
| op_xb -> m1_res (m1_rr) | +0.24, 4, 4.4 | -0.54, 7, 4.3 |
| op_xb -> lk_uh (lk_paq) | +0.97, 3, 3.5 | -0.51, 5, 5.0 |
| m2_h4 -> run_e (m2_hw) | +0.09, 6, 4.2 | +0.75, 4, 3.7 |
| run_a -> h_v | +0.17, 5, 5.2 | (h.dm -0.47, 4, 5.3) |
| run_a -> s_l3 | +0.29, 6, 4.3 | - |
| msr_q -> run_a | +1.05, 5, 4.3 | -0.51, 4, 5.5 (msr_q -> sh) |

Most families have the levels they had in v48 and 0.3-1.2 ns more routing; the pipeline is 820 ALM larger in the
same chip fill (76-77 %). The groups that went on since v48 (multiply, divide, group C, the MMU's walk) widened the
sources and sinks of the same two networks. So any fix has to take levels out and also not add area around these
registers. The levels alone gave v48 +0.1 to +0.4; with today's routing they need to be one to two levels shorter.

### (b) The forward network

Today (v58 / v59): each operand register loads at issue from a four-way choice {the file's MLAB word, EX's sum, EX's
logical / mid result, "others" = the AND-OR of M2's value, M1's result, WB's result, a shadow, the immediate, LR, CTR,
sh}, in four copies (op_x / op_y the ALU, op_xb / op_yb the rotator, compare, divider and DSP LUTs, op_xa / op_ya the
address, op_s the store). EX's own result reaches EX by EX's sum -> the choice -> the operand registers. Every
operand copy therefore has EX's adder and the file's read and every forward on its D side, and the routing to the
copies is where the slack goes.

The design. The same idea as the 603e's rename registers (603e manual 6.3.3.1: results are held in rename registers
before they are committed, and an instruction's operands come from a rename register or the file, tagged at
dispatch; 1.1.1: "independent pipelines with feed-forwarding"):
1. The only single-cycle loop: EX's result, registered at EX's end (M1's result register), back into EX through a 2:1
   in front of each consumer: a = f1 ? m1_res : o, f1 a register set at issue when the operand's producer is the uop
   leaving EX in the issue cycle (today's fsg / fx bits). One copy of the 2:1 per consumer group (keep), each one LUT:
   ALU (adder, logic), rotator and cntlzw, compare, address (adder and micro-TLB compare), the DSPs' input LUTs (which
   are a LUT per operand bit already: the 2:1 goes into that LUT, no level added).
2. Every other source chosen a cycle early into the operand register o, from registers only, with one-hot select
   registers made a cycle early (today's fs_* without the EX bits):
   - d = 2: M1's result (m1_rr | m1_rf | m1_cz, registers);
   - d = 3: M2's value: m2_res (a register) and the load's word as (select & m2_word & m2_wm) inside the same AND-OR
     (no gate level ahead of it);
   - d = 4: WB's result (wb_res);
   - d = 5: the value WB wrote at the last edge, kept a cycle (a register, pw_res, new);
   - d >= 6: the file, read a cycle early into a register (rf_q, new): the MLAB read address is the head's register
     numbers as they will be next cycle (the head staying, the next entry moving up, or the push), so the read has a
     cycle of its own; what it misses (a write at the read's own edge) is d = 5 and comes from pw_res;
   - the shadows, the immediate, LR, CTR and sh made a cycle early into one "others" register for y (they are known
     then; LR / CTR written by a uop ahead already make the head wait (ylr / yctr) as today).
   The operand register's D is then an AND-OR of six registered sources (x: m1, m2_res, m2_word, wb, pw, rf; y: the
   same and others): two LUT levels, no adder, no MLAB read in front.
3. The compare split: equality as a 32-bit XNOR tree (two levels) beside the subtractor's carry (the carry chain), on
   the compare's own copy of the 2:1 for both trees; LT / GT / EQ joined at the last LUT into crl_q (v58's CRJ form).
   With d = 1 both outcomes are computed: eq / lt on m1_res and on o in parallel, the 2:1 at the end, so the compare
   has no 2:1 in front of it.
4. CA and the rotator: the carry in of the uop behind (ex_cin_q) stays a 1-LUT loop on EX's own carry (it is EX's
   result too); sra_ca and the rotator take their own copy of the 2:1 so the ALU's copy feeds only the adder and the
   logic. srawi's sign and CA from the rotator's copy.
5. cntlzw into its own register (m1_cz, 6 bits) beside m1_rr / m1_rf: what form A meant to do. In v59 the cntlzw tree
   and the rotate's mask / sign terms still share the last three LUTs (op_xb -> m1_rr -0.54, 7 levels, probeZ59 s1).
6. The micro-TLB page compare (op_xb -> lk_paq, the largest forward family, -5.9 ns summed): its base is rA. Both
   outcomes: the compare against o_x (a register, two levels) and against m1_res (two levels) in parallel, f1 at the
   end, then B2's page AND-OR (two levels). (v59 has op_xb -> compare -> lk_wok's terms -> the AND-OR, 5-7 levels.)

Each bypass distance with v59's cycles (consumer C enters EX at edge E; its producer P at distance d entered EX at E - d
with no bubble between, so in the issue cycle E - 1 P is in EX (d = 1), M1 (2), M2 (3), WB (4), or left WB at edge
E - 1 (5) or earlier (6+)):

| d | v58 / v59 source, into o at edge E | new | cycles |
|---|---|---|---|
| 1 | EX's sum / logic result (combinational) | m1_res during E, through the 2:1 | same: C in EX at E either way |
| 2 | m1_res | m1_res | same |
| 3 | M2's value (m2_val, a gate ahead) | m2_res, m2_word & m2_wm in the AND-OR | same |
| 4 | wb_res | wb_res | same |
| 5 | the file (written at E - 1, read in E - 1) | pw_res (the value written at E - 1) | same |
| 6+ | the file | rf_q (the file read in E - 2) | same |

With a bubble between P and C (a hazard wait, a hold), "distance" is counted in EX-leaves, as fs_* already does
(fsel's fi / fn: the slot's stage next cycle); the new selects are the same function. When the whole pipeline holds, C,
P and the registers hold together; when an issue is taken back (m2_hb, undo_q), C issues again later with selects made
again, as today. The mid / late classes (rotate at ROTF 0, the multiply, loads, shifts by a register, sraw / srawi)
decide when C may issue; that rule is not touched, so the issue cycle of every uop is v59's. Checked by assertion:
the 2:1's output equals v59's operand value for every uop in EX, and rf_q / pw_res equal the file's word as v59 reads
it at issue.

### (c) The hold network

Today: run_n = S_RUN ? !(m2_hb || ev_go) : the slow path's exits; ten copies (run_a .. run_e, run_ah, run_w x 4).
run_n's late inputs: m2_bad (M2's hit registers, store-to-load, the injected miss, the predicted way, no-write, the
fault, and irq_take = MSR[EE] && (int_q || dec_pend) && m2_v && !m2.cont), m2_dw, ev_go. The copies then drive the
enables: issue = h_v && !hz_q && run_ah && drain0_q (&& !flush) into the head (h.*, s_l*, hr_*, fs_*, hz_q), the stages,
WB's choosers (run_e -> wb_dq4 / wb_res), and the flush (flq) clears the queue (h_v, qm_ne).

The design: every stage's enable is a register, and every term into that register's D is a register or one LUT of
registers; no term comes from a later stage's combinational logic in the same cycle.
1. irq: a register ip_q = MSR[EE] && (int || dec_pend) made from their next values (int_q's input, dec_pend's D,
   msr_q's D); irq_take = ip_q && m2_v && !m2.cont joins m2_bad's own LUT (dec_pend -> run_w / run_c -0.57 / -0.73,
   msr_q -> run_* -0.51: three levels to two).
2. m2_bad from registers in two levels (B2's m2_hw / m2_okq already; m2_stl, m2_ist, m2_ldp, m2_nw, m2_exc, m2_chk,
   m2_v are registers): m2_bad -> run_n -> copy. run_n is made again in each copy's own LUT (keep), so no copy's D is a
   1.8 ns hop from a shared LUT (m2_hw -> run_e asdata 1.78 ns, probeZ56 s1).
3. The head's enable: issue in four keep copies (head fields, slots s_*, register numbers hr_*, selects fs_*), each from
   the registers h_v, hz_q, run_ah, drain0_q, flq; the flush term joins at the last LUT of h_v / qm_ne / qn (flq ->
   h_v -0.57, flq -> qm_ne -0.67: the queue's count first, the flush's clear last).
4. The TGPR shadows' write select (msr_q -> sh -0.51): MSR[TGPR] && rd < 4 made as a register when the uop enters WB
   (wb_tg), so the shadow write enable is one LUT of registers.
5. WB's choosers by run_e (run_e -> wb_dq4 -1.79 summed): v58's DQS form (the hold joined last) stays; run_e's copy for
   them is its own register (one of the existing copies moved, not a new one).

Each stall cause, its cycles:

| cause | where it is known | new | cycles |
|---|---|---|---|
| D-miss / wrong way / store-to-load / injected miss (m2_bad) | M2, from registers (B2) | the same terms, two levels into each copy | same |
| divide not done (m2_dw) | M2, dv_run a register | same | same |
| eviction (ev_go) | registers | same | same |
| SPR / MMU sync, rfi, mtmsr (m2_sync -> exc_q, flq) | M2 -> registers | flq joins last in the queue | same |
| dec_pend / external interrupt (irq_take) | registers | ip_q from next values, equal to v59's term (asserted) | same |
| MSR changes (EE, PR, TGPR) | written only at exc_q (a flush) | ip_q / wb_tg from msr_q's next value | same |
| WB's slow paths (S_FIX, S_FM2, S_DIV, S_IC, S_BRV ...) | sh_q (v59) | same | same |
| flush | flq (v58) | same | same |

No cause needs a cycle. The one term that is not a register is m2_bad itself (two levels from M2's registers). Making
it a register would mean the hit, its AND and the "bad" combine all in M1: tag RAM -> m2_hw is -0.13 to +0.83 today
with one level after the compare, and two more levels there would fail; or the hold falling a cycle later, which is a
cycle on every lookup that is not good (the cycle form of section 118). Not taken. A skid (stages accept while the
next holds) is not needed: every cause above is known by the cycle in which today's registered hold is made.

### (d) Levels, estimated slack and area

Estimates (marked e): a level removed is worth 0.45-0.6 ns here (cell 0.35-0.55 plus a short hop), routing as in v59.

| path | v59 worst: slack, levels | new: levels | e: slack |
|---|---|---|---|
| hr_a -> op_xb (the file) | -0.40, 4 | head next -> MLAB -> rf_q 2 (a cycle of its own); rf_q -> o 2 | +0.6 / +0.5 |
| m2_res / m2_word -> op_* | -0.43, 3-4 | 2 | +0.1 to +0.5 |
| fs_x -> op_xb (selects) | -0.22, 4 | 2 | +0.6 |
| ht_a / sh -> op_* (shadows) | -0.68 summed, 3-4 | others register -> o 2 | +0.5 |
| EX -> EX (m1_res -> 2:1 -> adder -> m1_res) | (today sum -> op 3-4, inside the families above) | 2:1 1, adder carry, result OR 1 | +0.5 to +1.0 |
| op_xb -> crl_q | -0.60, 5-6 | two trees on registers 2, 2:1 1, join 1: 4 | -0.1 to +0.4 |
| op_xb -> ca_q | -0.40, 6 | rotator's 2:1 1, rotate 2, CA 1-2: 4-5 | 0 to +0.4 |
| op_xb -> m1_rr (cntlzw) | -0.54, 7 | 2:1 1, tree 3, m1_cz: 4 | +0.6 |
| op_xb -> lk_paq | -0.51, 5-7 | compare 2 ‖ 2, select 1, page AND-OR 2: 5 | -0.2 to +0.3 |
| dec_pend / msr_q -> run_* | -0.73, 4 | ip_q: 3 | -0.2 to +0.2 |
| m2_hw -> run_* | +0.01 to +0.22, 4 (v59) | 3, a run_n LUT per copy | +0.5 |
| run_a -> h.* / h_v / s_l* | -0.47, 4-5 | issue copy 1, head mux 1-2 | +0.3 |
| flq -> h_v / qm_ne | -0.67, 4-5 | 2-3 | +0.3 |
| msr_q -> sh | -0.51, 3 | wb_tg -> enable 1 | +0.8 |

Two forward paths stay marginal by this estimate: the compare into crl_q and the micro-TLB into lk_paq. Both carry
v59's routing; they close only if the operand registers' fan-out drops as planned (the 2:1 copies sit by their
consumers, and the operand registers no longer feed every EX consumer through one choice).

Area, against v59 (5,453 / 7,432 / 6,133 in the map; e = estimate):
- Forward: rf_q (x, y, s: 96 registers), pw_res (32), the others register (32), select registers: e +90 ALM; the 2:1
  copies (ALU 64, rotator 64, compare 64 with both trees, address 24 and both micro-TLB compares 2 x 4 x 20-bit): e +170
  ALM; the compare's equality trees e +25; m1_cz e +5. Out: EX's sum and logic inputs on the four operand choices
  (v58's NXD copies of a 4:1 now an AND-OR of registers) e -60. Net e +230 ALM.
- Hold: ip_q, wb_tg, run_n per copy, issue copies, flush last: e +30 ALM.
- Made redundant by the redesign (out): v59's st_go copies a way (run_w / wbv_w / wbs_w, 12 registers + their
  LUTs, e -10 ALM: the store's enables take run_e's own copy), v59's flat d.imm (no gain in the fits: +0.30 to +0.39,
  e -20 ALM, not in either network), v58's NXD fourth copy (op_xa / op_ya stay only for the address adder's low bits)
  e -15. Still needed: B2 (the hold side), form C (the SPR read), the one-hot state, the two bug fixes, form A's split
  (with m1_cz added).
- Net: e +215 ALM over v59, e +470 over v58: the pipeline at about 5,670 ALM in the map. That is the opposite of what
  (a) says routing needs. The new registers are where the area goes (rf_q and the 2:1 copies). Options to offset it, in
  the order I would take them: the area pass of section 120 (the HASH takeover cut to the hash's bits, e -40; the BTB
  keep copies, e -10); the rf_q read only for x and y (s, the store's data, is late class and can stay on the file,
  e -20); the 2:1 copies merged where two consumers sit in one LAB.

Base: v59, not v58. v58 lacks the two bug fixes and v59's closed loops (the M2 hit into the hold, the SPR read, d.we,
the store log, the state machine), and the redesign keeps those. What it replaces: the operand choice (NXD), the
st_go copies, flat d.imm.

Open, for the decision:
- The levels estimate closes the hold network with margin (+0.2 to +0.8) and most of the forward network (+0.5 to
  +0.6), but the compare and the micro-TLB stay at -0.2 to +0.4 at today's routing.
- The area grows by e +215 ALM where (a) says routing grew with area. The levels win is larger than the routing loss
  from 4 % more ALM by v48 -> v59's measure (820 ALM for 0.3-1.2 ns), but that is a rough guide.
- Order: the hold network first (smaller, e +30 ALM, the larger slack per ALM), then the forward network, each as
  its own version with the full bench and a three-seed fit; or both at once, one fit round fewer.

(2026-11-30) decided: v60, on v59, has both networks in one version, with no net area growth over v59 (its ROTF 0 map at
or under 5,453 ALM).

### (b2) The two marginal paths, before any RTL

Point by point in probeZ59 s2 (`tools/pzpath10.tcl`, slow 100 C):
- op_xb -> crl_q -0.60: op_xb -> Equal (2 LUTs, the equality) -> ex_crv's EQ bit (2 LUTs) -> the GT bit (1 LUT: GT is
  !LT && !EQ, so it waits for EQ) -> crl_q. Five levels, 4.5 ns of routing.
- op_xb -> lk_paq -0.51: op_xb -> the micro-TLB compare (Equal, 1 LUT) -> lk_pv's terms (2 LUTs, shared by Quartus with
  lk_wok) -> lk_wok's term -> pasel (B2's page AND-OR) -> lk_paq. Five levels; lk_wok itself -0.37 on the same chain.

Both start from op_xb, which is a register. A late 2:1 behind the operand registers (section 122 (b), item 1) would put
one more level in front of both. So the d = 1 choice stays on the operand registers' D side, as v58 has it (EX's sum
or logic result -> the choice's last LUT -> the operand register), and every EX consumer starts from a register. The
loop is then the adder through one LUT into the operand register: "EX's own result fed back through at most a 2:1"
with the 2:1 ahead of the register rather than behind it (the choice's last LUT takes the select code, EX's sum, EX's
logic result and one more input: the register file's word, now a register too, below). What changes in (b): the other
sources come from registers only (the file read a cycle early into rf_q, the shadows with it); no 2:1 behind the
operand registers.

The compare (crl_q): LT, GT and EQ in parallel, each joined at the last LUT.
- EQ: a 32-bit XNOR-AND tree, two levels from op_xb / op_yb.
- LT: the subtractor's carry chain on the sign-corrected operands (as today).
- GT: its own carry chain, the operands the other way round (y < x), not !LT && !EQ.
- The field into ex_crv: c_pl ? {LT, GT, EQ, SO} : crv_o, one LUT a bit (v58's CRJ, keep), and crl_q's enable from
  registers. EQ -> crl_q: 2 + 1 = 3 levels (was 5); LT / GT: the chain, then 1. Estimate (0.45-0.55 ns a level, v59's
  routing): -0.60 + 2 levels = +0.3 to +0.5. Cost: a second 33-bit chain, about 20 ALM.

The micro-TLB (lk_paq): B3, neither B nor B2. The lookup's registers keep the entry's number encoded (lk_ue, 2 bits)
and whether any entry hit (lk_any); the page is chosen in M1, pa = du_pa[lk_ue] (a 4:1 from registers), ahead of the
tag compare and the per-way AND of B2 (m2_hw / m2_okq / rl_hw stay). lk_wok, lk_wi and lk_wg go to M1 the same way
(du_w / du_wi / du_wg [lk_ue] && lk_any). The lookup's edge then has only the 20-bit compare and the encode: op_xb ->
Equal (2) -> lk_ue / lk_any (1, the replay's choice in the same LUT): 3 levels (was 5); v48 had op_xb -> lk_uh at 3
levels, +0.97; v58 +0.37 to +0.69. Estimate -0.51 + 2 levels = +0.4 to +0.6. In M1: lk_ue -> pa (1) -> the group
compare (1) -> the AND (1-2) -> m2_hw: 3-4 levels from registers where B2's lk_paq -> m2_hw was 3-4 at +0.80 / +2.21 /
+1.27; the tag RAM -> m2_hw path is B2's (unchanged). Cost: 20 lk_paq registers out, 3 in; the AND-OR moves to M1 as
a 4:1: about -10 ALM. B (sixteen compares) would end lk_paq too but costs +57 ALM over B2 and puts two levels on the
RAM side (-0.13 at worst today): not taken.

Both paths clear +0.3 by the estimate without a cycle, so v60 goes ahead.

## 123. v60 (`proto/ipipe60`, on v59; the bench is tb59 / tb59k; `tools/full60.sh`, `lat59.sh 60`)

What went in (section 122, (b2)):
- Forward network:
  - The register file's x and y ports are read a cycle early, at the head's register numbers as they will be next
    cycle (hn_ra / hn_rb, with the shadow flag ht_an / ht_bn), into registers rf_qa / rf_qb. WB's write at that edge is
    taken over, and a TGPR shadow's word comes with it. The operand choice takes the file's word from a register, and
    the shadow term leaves the "others" choice. The store's port s reads as before.
  - The compare: GT from its own chain (y < x), so LT, GT and EQ each join the field at its last LUT.
  - The micro-TLB (B3): the lookup keeps lk_ue / lk_any. The page (lpa_q too) and the entry's W / WI / WG are chosen
    in M1 by the number (lk_paq out).
  - cntlzw into its own register m1_cz.
  - d = 1 stays on the operand registers' D side; every EX consumer starts from a register.
- Hold network:
  - ip_q = MSR[EE] && (int || dec_pend), made from their next values. irq_take = ip_q && m2_v && !m2.cont.
  - The hold's next value is made in each copy's own LUT: rn_a .. rn_e, rn_h from the shared slow part.
  - The queue's count is made from terms without the flush (qn_d: f3_v, issue_d); the flush clears it at the register.
  - MSR[TGPR] for the file's write is a copy a cycle behind (tgw_q).
  - Not built: the issue copies of (c) item 3 (the v59 fits showed no run_a -> head family; area).
- Area cuts (section 120 list):
  - v59's st_go copies a way are out.
  - The BTB's take is in two keep copies, not four.
  - d.imm is the case's again; the flat form is kept for the check only, and d.we stays flat.
  - The HASH takeover is on the bits the hash reads only, after the miss kind's select. Form C's hash registers are
    the hash's parts (h_pq 19 bits, h_sq 25), with HASH1 / HASH2 made from them in M1's read.

Map (Quartus 17, ROTF 0, `tools/pmapp.sh`):

| | ALM | ALUTs | registers |
|---|---|---|---|
| v59 | 5,453 | 7,432 | 6,133 |
| v59 + the area cuts only (`proto/ipipe60c`) | 5,326 (-127) | 7,232 | 6,130 |
| + B3, GT's chain, m1_cz (`proto/ipipe60s1`) | 5,312 (-14) | 7,202 | 6,114 |
| + rf_qa / rf_qb, ip_q, the hold's LUT per copy, qn_d, tgw_q = v60 | 5,331 (+19) | 7,259 | 6,180 |
| v60 against v59 | -122 | -173 | +47 |

Proof:
- Each change has an assertion against v59's value, every cycle:
  - rf_qa / rf_qb against a 64-entry copy of the file read at the head's numbers now;
  - the queue count against v59's qn_n whenever there is no flush;
  - ip_q against MSR[EE] && (int_q || dec_pend);
  - each hold copy against run_q;
  - tgw_q against MSR[TGPR] at every write;
  - GT against !LT && !EQ;
  - lk_pau / lk_wok against v59's lk_pa and its registered lk_wok, and W / I / G against v59's AND-OR, with lk_uh
    one-hot.
- Bench pass v60 (2026-11-30): `proto/ipipe60/ipipe.sv` on `proto/ipipe59/tb59.cpp`, `tools/full60.sh 60`
  (`logs/full60_r1.txt`):
  - tb59 52 of 52, tb59k (TBK_UK, TBK_ISI) 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16
    D-eviction, 16 of 16 I-eviction; real mode with TB59H 16 of 16.
  - Cycle counts equal to v59's on every run (tb59 52, tb59k 52, real 12, BTB 12).
  - Latency loops (34 patterns) equal to v59's.
- Planted faults (failing of 16):
  - New: UE (the number's bits swapped) 16, CGT (GT unsigned always) 16, CZ (cntlzw's register left out) 7, all at
    ROTF 0 (at ROTF 1 cntlzw is fast and the register empty), 14 of 16 on sixteen ROTF 0 seeds; RFQ (WB's write not
    taken over) 16, IPQ (rfi's EE not taken) 16, QNF (a step counted as a pop) 16, RNC (one copy without the eviction)
    12, TGW (the shadows never written) 16.
  - Kept from v59: MRS 8, SPB 16, RPB 8, HIN 12 (TB59H, real mode), DWE 14, BTK 16, FBS 9, SHQ 12.
- Quartus 17 analysis and elaboration successful.

## 124. v60 in the chip (three seeds): worse; the old families are fixed, three new ones are worse than what they replaced

| fit (140 MHz, dual, release) | setup slow 100 / -40 (ns) | failing endpoints | negative slack summed, slow 100 / -40 | hold slow 100 / -40 / fast 100 / -40 | probe ALM |
|---|---|---|---|---|---|
| probeZ60 seed 1 | -0.799 / -0.747 | 97 / 125 | -25.04 / -44.43 | +0.347 / +0.348 / +0.178 / +0.157 | 5,232 |
| probeZ60 seed 2 | -0.803 / -0.882 | 124 / 124 | -30.42 / -45.58 | +0.238 / +0.233 / +0.177 / +0.141 | 5,233 |
| probeZ60 seed 3 | -0.743 / -0.806 | 58 / 70 | -12.20 / -11.98 | +0.307 / +0.273 / +0.179 / +0.151 | 5,257 |

| version | worst of three (100 / -40) | summed slow 100, three seeds | hold, worst |
|---|---|---|---|
| v57 | -0.765 | -22.93 | +0.162 |
| v58 | -0.752 | -19.31 | +0.163 |
| v59 | -0.726 | -39.17 | +0.095 |
| v60 | -0.882 | -67.66 | +0.141 |

The multiply +0.56 to +1.10, the divider +0.36 to +0.41. `cmp107.py`: 38, 39, 41 of 41. Probe 5,232-5,257 ALM in
the chip (v59 5,269-5,279).

By network (`tools/net122.py`, `logs/net123.txt`; rf_qa / rf_qb counted with the operand registers):

| | forward | hold | rest | total |
|---|---|---|---|---|
| v57, three seeds | -6.78 | -9.48 | -6.68 | -22.93 |
| v58 | -8.77 | -3.83 | -6.70 | -19.31 |
| v59 | -18.00 | -8.93 | -12.24 | -39.17 |
| v60 | -28.41 | -1.87 | -37.38 | -67.66 |
| v60, slow -40 C | -56.58 | -1.58 | -43.84 | -102.0 |

- The families v60 was for are fixed. Of the tally's 37, 26 are at or above +0.5 everywhere (v59: 18), and 3 are
  negative anywhere (v59: 12):
  - op_xb -> crl_q +0.04 / +0.26 / >1.5. It is positive, but the estimate was +0.3 to +0.5 and this misses it.
  - The micro-TLB (lk_uh -> m2_h4, op_xb -> lk_*) >1.5 on all seeds (v59 -0.51).
  - hr_a -> op_xb >1.5 (v59 -0.40), m2_res -> op_y +0.20 (v59 -0.43).
  - The hold network is down to -1.9 ns summed (v59 -8.9): m2_pv -> run_ah / run_c -0.80 / -0.49 on seed 1 are left.
- What made v60 worse:
  - The register file read a cycle early: hz_q / h_v / hp -> rf_qa / rf_qb, 5-7 levels, -26.1 ns summed over the
    three seeds (31 endpoints on seed 2), most of the slow -40 C total. The read address is the head's register
    numbers as they will be next cycle, and those come from the issue decision itself (h_v, hz_q, run_ah, drain0_q ->
    issue_d -> the head's load code -> hn_ra / hn_rb). So the decision, the MLAB read and the takeover sit in one
    cycle. Section 122 (b) assumed the read had a cycle of its own after a two-level address; it does not. v59's
    hr_a -> op_xb was 4 levels including the MLAB.
  - f2_w -> d.imm -19.8 ns summed (-0.47 to -0.74, 17-22 endpoints a seed). This is the area cut back to the case's
    d.imm: v59's flat d.imm had it at +0.30 to +0.39. Taking it out was wrong: it was not "no gain", it was the gain.
  - sh_q -> wb_dq4 -3.9 (seed 2 -0.80), the BTB -> pc_q with two copies -2.2 (-0.16 / -0.17; v59 with four
    +0.17 to +0.53), wb.sz -> wb_dq4, rdaddr_reg -> f2_w.
- Not converging, again: each version fixes its families, and the next set fails. The two network fixes that held
  (the hold, the compare / micro-TLB) are cheap. The one that did not (the early file read) is the one whose address
  depends on the cycle's own issue.
- Ways on, for the decision (none built):
  1. The file read: read every candidate the head can take next (the head's own numbers, the next entry's, the
     push's, EX's on an undo) each cycle into registers, and choose at issue. That is four reads a port, more MLAB
     copies: about +60 ALM for x and y. The issue decision then picks among registers.
  2. Or take the early read out again (v59's hr_a -> op_xb was -0.40 at worst, 4 levels): back to v59's file read
     with v60's other changes.
  3. d.imm flat again (+20 ALM in v59's attribution) and the BTB's four copies (+5): both were timing, not spare
     area.
  4. The hold's last family: M2's page-valid joined into m2_hw as the lookup's registers load (m2_hw already ANDs
     the groups; lk_pv into it a cycle early), so hit is a register.
  5. The area for these: v60 is 122 ALM under v59, so 1-4 fit inside v59's 5,453.
- Kept databases: probeZ53n, probeZ57 s1-3, probeZ58 s1-3, probeZ59 s1-3, probeZ60 s1-3.

## 125. v61 (`proto/ipipe61`, on v60; bench tb59 / tb59k; `tools/full61.sh`): the cycle each form lives in

(2026-11-30) decided: v61, on v60, corrects v60's two errors and keeps everything that worked, within the same
decision (both networks, area at or under v59's 5,453 ALM). For each form, first: the cycle it lives in and what else
is in that cycle. Section 122 missed this for the file read.

1. The register file read. The per-candidate read is not taken. Every candidate the head can take next (its own
   numbers, the next entry's, the push's, EX's on an undo) read every cycle means four reads a port. cf_regfile has one
   MLAB copy per read port, so that is six more 32 x 32 copies for x and y: twelve MLABs, about 120 ALM, and more MLAB
   than v60. Back to v59's read.
   - The read's cycle (the issue cycle, RR): the MLAB read at hr_a / hr_b, then the operand choice (nx_*), then the
     operand registers. hr_a / hr_b are registers loaded at the end of the previous cycle by the head's load code.
   - The issue decision's cycle: the decision (h_v, hz_q, run_ah, drain0_q -> issue_d -> hl* -> hn_ra) ends in the
     hr_a register a cycle before the read.
   - From hz_q / h_v to the operand registers: no path. The operand registers load on run_b, a hold copy register,
     and their D is nx_* from the MLAB (address a register) and the forwards (registers and EX's result).
   - In v60, hz_q -> issue_d -> hl1 -> hn_rb -> the MLAB -> the takeover -> rf_qb was 5-7 levels in one cycle.
2. d.imm flat again (v59's form) and the BTB's take in four keep copies again. Both were timing, not spare area.
   - d.imm's cycle: F2 -> D, the word register f2_w, then the decode, then d. Also in that cycle: the rest of the
     decode, and the case's d.imm, which is now unread.
   - The BTB's cycle: F1, the BTB's M10K read, the tag compare, then pc_q. Also in that cycle: pc_o, the other next
     PCs, from registers.
3. The page-valid into the hit registers: m2_hw <= m1_hw & lk_pv, m2_okq <= m1_hw[pw] && lk_pv, rl_hw likewise. hit
   and m2_okp are then registers.
   - Cycle: M1, with the tag RAM's output -> the group compares -> the AND -> m2_hw. lk_pv is a register and enters the
     AND's last LUT.
   - Also in M1: the page's 4:1 by lk_ue (B3), the predicted way's word and alignment.
   - In M2, the hold: m2_hw -> m2_miss -> m2_bad -> rn_* -> the hold copies, one level less than v60 (m2_pv -> hit ->
     m2_miss -> ... was 6 levels, -0.80 ns).
4. WB's four words (wb_dq4): the state's choice joined last, as wb_res's.
   - Cycle: one of WB's slow-path cycles. In S_RDB, the D RAM's read (dq_w) -> the aligner -> dq4_rd. In S_FW, the fill
     word's register (dfw_d) -> the aligner -> dq4_fw. The per-way select dq4_sf is one LUT of registers (sh_q[S_FW],
     dfw_we, dfw_wb, dfl_way).
   - Also in that cycle: M2's four words through M2's aligner (dq4_mn, registers). The hold (run_e) is a register.
   - wb_dq4's D is {run_e ? dq4_mn : S_RDB ? dq4_rd : dq4_sf ? dq4_fw : wb_dq4}, two levels after the aligned values.
     sh_q -> wb_dq4 was 6 levels (-0.80 ns, probeZ60 s2): the state, the fill-word decode, the writer's choice, then
     the hold's choice.
5. The compare register: crl_q is written by its own enable crl_we = !rst && run_c && ex_v && !flush && (ex.cmp ||
   ex.crl), all registers. ex_crv's join is then the register's D, and the enable can use the register's own enable.
   - Cycle: EX. The operand registers op_xb / op_yb feed the LT / GT trees and the EQ tree, then ex_crv's join, then
     crl_q.
   - Also in EX: the same operand registers feed the adder, the rotator, the micro-TLB compare and the DSPs.
   - v60's path was op_xb -> the comparator (2 LUTs) -> 3 LUTs of ex_crv and the nested enable -> crl_q, +0.04 ns.

v61's map (Quartus 17, ROTF 0): 5,371 ALM, 7,214 ALUTs, 6,115 registers. That is 82 ALM under v59 (5,453) and +40 over
v60 (5,331): the file read back, flat d.imm and the BTB copies in, the hold / WB / compare forms.

Proof:
- Assertions:
  - the page-valid hit registers against v59's groups with the page-valid (M2 and the replay);
  - wb_dq4 against v60's chooser (dq4_sl) every cycle;
  - crl_q against v60's nested write (crl_ref) every cycle;
  - v60's checks kept (except the early read's, gone with it).
- Bench pass v61 (2026-11-30): `proto/ipipe61/ipipe.sv` on `proto/ipipe59/tb59.cpp`, `tools/full61.sh 61`
  (`logs/full61_r1.txt`; tb59 / tb59k run again with the crl_ref check):
  - tb59 52 of 52, tb59k (TBK_UK, TBK_ISI) 52 of 52, 12 of 12 wrong BTB targets, 12 of 12 real mode, 16 of 16
    D-eviction, 16 of 16 I-eviction.
  - Cycle counts equal to v59's on every run (tb59 52, tb59k 52, real 12, BTB 12).
  - Latency loops (34) equal to v59's.
- Planted faults (failing of 16):
  - New: PVF (the page-valid not in the hit) 16; DQJ (the fill's way the wrong one) 13 (first form, the fill word's
    own flag left out: 0, because a fill word that is not WB's never arrives in S_FW); CRW (the flush not in the
    compare register's enable) 15 (0 before the crl_ref check: a compare's field written in a flush cycle is never read
    before it is written again).
  - Kept: UE 16, CGT 16, CZ 14 (ROTF 0, sixteen seeds), IPQ 16, QNF 16, RNC 12, TGW 16, MRS 8, SPB 16, RPB 8, DWE 14,
    DIM 16, BTK 16, FBS 9, SHQ 12.
- Quartus 17 analysis and elaboration successful.

## 126. v61 in the chip (three seeds): worse again, and now mostly the front end and placement

| fit (140 MHz, dual, release) | setup slow 100 / -40 (ns) | failing endpoints | negative slack summed, slow 100 / -40 | hold slow 100 / -40 / fast 100 / -40 | probe ALM |
|---|---|---|---|---|---|
| probeZ61 seed 1 | -0.848 / -0.867 | 94 / 74 | -28.34 / -22.18 | +0.231 / +0.231 / +0.150 / +0.129 | 5,215 |
| probeZ61 seed 2 | -1.167 / -1.194 | 68 / 76 | -17.06 / -17.60 | +0.372 / +0.331 / +0.178 / +0.160 | 5,210 |
| probeZ61 seed 3 | -1.755 / -1.794 | 102 / 58 | -23.98 / -16.86 | +0.391 / +0.374 / +0.178 / +0.163 | 5,191 |

| version | worst of three | summed slow 100 | forward / hold / rest | slow -40 summed (forward / hold / rest) | hold, worst |
|---|---|---|---|---|---|
| v57 | -0.765 | -22.93 | -6.78 / -9.48 / -6.68 | - | +0.162 |
| v58 | -0.752 | -19.31 | -8.77 / -3.83 / -6.70 | -16.52 (-6.97 / -0.81 / -8.74) | +0.163 |
| v59 | -0.726 | -39.17 | -18.00 / -8.93 / -12.24 | -21.62 (-13.32 / -3.49 / -4.81) | +0.095 |
| v60 | -0.882 | -67.66 | -28.41 / -1.87 / -37.38 | -102.0 (-56.58 / -1.58 / -43.84) | +0.141 |
| v61 | -1.794 | -69.38 | -17.22 / -1.17 / -50.98 | -56.63 (-16.91 / -1.34 / -38.38) | +0.129 |

The multiply +0.38 to +1.04, the divider +0.13 to +0.48. `cmp107.py`: 38, 40, 36 of 41. `att54.py`: 17 / 78 / 50 % not
listed in probeZ53n. Probe 5,191-5,215 ALM in the chip (v60 5,232-5,257, v59 5,269-5,279). `logs/net126.txt`,
`logs/fam61.txt`.

- What held:
  - The hold network: -1.17 ns over three seeds (hp -> hz_q, seed 2), against -8.93 in v59.
  - m2_pv / m2_hw -> run_* are gone; sh_q -> wb_dq4 is gone; the early read's hz_q / h_v -> rf_q* are gone.
  - Seeds 1 and 2 have the forward network at -1.05 / -0.71.
- The compare: op_xb / op_yb -> crl_q -0.27 / -0.34 (seed 1 / 2, 6-7 levels). The own-enable write did not take
  it to +0.3; it moved by placement both ways (v60 +0.04 / +0.26).
- What failed:
  - Seed 3's EX loop: op_y -> op_* -1.75 / -1.57 / -1.42 / -1.38, two levels with 5.3-5.7 ns of routing (the adder ->
    the choice -> the operand registers). Also ht_s -> op_s -1.21 and fs_x / fs_y -> op_* -0.74 to -0.88: the operand
    registers placed apart from the adder on that seed.
  - The front end, every seed: f2_w -> d.imm -10.9 ns summed (-0.50 to -0.76, 6-7 levels, with the flat form back);
    the BTB -> pc_q -8.8 (-0.31 to -0.74, four copies back); qn -> il_pg -7.3 (seed 2, the fetch's page register);
    wb_y -> pf_pa / pf_pg (the prefetched page entry), wb_ea -> rpl_ea_q.
- Over v59-v61 the rest's share went from 31 % to 74 %. The families of a version's target go each time, and the
  remainder moves between seeds by 1 ns and more with the same logic (seed 3's two-level EX loop at -1.75; v59 -0.4 at
  worst on the same path).
- Kept databases: probeZ53n, probeZ58 s1-3, probeZ59 s1-3, probeZ60 s1-3, probeZ61 s1-3 (probeZ57's deleted).

## 127. The CPU's gate measured with the rest of the chip relaxed (probeZ61r, probeZ58r)

(2026-11-30) decided: Real3D and the system side are fixed later. Until then the CPU's gate is the relaxed-rest
measurement, and it replaces the plain probe fit for the CPU from probeZ61r on, for every later version:
- In the probe tree's SDC only (never the core's own Model3.sdc), every path with both ends outside the CPU gets
  set_multicycle_path -setup 2 / -hold 1.
- Every path touching the CPU (u_cfp, the prototype; u_cpu, the system's CPU) keeps the full 140 MHz constraint,
  u_cfp's 7.143 ns set_max_delay included.
- The gate: setup and hold closed at every corner on seeds 1-3.

Why. In every plain probe fit, the rest of the chip fails worse than the CPU. The system clock (slow 100 C) per fit:

| fit | seed 1 | seed 2 | seed 3 |
|---|---|---|---|
| probeZ58 | -2.457 (TNS -1448, 3,465 endpoints) | -2.215 (-1387, 3,233) | -2.055 (-1157, 3,108) |
| probeZ59 | -1.985 (-1028, 2,941) | -2.001 (-1218, 3,139) | -1.769 (-1623, 3,891) |
| probeZ60 | -2.180 (-1686, 3,909) | -2.186 (-1406, 3,406) | -1.904 (-1285, 3,060) |
| probeZ61 | -2.147 (-1647, 4,105) | -2.269 (-1675, 3,509) | -2.340 (-1769, 3,674) |

The failing endpoints are mostly u_geo (-2.0), u_rast / u_tc (-1.46), u_zband, u_scsi and u_bus. The fitter's
timing-driven placement weights a path by how close it is to the chip's worst, so the CPU's -0.5 ns paths got little
effort, and their placement was a by-product of how Real3D landed on that seed. The two-level EX loop at -1.75 ns on
probeZ61 s3 fits that picture.

Method: `wt/pZ61r` = `wt/pZ61` with only these lines added to its Model3.sdc (and `wt/pZ58r` = `wt/pZ58` the same):

    set m3_cpuk [get_keepers -nowarn {*u_cfp|* *u_cpu|*}]
    set m3_rest [remove_from_collection [get_keepers *] $m3_cpuk]
    set_multicycle_path -setup 2 -from $m3_rest -to $m3_rest
    set_multicycle_path -hold 1 -from $m3_rest -to $m3_rest

Checked in TimeQuest on probeZ61 s1's database (`tools/mcpchk.tcl`, `fits/probeZ61_s1/mcpchk.txt`):
- 13,550 CPU keepers, 72,920 others.
- u_cfp's paths keep a 7.143 ns relationship, u_cpu -> u_bus and u_bus -> u_cpu 7.142.
- u_geo inside and u_rast -> anything have 14.284.

Results (the CPU's paths: probe.tcl, slow 100 C list; `tools/net122.py`, `logs/net127.txt`):

| fit | setup slow 100 / -40 (ns) | failing endpoints | negative slack summed, slow 100 / -40 | CPU hold s100 / s-40 / f100 / f-40 | probe ALM |
|---|---|---|---|---|---|
| probeZ61r seed 1 | -0.293 / -0.182 | 27 / 18 | -3.62 / -1.39 | +0.222 / +0.242 / +0.151 / +0.132 | 5,184 |
| probeZ61r seed 2 | -0.173 / -0.483 | 12 / 13 | -1.34 / -2.32 | +0.329 / +0.293 / +0.145 / +0.126 | 5,205 |
| probeZ61r seed 3 | -0.227 / -0.229 | 11 / 4 | -1.41 / -0.65 | +0.282 / +0.219 / +0.169 / +0.133 | 5,168 |
| probeZ58r seed 1 (v58) | -0.696 / -0.627 | 181 / 111 | -25.19 / - | +0.147 / +0.147 / +0.110 / +0.085 | 5,112 |

- The system clock's worst in these fits is the CPU's (-0.293, -0.173, -0.227; probeZ58r -0.696). Fast corners
  +2.7 to +3.6. Hold over every clock +0.067 to +0.197.
- The seed spread collapses. v61 plain: -0.85 / -1.17 / -1.76, summed -28.3 / -17.1 / -24.0. v61 relaxed: -0.29 /
  -0.17 / -0.23, summed -3.6 / -1.3 / -1.4. The same RTL; the plain fits' spread was the rest of the chip's
  placement.
- By network, three seeds (slow 100): forward -2.93 (26 endpoints), hold -0.74 (4), rest -2.70 (20); total -6.37 (v61
  plain -69.4).
  - Forward: ht_a -> op_xb -0.58 (summed), wb_res / m2_word -> op_yb, hr_a -> op_x*, op_xb -> m1_rr.
  - Hold: m2_hw -> run_e / run_a (-0.24 / -0.22, seed 1).
  - Rest: wb_v -> ib_brpn, the tag RAM -> rl_hw / m2_hw, f2_w -> d.imm, the BTB -> pc_q, rdaddr_reg -> f2_w.
- The multiply +0.57 to +1.05, the divider +0.16 to +0.44. Tally families (`logs/fam61r.txt`): 22 of 37 at +0.5
  everywhere; 8 negative somewhere, none below -0.29.
- v58 under the same measurement (probeZ58r s1) is -0.696, 181 endpoints, -25.2 ns summed: forward -7.8, hold -6.7,
  rest -10.8. Its families are the ones v59-v61 were built for: m1.sprn -> m2_res -0.70, run_ah -> ht_a / h.* -0.62
  to -0.33, m2_h4 -> ex_v / run_* -0.44 to -0.29, hr_b / hr_a -> op_* -0.41 / -0.28, op_xb -> m1_res -0.28. So under
  a fair measurement v59-v61's changes helped: on the same seed, -0.70 -> -0.29 ns and -25.2 -> -3.6 ns summed.
  Under the plain probe fits that was hidden by Real3D's placement.
- v61 does not pass the gate yet: setup -0.17 to -0.48 ns on all three seeds (hold passes at every corner). What is
  left is small and spread out: 11-27 endpoints a seed, nearly all within 0.3 ns.
- Kept databases: probeZ53n, probeZ58 s1-3, probeZ59 s1-3, probeZ60 s1-3, probeZ61 s1-3, probeZ61r s1-3, probeZ58r s1.

## 128. v62 (`proto/ipipe62`, on v61): the families failing or under +0.2 in probeZ61r, each form's cycle first

(2026-11-30) decided: v62, on v61, targets every family failing in probeZ61r seeds 1-3 at any corner, plus anything
under +0.2 there, aiming at +0.2 ns where each was worst. The rules are v60 / v61's.

What the paths are, cell by cell (`tools/pzpath12.tcl`, `fits/probeZ61r_s*/pzpath12.txt`):

| family | worst (fit, corner) | cells |
|---|---|---|
| tag RAM -> rl_hw / m2_hw | -0.48 / -0.42 (s2, -40) | RAM -> WideAnd x3 -> the page-valid's AND -> the register |
| BTB RAM -> f1_bt / pc_q | -0.35 / -0.08 (s2) | RAM -> 2 compare LUTs -> bt_h -> bt_take / 3 LUTs of pc_q's choice |
| op_ya -> lk_pw | -0.34 (s2, -40) | the address adder -> the MRU MLAB -> the forward -> lk_pw |
| ht_a -> op_xb | -0.29 (s1) | ht_a -> fsh_x -> ot_xw -> ot_x -> nx_xb |
| hr_a -> op_x | -0.23 (s3) | hr_a -> the shadow's 4:1 -> ot_xw -> ot_x -> nx |
| m2_hw -> run_e / run_a | -0.24 (s1) | m2_hw -> m2_miss -> a shared LUT -> m2_bad -> two shared LUTs -> rn_e -> run_e |
| rdaddr_reg -> f2_w | -0.22 (s3) | the I-side MRU MLAB -> its output mux -> ipw -> the way's 4:1 -> f2_w |
| f2_w -> d.g_add / d.imm | -0.23 / -0.14 (s3) | the decode, 6-7 LUTs |
| m1_rf -> cr_q | -0.20 (s1) | M1's zero over three registers -> CR0 |
| wb_v -> ib_brpn | -0.19 (s1) | wb_v -> cw_go -> cw_bat -> the entry's decode -> the BAT register |
| m2_word -> op_y, wb_res -> op_yb | -0.16 / -0.14 (s1) | the "others" AND-OR -> nx |
| op_xb -> m1_rr | -0.13 (s1) | the rotator 2 -> the mask 1 -> m1_rr |

Forms, each with the cycle it lives in and what shares that cycle:
1. The tag compare split in halves (M1). The cycle: M1, the tag RAMs' read (tq_w) and the page chosen by lk_ue. In M1
   the compare's groups and an AND of each half go into registers: m2_hwa (groups 0-3) and m2_hwb (groups 4-6), the
   same for the predicted way and the replay. The page-valid goes back to M2. M1's path is RAM -> group -> AND -> the
   register, two levels (four in v61). Also in M1: the predicted way's word and its alignment, M2's loads.
2. M2's "not good" as two kept LUTs from registers, then the hold copy's own LUT (M2). The cycle: M2, M2's registers
   only. bad_l = the lookup's part, from the hit halves, the page-valid, the store's no-write, ist, stl, ldp and
   okp; qual = m2_v, chk, !exc, !(ip_q && !cont). rn_* takes qual, bad_l, the divide's wait, ev_go, S_RUN and the slow
   part. With the halves, hit costs a level in M2 against v61, and the restructure takes back the shared LUTs Quartus
   built (seven cells in v61). Also in M2: the replay's decisions, M2's value for the forwards.
3. The BTB's compare as kept 3-bit groups, the take per copy from them, pc_o kept (F1 -> F0). The cycle: the BTB's
   M10K output, pc_q's choice among its next values (from registers: flush_tgt, fr_pc, pc_q's incrementers). RAM ->
   group (1) -> the copy's take (1) -> pc_q's bit (1). f1_bt and seq_q from a copy. Also in that cycle: the I-RAM's
   read address (im_ra), the fetch's control.
4. The I-side MRU read a cycle early (F0 -> F1): imru read at im_ra (f1_pc's next value) into a register (imu_q), with
   the MRU's write at that edge taken over; F1's way select from registers (f1_fw, f1_fway, imu_q, f1_ijw). The cycle
   of the read: F0, where im_ra goes to the I-RAM's address too (the MLAB reads beside it). F1's cycle keeps the 4:1
   of the four ways' words into f2_w, now one LUT after registers. In v60 the address came from the issue decision of
   the same cycle; here im_ra is the fetch's own next address, which the I-RAM already takes in that cycle.
5. d.imm's kind made per way as the word loads (F1 -> F2). The cycle: F1, the four ways' words are registers (iq_w);
   each way's kind (shifted, unsigned, the rotate's mask, srawi's, the link value, addze's, signed) is decoded from its
   word, and the predicted way's set (4:1 by the way of form 4) goes into registers beside f2_w. F2's d.imm is then the
   AND-OR of the candidates by registered kinds. Also in F1: f2_w's own 4:1, the predecode bits.
6. The shadow flag for the operand choice as a register (RR). fsh_x = fs_x[4] && ht_a and fsh_y are made from fs_*'s
   and ht_*'s next values into registers fsh_xq / fsh_yq. The cycle of the D: the issue cycle, the head's load code
   (hl*) and the selects' loads. ot_xw / ot_yw then take a register for the shadow's gate (ht_a -> fsh_x -> ot_xw: one
   level less). Also in RR: the MLAB read at hr_a, the operand choice.
7. The BAT's write enables per entry as registers (M2 -> WB). The cycle: the edge M2's uop enters WB; the entry decoded
   from M2's SPR number (bw_q, one-hot). cw_bat's per-entry enable is then cw_go && bw_q[k]. Also at that edge: WB's
   other registers.
Not taken: m1_rf -> cr_q (M1's zero over the three result registers: a class flag would select one zero tree, the
same depth); m2_word / wb_res -> op_y* (the others' AND-OR: a level less only with more area than is left); op_xb ->
m1_rr (two rotator levels and the mask: routing, 4.7 ns); op_ya -> lk_pw (the adder's carry into the MLAB's address:
a second MRU copy read at both carries would be about +40 ALM, over the area left after 1-7).

## 129. The gate at 160 MHz, and v61's distance from it (no new fit)

(2026-11-30) decided, replacing section 127's "at full 140":
- In the relaxed-rest probe SDC, every path touching the CPU (u_cfp and u_cpu, the bus interfaces included) is
  constrained to 6.250 ns (160 MHz). Hold stays at the real clock.
- The gate: setup closed at 160 at every corner on seeds 1-3, hold positive. (Corrected in section 130: the pass bar is
  157 MHz, 6.369 ns; the fit constraint stays at 6.25 ns.)

Section 32 found that the chip takes 12-15 MHz off what the CPU does alone, so the block's bar was about 160 MHz. That
bar was lost when the probe fit became the measure: the probe was held to 140 in the chip, and the relaxed-rest gate
at 140 kept the loss. With the CPU at 140 alone it would have no room once Real3D and the system side are held to 140
too. (v9 alone was 153-160 MHz, mean 157, and closed in the chip by +0.01 to +0.27 ns. The exact pass bar, 157 or 160,
is being confirmed; the fit constraint is 6.25 ns either way.)

v61 at 160, from probeZ61r's databases re-constrained in TimeQuest only (`tools/pz160.tcl`: set_max_delay 6.250 from
and to the CPU's keepers; `fits/probeZ61r_s*/probe160.txt`, `probe_worst160*.txt`):

| seed | setup slow 100 / -40 (ns) | failing endpoints 100 / -40 | summed 100 / -40 | hold (CPU) s100 / s-40 / f100 / f-40 | CPU Fmax slow 100 / slow -40 / fast 100 / fast -40 |
|---|---|---|---|---|---|
| 1 | -1.186 / -1.075 | 1,573 / 1,116 | -518.6 / -286.3 | +0.222 / +0.242 / +0.151 / +0.132 | 134.5 / 136.5 / 229.7 / 273.7 MHz |
| 2 | -1.066 / -1.376 | 780 / 535 | -216.0 / -129.2 | +0.329 / +0.293 / +0.145 / +0.126 | 136.7 / 131.1 / 234.9 / 283.0 MHz |
| 3 | -1.120 / -1.122 | 1,063 / 690 | -295.4 / -161.5 | +0.282 / +0.219 / +0.169 / +0.133 | 135.7 / 135.6 / 230.2 / 278.8 MHz |

- u_cpu's own paths (the system's CPU stub to and from the bus) meet 160 with +0.74 to +2.2 ns. Every failure is the
  probe's.
- By network, three seeds at slow 100: forward -249.0, hold -149.8, rest -631.3 ns summed. 434 families fail at 160 on
  some seed.
  - Forward: op_xb -> m1_rr, op_yb / op_xb -> the multiply's DSP outputs (m1_pmd / m1_phh / m1_pll, -0.2 to -0.3 but
    211 endpoints), hr_a / ht_a -> op_xb, wb_res / m2_word / m2_res -> op_yb, fs_s -> op_s (-0.9 to -1.2).
  - Hold: run_e -> wb_dq4 (115 endpoints, -0.74), run_d -> m2_dq4 (84, -0.57), wb_rd -> the shadows, run_e -> wb_res /
    dmiss_q / rpa_q / icmp_q, m2_hw -> run_a (-1.11).
  - Rest: f2_w -> d.imm (-1.04), the BTB -> pc_q (-0.98), wb_v -> the BAT registers (ib_* / db_*, -0.67 to -1.08,
    about 280 endpoints), flq -> d_q, dfl_dly -> dfw_d, sh_q -> rpl_ea_q, wb_v -> the D RAM.
- v61 is a 135 MHz CPU alone at the slow corners (131-137), 1.1-1.4 ns from 160. That is about two LUT levels on every
  network at once, not a list of paths.
- v58 at 160 the same way (probeZ58r s1): -1.589 / -1.520 ns, 1,729 / 1,286 endpoints, -722.7 / -496.1 summed, CPU
  127.5 MHz at slow 100. So v59-v61 gained about 7 MHz on that seed (127.5 -> 134.5).
- The list at 160 is too long for one version (434 families, 0.5-1.4 ns each). Section 128's forms were drawn against
  the 140 list and are not built. Held for a decision, the plan:
  1. Measure first where the 20-25 MHz since v9 went: a CPU-only Fmax by group, the same method (relaxed rest,
     TimeQuest at 6.25 ns), from a v9-like build and v48 (no database is kept for either). Then each group's cost is
     known before the redesign picks its target. (Correction, section 131: v9's 153-160 was the block fitted alone,
     v61's 131-137 the block in the chip with the rest relaxed. "20-25 MHz lost" is not established until both are
     measured the same way.)
  2. Hold banks: a hold copy (dont_merge) per large register bank: wb_dq4 (128 bits), m2_dq4 (128), wb_res, the SPR /
     miss registers. run_e / run_d -> those is -0.57 to -0.75 on about 270 endpoints at 160. A few registers; zero
     cycles.
  3. MMU and SPR writes from registered per-entry enables: cw_go's terms and the entry's one-hot as registers at M2 ->
     WB (section 128 form 7). wb_v -> ib_* / db_* is about 280 endpoints, -0.67 to -1.08.
  4. The front end: d.imm's kinds per way at F1 -> F2, the I-side MRU read a cycle early, the BTB's compare in kept
     groups (section 128 forms 3-5). f2_w -> d.imm -1.04, the BTB -> pc_q -0.98 (160 endpoints together).
  5. The operand network, aimed at two LUT levels from registers into the operand registers (the file read's address a
     register; the "others" pre-gated; the shadows' gate a register, section 128 form 6). -0.9 to -1.2 at 160.
  6. The multiply: anything -> the DSP outputs is -0.2 to -0.3 on 211 endpoints at 160. The DSP's combinational multiply
     with a LUT ahead does not reach 6.25 ns; at 160 it needs the DSP's own input registers packed (section 108's
     finding), with the operand copies as the DSP's inputs and no LUT between.
  Each as its own version with the full bench and a three-seed fit at 6.25 ns, the gate measured after each.

## 130. The pass bar is 157 MHz; v61's list at 157; v62's design against it (not built)

(2026-11-30) decided: the CPU's pass bar is 157 MHz (6.369 ns) on every CPU-touching path, at every corner on
seeds 1-3, in the relaxed-rest fit, with hold positive at the real clock. The fit constraint stays at 6.25 ns (160) so
the fitter works for the margin. The reason: v9 alone was 153-160 MHz (mean 157) and closed in the chip by +0.01 to
+0.27 ns; 157 alone is what closed at 140 in the chip.

v61 against 157 (probeZ61r's 160 lists with 0.119 ns added):

| seed | worst slow 100 / -40 | failing endpoints 100 / -40 | summed 100 / -40 | forward / hold / rest, slow 100 |
|---|---|---|---|---|
| 1 | -1.067 / -0.956 | 1,199 / 770 | -355.5 / -172.3 | -93.3 / -71.0 / -191.2 |
| 2 | -0.947 / -1.257 | 560 / 315 | -138.5 / -79.3 | -24.3 / -16.2 / -98.1 |
| 3 | -1.001 / -1.003 | 750 / 469 | -189.1 / -92.6 | -50.6 / -11.2 / -127.2 |

393 families fail at 157 somewhere; 248 at both corners or on two seeds. By summed slack over the three fits:
- Rest:
  - the BTB -> pc_q -55.6 (154 endpoints, -0.86);
  - f2_w -> d.imm -49.9 (141, -0.92);
  - wb_v -> the BAT registers (ib_* / db_*) about -104 over 366 endpoints (-0.55 to -0.97);
  - flq -> d_q / d_div -39.3 (118: the flush into the divider's registers);
  - dfl_dly -> dfw_d -19.2 (the fill word);
  - sh_q -> rpl_ea_q -13.1;
  - rdaddr_reg -> f2_w -11.2 (-1.00);
  - ex_crf_q -> redir_tgt_q -9.8.
- Hold:
  - run_e -> wb_dq4 -30.4 (132, -0.63);
  - run_d -> m2_dq4 -24.2 (105, -0.45);
  - run_e -> wb_res / dmiss_q / rpa_q / pf_pg;
  - wb_rd -> the shadows;
  - m2_hw -> run_* (-1.0).
- Forward:
  - op_xb -> m1_rr -26.3 (65, -0.91);
  - hr_a / ht_a / hr_b -> op_* -33 (-0.69 to -1.07);
  - wb_res / m2_res / m2_word -> op_* -60 (-0.8 to -0.93);
  - fs_s -> op_s -9.7;
  - op_ya -> lk_pw -1.11;
  - the multiply's DSPs (op_yb / op_xb -> m1_pmd / m1_phh / m1_pll) -20 over 212 endpoints (-0.12 to -0.20).

About 1 ns on each of the three networks: still two levels on every network, too long for one version. v62's design
(not built; for the decision) takes the bulk that is register-enable and fan-out, where a zero-cycle form is a few
registers. The operand network and the multiply follow as v63 / v64.

v62's forms, each with its cycle and what shares it:
1. Hold banks (the stage moves, every cycle): a dont_merge copy of the hold for each large bank: wb_dq4 (128 bits),
   m2_dq4 (128), wb_res, and the miss / SPR registers (dmiss_q, rpa_q, pf_*). Each loads as the other copies do (rst ||
   rn_*), with its own rn LUT. The cycle: the copy's D is v61's rn_* (M2's terms, from registers). The bank's enable is
   the copy, one register. Shared: the other copies' LUTs. About +6 registers and 6 LUTs. run_e -> wb_dq4 -0.63 and
   run_d -> m2_dq4 -0.45 are fan-out over 128-bit banks (5.4-5.8 ns of routing): estimate +0.3 to +0.6.
2. The MMU's and SPRs' writes by per-entry registered enables (M2 -> WB edge, and WB's commit cycle). Section 128
   form 7, widened:
   - each BAT's half (16 one-hots) and each written SPR as a one-hot made from M2's SPR number as the uop enters WB;
   - cw_go's terms (wb_v, !wb_exc, the sync's case, run_e) as one kept LUT;
   - each write enable is then cw_go && the entry's register, one LUT.
   The cycle of the D: the M2 -> WB edge, with WB's other registers. wb_v -> the BAT registers, -0.55 to -0.97, 366
   endpoints. Estimate +0.4 to +0.6. About +24 registers.
3. The front end (section 128 forms 3, 4, 5):
   - the BTB's compare in kept groups with the take per copy and pc_o kept;
   - the I-side MRU read a cycle early at im_ra, with its write taken over;
   - d.imm's kinds per way as the word loads.
   Cycles: F0 (the BTB's read and pc_q's choice; im_ra's MLAB read beside the I-RAM's), F1 (the way's 4:1 and the
   kinds), F2 (d.imm's AND-OR from registered kinds). The BTB -> pc_q -0.86, f2_w -> d.imm -0.92, rdaddr_reg -> f2_w
   -1.00: 353 endpoints. Estimate: two levels each, +0.1 to +0.3.
4. The flush into the divider and the fill word:
   - flq -> d_q / d_div (118 endpoints, -0.76): the divider's registers take the flush as a clear joined last (the
     divider's step logic from its registers, flq at the register's last LUT, as the queue's count in v60).
   - dfl_dly -> dfw_d (48, -0.74): the fill word's register enable from a register (the delay counter's zero made a
     cycle ahead as dfl_dz, set as the count reaches one).
   Cycles: the divider's step (EX..WB, the divider's own registers); the fill's word cycle (dfl_dly counting, the
   backing memory's word in a register). Estimate +0.3 to +0.6.
5. M2's not-good and the tag compare (section 128 forms 1-2): the compare's halves registered in M1, bad_l / qual
   kept in M2, each hold copy's rn from them. m2_hw -> run_* -1.0, the tag RAM -> m2_hw / rl_hw.
   Estimate +0.3 to +0.5.

What v62 would leave at 157 (estimate):
- the operand network: -0.7 to -1.1, about 700 endpoints over the seeds;
- the multiply's DSP inputs: -0.12 to -0.20, 212 endpoints;
- op_ya -> lk_pw;
- part of the front end.
That is v63 (the operand network: every source a register, two levels into the operand registers; the file read's
address a register as v61; the "others" pre-gated) and v64 (the DSPs' input registers packed, no LUT ahead).

Area: forms 1-5 are about +40 to +60 ALM in registers and kept LUTs, inside v61's 82 ALM under v59.

## 131. Like for like: v61 alone (G2), and the in-chip calibration (v9, v48)

PLAN.md is binding (2026-11-30): the gates G1-G4, its gate table filled in for every version, fit before building on a
version, two versions without moving G2 or G3 and the method changes.

G2, v61 alone with section 32's standalone flow (`tools/pfit.sh ipipe`, all ports virtual but clk, Model3.qsf's fitter
settings, the clock at 6.25 ns; `proto/fits/ip61_0_160*`):

| seed | slow 100 / slow -40 / fast 100 / fast -40 setup (ns) | hold | worst corner | ALMs |
|---|---|---|---|---|
| 1 | -1.421 / -1.115 / +1.649 / +2.473 | +0.115 to +0.229 | 130.4 MHz | 5,542 |
| 2 | -1.488 / -1.454 / +1.914 / +2.567 | +0.119 to +0.323 | 129.2 MHz | 5,579 |
| 3 | -1.097 / -1.358 / +2.033 / +2.720 | +0.123 to +0.202 | 131.4 MHz | 5,546 |

v9 alone the same way, at 6.061 ns (165 MHz): worst corner 155.6 / 152.9 / 157.7 MHz (`proto/fits/ip9_0_165*`). So like
for like, alone, v61 is 26-28 MHz under v9 and under the 157 bar.
- At 157 alone, the worst paths are the operand network: m2_word -> op_yb / op_xb, hr_a -> op_xb, wb_res / fs_x /
  fsg_x -> op_*, 3-4 levels with 4.2-5.9 ns of routing even alone.
- Then the multiply's DSP inputs (op_xb / op_yb -> m1_pll / m1_pmd / m1_phh, many endpoints, -0.1 to -0.2), dfl_act
  -> rpl_ea_q, wb_ea -> fb_sel, crl2_q -> redir_tgt_q.
- Split at 157, three seeds: forward 60-67 % of the summed slack, rest 25-35 %, hold 1-4 %. Alone the hold network
  is not the problem; in the chip it was.

Calibration, the relaxed-rest in-chip probe fitted at 6.25 ns (`wt/p9r`, `wt/p48r`: wt/pZ61's chip with each version's
own probe wrapper and pipeline, the SDC lines of `tools/sdc_r160.txt`), seed 1:

| build | setup slow 100 / -40 (ns) | worst corner | failing endpoints | CPU hold | real-chip result |
|---|---|---|---|---|---|
| v9 (probeP9r) | -0.641 / -0.511 | 145.1 MHz | 65 | +0.140 to +0.268 | closed at 140, +0.01 to +0.27 (plain probe); alone 153-158 |
| v48 (probeP48r) | -0.803 / -0.600 | 141.8 MHz | 588 | +0.115 to +0.171 | closed at 140 on three seeds (plain probe) |

- What the relaxed in-chip measure reads for CPUs that closed in the real chip: 142-145 MHz at 6.25. v61 read in
  TimeQuest from its 140 fits: 131-137 MHz. A fit at 6.25 should read a little higher.
- v9 alone 156 against in-chip 145: the chip costs about 11 MHz (section 32's 12-15). v61 alone 129-131 against
  in-chip 131-137 (from a 140 fit). The two methods do not order v61 the way they order v9; the standalone fits have
  all bench ports as virtual pins, but v61's worst paths alone are internal (the operand network), so the
  difference is not those ports.
- So G2 (alone, 157) is about 26-28 MHz away for v61. The calibration says an in-chip reading of 142-145 at 6.25
  corresponds to a CPU that closes in the real chip.
- probeP9r's whole-system hold at slow 100 / -40 was -0.046 / -0.053 (not in the CPU, whose hold is positive). That
  is a property of the old probe wrapper's chip; noted, not followed up.
- A slip in the work, recorded: the v9 calibration fit was first started with a shell "&" (against the working rules).
  I stopped it and its orphaned compile before it got past analysis, removed its folder and started it again properly.

## 132. v62 (`proto/ipipe62`, on v61): built, benched, fitted alone and in the chip

What went in (section 130's five forms, plus the review of v61):
1. Hold copies for the large banks: run_q4 (WB's four words), run_m4 (M2's four words), run_wr (wb_res), each a
   dont_merge copy loaded as the others (rst || its own kept rn LUT).
2. The BAT writes by entry: bw_q, a one-hot of the written BAT half made from M2's SPR number as the uop enters WB;
   cw_gok kept; each entry's write is cw_gok && its bit.
3. The front end: the BTB's compare in three kept 3-bit groups (bt_g0..2) with the take per copy, pc_o kept; the
   I-side MRU read a cycle early at im_ra into imu_q (its write at that edge taken over); d.imm's six kinds (f2_k)
   made from F1's word as it loads.
4. The divider's flush as its own copy (flq_d) and the fill word's delay-zero as a register (dfl_dz).
5. M2's tag compare in halves made in M1 (m2_hwa / m2_hwb, m2_oka / m2_okb, rl_ha / rl_hb); m2_bl / m2_qu kept.
Not built from section 128: the shadow flag as a register (form 6); section 130 left it out.

From the review of v61:
- RPA: mfspr RPA reads back the whole word mtspr wrote. v59's masks are gone; rpa_w holds the word for mfspr and
  rpa_q keeps the 27 bits tlbld / tlbli use. Today's core does the same: RPA is not one of the registers it keeps
  apart (ix 13-18), so mtspr writes the whole word into spr_mem (ppc_core.sv 5259) and mfspr reads it from there
  (2136-2149); rpa_q there is its own 27-bit copy for tlbld (5237). The bench model's RPA mask is gone too
  (tb59.cpp: rpa = v). v61f (`proto/ipipe61f`) is v61 with only this change, the cycle reference for the new bench.
- The M1 compare's comment rewritten (du_pa[lk_ue] in M1, du_v cleared at every exc_q flush). Its timing, from the
  fits: the halves are a register in M2 as the comment says, but M1's path into them is 3-5 levels, not the two
  section 128 form 1 expected: du_pa -> m2_hwa/hwb -0.88 ns at 6.25 in probeZ62r s2 (5 levels), -0.39 in s3; alone
  -0.25 to +0.21. Out of the halves into the hold copies is still 5-6 levels (m2_hwa -> run_ah -0.61 alone s2, m2_hwb
  -> run_ah -1.34 in the chip s3). Section 128's "two levels (four in v61)" was wrong.
- The bench:
  - a directed SPR-block form: mfmsr; xori EE or xoris TGPR; mtmsr; d - 1 writes to r1-r3 (the shadows under TGPR);
    then the same back. It drives ip_q's mtmsr branch and the TGPR copy. A wrong turn first: the closing andis.
    cleared MSR bits 0-15 as well as TGPR and ended every run early on a wild MSR; xoris toggles TGPR back.
    3-5 such blocks a seed (SPR blocks are about 22 a seed).
  - a planted fault for that branch, MEE (mtmsr's EE not taken): 9 of 16.
  - full62.sh now also runs TB59H in real mode (hin, 12) and tb59k in real mode (16), for the reference too.
  - three weak planted faults made stronger: HHV (now group 0 of the first half left out; group 6 had caught 0 of
    16), KD (now addis's shifted immediate; bcctr's link had caught 6), RPB (v59's mask on the bypass and on the
    register; the bypass alone had caught 6).

G1: tb59 52/52, tb59k 52/52, BTB 12/12, real 12/12, hin 12/12, tb59k real 16/16, D-eviction 16/16, I-eviction 16/16.
Cycles: every run equal to v61f (t59, t59k, bt, real, hin, t59k real); the latency loops equal to v59's. Planted
faults, runs failing of 16: HBK 12, BWQ 16, BTK 16, IMU 16, KD 16, HHV 13, FLD 16, DZQ 16, DQJ 10, CRW 15, UE 16,
CGT 16, IPQ 16, MEE 9, QNF 16, RNC 12, TGW 16, MRS 8, SPB 12, RPB 10, DWE 16, DIM 16, FBS 8, SHQ 16; CZ 13 at ROTF 0
(sixteen seeds). Every one of them except MRS and part of RPB stops first on an equivalence assertion; which of them the
model also catches on its own was measured with the assertions silenced (each `$fatal` made a dead `$display`, 4 seeds
at ROTF 0 and 1, 8 runs). Runs where the model's own check fails:
- 8 of 8: BWQ, BTK, KD, FLD, DZQ, CGT, QNF, TGW, DWE, DIM, SHQ.
- 6 of 8: HBK, HHV, DQJ, UE, RNC, SPB.
- 4 of 8: RPB, FBS.
- 0 of 8: IMU, CRW, IPQ, MEE. The cycle counts in these runs are also equal to v62's.
These four plant a wrong state that is put right before anything reads it:
- IPQ and MEE: ip_q is made again from msr_q the next cycle, while the rfi's or mtmsr's flush keeps M2 empty for
  longer than that.
- CRW: the flushed compare's CR write is written over before it is read.
- IMU: whenever the MRU's write meets the early read's set, F1's way comes from f1_fw, not imu_q. So the takeover in
  imu_q is not seen in these runs either.
The model cannot catch any of these four, because there is nothing architectural or in the timing for it to see. For
them the equivalence assertions are the only guard, and they are the check that the forms are equal by construction.
Nothing cheap makes the model see them.

G4: map at ROTF 0 5,388 ALM, 7,305 ALUTs, 6,151 registers (v61 5,371 / 7,214 / 6,115): +17 ALM. Projection for the
finished CPU about 11,717 of today's 13,328, about 1,611 free, about 411 spare over the 1,200.

G2, alone (section 32's flow, 6.25 ns; `proto/fits/ip62_0_160*`):

| seed | slow 100 / slow -40 / fast 100 / fast -40 setup (ns) | hold | worst corner | ALMs | v61 |
|---|---|---|---|---|---|
| 1 | -1.330 / -1.335 / +1.984 / +2.708 | +0.127 to +0.259 | 131.8 MHz | 5,606 | 130.4 |
| 2 | -1.258 / -1.108 / +1.824 / +2.556 | +0.092 to +0.321 | 133.2 MHz | 5,577 | 129.2 |
| 3 | -0.856 / -0.808 / +2.097 / +2.787 | +0.114 to +0.233 | 140.7 MHz | 5,596 | 131.4 |

At 157 alone: 335 / 393 / 261 failing endpoints, summed -84.8 / -79.1 / -41.0 ns (v61 s1-s3: 414 / 290 / 343,
-131.4 / -72.8 / -88.6), 152 / 91 / 83 families. Into the operand registers or out to the DSPs about half (-41 / -29 /
-18). The largest: hr_a -> op_xb / op_x (-1.15 / -1.21, 5 levels), wb_res / m2_word / m1_rr -> op_* (3-4 levels,
5.0-5.4 ns routing), op_xb -> m1_rr, exc_q -> du_pg / du_pa (2 levels, 5.2 ns routing), f2_w -> d.il2 (-1.20),
crl2_q -> redir_tgt_q, exc_tgt_q -> iu_pg / iu_pa, drain0_q / h_v -> h.tgt / h.imm, op_yb -> m1_pmd (1 level).

G3, in the chip, relaxed rest, fitted at 6.25 (`fits/probeZ62r_s*`, KEEPDB):

| seed | slow 100 / -40 setup (ns) | failing 100 / -40 | hold (worst corner) | worst corner | at 140 | at 157: endpoints, summed, forward / hold / rest |
|---|---|---|---|---|---|---|
| 1 | -1.105 / -1.064 | 796 / 394 | +0.124 | 136.0 MHz | -0.212 | 508, -86.3, -47.8 / -15.8 / -22.7 |
| 2 | -1.238 / -1.419 | 1,166 / 853 | +0.071 | 130.3 MHz | -0.526 | 869, -262.6, -72.5 / -38.2 / -151.9 |
| 3 | -1.375 / -1.242 | 1,154 / 750 | +0.127 | 131.1 MHz | -0.482 | 904, -244.2, -83.0 / -5.7 / -155.6 |

("At 140" is the CPU paths' slack plus 0.893 ns, from the 6.25 fit.) Against v61 at 157 (section 130, read from fits
at 140): seed 1 much better (508 against 1,199 endpoints, -86 against -356), seeds 2 and 3 worse (869 against 560,
904 against 750). The hold network is down to -6 to -38 summed (v61 -11 to -71). The rest moved to new families:
wb_v -> sl_d / sl_a (the store line's shift enable, -54.6 + -11.2 in s2, two levels with 4.8 ns of routing), dfl_set
-> rpl_ea_q (-18.8, s3), exc_q -> du_pa / dmiss_q, ex.md -> d_res_q / d_q (the divider), wb.ld -> wb_res, the BTB RAM
-> pc_q, run_e -> sdr1_q / rpa_w / rpa_q (the new 32-bit rpa_w on run_e). The whole chip: 32,691-32,826 ALM.

v62 moved G2 (+1.4 / +4.0 / +9.3 MHz alone) and left G3 about where it was (better on one seed, worse on two). It
passes G1 and G4, not G2 or G3.

## 133. Can G2 (157 MHz alone) be reached with zero added cycles inside the ALM projection? (no RTL)

The question before building past v62. My answer from the measurements: not on the present road. I expect v63 (the
operand network) and v64 (the DSP inputs) to bring the CPU alone to about 138-145 MHz on its worst seed, not 157.

1. The budget at 157. From the fits, a register-to-register path has about 0.70 ns of set-up, clock skew and
   uncertainty on top of its cells and routing, so a path has about 5.67 ns for cells and routing. Cells cost about
   1.4 ns at two levels, 1.9 at three and 2.1 at four. That leaves about 4.2 ns of routing at two levels, 3.7 at three
   and 3.5 at four.
2. What routing costs at this size. At the same number of levels, v61 alone (5,542 ALM) routes 0.7-1.1 ns longer than
   v9 alone (2,273 ALM). Three levels average 4.18 ns against 3.48, and four levels 4.37 against 3.25. v62 is the
   same: three-level paths 4.2-4.8 ns, and two-level paths on wide nets 4.6-5.2 ns (exc_q -> du_pg, wb_v -> sl_d).
   v9 fits the 157 budget at three levels; v61 / v62 do not at three, and only just at two.
3. EX's own logic shows it most plainly. The paths out of the operand registers are the ALU's carry (op_xb -> ca_q),
   the rotator (-> m1_rr), the compare (-> crl_q) and the address adder (-> lk_nf). They are the same logic as v9's:
   - at 157 alone v9 had them at -0.17 to +0.15 ns (3.0-3.9 ns of routing);
   - v62 has them at -0.41 to -0.92, with 32-53 failing endpoints a seed (3.8-5.2 ns of routing).
   The operand registers are already per-consumer copies (op_x / op_xb / op_xa, ...). No form in v63's operand
   network touches these paths; they are EX's single cycle. Shortening them with zero added cycles would mean a
   smaller footprint around EX, not fewer levels.
4. The tail is wide and moves with the seed. Alone at 157, v62 has 83-152 failing families a seed, and about 80 % of
   the failing endpoints are three levels or more. The worst corner runs from 131.8 to 140.7 MHz across three seeds.
   That 9 MHz spread is as large as anything one version has moved. In the chip, seed 1 improved by three quarters
   while seeds 2 and 3 got worse on new families (the store line's enable, the fill's replay address, the divider).
   That is the pattern v58-v61 showed: the targeted families go and others take their place.
5. Area works against it. Every zero-cycle form available is a register copy, a pre-decoded select or a kept LUT,
   so it costs registers and LUTs. v62's +17 ALM net came only with cuts elsewhere. 411 ALM are spare for timing
   over the 1,200, and the footprint is itself the cause in 2. An operand network rewritten to two levels from
   registered one-hot selects is about 224 bits by three LUTs plus about 40 select copies. That is roughly v61's
   operand logic again, not less.

So the estimate for v63 + v64 is this. The operand network's half of the summed slack mostly goes, and the worst
seed reaches about 138-145 MHz alone. EX's own paths (-0.4 to -0.9), the RAM-output paths (the BTB -> pc_q, the tag
RAM -> the compare, the queue's read address) and the wide two-level nets stay. None of them has a zero-cycle form
that does not add area.

What would reach 157 alone, each of them held for a decision:
- An added cycle where the paths are: EX split (the carry / rotate / compare into M1), or a registered forward from
  M2's load word. Each costs CPI and would need pricing on the bench first.
- A smaller CPU footprint at the same function: moving register state that is not read in the critical cycles (the
  BATs, the SPRs, the micro-TLB's tags) into MLABs. This is an area-first rewrite of the MMU / SPR side, not a
  timing form, and it would have to be measured before it could be priced.
- A bar change. G2 = 157 comes from v9, where the chip cost 11-15 MHz against the CPU alone. For v61 / v62 the chip
  costs 0-10 MHz: v62 alone 131.8 / 133.2 / 140.7 against 136.0 / 130.3 / 131.1 in the chip, and v61's methods did
  not order the same way either. G3 (closed in the chip) is the gate the product needs. Whether G2 should stay at
  157 for a CPU this size is a decision, not a finding. The old bar would be carried over.

Not built: anything past v62.

## 134. The cycle routes priced (no RTL): added cycles, the clock each allows, the frame against v62 and today's core

The question for each form: is a cycle that buys MHz a net speed gain? Nothing here is built.

Cycles: `tools/price63.py` (price58.py's method, `model/price63.txt`). It is a rigid count on review140's replay
traces: Daytona 2 race (7,167,394 busy cycles) and Sega Rally 2 start line (5,437,269). A result is usable L cycles
after its producer leaves EX, and each consumer's added wait is the most over its sources, against v62's latencies.
Those are: fast 1, mid 2, late 3, load 3; compare CR 1, record-form CR0 2; CA 1. As a check, v62's own classes
against today's core come out at +2.61 % / +3.93 %. Section 2's per-rule counts sum to +2.63 % / +3.81 %.

| form | what moves | D2 | SR2 |
|---|---|---|---|
| S1a | the rotator into M1 (mid 2 -> 3) | +0.72 % | +2.08 % |
| S1b | the compare and the carry into M1 (CR 1 -> 2, CA 1 -> 2) | +1.07 % | +1.68 % |
| S1c | the whole ALU a cycle later (fast 2, mid 3, late 4, CR +1, CA +1) | +6.10 % | +6.95 % |
| S2 | M2's load word through a register before the forward (load 3 -> 4) | +1.44 % | +1.99 % |
| S4 | the address adder split from the lookup (load 3 -> 4) | +1.44 % | +1.99 % |
| S3 | the operand choice as its own stage (every latency +1 and every hard redirect +1) | +7.71 % operands, +0.81 % redirects (est.): +8.5 % | +9.25 % operands, +0.68 % redirects (est.): +9.9 % |

(S3's redirects: the rigid count is +1.85 % / +1.12 %; section 2's RTL check (xrh) measured +0.81 % / +0.68 % for one
cycle more after every hard redirect, and that is the figure used.)

The clock each allows (an estimate): I took v62's own fit lists and removed every path the form would take out of the
cycle. The worst path left gives the clock, assuming everything else stays where this fit put it.
- In the chip: slow 100 lists (6,000 endpoints) and slow -40 failing lists, seeds 1-3.
- Alone: the worst lists, seeds 1-3.

| form | chip, worst seed and corner | alone, worst seed | what is then the worst |
|---|---|---|---|
| none (v62) | 130.4 MHz | 131.9 MHz | op_ya -> lk_pw (s2 -40) |
| S1a / S1b / S1c / S2 | 130.4 | 131.9 | op_ya -> lk_pw |
| S4 | 131.1 | 131.9 | op_yb -> crl_q |
| S3 | 130.4 | 132.1 | op_ya -> lk_pw; alone f2_w -> d.il2 |
| S3 + S1c + S4 (every path into or out of the operand registers gone) | 131.7 | 132.1 | m2_hwb -> run_ah (s3, -1.34 ns at 6.25) |

No single cycle form buys more than about 1.4 MHz. The paths it removes are only part of each seed's tail: at 157 in
the chip, seed 3 has 213 failing families and 159 of them are outside the operand / EX / address classes. At 140
there are 6 / 12 / 16 failing families, and 0 / 3 / 8 of them lie outside those classes.

Frame time is busy cycles / clock. The baselines are v62 at the in-chip clock it reaches, 130.3 MHz (worst seed,
G3), and today's core at its board clock, 140 MHz, which runs on the board with setup at -4 ns and so is not a
release. v62's cycles against today's are taken as its classes only (+2.61 % / +3.93 %). The rest of section 5's
ledger is left out.

| form | clock (est.) | D2 frame vs v62 | SR2 vs v62 | D2 vs today | SR2 vs today | break-even clock D2 / SR2 | at +20 MHz (150.3), vs v62 D2 / SR2 |
|---|---|---|---|---|---|---|---|
| v62 | 130.3 | 0 | 0 | +10.3 % | +11.7 % | | |
| S1a | 130.4 | +0.6 % | +2.0 % | +11.0 % | +13.9 % | 131.2 / 133.0 | -12.7 % / -11.5 % |
| S1b | 130.4 | +1.0 % | +1.6 % | +11.4 % | +13.5 % | 131.7 / 132.5 | -12.4 % / -11.9 % |
| S1c | 130.4 | +6.0 % | +6.9 % | +16.9 % | +19.3 % | 138.2 / 139.4 | -8.0 % / -7.3 % |
| S2 | 130.4 | +1.4 % | +1.9 % | +11.8 % | +13.8 % | 132.2 / 132.9 | -12.1 % / -11.6 % |
| S4 | 131.1 | +0.8 % | +1.4 % | +11.2 % | +13.2 % | 132.2 / 132.9 | -12.1 % / -11.6 % |
| S3 | 130.4 | +8.4 % | +9.9 % | +19.6 % | +22.7 % | 141.4 / 143.2 | -5.9 % / -4.7 % |
| S3 + S1c + S4 | 131.7 | +7.4 % | +8.8 % | +18.4 % | +21.5 % | 141.4 / 143.2 | -5.9 % / -4.7 % |

(Negative is faster.) A cycle that bought about 20 MHz would be a clear net gain for every form, 5-13 % of the busy
frame. On v62's own fits, though, no single form buys more than about 1.4 MHz, so each one measured here is a net
loss of 0.6-9.9 %. v62 at 130.3 needs 143.7 / 145.5 MHz to match today's core at 140 on the classes alone. All the
clocks above are estimates from v62's fits, not new fits.

## 135. v63m (`proto/ipipe63m`, on v62): the footprint route measured. Register state read by index into MLABs, zero cycles

The question: how much MHz is the CPU's footprint worth? v63m moves into MLABs the state that is only ever read one
word at a time, at an address that is a register or one LUT from registers. Each piece, with the cycle it lives in
and what shares that cycle:
- The IBATs' lower halves (BRPN, PP, G; ibl_m, 4 x 18). Cycle: the fetch's BAT step. i_bh (the compares, a register)
  -> the lowest hit's number (one LUT) -> the MLAB -> i_bpa / i_bpp / i_bg. The same cycle holds the ITLB's compare
  and i_srq. Written by the BAT's registered entry (bw_q) at cw_gok, as the registers were.
- The DBATs' lower halves (BRPN, PP, the two WIMG terms; dbl_m, 4 x 19). Cycle: S_TB's edge, t_bh -> t_bpa / t_bpp /
  t_bat. The same cycle holds the DTLB's compares t_c0 / t_c1.
- SPRG0-3 (sg_m, 4 x 32). Cycle: EX's SPR read, ex.sprn -> the MLAB -> spx_c -> m1_spc. The same cycle holds the
  other SPRs' case and WB's writer taken over.
- The micro-TLB's physical pages (dp_m, 4 x 20). Cycle: M1, lk_ue -> the MLAB -> the tag compare's halves (m2_hwa /
  m2_hwb / m2_oka / m2_okb, rl_ha / rl_hb). The same cycle holds the tag RAMs' read and the predicted way's word.
Not moved: the BATs' upper halves (BEPI, BL, Vs / Vp: all four compared at once), the micro-TLB's tags and valid
bits (compared at once), SRR0 / SRR1, DSISR, DAR, DMISS / DCMP / IMISS / ICMP, SDR1 and RPA. Hardware writes several of
these in one cycle, or reads them as wires (rfi, the hashes, tlbld). Putting any of them in an MLAB needs a port or a
cycle, so I stopped on those.

The registers stay in the source as the bench's reference. Nothing synthesised reads them, and checks compare each
MLAB with them. Two wrong turns, both in the map:
- With the read address a plain register (lk_ue, ex.sprn), Quartus took it into the memory's address register. It
  then added 80 / 128 registers of read-during-write pass-through, and the memory came out as altsyncram AUTO, not
  MLAB. A kept LUT on the address fixes it, as ppc_core's spr_mem does.
- An assertion that reads every word at once stops Quartus taking the array as a memory at all. Those checks are now
  inside `synthesis translate_off`; Verilator still runs them (checked with the planted SGM).

G1: tb59 52/52, tb59k 52/52, BTB 12, real 12, hin 12, tb59k real 16, D-eviction 16, I-eviction 16. Cycles are equal
to v62's in every run, and the latency loops are equal. Planted faults: BLM (IBAT entry number off by one; the bench
sets up IBAT0 only) 16/16, DBM (DBAT number bits swapped) 16/16, SGM (SPRG number not mapped) 16/16, DPM (the walk's
page not written) 16/16. All four are caught first by the MLAB-against-register checks. With the assertions silenced
the model catches BLM 8/8, DBM 2/8, SGM 8/8 and DPM 6/8. Gaps in the bench: BAT entries 2 and 3 and two BATs hitting
at once are never exercised.

G4: map 5,325 ALM, 7,204 ALUTs, 5,795 registers. Against v62 that is -63 ALM, -101 ALUTs, -356 registers. MLAB
memory bits go from 6,304 to 6,660 (four new MLABs, 356 bits); M10K is unchanged (79 alone, 417 in the chip).
Fitted alone:
- ALMs needed 5,561 / 5,526 / 5,533 against v62's 5,606 / 5,577 / 5,596: -45 to -63. The ALMs used for memory rise
  290 -> 340: five more MLAB LABs.
- LABs used 775 / 756 / 775 against 783 / 778 / 782, so -1 % to -3 %.
Projection about 11,654 of 13,328: about 1,674 free, 474 spare.

G2, alone at 6.25 (`proto/fits/ip63m_0_160*`):

| seed | slow 100 / -40 (ns) | worst corner | v62 | at 157: endpoints, summed, families |
|---|---|---|---|---|
| 1 | -1.018 / -1.032 | 137.3 MHz | 131.8 | 251, -51.5, 76 |
| 2 | -0.925 / -0.763 | 139.4 MHz | 133.2 | 302, -104.2, 82 |
| 3 | -1.251 / -1.273 | 132.9 MHz | 140.7 | 269, -83.3, 89 |

Hold is +0.101 or better. The mean is 136.5 MHz against v62's 135.2 and the worst seed 132.9 against 131.8. The
seeds moved +5.5 / +6.2 / -7.8 MHz, so the difference is inside the seed spread. Routing per level (300 worst paths a
seed, three seeds) is unchanged within 0.1 ns: three levels 4.15 against 4.24 ns, four levels 4.18 against 4.13.
The new memory reads, alone:
- lk_ue -> the page MLAB -> m2_oka is -0.41 ns on seed 1, against v62's +0.21 through the 4:1: the MLAB's read
  costs about 0.6 ns on M1's compare.
- ex.sprn -> m1_spc is -0.18 on seed 2, against v62's -0.25 (s3).
- The BAT reads are not on the worst lists.

G3, the chip at 6.25, relaxed rest, seed 1 (`fits/probeZ63mr_s1`, KEEPDB):
- Setup -1.255 / -1.247 ns slow 100 / -40, which is 133.2 MHz against v62 s1's 136.0. Hold is +0.128 or better.
- At 157: 716 failing endpoints, summed -213.2 (forward / hold / rest -95.5 / -20.3 / -97.3), 196 families. v62
  s1 had 508 and -86.3.
- Worst: m2_hwa -> run_e -1.25 (six levels), fs_x -> op_xb, op_xb -> m1_rr, op_xa -> lk_pw, d_run -> run_ah,
  ex_crf_q -> redir_tgt_q, exc_q -> db_bepi / db_bl.
- The whole chip 32,315 ALM, 417 M10K.

What the footprint is worth: removing 1-3 % of the CPU's LABs moved nothing I can tell from the seed spread. Alone
it was about +1 MHz on the mean; in the chip, seed 1 got 2.8 MHz worse. Routing per level did not change. Section
133's v9 comparison needs about half the footprint (2,300 against 5,500 ALM) for 0.7-1.1 ns. The state that can go
to MLABs with no cycle is about 300 bits here, so this route does not reach it.

## 136. The gate after the design review; the FP-side measurement dropped; the multiply's pull at 140

(2026-11-30) decided, after the design review (`cpu-review/REVIEW-design.md`):
- The CPU must close 140 MHz in the chip. Anything slower isn't usable, because the games need 140. G3 is the pass:
  in the chip, rest relaxed, CPU paths at 140, setup at least +0.25 ns at both slow corners and hold at least +0.05
  ns, on seeds 1-3. Why +0.25: under the relaxed measurement the same RTL moves 0.1-0.3 ns between seeds, and the
  versions that later held in the real chip had +0.0 to +0.46.
- G2 (alone) is recorded only. The reference is v48 alone at 6.25 ns: 144.2 / 144.8 / 146.0 MHz worst corner (the
  review's fits, `cpu-review/fits/ip48_0_160_s*`). v48 closed in the real chip on three seeds, and the 157 bar would
  have failed it by 11-13 MHz.
- Old bars, carried over:
  - G2: 157 MHz alone at every corner, seeds 1-3 (sections 129-131).
  - G3: closed at every corner at 140 (first form), then 157 with the fit at 6.25 (section 130).
- Speed is compared 140 against 140. Section 134's "against today's core" columns set v62's closed worst-corner clock
  against today's core at 140, which on paper fails setup by 4 ns. That mixes a closed figure with an unclosed one,
  and I record it as a wrong turn. On equal terms, closed against closed, today's core closes near 96-100 MHz.

The FP-side measurement (v62 beside wt/dmc's FP units, MC + PRE, behind registers, seeds 1-2) was dropped before it
was fitted. Without the FP issue logic it measures only placement pressure, and its result would not change the next
step. I had written the wrapper (all the FP units with the core's parameters; the double unit's multi-clock lines
from mc12.sdc by hierarchy) and the tree, but started no fit: no Quartus process ran for it, and no fit folder was
made. I deleted the tree (`wt/pZ62f`).
- A finding from building it, for when the FP side goes in: the probe SDC's `set_max_delay 7.143` on u_cfp -> u_cfp
  would override the double unit's multi-clock paths, because max_delay ranks above multicycle. The system clock is
  140 MHz already, so the line is redundant at 140. The trees from probeZ62n on leave it out.
- ppc_fpu_fast's MC select (issue values in the issue cycle, a held copy after) is a bench device. In a fit it would
  time e_v -> the select -> R1 as one clock, through the whole first two-clock group. The real core must give the
  unit operand registers loaded on a double op alone, as its comment says.

probeZ62n (`wt/pZ62n`): v62 with the multiply's products forced to zero, as probeZ53n was (no DSP; the fabric copies
and the sum go with them). The SDC is the relaxed rest with CPU paths at 140 (the 6.25 lines and the redundant 7.143
line left out). Seed 1. Results below.

probeZ62n seed 1 (`fits/probeZ62n_s1`, KEEPDB), fitted and read at 140:

| corner | setup worst | failing | hold worst |
|---|---|---|---|
| slow 100 | -0.188 | 5 | +0.171 |
| slow -40 | -0.275 | 3 | +0.134 |
| fast 100 / -40 | +3.156 / +3.694 | 0 | +0.143 / +0.102 |

The whole chip is 32,795 ALM, 417 M10K and 77 DSP (80 with the multiply).

Against the margin, slow 100: 24 endpoints under +0.25 in 17 families. The sum short of +0.25 is -3.6 ns, and none of
it is into the DSPs. The families are sh -> op_x / op_xb / op_ya (the head's shadow flag, four levels),
ht_a / hr_a -> op_xb / op_x, m2_word / m2_wm -> op_y / op_yb, and m2_pv / m2_chk -> run_e / run_ah (the hit into the
hold).

What to set it against, seed 1:

| fit | method | worst slow 100 / -40 at 140 | failing at 140 | under +0.25 (endpoints, families, ns short) |
|---|---|---|---|---|
| probeZ62n (v62, products zeroed) | fitted at 140 | -0.188 / -0.275 | 5 / 3 | 24, 17, -3.6 |
| probeZ62r (v62) | fitted at 6.25, read at 140 | -0.212 / -0.171 | 8 | 25, 12, -4.0 |
| probeZ61r (v61) | fitted at 140 | -0.293 / -0.173 | 27 | 171, 56, -24.7 |

- On seed 1 the multiply's pull under the relaxed method is about 0.1 ns or less, not the 20 ns summed that
  probeZ53n showed under the plain probe (section 108). That figure came from the plain method, like the others of
  that period.
- The v62 comparison is not like for like: probeZ62r was fitted at 6.25, which pushes harder than a fit at 140. A fit
  of v62 at 140 with probeZ62n's SDC, seed 1, would make it exact. It has not been run.
- Without the multiply, v62 still misses G3's margin on this seed by 0.44 / 0.53 ns, on the shadow flag, the
  operand choice and the hit into the hold. So the multiply's slower class would not close G3 on its own. That class
  is a cycle form and my decision, with section 101's price (+0.037 % / +0.097 % of the busy frame).

## 137. v64's design note: the three families short in probeZ62n

(2026-11-30) decided: v64 on v62 (not v63m: its MLAB moves gave nothing measurable and cost M1's compare 0.6 ns). The
target is G3: rest relaxed, CPU paths at 140, setup at least +0.25 ns at both slow corners and hold at least +0.05 ns,
on seeds 1-3. If a family has no zero-cycle form, I stop on it and report its cost.

The paths, cell by cell, in probeZ62n s1 at 140 (`tools/pzpath13.tcl`, `fits/probeZ62n_s1/pzpath13.txt`):

| family | worst slow 100 / -40 | cells |
|---|---|---|
| the shadow: u_rf's sh -> op_x / op_xb / op_ya | -0.188 / -0.275 | sh[k] -> the 4:1 by hr_a[1:0] (u_rf Mux14) -> ot_xw -> ot_x -> nx_xb -> op |
| hr_a -> op_x / op_xb | -0.098 / -0.191 | hr_a -> the same 4:1 -> ot_xw -> ot_x -> nx_xb -> op: the shadow's path again |
| ht_a -> op_xb | -0.020 / +0.071 | ht_a -> fsh_x -> ot_xw -> ot_x -> nx_xb: the shadow's gate |
| m2_word / m2_wm -> op_y / op_yb | +0.196 / +0.209; m2_wm +0.070 / +0.267 | m2_word -> m2_val -> a shared AND-OR (comb~202) -> ot_y -> nx_yb -> op |
| m2_chk -> run_ah | +0.050 / +0.363 | m2_chk -> m2_qu -> m2_bad -> a shared LUT of the state's next value (sh_n~1) -> rn_h -> run_ah's D |
| m2_pv / m2_hw -> run_e / run_ah | +0.160 / +0.378; +0.106 / +0.300 | m2_pv -> hit == 0 -> m2_miss -> m2_bl -> m2_bad -> sh_n~1 -> rn_e -> run_e's D (seven cells) |

**1. The shadow (sh, hr_a and ht_a into the operand choice): no zero-cycle form built; stopped.**
- Cycle: RR, the issue cycle. The head's numbers (hr_*) and shadow flags (ht_*) are registers loaded by the issue
  decision a cycle ahead, and the forward selects (fs_*) are made a cycle ahead by fsel. The cycle is shared with the
  MLAB reads at hr_*, the other forward sources (M2's value, M1's and WB's results) and EX's sum and logic result.
- Levels now: four (the 4:1 by hr_a, ot_xw, ot_x, nx). The family needs about one level less.
- Tried first, in RTL before this note was written (a slip in order, recorded here): **the bank swap**. The file's
  rows 0-3 always hold the bank MSR[TGPR] names. When TGPR changes (only at a flush's entry), a four-cycle sequence
  exchanges them with the four flip-flops, using port s and the write port. No shadow then reaches the operand
  choice, and ot_xw goes. The bench stopped it: the first issue after a TGPR change comes three cycles into the
  four-cycle swap (tb59 seeds 1-2, every run). A correct swap needs an interlock, which holds a read of r0-r3 or port
  s until the swap ends. That is an added cycle: up to two per TGPR change, and two changes per TLB miss (entry, rfi).
  On Daytona 2's figure of about 3,800 TLB misses a frame, the estimate is at most about 15,000 cycles, under 0.21 %
  of the busy frame. The register file can only exchange one row a cycle: one write port per MLAB copy.
- Zero-cycle on paper, not built: **the shadow's word read a cycle ahead**. Each port gets rt_* <= sh[hn_r*[1:0]]
  at the head's next number, with WB's write of that shadow at the same edge taken over, so ot_xw takes a register.
  That removes the 4:1 and its hr_a fan-in, one level. The cost:
  - about 100-150 ALM (estimate): three ports x 32 bits of a 4:1 and the bypass;
  - two levels more on the issue decision -> the head's numbers path. That has +0.5 to +1.2 ns at 140 in the
    relaxed fits now, and it is the path v60's early read broke (5-7 levels, -26 ns summed).
  I stopped here instead of building it: it is the riskiest place in the pipeline, and the swap needs a cycle.
  my decision, with these numbers.
- Also considered: one-hot shadow selects as registers (fsh && hr_a == k). They need the next values of fs_*, ht_*
  and hr_*, which load under different conditions, so they come to the same two levels on the issue path.

**2. M2's load word into y's choice: built.**
- Cycle: RR, as above. y's "others" are M2's value, M1's result, WB's result and the shadow (ot_yw), the immediate,
  LR, CTR and the rotate's amount.
- Form: M2's value is taken apart (m2_res, and m2_word under its per-bit gate m2_wm) into the first of two kept
  six-input groups: oa_y = fl & m2_res | fl & m2_word & m2_wm | fs1 & m1_res, and ob_y = the immediate, LR and CTR.
  Then ot_y = oa_y | ob_y | ot_yw (| the amount, bits 0-4).
- Levels: m2_word -> oa_y -> ot_y -> nx_yb is three (four before). x's and s's choices keep m2_val; they are three
  levels already.
- Expected: about +0.3 ns on m2_word / m2_wm -> op_y*, which gives +0.37 to +0.57 at 140 on seed 1.
- Checked by an assertion against the AND-OR. Planted YGR (the load word's gate left out).

**3. The hit into the hold: built (zero-cycle).**
- Cycle: M2. The page-valid, the compare's halves, the predicted way's halves, the uop's flags and M2's qualifiers are
  registers. The cycle is shared with the state's next value (sh_n), which still takes m2_bad and m2_miss.
- Form: hit == 0 is !pv or no way with both halves. Two kept LUTs give hn01 / hn23; the uop's own terms are one kept
  LUT each (ux = ist | stl | (!ldp & nw); lx = ldp & !(oka & okb)). m2_bl = ux | !pv | lx | (!ldp & hn01 & hn23) is
  one LUT of six.
- Each hold copy's D is one kept LUT with the reset inside: rst | (rn_p & !(qu & bl)) | rn_q. Here rn_p = S_RUN, no
  eviction, no divide wait; rn_q = the slow part when not in S_RUN. Both come from registers, off the lookup's path.
- Levels: m2_hw -> hn01 -> m2_bl -> run_*'s D is three (seven cells before). m2_chk -> m2_qu -> run_*'s D is two.
- Expected: +0.5 ns or more on the family.
- Checked by an assertion of m2_bl against its terms and one of each copy's D against the hold's next value.
  Planted HTB (the page-valid left out); RNC and HBK kept in the new form (the eviction left out of one copy).

## 138. v64's take-back of keeps and copies, measured

`tools/keepchk.tcl` reads, from the kept databases, the worst setup slack through each kept net and from / to each
dont_merge copy. It covers both slow corners on seven relaxed fits: probeZ62n s1 and probeZ61r s1-3 (at 140), and
probeZ62r s1-3 (at 6.25, read at 140 by +0.893). I took back each keep or copy whose worst over the 14 readings is
above +0.5 ns at 140:

| keep / copy | worst at 140 | taken back |
|---|---|---|
| bt_g | +1.061 | keep removed |
| ca_alt | +1.993 | keep removed |
| ca_fw | +0.995 | keep removed |
| crl_we | +1.509 | keep removed |
| x_ovg | +0.779 | keep removed |
| cw_gok | +0.528 (8 readings, v62's fits) | keep removed |
| ex_clzq | +1.319 | dont_merge removed |

Kept, with what they measure:
- issue_dk +0.10, ra_k -0.07, rb_k +0.05, rs_k +0.59. The address keeps stop Quartus taking the head into the MLABs'
  address registers, so they stay whatever their slack.
- The copies: hr_a -0.23, hr_b +0.05, hr_s +0.27, run_a -0.22, run_c +0.27, run_d +0.09, run_e -0.24, run_ah -0.45,
  op_xb / op_yb / op_xa / op_ya -0.32 / -0.48 / -0.15 / -0.53, ex_kq +0.09, m2_wm +0.07, tgw_q +0.49.
- run_b +0.92, run_q4 +0.62, run_m4 +0.87 and run_wr +0.73 are over +0.5 themselves. But taking one back moves its
  loads onto run_a / run_d / run_e, which are at -0.24 to +0.09, so I left them.
- About half the keeps gave no reading, because their nets are renamed in the netlist (ft_inc / fr_inc / pc_inc on
  carry chains, bt_g0-2, pc_ok, hl0-3, wb_rdk, x_pre, k_xl-k_yh, crv_o, m2_oth, dq4_*, wb_sl). They are left
  as they are. wb_rdk is a hold fix and stays in any case.

ALM: v62 with only these take-backs maps to 5,401 ALM, 7,304 ALUTs and 6,146 registers, against v62's 5,388 / 7,305 /
6,151. That is no measurable change: the map's estimate moves by more than that between two compiles of the same idea.
The keeps that remain are on paths at or under +0.5 ns. The review's estimate of 60-120 ALM is not there in these
seven.

## 139. v64 benched, mapped and fitted at 140 (three seeds), and v62 at 140 like for like (seed 1)

G1:
- tb59 52/52, tb59k 52/52, BTB 12, real 12, hin 12, tb59k real 16, D- and I-eviction 16 each.
- Every run's cycles are equal to v62's, and the latency loops are equal.
- Planted faults: YGR 10/16, HTB 16/16, RNC 12/16, HBK 12/16 (RNC and HBK in the new form), all caught first by an
  assertion. With the assertions silenced the model catches YGR 6/8 and HTB 6/8.
- The take-backs change no logic and have no planted fault.

G4: map 5,383 ALM, 7,245 ALUTs, 6,146 registers (v62 5,388 / 7,305 / 6,151). The projection is about 11,695 of 13,328:
about 1,633 free, about 433 spare.

G3, the relaxed rest with CPU paths fitted and read at 140, probeZ62n's SDC (`wt/pZ64`, `wt/pZ62t`; KEEPDB):

| fit | slow 100 setup / failing | slow -40 setup / failing | hold, worst | under +0.25 at slow 100: endpoints, families, ns short |
|---|---|---|---|---|
| v62 s1 (probeZ62t) | -0.572 / 3 | -0.231 / 2 | +0.044 (fast -40) | 47, 6, -3.5 |
| v64 s1 | -0.944 / 98 | -0.849 / 58 | +0.139 | 180, 69, -52.3 |
| v64 s2 | -0.669 / 5 | -0.520 / 9 | +0.130 | 39, 18, -6.1 |
| v64 s3 | -0.549 / 40 | -0.736 / 36 | +0.115 | 132, 54, -25.7 |

- v64 fails G3 on every seed, short of +0.25 by 0.77-1.19 ns.
- v62 at 140 on seed 1 also fails, by 0.82 ns, on one family: wb_v -> the D-cache's data RAM input, two levels with
  5.6 ns of routing. Its hold at fast -40 is +0.044, under the +0.05 bar.
- The targeted families did move, seed 1, v62 -> v64 like for like:
  - M2's word -> y: +0.58 -> +1.00.
  - The hit into the hold: +1.02 -> off the list.
  - The shadow (not built): +0.57 -> +0.22.
- The worst in v64 are families no version has targeted, or that earlier forms made, and they differ by seed:
  - s1: ix_busy -> fr_go -> im_ra -> the I-side MRU MLAB -> imu_q (-0.94: v62's early MRU read); ix_busy -> il_pg;
    f2_h7 -> f2_fill -> fl_dly; fs_y -> oa_y -> ot_y (-0.51: the new group's select); hp -> hz_q;
    wb_ea -> fb_sel; h.ylr -> op_y.
  - s2: wb_v -> pf_v / pf_pr / pf_pa (the prefill); f2_w -> d.g_add; op_xa -> lk_pw.
  - s3: wb.sz -> wb_dq4; m2_v -> h_pq; hr_a -> op_x (the shadow); the I-RAM -> f2_k; bm_r -> fw_d; op_xb -> ca_q;
    h.imm -> op_y.
- probeZ62n (v62 with the products zeroed, seed 1) against probeZ62t (v62, seed 1), the same SDC and method: zeroing
  the multiply gave 17 families under +0.25 against 6, and a worst of -0.19 against -0.57. So on one seed the
  multiply's pull does not show; the placement does.

The finding: under the gate's own method, each seed fails on different families, and forms on three families moved
those three and others appeared in their place. This is section 116's and the review's "wide and flat" tail, now
measured at 140 like for like. v64 moved G3 on seeds 2 and 3 against v62's earlier readings (from 6.25 fits:
-0.53 / -0.48) but not on seed 1, where the like-for-like v62 fit is better. No v65 without a decision.

## 140. Diagnosis before any RTL: the CPU is a strip fifty columns long (2026-12-01)

I took the rebuild back today. PLAN.md's two-versions rule has fired (v63m, v64), so the method changes before any
form is written. The question: why does the integer half at about 5,400 ALM read 130-137 MHz in the chip when v48 at
4,450 read about 142, and what closes 140 with +0.25 ns?

**What the kept fits say (no new fit).** `tools/loc.tcl` / `ramloc.tcl` read every register's and block RAM's site
from a kept database; `tools/locsum.py` groups them by stage. The scratch scripts for the path statistics are
described here, not kept.

1. The paths are not deep; they are long. In probeP48r s1 (v48) and probeZ62r s1 / s2 (v62), all fitted at 6.25 ns
   with the rest relaxed, the worst 1,500 paths average 3.2-3.4 levels and **3.8 ns of routing**, 0.86-0.92 ns a hop.
   Two-level paths carry 4.2-5.1 ns of routing (run_e -> the D RAM's data-in: 2 levels, 5.11 ns; wb_v -> sl_d: 2
   levels, 4.84). A hop between neighbouring LABs is a third of that. v48 and v62 are alike in this: v48 had the
   same disease with less logic to stretch.
2. Where the registers sit (median X, 5-95 % span; Y):

   | group | v48 (probeP48r s1) | v62 (probeZ62r s2) |
   |---|---|---|
   | all | X 48 (26-73), Y 8 (1-14) | X 55 (27-76), Y 8 (2-15) |
   | front end | X 67 (47-75) | X 71 (59-77) |
   | queue head | X 62 (55-68) | X 64 (57-71) |
   | EX | X 56 (37-66) | X 61 (47-67) |
   | operand registers | X 40 (31-45) | X 47 (43-52) |
   | M1 | X 40 (30-63) | X 50 (40-63) |
   | M2 | X 33 (25-61) | X 42 (27-64) |
   | WB | X 30 (24-57) | X 31 (24-64) |
   | hold copies | X 37 | X 39 |

   **The CPU is a strip about 50 LAB columns long and 14 rows high along the chip's bottom edge**, the pipeline laid
   out along it from the front end at X 70 to WB at X 30. The queue head (X 62-64) is twenty columns from the
   operand registers it feeds (X 40-47): that is hr_a -> op_x's 4.3 ns. The hold at X 37-39 reaches RAMs at X 26 and
   X 69. 5,400 ALM is about 540 LABs: as a block it would be 23 x 23.
3. Why a strip: the block RAMs. The device has nine M10K columns (X 5, 14, 26, 38, 41, 49, 58, 69, 76), one site a
   row. The prototype has 79 M10K, and the fitter spreads them over six to eight columns inside a band of 13-20
   rows, in every fit, alone as well as in the chip:

   | fit | M10K columns used (count) | rows |
   |---|---|---|
   | probeP48r s1 | 14 (3), 26 (12), 38 (13), 41 (12), 49 (9), 58 (7), 69 (12), 76 (10) | 1-13 |
   | probeZ62r s1 | 5 (7), 14 (17), 26 (18), 38 (17), 41 (15), 49 (5) | 60-79 |
   | probeZ62r s2 | 26 (9), 38 (14), 41 (12), 49 (12), 58 (6), 69 (13), 76 (13) | 2-16 |
   | probeZ62r s3 | 14 (7), 26 (11), 38 (11), 41 (11), 49 (2), 58 (12), 69 (15), 76 (10) | 1-16 |
   | v62 alone (ip62_0_160) | 5 (7), 14 (18), 26 (13), 38 (6), 41 (12), 49 (12), 58 (11) | 18-38 |

   In probeZ62t s1 the D-cache's sixteen data RAMs are in columns 41, 49 and 58, its tags and dirty bits in 58, the
   I-cache in 69 and 76, the TLBs in 58, 69 and 76. The logic follows its RAMs, so the strip is the RAMs' strip.
4. **Twenty-three of the 79 are the bench's**, not the CPU's: the backing memories `dbm` (16 M10K) and `bm` (7), which
   stand for the bus. In probeZ62t s1 `dbm` sits in columns 38 / 41 / 49, rows 1-6: in the middle of the CPU's
   D side, taking the sites nearest the pipeline. The real CPU has 56. Every probe since v19 has measured the CPU
   with a third more RAM than it has, placed where the fitter liked.
5. This explains what sections 107-139 kept meeting: failing families that are short in levels and long in routing;
   new families on every seed (the strip's shape and the RAMs' columns change with the seed: rows 60-79 on one
   seed, 1-16 on the next); no single cycle worth more than 1.4 MHz (section 134: the tail is everything that
   crosses the strip); the footprint test finding nothing (63 ALM does not shorten a 50-column strip); the take-back
   of keeps doing nothing (section 138). And v48 against v62: the same strip with 1,000 ALM more logic along it.
   Section 107 had it in one line ("the pipeline spreads over about 35 columns") and drew no consequence; I did
   not either in my review.

**What would close 140.** Not a different pipeline split and not more forms: the cure is the shape. LogicLock is not
in this licence, but a plain location assignment on a RAM is, and the RAMs are what make the shape.
- Pin the CPU's 56 M10K to adjacent columns in pipeline order, in a band of about 22 rows: the D data in column
  38, the D tags, dirty bits and both TLBs in 41 (three columns away), the I-cache, BTB and direction table in 49.
  The logic between and beside them is then a block of about 30 x 22 LABs instead of 50 x 14, and the longest
  crossing falls from about 50 columns to about 30, with the D RAMs between M1 / M2 / WB and the I RAMs at the
  front end.
- Put the bench's 23 at the two ends (column 26 for `dbm`, 58 for `bm`), where the bus would be.
- Zero cycles, zero ALM, no RTL. It carries over to the real chip unchanged: there the CPU's RAM sites are a
  property of the build, written in Model3.qsf beside the pins.
- Estimate, to be replaced by the fit: routing a hop from about 0.9 ns toward the 0.6-0.7 ns of a compact block
  (v9 alone, section 133: 0.7-1.1 ns less at the same levels), so 0.5-1.0 ns on the three- and four-level families.
  The gate needs about 0.5-0.8 ns (v62 at 140: -0.21 to -0.57, the pass is +0.25).

**Plan.**
1. Measurement first: v62's RTL as it is (the best measured base; v64's forms did not help and are not carried),
   probe tree `wt/pZ62f` = `wt/pZ62t` with 79 `set_location_assignment` lines and nothing else changed, fitted like
   probeZ62t (rest relaxed, CPU paths at 140), seeds 1-3: `fits/probeZ62f_s1..3`. Read: the gate row, the strip's
   span again by `locsum.py`, routing a hop.
2. If the shape answers (setup moves by 0.3 ns or more on all seeds): a second floorplan or two to find the best
   order (the I side in 41 and the tags in 38; the band's height), three fits each, then the forms that are still
   short on the good shape, each designed on paper with its cycle first. Base v62.
3. If it does not: the strip is a consequence, not the cause, and the next measurement is the bench's memories
   out of the probe (the bus as registers) before any other idea. I stop and report in that case.
4. No RTL before step 1's fits are read. Nothing here adds a cycle or an ALM.

## 141. The floorplan fit did not move G3, and section 140's diagnosis was mostly wrong (2026-12-01)

Gate row (measurement only, v62's RTL, `wt/pZ62f` = `wt/pZ62t` + 79 RAM site assignments, rest relaxed, CPU at 140,
databases kept):

| fit | setup slow 100 / -40 (ns) | failing endpoints s100 / s-40 | hold, worst corner | against v62 unpinned |
|---|---|---|---|---|
| probeZ62f s1 | -0.879 / -0.748 | 181 / 90 | +0.090 | probeZ62t s1: -0.572 / -0.231, 3 / 2 |
| probeZ62f s2 | -0.468 / -0.544 | 88 / 36 | +0.258 or better at slow | probeZ62r read at 140: -0.53 |
| probeZ62f s3 | -0.557 / -0.374 | 23 / 13 | +0.097 | probeZ62r read at 140: -0.48 |

- The assignments were honoured (columns 26, 38, 41, 49, 58, rows 3-24). The logic did not become a block: on seed 1
  the registers span X 25-65 (unpinned: 41-83), the operand registers went to X 29 beside the bench's `dbm` I had
  put in column 26, and the queue head stayed at X 62. Routing a hop 0.93-0.96 ns against 0.90. **No gain; seed 1
  worse.** By my own plan (section 140, step 3) I stop here and report.
- Putting the bench's memories at the two ends was my mistake inside the experiment: they pulled the two halves
  of the pipeline apart. But the next finding says a better floorplan would not have been worth much either.

**What the routing delay is made of** (`tools/hops.tcl` -> `hops.txt`, `tools/hopsum.py`, `tools/dist.py`;
probeZ62t s1, the 400 worst paths at slow 100 C, point by point; `logs/hopsum_Z62t_s1.txt`):

| a hop that travels | hops | mean delay | share of all routing delay |
|---|---|---|---|
| 0-2 LABs | 742 | 0.33 ns | 16.4 % |
| 2-5 LABs | 436 | 0.94 ns | 27.4 % |
| 5-10 LABs | 362 | 1.36 ns | 33.0 % |
| 10-20 LABs | 146 | 1.81 ns | 17.7 % |
| 20-35 LABs | 47 | 1.75 ns | 5.5 % |

- A path travels 17.4 LABs on average for 3.74 ns of routing (12.5 LABs end to end). **Hops of 10 LABs or more are
  11 % of the hops and 23 % of the delay. Three quarters of the routing delay is in hops of under 10 LABs**, and a
  hop that merely leaves its LAB's neighbourhood (2-5 LABs) already costs 0.94 ns.
- `dist.py` says the same from the other side: paths whose two ends are 0-6 LABs apart carry 3.35 ns of routing;
  30 LABs or more apart, 4.30 ns. Fifty columns of strip are worth about 1 ns on the few paths that cross it, not
  on the mass.
- So section 140's "the cure is the shape" was wrong for the mass of paths. The strip is real, and it is what the
  very worst path of a seed usually is (probeZ62t s1's three failing endpoints are wb_v -> st_go -> the store data's
  LUT -> a D RAM's data-in: two levels, with hops of 29 and 15 LABs because that LUT sits between RAMs in three
  columns). But behind those few sits the mass at 0 to +0.5 ns, and that is hop count.
- The arithmetic of this fabric at 140, from the table: a LUT level is about 0.45 ns of cell and, for a 32-bit
  datapath whose banks are each two to four LABs, about 0.9-1.3 ns to reach it. A register-to-register path has
  about 6.4 ns after set-up, skew and uncertainty. **That is three LUT levels with ordinary hops, four only when
  the hops stay local.** v9 was two levels nearly everywhere. v62's worst 1,500 paths average 3.1-3.4 levels with
  the deep families at 4-6 (the hit into the hold, the operand choice with the shadow and the immediate, the
  compare into CR, the address into the page compare).
- This reads sections 107-139 differently again: "placement, not depth" (107) was right that the levels had not
  grown much since v48, and wrong to conclude depth was not the limit: v48 was already at the limit (it closed with
  +0.0 to +0.28), and every group added one more input to selects that were at three levels.

**Where that leaves the question.** Closing 140 with +0.25 on this pipeline with zero cycles means every
register-to-register path at three LUT levels or fewer with its banks adjacent, and the handful of RAM-crossing paths
at two. I have not counted how many families that is on v62 or what it costs in ALM; that count is the next piece
of work (from `hops.txt` on the three kept probeZ62f / probeZ62t databases: every family with four or more levels
under +0.75 ns, its cycle, its inputs, the form that brings it to three). It is not a different method from
v58-v64's, which is why I stop and report rather than start it: those versions did exactly this family by family
and did not converge. What would be different is doing it by rule over the whole list at once, and knowing the
count and the ALM before the first form is written.

Wrong turns, recorded: section 140's diagnosis written and sent before the test that would have refuted it (the
per-hop table took one TimeQuest run on a kept database); the bench's memories placed at the ends.

## 142. The count: how many families the rule covers (tally done; the forms are not) (2026-12-01)

`tools/famcount.py OUT fits...` tallies, from each fit's `probe_worst.txt` (slow 100 C, every prototype path under
+1.5 ns), every register-to-register family (source -> destination, indices stripped) that has four or more levels,
or is under +0.75 ns, or touches a block RAM with three or more levels. Slow -40 C is not in those files, so the
tally is slow 100 only. The lists: `logs/famcount_v62_140.txt` (the eight fits made at 140: probeZ61r s1-3, probeZ62n
s1, probeZ62t s1, probeZ62f s1-3), `logs/famcount_v62_140_nof.txt` (the same without probeZ62f, whose floorplan I
distorted), `logs/famcount_v48_625.txt` and `logs/famcount_v62r_625.txt` (probeP48r s1 and probeZ62r s1, both fitted at
6.25 ns, for v48 against v62 like for like). probeZ62r and probeZ64 are left out of the 140 tally: the first was
fitted at 6.25, the second is not v62's RTL.

| tally | families | 4+ levels | under +0.75 | under +0.25 | negative somewhere | under +0.25 in 3+ fits | RAM, 3+ levels |
|---|---|---|---|---|---|---|---|
| v61 / v62 at 140, eight fits | 966 | 750 | 638 | 215 | 101 | 108 | 48 |
| the same without probeZ62f | 713 | 590 | 406 | 108 | 33 | 44 | 31 |
| v48 at 6.25, one fit | 440 | 240 | 383 | 160 | 88 | - | 6 |
| v62 at 6.25, one fit | 448 | 265 | 399 | 211 | 133 | - | 16 |

- The eight-fit tally has 349 distinct destination registers; 273 of them have a family of four or more levels and
  115 a family under +0.25. Most often: the operand registers (op_y 17, op_yb 14, op_ya 13 families of 4+ levels),
  m2_res 15, the state register sh_q 13, cr_q 11, exc_tgt_q 10, wb_res 9, crl_q / pc_q / h_pq / rpl_ea_q / flq 8.
- **The rule as I wrote it in section 141 ("three levels or fewer") is too blunt to be a work list.** v48, which
  closed in the real chip, has 240 families of four or more levels on its one fit; v62 has 265. Four-level paths
  whose hops stay local pass. Read like for like at 6.25, the difference between v48 and v62 is not the number of
  deep families (240 against 265) but how many of them are negative (88 against 133) and by how much (-0.80
  against -1.10).
- The list that matters for G3 is the families under +0.25 at 140: **108 on v62's normal fits (44 of them in three
  or more fits), 215 with the distorted floorplan's included.** Behind them sit about 300 more between +0.25 and
  +0.75, which is where each new seed's failing families come from.

**Not done, and I will not pretend otherwise:** the three-level or two-level form for each of those families, the
cycle it lives in and what shares it, its ALM, and whether any needs a cycle. That is the design work the count
was meant to carry, and it is 108 forms at the least. I have the list and not the forms, so I have no ALM total and
no answer to "does anything need a cycle". Nothing was built.

What the tally already says about the answer, as estimates:
- v64's two forms (the load word into y, the hit into the hold) are on the list and count as designed. They took
  two families out and three seeds found others: with about 300 families inside half a nanosecond of the bar, a
  version that fixes ten of them moves which ten fail, not whether ten fail.
- 108 forms at v58-v64's rate of about +15 to +50 ALM a form where a form exists is 1,600-5,000 ALM. The line has
  about 400 spare. Even at a third of that rate the list does not fit inside the ALM line.
- The history of the probe's worst setup against the prototype's size in the chip is close to a straight line: v23
  2,814 ALM +0.4 to +0.5; v37 4,024 +0.20 to +0.46; v48 4,450 +0.00 to +0.13; v62 about 5,200 -0.21 to -0.57. That is
  about 0.35-0.4 ns lost per 1,000 ALM, across every form tried. +0.25 at v62's size is about 0.6-0.8 ns from where
  it is; groups D and F (about 950 ALM) would take another 0.3-0.4.

So my reading, to be decided and not built on: the four requirements together (140 with +0.25, no added cycle,
today's behaviour, the ALM line) are not met by more forms on this pipeline, and I do not have a zero-cycle design
that meets them. What each one would buy if it gave:
- the clock: v62 as it stands closes at about 130 MHz at the worst corner in the chip, against today's core's
  96-100 closed;
- a cycle: section 134 priced single cycles at no more than 1.4 MHz each, because the tail is everywhere; only a
  general re-stage would move it, and that is a new pipeline with the classes' cost again;
- the ALM line: forms cost area, and area costs slack by the line above; I do not think it buys the clock;
- the size: the only direction the measurements all agree on is that slack follows ALM. A CPU of v37's size had the
  margin. What a 603e integer half of 4,000 ALM would have to leave out or share is not something I have studied.

## 143. The fitter-only bar: built, checked, and not a lever by itself (2026-12-01)

The rebuild goes on with the requirements fixed: G3 at 140 in the chip, no added cycle, nothing removed, the ALM line.
The first lever to try was to give the fitter a tighter bar than the clock on the CPU's paths while the sign-off stays
at 140. Section 139 had one pair in its favour: v62 seed 1 fitted at 6.25 and read at 140 gave -0.212 / -0.171, fitted
at 140 it gave -0.572 / -0.231.

**The construct** (the probe tree's Model3.sdc, last lines; `wt/pZ62o67`, `wt/pZ64o67`, `wt/pZ64o62`):

    if {[string equal $m3_exe "quartus_fit"]} {
        set m3_allk [get_keepers *]
        set_max_delay -from $m3_cpuk -to $m3_allk 6.667
        set_max_delay -from $m3_allk -to $m3_cpuk 6.667
    }

`m3_exe` is `$::quartus(nameofexecutable)`, as the SDC's hold lines already use it. Checked two ways:
- a `post_message` after the block prints the executable and whether the bar is on. In every flow.log it is ON under
  `quartus_fit` (8 reads) and off under `quartus_sta` (2 reads); under `quartus_map` it is off.
- `tools/probe2.tcl` prints the worst path's launch-to-latch relationship: 7.142 ns at both slow corners in every
  reading below. The sign-off is at the clock.
set_max_delay is setup only; hold is not touched. When the FP side goes in, the double unit's multi-clock paths must
be left out of the two lines (max_delay ranks above multicycle, section 136).

New tools: `tools/probe2.tcl` (the gate's reading from a kept database: both slow corners listed, endpoints negative
and under +0.25, the relationship), `tools/g3.sh FIT [SDC [TAG]]` (runs it; with SDC, the fit's own Model3.sdc is
swapped for the run and put back, checked by md5), `tools/fam2.py LIMIT lists...` (families under a limit over both
corners).

**Readings** (rest relaxed, signed off at 140; setup slow 100 / slow -40 with failing endpoints, worst hold over the
four corners; every number from the fit's probe.txt or g3 file):

| RTL | fitted to | seed 1 | seed 2 | seed 3 |
|---|---|---|---|---|
| v62 | 7.142 (the clock) | -0.572 (3) / -0.231 (2), hold +0.044 | - | - |
| v62 | 6.667 | -0.741 (42) / -0.804 (26), hold +0.027 | -0.332 (13) / -0.237 (8), hold +0.103 | - |
| v62 | 6.250 (probeZ62r, re-read at 140 by TimeQuest) | -0.213 (8) / -0.172 (6), hold +0.124 | -0.346 (41) / -0.527 (14), hold +0.071 | -0.483 (25) / -0.350 (17), hold +0.127 |
| v64 | 7.142 | -0.944 (98) / -0.849 (58), hold +0.139 | -0.669 (5) / -0.520 (9), hold +0.130 | -0.549 (40) / -0.736 (36), hold +0.115 |
| v64 | 6.667 | **-0.097 (1) / -0.038 (6)**, hold +0.128 | -0.952 (169) / -0.609 (126), hold +0.100 | -0.471 (31) / -0.313 (21), hold +0.147 |
| v64 | 6.250 | -0.328 (15) / -0.194 (9), hold +0.142 | - | - |

The prototype is 5,167-5,210 ALM in these fits; the chip 32,800 ALM, LABs 4,045 of 4,191.

- The +0.893 shortcut I used in section 132 to read the 6.25 fits at 140 agrees with TimeQuest to 0.001 ns.
- **The bar does not decide the result; the draw does.** v62: -0.80, -0.33 at 6.667 against -0.57 at the clock and
  -0.21 to -0.53 at 6.25. v64: -0.10, -0.95, -0.47 at 6.667 against -0.94, -0.67, -0.74 at the clock. Sixteen
  readings of v61 / v62 / v64 (section 127's three included) lie between -0.10 and -0.95 at the worst slow corner,
  mean about -0.5, and the same RTL at the same bar moves by 0.85 ns between seeds. The pair that started this was
  one draw against another. v64's three at 6.667 average 0.27 ns better than its three at the clock, which is
  inside that spread; I do not count it as a gain.
- So the first lever, as a way to move the gate by itself, fails. The construct is kept: it is correct, it costs
  nothing, and 6.667 is used in what follows so that fits stay comparable.
- What the batch does show is one placement much better than the rest: **probeZ64o67 seed 1, -0.097 / -0.038, seven
  failing endpoints, 17 families under +0.25 over both slow corners, the worst 0.35 ns short** (`fam2.py 0.25` on its
  g3 lists: exc_q -> imu_q, op_ya -> lk_pw, the BTB -> pc_q, op_xb -> crl_q, f2_w -> d.sprn, fr_q -> il_pg, the I RAM
  -> f2_k, wb_v -> h_pq, op_xb -> lk_pv, f2_dv -> fr_rdy_q, wb_y -> pf_v / pf_pr, exc_tgt_q -> pc_q, op_yb -> crl_q,
  fr_q -> pc_q, ht_a -> op_xb, exc_q -> the I RAM). The design can be placed that well; the fitter finds such a
  placement one time in several.
- v64 against v62 as a base: nothing separates them in these readings. v64 has the better best case and its two forms
  measured as designed on like-for-like fits (section 139), so v64 is the base from here.

**The method changes here** (PLAN.md's rule; two versions and now this batch without moving G3). Sections 139-142
found that each seed fails on different families and that forms on three families move which fail, not whether. The
cause is on the table above: the placement changes by more between seeds than any form is worth, so no form can be
judged and no list of families stays still. The change: **make the placement a property of the build.** Take the
best placement found, write the CPU's registers and RAMs into the project as location assignments, and fit every
seed on it. Then the seeds differ only in the rest of the chip and in routing, the family list stays still from
version to version, and the forms can be designed against it and measured. Section 144.

## 144. The placement written into the project: tried three ways, worse every time; and what recurs across seeds (2026-12-01)

**Wrong turn, recorded.** Section 143 ended on "make the placement a property of the build": the CPU's registers and
RAMs of the best fit (probeZ64o67 seed 1) as location assignments, so that every seed fits on it. This Quartus has no
LogicLock (section 108) and refuses LAB back-annotation for this family (`quartus_cdb --back_annotate=lab`: "demotion
type lab ... is illegal"), so `tools/mklock.py` writes the assignments from `loc.txt` / `ramloc.txt`: the 5,680
flip-flops that carry an RTL name (the fitter's own duplicates and retimed registers left out) and the 79 M10K.

| tree | assignments | seed | result |
|---|---|---|---|
| pZ64L | flip-flops to their LAB, RAMs to their site | 1, 2, 3 | no fit: "failed to find a legal sublocation" for 20 cells given one LAB (error 170071); before that, 60 flip-flops that sat in MLAB sites refused by name (171011), taken out |
| pZ64Lf | every flip-flop to its own site, RAMs | 2 | -1.386 / -1.347, 436 / 305 failing |
| pZ64Lf | the same | 3 | -1.710 / -1.780, 588 / 346 failing |
| pZ64Ls | every third flip-flop to its site, RAMs | 2 | -1.429 / -1.404, 644 / 455 failing |

The free fit the sites came from read -0.097 / -0.038. With the registers pinned and the LUTs free the fitter does not
find the LUT placement again, and it is 1.3-1.7 ns worse than leaving everything free: the same lesson as the RAM
sites of section 141, at larger scale. Pinning the LUTs too would need their synthesis names, which do not survive an
RTL change, and the fitter's own duplicates have no name before the fit. I dropped the method. The failed LAB-level
folders and tree are deleted; pZ64Lf / pZ64Ls keep their reports, not their databases.

**What recurs.** Over v64's seven free fits (probeZ64 s1-3 at the clock, probeZ64o67 s1-3, probeZ64o62 s1; slow 100,
`logs/famcount_v64_7.txt`): 898 families listed, **216 under +0.25 in at least one fit, 16 under +0.25 in three or more
of the seven**, and none in all seven:

| family | fits under +0.25 (of 7) | negative in | worst | median over the 7 | levels |
|---|---|---|---|---|---|
| hr_a -> op_xb | 4 | 3 | -0.20 | +0.07 | 4 |
| f2_w -> d.imm | 4 | 1 | -0.01 | +0.09 | 6 |
| ht_a -> op_xb | 5 | 2 | -0.49 | +0.10 | 4 |
| f2_w -> d.sprn | 4 | 1 | -0.63 | +0.20 | 7 |
| op_xb -> ca_q | 4 | 3 | -0.34 | +0.21 | 7 |
| hr_b -> op_yb | 4 | 1 | -0.30 | +0.22 | 4 |
| the I RAM -> f2_k | 4 | 1 | -0.40 | +0.24 | 4 |
| op_xa -> lk_pw | 3 | 3 | -0.21 | +0.30 | 4 |
| fs_y -> op_yb | 3 | 2 | -0.51 | +0.34 | 3 |
| op_yb -> crl_q | 3 | 1 | -0.00 | +0.39 | 7 |
| ht_b -> op_yb | 3 | 2 | -0.46 | +0.39 | 4 |
| hr_b -> op_y | 3 | 1 | -0.04 | +0.42 | 4 |
| m1_kg -> m2_res | 3 | 1 | -0.04 | +0.53 | 5 |
| wb.sz -> wb_dq4 | 3 | 2 | -0.55 | +0.65 | 4 |
| h.ylr -> op_yb | 3 | 2 | -0.48 | +0.70 | 3 |
| f2_h7 -> fl_dly | 3 | 2 | -0.53 | +1.20 | 6 |

- Two hundred of the 216 are under the bar in one or two fits and comfortable in the others. A fit's failing list is
  mostly which part of the design that placement gave up, not which part is deep. That is why forms on a fit's list
  did not converge (v58-v64), and it is the same fact as section 143's spread seen per family.
- The whole placement moves, not only its worst path: the slack of the 300th-worst endpoint is +0.20 to +0.72 over
  thirteen fits of v61 / v62 / v64 and the 1,000th-worst +0.66 to +1.10. The best fit is best at every rank. From here
  I read a fit by its worst slack, its 100th and its 300th, and judge a change on three seeds, not one.
- The 16 are a real list (the operand choice from the head's numbers and shadow flags, the decode's immediate and SPR
  number, the carry and the compare into CR, the I RAM into the predecode, the MRU read): they are the ones forms can
  be judged on. They are not the gate: clearing all 16 leaves the other two hundred.

So two things are needed, and the second is the larger: forms on the 16, and a placement that is better as a whole,
about 0.75 ns at the typical seed. For the second I am measuring the fitter's own settings first, because they cost no
ALM and no cycle: placement effort 4 (`wt/pZ64k1`), mux restructuring and area-driven physical synthesis off
(`wt/pZ64k2`), physical synthesis effort extra with the router's timing optimization at maximum (`wt/pZ64k3`), each on
seeds 1-3 with the 6.667 bar, against probeZ64o67's three.

## 145. The fitter's and the synthesis' settings, the RAM sites alone, and the shape: nothing outside the spread (2026-12-01)

All on v64 with the 6.667 bar, rest relaxed, signed off at 140; the reference is probeZ64o67 s1-3. `tools/row.py FIT ...`
prints a fit's line (worst setup at the two slow corners with failing endpoints, the 100th- and 300th-worst endpoint at
slow 100, worst hold, the prototype's ALM).

| tree | what is set | seed | setup slow 100 / -40 (failing) | 100th / 300th worst | prototype ALM |
|---|---|---|---|---|---|
| pZ64o67 (reference) | - | 1 | -0.097 (1) / -0.038 (6) | +0.543 / +0.715 | 5,186 |
| | | 2 | -0.952 (169) / -0.609 (126) | -0.183 / +0.202 | 5,167 |
| | | 3 | -0.471 (31) / -0.313 (21) | +0.227 / +0.476 | 5,194 |
| pZ64k1 | PLACEMENT_EFFORT_MULTIPLIER 4.0 | 1, 2, 3 | identical to the reference, digit for digit | | |
| pZ64k3 | PHYSICAL_SYNTHESIS_EFFORT EXTRA, ROUTER_TIMING_OPTIMIZATION_LEVEL MAXIMUM | 2 | identical to the reference | | |
| pZ64k6 | PHYSICAL_SYNTHESIS_COMBO_LOGIC_FOR_AREA OFF | 2 | identical to the reference | | |
| pZ64k2 | MUX_RESTRUCTURE OFF (whole chip) and the line above | 2 | -0.267 (31) / -0.158 (6) | +0.227 / +0.461 | 5,397; the chip 35,457 (+2,650) |
| | | 3 | -0.660 (107) / -0.669 (48) | -0.029 / +0.305 | 5,383 |
| pZ64k5 | MUX_RESTRUCTURE OFF on the prototype alone | 2 | -0.980 (155) / -1.143 (127) | -0.148 / +0.221 | 5,389 |
| pZ64k4 | MAX_FANOUT 20 on the prototype | 2 | -0.647 (22) / -0.513 (17) | +0.237 / +0.421 | 5,459 (+292) |
| pZ64m | the 79 M10K at probeZ64o67 s1's sites, nothing else | 2 | -0.506 (86) / -0.656 (50) | +0.045 / +0.315 | 5,212 |
| | | 3 | -0.715 (28) / -0.556 (32) | +0.229 / +0.526 | 5,192 |

Hold +0.100 or better in every one.

- Three settings do nothing at all in this flow (k1, k3, k6): the fit is the same to the last digit. The project already
  runs the high-performance mode with physical synthesis on; these knobs are either inside it or not read by it.
- Mux restructuring off costs about 220 ALM in the prototype and gives one better and two worse readings. Not a lever.
- The fan-out limit costs 292 ALM, most of the spare, for one reading inside the spread. Not taken further.
- **The shape.** The prototype's flip-flops by position (`loc.txt`; 5-95 % span): probeZ64o67 s1 X 2-31, Y 35-55, a block
  of 30 x 21 LABs at the chip's left middle, its RAMs in columns 5, 14 and 26. Seed 2: X 21-68, Y 2-14, a strip of
  48 x 13 along the bottom edge. Seed 3: 34 x 19. probeZ64o62 s1: 42 x 15. probeZ62t s1: 39 x 16. The squarer, the better,
  over these five. Section 140 said this and section 141 withdrew it on a fit with RAM sites of my own design.
- **But the RAM sites of the good fit do not bring its result with them.** pZ64m does land as the block (seed 2: X 2-33,
  Y 35-56) and reads -0.51 / -0.66 and -0.72 / -0.56 on seeds 2 and 3, against -0.95 and -0.47 free: one better, one
  worse, the 300th-worst endpoint +0.32 and +0.53 against the source fit's +0.72. The shape is a part of the spread and
  the rest is inside the block. Dropped.

So after sections 143-145 the count is: a tighter bar for the fitter, the placement pinned three ways, six settings,
the RAM sites of the best fit. Twenty-nine in-chip fits of v64 and v62 since this morning, none at or above zero, the
best -0.097, and no lever that moves the readings out of their own spread. Everything so far that needs no RTL is
spent.

What the gate table has said since section 131 without my drawing the consequence: the limit is not the chip. Alone
on an empty device at 6.25 ns, v48 reads 144.2-146.0 MHz and v62 131.8-140.7; read at 140 that is +0.2 to +0.3 for
v48 and -0.45 to +0.04 for v62, the same figures as in the chip. Between v48 and v62 the CPU itself lost about 10 MHz
and nobody measured where: G2 was "not measured" for every version from v49 to v60. That measurement is next
(section 146): the versions alone, three seeds each (`tools/alone.sh VER SEED`, about eight minutes a fit).

## 146. Where the 10 MHz went: the versions and four stubs alone (2026-12-01)

`tools/alone.sh VER SEED`: the G2 record's flow (cpu-review's script: every port a virtual pin, ROTF 0, the clock at
6.25 ns, the project's fitter settings), three Quartus jobs at a time, into `fits/aVER_sSEED`; one line a fit in
`logs/alone_*.txt`. Worst slow corner, MHz, seeds 1 / 2 / 3; "at 140" is the slack + 0.893.

| RTL | seeds 1 / 2 / 3 (MHz) | mean | at 140 (ns) | ALMs alone |
|---|---|---|---|---|
| v48 (the review's fits) | 144.2 / 144.8 / 146.0 | 145.0 | +0.21 to +0.29 | 4,996-5,006 |
| v50 | 87.9 / 91.6 / 88.4 | - | (v49's multiply with the DSPs' inputs unregistered: not a point on the line) | 5,405-5,418 |
| v54 | 135.4 / 134.1 / 128.8 | 132.8 | -0.62 to -0.25 | 5,338-5,356 |
| v58 | 135.7 / 135.8 / 137.6 | 136.4 | -0.23 to -0.13 | 5,441-5,461 |
| v61 (section 131) | 130.4 / 129.2 / 131.4 | 130.3 | | |
| v62 (section 132) | 131.8 / 133.2 / 140.7 | 135.2 | | 5,577-5,606 |
| v64 | 139.1 / 133.0 / 132.2 | 134.8 | -0.42 to -0.04 | 5,562-5,582 |
| v64, the products zeroed (`ipipe64n`) | 134.0 / 150.2 / 142.2 | 142.1 | -0.32 to +0.49 | 5,440-5,464 |
| v64, the divider's outputs tied off (`ipipe64d`) | 128.7 / 123.8 / 130.2 | 127.6 | -0.93 to -0.54 | 5,331-5,363 |
| **v64, both (`ipipe64nd`)** | **152.2 / 145.8 / 148.7** | **148.9** | **+0.29 to +0.57** | 5,295-5,310 |

The stubs are measurements, not versions: never benched, and Quartus prunes what hangs on the constants.

- The CPU lost its speed between v48 and v54, when the multiply, the divide and group C went in, and v55-v64 moved it
  by less than the seeds do. Thirteen versions of forms were inside the noise of the thing they were meant to cure.
- **Without the multiply and the divider, today's file is faster than v48 was** (148.9 against 145.0 mean) and reads
  +0.29 / +0.57 / +0.42 at 140 on the three seeds, alone. Group C, the forms since v54 and the 300 ALM beside them are
  not what is in the way.
- Neither alone accounts for it: the multiply out gives two good seeds of three, the divider out gives none. The two
  units share one thing, EX's second operand copy (op_xb / op_yb: the rotator's, the compare's, the lookup's micro-TLB
  compare's, the CA's, cntlzw's), and each pulls it to its own place (the DSP column; the divider's 64 operand
  flip-flops and its subtract chain).
- Section 136 measured the multiply's pull in the chip on one seed (probeZ62n) and found nothing. One seed could not
  have shown this either way; the spread alone is 16 MHz between seeds of 64n.
- Both units stay (every function is needed) and stay at their latency. What can change at no cycle is how they hang
  on EX. Section 147.

`tools/aworst.tcl` lists an alone fit's paths under +0.6 ns at 140 from a database kept with `KEEPDB=1`.

## 147. v65 (the multiply and the divider on operand registers of their own), v66 (not carried), and the detach fits (2026-12-01)

**v65** (`proto/ipipe65`, on v64; bench tb59 / tb59k, `tools/full65.sh`, `lat59.sh 65`).
- The form: a fourth operand register group, op_xm / op_ym, loaded at issue from a kept choice LUT of its own (nx_xm /
  nx_ym: the same coded four-way choice as nx_xb), as the three other groups are. The DSPs' LUTs (k_xl, k_yl, k_xh,
  k_yh) and the divider's operand load take it; op_xb / op_yb keep the rotator, the compare, the micro-TLB compare,
  CA and cntlzw.
- The cycle it lives in: RR, the issue cycle. It shares that cycle with the three other choices; every source gains
  one load a bit (rf_a / rf_b, the sum, EX's logic result, the "others"). The multiply's own cycle (EX: op_xm -> the
  LUT -> the DSP -> its output register) and the divider's load are as before, from registers that now have no other
  reader. No cycle added; a multiply's and a divide's latency are v64's.
- Expected: section 146's 14 MHz is the two units together; this takes one of the things they share. I expected a part
  of it, not all.
- G1: tb59 52/52, tb59k 52/52, wrong BTB 12, real 12, hashes 12, tb59k real 16, D- and I-eviction 16 each: all pass.
  Cycle counts equal to v64's on every one of the 188 runs (compared run by run), the latency loops equal. Planted
  MDC (y's low bit inverted on the new copy): 16 of 16, caught first by the new assertion (op_xm / op_ym against
  op_xb / op_yb every cycle). YGR and HTB carried: 10 and 16 of 16. Not done: MDC with the assertions silenced (what
  the model alone sees of it).
- G2 (record): 142.8 / 140.0 / 135.4 MHz, mean 139.4 (v64: 139.1 / 133.0 / 132.2, mean 134.8). ALMs alone 5,564-5,609
  (v64 5,562-5,582).
- G4: map 5,476 ALM, 7,382 ALUTs, 6,172 registers (+93 on v64's 5,383; fitted in the chip +25). Projection about
  11,788 of 13,328: about 1,540 free, about 340 spare.
- G3 (`wt/pZ65` = `wt/pZ64o67` with v65; 6.667 bar, signed off at 140):

| fit | setup slow 100 / -40 (failing) | 100th / 300th worst | hold | prototype ALM |
|---|---|---|---|---|
| probeZ65 s1 | -0.103 (8) / -0.020 (1) | +0.191 / +0.536 | +0.111 | 5,191 |
| probeZ65 s2 | -0.825 (118) / -0.821 (64) | -0.041 / +0.257 | +0.118 | 5,221 |
| probeZ65 s3 | -0.558 (22) / -0.327 (12) | +0.310 / +0.489 | +0.123 | 5,196 |

  **Fails**, and is v64's three readings again (-0.097 / -0.952 / -0.471). The 4.6 MHz alone is under two standard
  errors of a three-seed mean and does not show in the chip. v65 is kept as the base: it passes G1, costs 25 ALM in the
  chip, and removes one thing the two units share.

**v66** (`proto/ipipe66`, on v65): the operands' "others" by rule, three LUTs from every register (four kept groups a
port: M2's value taken apart with M1's fast class; M1's rotate class with WB's register; the shadows 0 / 1 and 2 / 3
each with the select's gate and the head's number inside the LUT; then the OR, then the coded choice). It was aimed
at the families that recur (hr_* / ht_* / the shadow flip-flops / m1_rr -> op_*, four LUTs in v65). It elaborates and
its assertions against v65's form are in the file with two planted faults (WBG, SHG). Alone: 136.9 / 127.8 / 131.4,
mean 132.0, ALMs 5,620-5,638 (+40). **Worse than v65 by 7 MHz in the mean; not benched, not carried.** A level less on
the recurring families did not buy anything that three seeds can see, and it cost area.

**Which side of the two units costs** (measurement variants of v65, alone, never benched; `logs/alone_detach.txt`,
`logs/alone_bisect3.txt`, `logs/alone_65x.txt`). Each keeps the unit in the netlist; a detached side goes to or comes
from dummy registers on extra ports.

| variant | seeds 1 / 2 / 3 (MHz) | mean |
|---|---|---|
| v65 | 142.8 / 140.0 / 135.4 | 139.4 |
| 65n: the products zeroed (the DSPs and the sum pruned) | 144.7 / 139.5 / 149.7 | 144.6 |
| 65d: the divider's outputs tied off (pruned) | 130.1 / 139.4 / 136.0 | 135.2 |
| 65mi: the DSPs fed from dummies | 129.2 / 133.6 / 136.0 | 132.9 |
| 65mo: the product not taken into M2 (to a dummy) | 137.5 / 137.9 / 132.3 | 135.9 |
| 65di: the divider's operands from dummies | 138.2 / 142.9 / 127.8 | 136.3 |
| 65do: the divider's outputs to a dummy, constants to the pipeline | 136.4 / 134.8 / 136.1 | 135.8 |
| 65x: both units islands (all four sides detached, start / load from dummies) | 141.4 / 137.2 / 145.6 | 141.4 |
| v64 with both pruned (section 146) | 152.2 / 145.8 / 148.7 | 148.9 |

- No single side is it: each one-side variant is at or under v65. Three seeds resolve about 5 MHz between two means
  (one fit's standard deviation is about 4), so the only differences I can call real in this table are "both pruned"
  against everything else, and perhaps the products zeroed.
- The islands (65x) read 141.4: with both units present and touching nothing, half of the 14 MHz is still missing.
  I did not keep those databases, so I cannot yet say whether 65x's worst paths are inside the islands (the
  divider's own five-level paths, the dummy into the DSP) or in the pipeline. That is the next reading to take, with
  `KEEPDB=1` and `tools/aworst.tcl`: if the pipeline's paths in 65x are as good as in 64nd, the cost is the couplings
  together and a form exists; if they are not, it is the units' presence in the placement.
- In v65's kept database (a65 s3, 135.4) the paths under +0.25 at 140 are not the units' own: they are the operand
  choice again (hr_b / ht_b -> op_yb / op_ya / op_ym / op_y, run_ah -> hr_b / ht_b, flq -> imu_q, wb.sz -> wb_dq4). The
  units make the pipeline's old families worse; their own paths pass.

**Where this leaves the gate.** v65 fails G3 by 0.35 to 1.08 ns. What is established today, in the order found:
1. The fitter's bar, the placement written into the project, the fitter's and the synthesis' settings and the RAM
   sites do not move it (sections 143-145).
2. The spread between seeds (0.85 ns in the chip, 16 MHz alone) is larger than any form built since v54, and only 16
   of 216 families recur across fits (144). A form can be judged only on a three-seed mean, alone, and then only if it
   is worth 5 MHz.
3. The CPU with the multiply and the divide as they are hooked up reads 132-143 MHz alone; without them 146-152,
   which at 140 is +0.29 to +0.57 on three seeds (146). That is the first measurement since v48 that puts the
   integer half above the bar, and it names what stands between.
4. Operand registers of their own (v65) give back about a third at most. The rest is not one coupling (above).

**Next, in order.** (a) 65x and 64nd again with databases kept and six seeds each, and the path lists side by side:
is the remaining cost in the islands or in the pipeline? (b) If in the pipeline through the couplings: the product
into an M2 register of its own that only the readers of a multiply's result take, and the divider's "still running"
into the hold as a registered copy beside the hold's own terms; each alone on six seeds before any bench. (c) If it
is the units' presence: the multiply's and the divider's own area and shape (the 64-bit three-term sum in M1 is about
100 ALM beside M2's register; the divider's two 32-bit registers and subtract chain sit beside EX), made smaller at
the same latency. (d) v65 in the chip again only when a form shows 5 MHz alone.

Not built and not started, written here because the rule is to price what needs a cycle: the multiply a class later
(the DSPs' own input registers loaded from EX's operand registers, the product a cycle later, the result from WB) is
on file at +0.037 % / +0.097 % of the busy frame (section 101). Whether it would give the 14 MHz back is not
measured; 65n says the multiply is the larger half. It is an added cycle and stays out.

## 148. Six seeds: it is the units' presence, and of the multiply it is the DSPs' registers into the sum (2026-12-01)

`tools/alone.sh` now takes `PATHS=1` (writes `aworst.txt` from the database before deleting it), `XSDC=...` (more SDC
lines) and `TAG=...` (a folder suffix). `tools/asum.py VER...` prints the six seeds, the mean and standard deviation,
and the families under +0.25 at 140 split into the unit's own and the pipeline's. Lists: `logs/alone_six*.txt`. Every
variant below is a measurement on v65, never benched; "island" means the unit is in the netlist, fed from dummy
registers on extra ports and read only by dummy registers.

| variant, alone at 6.25 ns | seeds 1-6 (MHz, worst slow corner) | mean | sd | families under +0.25 at 140: the unit's own / the pipeline's |
|---|---|---|---|---|
| v65 | 142.8 / 140.0 / 135.4 / 138.0 / 136.3 / 133.2 | 137.6 | 3.4 | 7 / 51 |
| both units pruned (64nd) | 152.2 / 145.8 / 148.7 / 148.3 / 145.4 / 147.1 | **147.9** | 2.5 | 0 / 0 (all six seeds +0.27 or better at 140) |
| both units islands (65x) | 141.4 / 137.2 / 145.6 / 130.3 / 146.5 / 131.3 | 138.7 | 7.0 | 0 / 31 |
| the multiply an island, the divider pruned (65xm) | 143.1 / 140.0 / 140.3 / 137.5 / 137.2 / 139.8 | 139.6 | 2.1 | 0 / 43 |
| the divider an island, the multiply pruned (65xd) | 140.8 / 142.2 / 147.6 / 139.5 / 148.3 / 146.3 | 144.1 | 3.8 | 0 / 5 |
| 65xm, the island's registers free-running: nothing shared but the clock (65xmf) | 140.8 / 138.9 / 132.1 / 144.0 / 134.6 / 135.6 | 137.7 | 4.4 | 0 / 47 |
| 65xm, the island's registers on a hold copy of their own (65xmc) | 138.9 / 142.7 / 128.1 / 140.0 / 129.3 / 135.2 | 135.7 | 6.0 | 0 / 44 |
| 65xmf with the island's sum path a false path | identical to 65xmf, digit for digit | | | |
| the island the three DSPs alone, no sum (65xp) | 149.7 / 147.3 / 149.2 / 144.8 / 143.2 / 147.1 | **146.9** | 2.5 | 0 / 2 |
| the island the 64-bit three-term sum alone, from fabric registers, no DSP (65xa) | 148.5 / 141.5 / 144.5 / 146.4 / 149.6 / 147.4 | **146.3** | 2.9 | 0 / 3 |

- The owed bench item: v65's planted MDC with all 83 assertions silenced fails 8 of 8 (4 seeds, ROTF 0 and 1), each at
  the reference model's compare of a multiply's or a divide's result (`proto/ipipe65na`, `logs/sim_v65na_MDC.txt`).
- **Step 1's answer: presence, not coupling.** With both units in the netlist and touching nothing (65x) the pipeline
  reads v65's figure, and every family under the bar is the pipeline's own. No form on the couplings is worth
  building; the two I had listed (the product into its own M2 register, the divider's "still running" as a hold copy)
  are dropped unbuilt.
- **The multiply is two thirds of it, the divider one third**: 139.6 with the multiply alone present, 144.1 with the
  divider alone, 147.9 with neither.
- **Of the multiply it is not the DSP blocks and not the sum's area.** The DSPs alone as an island: 146.9. The sum alone
  as an island: 146.3. Both level with neither. The two together, the DSPs' output registers feeding the three-term
  64-bit sum, with nothing else attached and not even the hold shared: 137.7. The hold is not it (65xmf against 65xm,
  and the hold's path into the DSPs' enables has +3.1 ns in v65's kept fit), and the fitter's effort on that path is
  not it (the false path changes nothing).
- So the thing that costs the pipeline about 10 MHz alone is a structure: three DSP blocks, which sit in a fixed
  column, with a 64-bit carry chain bound to their outputs. I do not yet know why an unconnected structure of that
  kind costs the logic beside it; I know it does, on six seeds, by four standard errors.

More islands of the multiply (each on 65xmf, the free-running island; six seeds; `logs/alone_six6.txt`, `alone_six7.txt`):

| the island | DSP blocks | seeds 1-6 (MHz) | mean | sd |
|---|---|---|---|---|
| the low word only: xl * yl and the middle sum, a 16-bit add (65xl) | 2 | 155.4 / 147.8 / 146.1 / 138.3 / 152.7 / 148.9 | **148.2** | 5.9 |
| the whole sum as a 3:2 level and one binary adder (65xc) | 3 | 134.2 / 139.0 / 140.8 / 138.4 / 134.1 / 140.7 | 137.9 | 3.0 |
| the whole 33 x 33 product as one registered statement, the word chosen after the register (65xq) | 3 | 148.3 / 141.1 / 132.5 / 140.8 / 136.6 / 140.3 | 139.9 | 5.3 |

- The low word alone is free. The sum's shape does not matter (65xc). Letting Quartus build the whole product inside
  EX's cycle does not matter either (65xq: it uses three blocks and its own adders, and costs the same; its own path
  has no endpoint under +0.6 at 140, so as a form it would have met the clock and moved the sum out of M1, but it buys
  nothing for the pipeline). The trigger is the full product: three blocks joined by a wide sum of their registered
  outputs.
- Where the three blocks landed (alone fits): one column, three blocks in a row, in every fit but one (X 20, 32 or 86;
  65xmf seed 2 had two in X 54 and one in X 86 and read 138.9 all the same). The device has four DSP columns (X 20, 32,
  54, 86).
- The notification for 65xq's batch did not reach me and the queue stood idle for an hour (09:13-10:20). From here a
  batch's end is watched by a monitor on the fit's own process, not waited for.

## 149. Two blocks or three: the island says two are free, the real multiply in two blocks gains nothing (2026-12-01)

One more island first (on 65xmf; `logs/alone_six8.txt`):

| the island | DSP blocks | seeds 1-6 (MHz) | mean | sd |
|---|---|---|---|---|
| the middle and high products with the wide sum, the low product left out (65xw) | 2 | 139.3 / 153.0 / 138.7 / 148.8 / 144.6 / 154.6 | **146.5** | 6.7 |

So over the islands: two blocks joined by a sum, wide or narrow, cost nothing (65xl 148.2, 65xw 146.5); three blocks
not joined cost nothing (65xp 146.9); three joined cost about 10 MHz whatever joins them (65xmf 137.7, 65xc 137.9,
65xq 139.9). That pointed at one form: the multiply in two blocks.

Why it is three today: the fit's DSP report has xl * yl and xh * yh each alone in a block in "two independent 18 x 18"
mode, the first unsigned, the second signed. In the whole chip every block in that mode holds one multiplier (twelve of
them): this Quartus does not pair inferred multiplies.

**v67** (`proto/ipipe67`, on v65): the low product's operands given two top bits from a preserved register that is
always zero, so that both products are signed 18 x 18. The report then shows both as the same sign kind and still three
blocks. Seed 1 alone 133.2. Not a form; dropped.

**v68** (`proto/ipipe68`, on v65): the two products as the two halves of one named block, `cyclonev_mac` in
`m18x18_full` mode with the output register on clock 0, the low product unsigned on the a half and the high product
signed on the b half. The parameters are the ones Quartus writes for v65's own inferred atoms (read from the post-fit
netlist of `fits/a65_s3_kept`, `quartus_eda`: mode, `ax_width` / `ay_scan_in_width`, `signed_max` / `signed_may`,
`output_clock`), with the b half's set the same way. The enable is the registers' own (run_c outside reset). The cycle
is unchanged: EX into M1's registers. Verilator cannot build the primitive, so the bench still builds the two products
as v65 wrote them; the block itself is outside G1 and would be proved by the fit's report and the board.
- Quartus accepts it. The fit's DSP report: `u_m2`, Two Independent 18x18, AX / AY and BX / BY in use, output register
  yes; `Add64~8`, Sum of two 18x18. **Two blocks**, on all six seeds.
- Alone, six seeds: 135.5 / 134.2 / 133.7 / 142.0 / 133.1 / 144.2, mean **137.1**, sd 4.8 (v65: 137.6, sd 3.4). ALMs
  5,585. Families under +0.25 at 140: one of the unit's own (op_xm -> m1_pmd, -0.05 on one seed), 44 of the pipeline's.
- **No gain.** Not benched, not fitted in the chip, not carried. v65 stays the base.

**What that means for the method.** The islands measured what an unattached structure costs the logic beside it, and
the answer was sharp and repeatable. It did not carry to the attached multiply: with two blocks the real one reads
what the real one with three reads. So the cost of the multiply as it stands in the pipeline is not the island's
cost, or not only. The readings that are about the real thing are still these three, alone, at 6.25 ns:

| | mean MHz | at 140 |
|---|---|---|
| v65, both units as they are (six seeds) | 137.6 | -0.36 to +0.14 |
| v65 with the products zeroed (three seeds, section 147) | 144.6 | -0.03 to +0.46 |
| v64 with both pruned (six seeds) | 147.9 | +0.27 to +0.57 |

Forms tried on the two units at zero cycles, all measured: operand registers of their own (v65: +4.6 on three seeds,
+2.8 once six are counted against v64's three, nothing in the chip); the operands' "others" a level shorter (v66:
worse); a hold copy of the unit's own (65xmc, island: nothing); the whole product inside EX's cycle (65xq, island:
nothing); the multiply in two blocks (v68: nothing).

**Not built, and what I would measure next rather than build.**
1. The connected multiply taken apart the way the islands were, but in place: v65 with only the high product pruned
   (mullw and mulli whole, mulhw / mulhwu / mullwo's OV wrong: a measurement), and with only the middle and high
   pruned. If the low word alone is free in place too, the cost is the high word's hookup (the 64-bit sum beside M2's
   register, the six OV group flags, the high word into m2_y), which is a narrower target than "the multiply".
2. The divider in place the same way: its 64 operand flip-flops and subtract chain kept, its result's way into WB's
   register cut, and the reverse.
3. Only after 1 and 2 name a part: a form for that part, six seeds alone, the chip at +5 MHz.

The cycle form stays where section 147 left it: on file at +0.037 % / +0.097 % of the busy frame, not measured for
timing, not built.

## 150. The attached units taken apart in place; v69 and v70; both units pruned in the chip (2026-12-01)

**In place** (v65 with parts pruned; six alone seeds; `logs/alone_six9.txt`; measurements, never benched):

| variant | DSP blocks | seeds 1-6 (MHz) | mean | sd |
|---|---|---|---|---|
| v65 | 3 | 142.8 / 140.0 / 135.4 / 138.0 / 136.3 / 133.2 | 137.6 | 3.4 |
| the high product pruned (65h: mullw / mulli whole) | 2 | 140.3 / 142.3 / 134.8 / 140.2 / 143.3 / 139.5 | 140.1 | 3.0 |
| the middle and high pruned (65mh: xl * yl alone) | 1 | 137.6 / 143.9 / 143.0 / 143.1 / 130.1 / 138.2 | 139.3 | 5.3 |
| the multiply pruned, the divider whole (65n) | 0 | 144.7 / 139.5 / 149.7 / 144.2 / 136.5 / 145.8 | 143.4 | 4.7 |
| the divider pruned, the multiply whole (65d) | 3 | 130.1 / 139.4 / 136.0 / 139.4 / 130.9 / 135.1 | 135.1 | 4.0 |
| both pruned (64nd) | 0 | 152.2 / 145.8 / 148.7 / 148.3 / 145.4 / 147.1 | 147.9 | 2.5 |

- In place the multiply is about 6 MHz of the 10 and most of that arrives with the first product (one block, the low
  word's path into M2's register: 139.3 against 143.4). The divider shows only once the multiply is gone (143.4 against
  147.9); with the multiply whole, taking the divider out changes nothing (135.1 against 137.6).
- The divider's two sides had been cut one at a time on three seeds (section 147: operands 136.3, outputs 135.8) with
  the multiply whole, where the divider does not show at all; they say nothing either way.
- No part is worth 5 MHz by itself. The steps are 2-4 MHz and six seeds resolve about 3.

**The multiply's own path.** In v65's alone fits the unit's own families under +0.25 at 140 are op_xm -> m1_phh / m1_pll
(-0.10 to +0.00: the kept LUT, 2.8 ns of routing and 4.1 ns in the block, all in EX's cycle) and the sign registers.
Two forms for it, both zero cycles:

- **v69** (`proto/ipipe69`): each DSP block's operands in registers of its own, loaded at issue from the multiply's
  choice LUT with nothing after them (v51's form with v65's own choice LUT). Quartus packs them: the fit's DSP report
  has every block's input registers "yes". EX's multiply is then inside the block. The cycle the load lives in is RR's,
  behind the forward network, and that is where it fails: m1_rr / fs_x / fsg_y / hr_a -> the blocks' registers at -0.36
  to +0.09 with over 5 ns of routing. Six seeds: 132.5 / 131.0 / 137.6 / 136.5 / 124.7 / 133.7, **mean 132.7**, 130
  pipeline families under the bar. Worse than v65 by 5 MHz. Not benched, not carried.
- **v70** (`proto/ipipe70`): the registers stay in the fabric and the kept LUT between them and the blocks goes; the
  packing is refused by attribute (QII_AUTO_PACKED_REGISTERS OFF on op_xm, op_ym and the sign registers; the report
  has the input registers "no"). One LUT and one hop less in EX, 66 LUTs fewer. The unit's own path improves (op_xm ->
  m1_phh worst +0.20). Six seeds: 141.3 / 141.2 / 137.6 / 132.7 / 134.9 / 134.8, **mean 137.1**: v65's figure. The
  pipeline's families are unchanged (53 against 51). Not benched, not carried; the attribute is worth remembering.

**Both units pruned, in the chip** (`wt/pZ64nd` = `wt/pZ64o67` with `ipipe64nd`; 6.667 bar, rest relaxed, signed off at
140; a measurement, not a version):

| fit | setup slow 100 / -40 (failing) | 100th / 300th worst | hold, worst corner | prototype ALM |
|---|---|---|---|---|
| probeZ64nd s1 | +0.181 (0) / +0.195 (0) | +0.743 / +0.946 | +0.142 | 4,872 |
| probeZ64nd s2 | -0.242 (2) / -0.351 (3) | +0.408 / +0.724 | **-0.075** (slow -40; -0.048 slow 100, +0.004 fast -40) | 4,887 |
| probeZ64nd s3 | +0.090 (0) / +0.065 (0) | +0.694 / +0.946 | +0.065 | 4,862 |

- Against v65 (-0.10 / -0.83 / -0.56) that is about 0.47 ns better in the mean and the first readings at or above
  zero since v48. It is also the answer to "what is the most a form on the two units could give": **with the two units
  costing nothing at all, G3 still fails on all three seeds** (+0.18, -0.35, +0.07 against +0.25), and one seed fails
  hold.
- So the alone figure I was steering by (147.9, +0.27 or better on six seeds) is not a figure that passes the gate in
  the chip. Whatever is done to the multiply and the divider, the gate needs about 0.2 to 0.6 ns more from the rest of
  the integer half at 4,870 ALM, before groups D and F and the FP side are added.

## 151. A cycle for the multiply and the divider: the decision, the price, the measurement form (2026-12-01)

(2026-12-01) decided: **a cycle may be added to the multiply and to the divider, to be won back later elsewhere.
Nothing else gets a cycle.** PLAN.md's "zero added cycles" stands for everything but these two units.

**The price** (rigid: every added bubble a lost cycle, nothing absorbed; % of the busy frame, Daytona 2 race d2r_4302,
7,167,394 busy cycles / Sega Rally 2 start sr2r_5620, 5,437,269; from `model/price49.txt`, price49.py's counts, which
is price58's method):

| | Daytona 2 | Sega Rally 2 |
|---|---|---|
| the multiply a class later (class 3: usable by a uop leaving EX four cycles after it, from WB, as lha's): consumers at EX-leave distance 1-3 wait one more | +2,659 cycles, **+0.037 %** | +5,301 cycles, **+0.097 %** |
| its record forms serialize a cycle longer (mullw.: 6 / 57) | +6, +0.0001 % | +57, +0.001 % |
| the divider a cycle later (666 / 4,080 divides, each one cycle) | +666, **+0.009 %** | +4,080, **+0.075 %** |
| the divider two cycles later | +1,332, +0.019 % | +8,160, +0.150 % |
| **one cycle each, together** | **+0.046 %** | **+0.172 %** |
| one for the multiply, two for the divider | +0.056 % | +0.247 % |

Against today's core the multiply is still ahead with the cycle (-0.029 % / -0.513 %: its two held cycles are gone);
a divide comes to +0.007 % / +0.020 % behind today's (the two uops that go ahead of it were worth 0.002 % / 0.055 %).

**What the cycle can buy at most** is already measured: with both units gone altogether the probe in the chip reads
+0.18 / -0.35 / +0.07 (section 150) and alone 147.9. A cycle form keeps the units, so it lies between v65 and that.
It cannot pass G3 by itself; it can bring the integer half within reach of the rest.

**The split, by what sections 146-150 point at.**
- The multiply: its EX cycle today is operand register -> the block (4.1 ns inside) -> the block's output register,
  which ties the operand registers to the DSP column inside the forward network; then M1's sum beside M2's register.
  With the cycle: EX is only the way into each block's own input register; M1 is the multiply, block register to block
  register (no fabric in it); M2 is the sum and the word, into WB's register. A consumer takes it from WB (class 3).
  The three things the zero-cycle forms could not have at once are then each in a cycle of their own: the route to the
  blocks (v65 had it beside the multiply, v69 behind the forward network), the multiply, the sum.
- The divider: its quotient is taken in its last cycle from the restore step's logic into WB's register (dv_q); with
  the cycle it is taken from its own register (dv_rq) the cycle after. Its start is left where it is until a
  measurement says the start is in a failing family (it has not been: dv_ld's path has +2.0 ns in v65's kept fit).

**The measurement form** (`proto/ipipe71m`, on v65; never benched: the registers and the logic between them are the
form's, the staging of values for dependents is not done): eight input registers for the blocks loaded from op_xm /
op_ym as EX ends, the products into the blocks' output registers as M1 ends, the sum and the word in M2 joined into
WB's register's own choice (wb_mn), M2's register without the product; the divider's quotient from dv_rq at both
places it is taken. Six alone seeds against v65's 137.6 and the both-pruned 147.9; the real v71 (the class changed in
the decode and the issue tracking, the late CR0 / OV made in WB as a divide's are, the full G1 proof) only if it shows
5 MHz.

**Queued behind v71m's six seeds, before the FP issue is designed (2026-12-01):** what the FP units' presence costs the
integer half, measured as sections 146-148 measured the multiply and the divider. The 140 MHz units from `wt/dmc` (the
double unit's 12-clock form, the 8-stage single unit) as islands beside v65 (beside v71 if it is carried), fed and
read by dummy registers; six seeds alone, then the chip at 140 on seeds 1-3. Since presence was the cost for the
multiply, this is the measurement the FP issue's design starts from. The requirement for the FP issue: it closes at
140 with no cycle added against today's core's FP timing; the FP store slot is the planned cycle gain. Section 152
when it is run.

**Added to the queued FP presence measurement (2026-12-01):** beside the unpinned islands, a pinned variant: the FP
units' DSP blocks and RAM blocks given single-node location assignments at sites chosen for how they will be wired
(next to EX's operand / forwarding side, where the FP issue will sit, in one or two adjacent DSP / RAM columns, so the
integer half is not split around them), the sites read from v65's kept placement. Six alone seeds and the chip on
seeds 1-3, as the unpinned. And one six-seed run of the multiply's own three blocks pinned away from where the fitter
puts them (`XQSF=` in `tools/alone.sh`): v65 with Mult0 / Add64 / Mult3 at the edge column (DSP_X86), where the pipeline
can lie on one side of them only.

## 152. The bar calibrated on v48, the last version that closed in the real chip (2026-12-01)

`wt/pZ48o` = `wt/pZ64o67` with v48's file (the trees differ in nothing else): the same method as every fit of sections
143-150, rest relaxed, 6.667 bar for the fitter, signed off at 140.

| fit | setup slow 100 / -40 (failing) | 100th / 300th worst | hold, worst corner | prototype ALM |
|---|---|---|---|---|
| probeZ48o s1 | +0.277 (0) / +0.261 (0) | +0.784 / +1.020 | +0.120 | 4,486 |
| probeZ48o s2 | -0.220 (6) / -0.133 (2) | +0.319 / +0.630 | +0.130 | 4,495 |
| probeZ48o s3 | +0.066 (0) / +0.008 (0) | +0.671 / +0.839 | +0.130 | 4,476 |

Side by side, worst slow corner by seed:

| | seed 1 | seed 2 | seed 3 | ALM in the chip |
|---|---|---|---|---|
| v48 | +0.261 | -0.220 | +0.008 | 4,486 |
| v64 with the multiply and divider pruned | +0.181 | -0.351 | +0.065 | 4,872 |
| v65 | -0.103 | -0.825 | -0.558 | 5,191 |

- **v48 does not pass G3 as the gate is written**: one seed of three clears +0.25, one is negative. v48 is the version
  section 99 records as closing in the real chip on three seeds (+0.001 to +0.279 under the plain probe), and the gate's
  +0.25 was set from the versions that later held there ("+0.0 to +0.46", section 136). Under today's method the same
  RTL gives -0.22 on seed 2. The margin of 0.25 on three seeds is a bar no version of this pipeline has met, v48
  included.
- v64 without its multiply and divider reads as v48 does, seed for seed, within 0.13 ns, at 390 ALM more. So what
  sections 146-150 found is the whole of the difference between v48 and today: the two units. Group C, the fixes and
  the forms of v51-v64 cost nothing that shows.
- Seed 2 is the worst seed for all three. Its placement of the probe is the strip along the bottom edge in every case
  I looked at (section 145).
- I do not change the bar; that is a decision (PLAN.md). What the calibration says about it: reaching "as good as
  v48" is a matter of the two units (the cycle of section 151 is aimed at exactly that); reaching +0.25 on three seeds
  is 0.25 to 0.5 ns beyond anything this pipeline has done at any size, on the seed that lands as a strip.

## 153. The floor before the multiply and the divider: v48's worst paths in the chip against 64nd's and v65's (desk, 2026-12-01)

From the nine kept fits (probeZ48o, probeZ64nd, probeZ65, seeds 1-3; all rest relaxed, 6.667 bar, signed off at 140):
each fit's prototype paths under +1.5 ns at slow 100 C (`probe_worst.txt`), by `tools/floor.py`. The whole list, the 20
worst a seed with levels and the routing / cell split, is `logs/floor_v48_64nd_v65.txt`; the table below has each
seed's six worst families (slack, levels, routing / cells in ns).

| fit | the six worst families |
|---|---|
| v48 s1 | wb.sprn -> m2_res +0.277 (7 lv, 3.60 / 2.59); wb.sz -> wb_dq4 +0.417 (3 lv, 4.60 / 1.84); redir_q -> qn +0.423 (5 lv, 4.25 / 2.21); f2_pc -> fr_rdy_q +0.465 (5 lv, 3.15 / 2.93); redir_q -> h_v +0.475 (5 lv, 5.10 / 1.36); RAM:btb_rtl_0 -> pc_q +0.511 (5 lv, 2.08 / 1.95) |
| v48 s2 | run_e -> RAM:g_w.g_b.dm -0.220 (3 lv, 4.89 / 2.66); op_ya -> lk_pw -0.165 (4 lv, 3.62 / 3.04); run_a -> s_l3 -0.089 (6 lv, 4.15 / 2.42); hr_s -> op_s -0.045 (4 lv, 4.81 / 1.68); run_a -> fs_s +0.006 (5 lv, 4.84 / 1.65); m2_ld -> op_ya +0.036 (4 lv, 5.48 / 0.95) |
| v48 s3 | cfa -> crl_q +0.066 (4 lv, 4.54 / 1.85); crl_q -> crl_q +0.152 (4 lv, 4.69 / 1.65); exc_q -> ex_crf_q +0.173 (6 lv, 4.82 / 1.86); m2_ld -> op_y +0.258 (4 lv, 4.16 / 2.40); exc_q -> pc_q +0.258 (6 lv, 4.15 / 2.06); vt_q -> rpl_ea_q +0.333 (5 lv, 4.48 / 1.98) |
| 64nd s1 | h.rot -> op_y +0.181 (3 lv, 4.22 / 2.11); wb_v -> RAM:g_w.g_b.dm +0.244 (2 lv, 5.19 / 1.15); qn -> imu_q +0.249 (6 lv, 4.30 / 2.38); m2_v -> h_pq +0.311 (6 lv, 3.75 / 2.44); m2_hwb -> undo_q +0.322 (4 lv, 3.96 / 2.15); ex.inv_x -> op_x +0.350 (2 lv, 4.33 / 2.17) |
| 64nd s2 | hr_a -> op_x -0.242 (4 lv, 4.21 / 2.90); op_y -> op_ya -0.162 (2 lv, 5.24 / 1.39); fsg_y -> op_yb +0.023 (3 lv, 4.48 / 1.96); fsg_y -> op_y +0.027 (3 lv, 4.47 / 1.96); hr_b -> op_yb +0.029 (4 lv, 3.90 / 2.50); hr_a -> op_xa +0.033 (4 lv, 3.60 / 2.84) |
| 64nd s3 | op_yb -> crl_q +0.090 (6 lv, 3.71 / 2.68); m1_cz -> cr_q +0.229 (7 lv, 4.05 / 2.20); hr_a -> op_xb +0.264 (4 lv, 4.28 / 2.23); hr_b -> op_ya +0.294 (4 lv, 4.54 / 1.98); m1_cz -> crl2_q +0.316 (7 lv, 4.07 / 2.11); h.imm -> op_yb +0.328 (3 lv, 3.95 / 2.21) |
| v65 s1 | ix_busy -> il_pg -0.103 (5 lv, 4.42 / 2.20); op_yb -> m1_shp -0.084 (3 lv, 6.01 / 0.93); hr_b -> op_yb -0.066 (4 lv, 4.31 / 2.56); qn -> fr_way -0.045 (4 lv, 4.84 / 1.56); m1_rr -> op_y +0.018 (4 lv, 5.07 / 1.79); m2_res -> op_yb +0.031 (3 lv, 4.28 / 2.16) |
| v65 s2 | run_ah -> hr_b -0.825 (4 lv, 4.68 / 2.63); run_ah -> h_v -0.632 (5 lv, 4.74 / 2.37); run_ah -> ht_b -0.615 (5 lv, 4.31 / 2.79); run_ah -> h.pc -0.533 (3 lv, 4.76 / 2.23); run_ah -> hr_a -0.500 (4 lv, 4.88 / 2.08); op_xa -> lk_pw -0.496 (4 lv, 3.40 / 3.59) |
| v65 s3 | m1_rr -> op_y -0.558 (4 lv, 4.60 / 2.43); m1_rr -> op_yb -0.366 (4 lv, 4.43 / 2.44); run_ah -> hr_a -0.318 (3 lv, 4.61 / 2.17); m1_rf -> op_yb -0.239 (4 lv, 5.02 / 2.11); ex_v -> exq_b -0.192 (6 lv, 4.62 / 2.42); run_ah -> h.ra -0.163 (3 lv, 5.19 / 1.83) |

A family here is source register -> destination register, indices stripped. "Under +0.5" is the reach of a version
that would pass the gate's +0.25 with room for the seed.

**Which families limit v48, and what became of them** (worst slack over the three seeds, v48 / 64nd / v65; seeds under
+0.5 in each):

| class | families | what they are |
|---|---|---|
| **the floor since v48**: under +0.5 in v48 and still in 64nd or v65 | 22 | the operand choice from the head's numbers and the forward selects (hr_a -> op_x +0.33 / -0.24 / +0.16; hr_a -> op_xb +0.10 / +0.22 / +0.21; hr_a -> op_xa +0.08 / +0.03 / +0.58; hr_s -> op_s -0.04 / +0.54 / +0.26; hr_b -> op_ya; fs_x -> op_xb; fs_y -> op_ya; fs_s -> op_s; m2_res -> op_x / op_xb / op_y / op_yb: 3-5 levels, 4.2-5.5 ns of routing); the compare and the carry into CR and XER (op_yb -> crl_q +0.18 / +0.08 / -0.17; op_yb -> m1_crv; op_yb -> ca_q: 6 levels); WB's store into the D-cache's data RAM and WB's four words (wb_v -> the data RAM +0.42 / +0.24 / +0.33, 2-3 levels with 5 ns of routing; wb.sz -> wb_dq4); the replay's address (wb_ea / vt_q -> rpl_ea_q); the BTB into pc_q; run_a -> s_l3 |
| v48's own, gone since: under +0.5 in v48 only | 53 | m2_ld -> op_* (seven families, +0.04 to +0.16: gone with v53's word gate a register a bit); run_e -> the data RAM / sl_d / sl_l (-0.22: gone with v62's hold copies); m2_h4 -> run_a / run_e (v61-v62's hit as a register); wb.sprn -> m2_res (v48 seed 1's worst, +0.28, 7 levels: gone with v53 / v59's SPR read); hz_q -> the head (v58); cfa / crl_q -> crl_q, exc_q -> ex_crf_q / exq_b / pc_q (v58-v61); op_ya -> lk_pw / lk_nf |
| new since v48, the units aside: under +0.5 in 64nd, not in v48 | 62 | M1's rotate class into y (m1_rr -> op_y / op_yb: +1.5 / +0.22 / -0.56, four levels since v59 split M1's result); the shadow file's own flip-flops into the operands (u_rf -> op_x / op_xb, v57); the sum's own gate (fsg_y -> op_y / op_yb +0.02); hr_b -> op_y / op_yb (+0.03); op_xa -> lk_pw (+0.07 / -0.50); cntlzw's count into CR (m1_cz -> cr_q / crl2_q, 7 levels, v60); the decode's class and immediate (f2_w -> d.cls); qn / hp -> hz_q / imu_q (v62's early MRU read) |
| with the units only: under +0.5 in v65 alone | 188 | the head's load from its hold copy (run_ah -> hr_b -0.82, h_v -0.63, ht_b -0.61, h.pc, hr_a, ht_a, h.da, h.rs, h.imm ...: 3-5 levels; +1.0 or better in 64nd); the shadow flags (ht_a / ht_s -> op_*); M1's fast class into y (m1_rf -> op_yb); the compare's page and halves (lk_ue -> m2_hwa / rl_ha, du_v -> lk_pv); the multiply's own flags (m1_pmd -> m2_o1 / m2_z1) and block (op_xm -> m1_pll +0.04) |

**What the table says.**
- **The floor is one place: the operand registers' inputs.** Of the 22 families that limit v48 and still limit a later
  version, twelve end in op_x / op_xb / op_xa / op_y / op_yb / op_ya / op_s, from the head's register numbers (through
  the file's read), the forward selects and M2's value. They are 3-5 LUTs with 4.2-5.5 ns of routing: the routing, not
  the levels, is what they have in common, and in every version the worst seed's list is headed by them (v48 seed 2:
  hr_s -> op_s, hr_a -> op_xa / op_xb; 64nd seed 2: hr_a -> op_x at -0.24, hr_b -> op_yb, hr_a -> op_xa). This is where
  a gain would lift v48, 64nd and v65 alike.
- The second is the compare / carry into CR and XER from the rotator's operand copy (op_yb -> crl_q / m1_crv / ca_q):
  six levels, in all three versions, on one or two seeds each.
- The third is WB's side of the D-cache: the store's data into the RAM (two levels, 5 ns of routing: a placement
  path, the RAM columns against WB's registers) and WB's four words.
- Fifty-three of v48's seventy-five limiting families are gone: the forms of v53-v62 did what they were built for.
  They were replaced by sixty-two new ones that do not need the units to appear, and most of those also end in the
  operand registers (m1_rr, u_rf, fsg_y, hr_b into op_y*): the forms moved the operand network's weak point from one
  source to the next. v66 (section 147) shortened the "others" side of it by a level and measured worse alone; the
  file's read from the head's numbers (hr_* -> the MLAB -> the choice) was not touched by it and is the part that is in
  the floor in all three versions.
- The units' own contribution is of a different kind: 188 families that appear only with them, led by the head's load
  from its hold copy (run_ah -> the head's registers) at -0.5 to -0.8 on seed 2. Those paths are +1.0 or better
  without the units, at the same levels. They are the displacement sections 146-150 measured, not depth.

**What would raise every version**, in the order the table gives, none of it built:
1. The file's read into the operand choice (hr_a / hr_b / hr_s -> op_*): the read address is the head's number, a
   register, then the MLAB, then the coded choice. Three versions fail there on their worst seed. The zero-cycle
   candidates on file are the read a cycle ahead (v60: broke the head's own load, withdrawn in v61) and a second copy
   of the file's read ports beside each operand group; neither is measured in today's form.
2. The compare's and the carry's six levels into crl_q / m1_crv / ca_q.
3. WB's store data and four words against the D-cache's RAM columns.

## 154. The first 135 MHz reading: v65's probe tree, the whole chip at 7.407 ns, nothing relaxed (2026-12-01)

`wt/pZ65c135` = `wt/pZ65` with the system clock at 135 MHz and the relaxed-rest lines taken out of the SDC: every path
at the clock. The fitter-only bar stays 6.667 ns, which is 10 % under 7.407. `MHZ=135 tools/prbm.sh TREE NAME SEED`
(prb.sh with fit140.sh's `--mhz`). The report: `tools/chipfail.tcl` (every failing endpoint of the chip, by corner) and
`tools/chipsum.py FIT...` -> `logs/chip135.txt`.

- **The PLL.** 135 is not a whole division of the 840 MHz VCO, so the VCO is 810 MHz here (m 81 = 41 + 40, n 5; the c
  counters as they were). 810 / 6 = 135 keeps 48 phase steps to a period (154.3 ps each), so the capture clocks' step
  counts stand (22, 10 and 8 steps: 3,395, 1,543 and 1,235 ps) and the SDC's capture band is 14 / 8 steps of 154.3 ps
  (2.160 / 1.235 ns). Side effects in this tree only: outclk_0 is 20.25 MHz, not 20; clk_hps is 67.5 MHz. The timing
  report has the system clock at 7.407 ns. A real 135 MHz build would have to settle outclk_0 and the calibration's
  constants; this is a timing measurement, not a build to load.
- **What the chip is**: the probe's chip, as every fit of sections 127-153: Real3D and the system side of main 61d5786
  with today's CPU out, and the prototype (v65) beside them, attached to the bench's memories, not to the bus. So the
  CPU's figures are the prototype's own paths, and the bus's are the system's without a CPU driving it.

**The CPU (prototype to prototype), every corner:**

| seed | setup slow 100 / slow -40 (failing) | setup fast 100 / -40 | hold slow 100 / slow -40 / fast 100 / fast -40 | ALM |
|---|---|---|---|---|
| 1 | -0.007 (1) / -0.132 (2) | +3.070 / +3.803 | +0.325 / +0.273 / +0.177 / +0.159 | 5,209 |
| 2 | +0.059 (0) / +0.051 (0) | +3.013 / +3.740 | +0.328 / +0.270 / +0.177 / +0.131 | 5,192 |
| 3 | -0.142 (11) / -0.081 (5) | +3.019 / +3.780 | +0.363 / +0.311 / +0.179 / +0.153 | 5,211 |

**The whole chip, worst setup / hold a clock** (ns; TNS in brackets for the system clock):

| clock | seed 1 | seed 2 | seed 3 |
|---|---|---|---|
| system (135), setup slow 100 | -1.791 (-611) | -2.075 (-851) | -1.938 (-624) |
| system, setup slow -40 | -1.834 (-584) | -2.325 (-766) | -1.873 (-522) |
| system, hold (worst corner) | +0.059 | +0.083 | +0.072 |
| the scaler's clock (the second PLL; ascal), setup slow 100 / -40 | -0.001 / -0.227 | -0.013 / -0.275 | -0.095 / -0.341 |
| capture 1 / capture 2, setup slow (worst) | +0.753 / +0.541 | +0.749 / +0.554 | +0.766 / +0.531 |
| capture 1 / capture 2, hold (worst corner) | +1.070 / +0.870 | +1.105 / +0.866 | +1.059 / +0.875 |
| clk_hps (67.5), setup slow / hold worst | +1.388 / +0.081 | +1.514 / +0.080 | +1.460 / +0.119 |
| h2f_user0, FPGA_CLK1_50, FPGA_CLK2_50, the SDRAM pins' and the 20 MHz outputs | all positive: setup +2.2 or better, hold +0.10 or better | | |

Hold is met at every corner on every clock on all three seeds. Fast-corner setup is positive everywhere.

**Failing setup endpoints by block** (count, and the block's worst, slow 100 / slow -40):

| block | seed 1 | seed 2 | seed 3 |
|---|---|---|---|
| all | 1,774 / 1,643 | 2,270 / 2,061 | 1,794 / 1,620 |
| u_rast | 547 (-1.791) / 623 (-1.834) | 731 (-1.862) / 711 (-1.762) | 703 (-1.938) / 725 (-1.767) |
| u_geo | 585 (-1.399) / 531 (-1.541) | 573 (-1.846) / 525 (-1.747) | 421 (-1.501) / 403 (-1.605) |
| u_tg | under the top 14 | 209 (-0.603) / 117 (-0.423) | 118 (-1.093) / 49 (-1.044) |
| u_r3mem | 102 (-1.188) / 107 (-1.236) | 113 (-0.514) / 115 (-0.422) | 80 (-0.405) / 54 (-0.271) |
| u_r3tex | 50 (-1.081) / 46 (-1.124) | 102 (-1.343) / 102 (-1.107) | 41 (-0.466) / 44 (-0.752) |
| u_r3cmd | 59 (-0.653) / 56 (-0.340) | 66 (-0.968) / 64 (-0.814) | 66 (-0.741) / 63 (-0.749) |
| u_scsi | 118 (-0.303) / under the top 14 | 123 (-0.740) / 97 (-1.049) | 78 (-0.739) / 23 (-0.701) |
| u_ddr3 | 68 (-1.526) / 47 (-1.505) | 74 (-2.075) / 59 (-2.325) | 64 (-1.895) / 50 (-1.873) |
| u_sdram (and u_sdr2) | 48 (-0.932) / 35 (-0.639) | 62 (-0.890) / 46 (-0.808) | 35 (-0.690) / 30 (-0.579) |
| the output register block (u_dreg) | 38 (-1.456) / 35 (-1.291) | 82 (-1.303) / 60 (-1.274) | 70 (-1.446) / 45 (-1.489) |
| u_xmem | 29 (-0.888) / 13 (-1.054) | 24 (-0.938) / under | 24 (-0.622) / 26 (-0.757) |
| u_inputs | 14 (-0.691) / 17 (-1.110) | 21 (-1.570) / 22 (-1.701) | 20 (-0.810) / 20 (-1.054) |
| u_bus | 34 (-0.545) / 11 (-0.640) | 17 (-0.791) / 22 (-0.794) | under / under |
| u_sec, u_darb, u_jtag, sysmem | 20 / 20; 12; -; - | -; 19; 19; - | -; -; -; 15 / 13 |
| the scaler (ascal) | - / 40 (-0.227) | - / 42 (-0.275) | - / 40 (-0.341) |
| **u_cfp (the prototype)** | 1 / 2 (-0.132) | **0 / 0** | 11 (-0.142) / 5 |

("under the top 14": the tool lists the fourteen largest blocks a corner; the full lists are `fits/probeC135_s*/chipfail.txt`.)

- **At 135 the integer half is within 0.15 ns of closed in the full chip with nothing relaxed**: +0.05 on one seed,
  -0.13 and -0.14 on the others (1 to 11 endpoints), hold +0.13 or better. At 140 under the relaxed method the same
  RTL reads -0.10 / -0.83 / -0.56. The 0.265 ns of period is there, and the seeds' spread is smaller here: -0.14 to
  +0.06 against -0.83 to -0.10. That is three fits, and they are the first with Real3D at its true constraint beside
  the CPU since section 126.
- **The rest of the chip is what fails at 135**: about 1,800-2,300 endpoints at slow 100, 1.8 to 2.3 ns short. The
  rasteriser and the geometry engine are two thirds of them (u_rast 550-730 endpoints at -1.8 to -1.9; u_geo 420-590
  at -1.4 to -1.8), then the tile generator, Real3D's memory, texture and command blocks, the SCSI, the DDR3 and SDRAM
  sides, the output register block. The system's bus has 17-34 endpoints at -0.5 to -0.8 on two seeds. The scaler's
  clock misses by 0.2-0.3 ns at slow -40 on every seed.
- Read with section 152: the CPU is not the block that decides whether the chip runs at 135 or 140; at either clock
  Real3D is 1.8-2.3 ns from closing and the CPU 0.1-0.8.

## 155. Two decisions: the gate, and the operand registers' inputs as the next thrust (2026-12-01)

(2026-12-01) decided:
1. **G3 is now**: in the chip, rest relaxed, CPU paths at 140, setup at least 0 at both slow corners and hold at least
   +0.05 ns, **on at least one of seeds 1-3**. All three seeds are reported every time. The bar of 2026-11-30 (+0.25 on
   all three) is retired and stays in PLAN.md's table as retired, for section 152's reason: no version, v48 included,
   ever met it.
2. **The operand registers' inputs are the next main thrust** (section 153's floor): the register file's read from the
   head's numbers, the forward selects and M2's value into op_x / op_xb / op_xa / op_y / op_yb / op_ya / op_s. They limit
   every version since v48, so a gain there helps everything after. Zero cycles. Designed as a whole for the
   operand-input network, on paper first (the cycle, what shares it, levels, routing), then six alone seeds, then the
   chip. Order: v71's and the pinned multiply's measurements first; the operand work on v71 if it is carried, else on
   v65; the FP presence test (pinned and unpinned) after.

Where the fits on file stand under the new gate (worst of the two slow corners by seed, hold the worst corner):

| | seed 1 | seed 2 | seed 3 | hold | new G3 |
|---|---|---|---|---|---|
| v48 | +0.261 | -0.220 | +0.008 | +0.120 | **passes** (seeds 1 and 3) |
| v64 without its multiply and divider (a measurement) | +0.181 | -0.351 | +0.065 | +0.142 / -0.075 / +0.065 | passes (seeds 1 and 3) |
| v64, 6.667 bar | -0.097 | -0.952 | -0.471 | +0.100 | fails by 0.10 on its best seed |
| v65 | -0.103 | -0.825 | -0.558 | +0.111 | fails by 0.10 on its best seed |

So the integer half as it stands is 0.10 ns from the gate on its best seed, and the two units are worth about 0.3 on
that seed (v65 against the pruned variant).

## 156. The operand registers' inputs as a whole: the network as it is, and the form (paper, 2026-12-01)

**The cycle.** RR, the issue cycle. At its end the seven operand groups load (op_x, op_xb, op_xa, op_xm; op_y, op_yb,
op_ya, op_ym; op_s), each from a coded four-way choice of its own (nx_*: the file's word, EX's sum, EX's logic result,
the "others"), the code a kept LUT of registers (en_*). What shares the cycle: EX's own loop (the operand registers
through the adder or the logic level into nx_*), the register file's read at the head's numbers, the head's own load
(issue_dk -> the load code -> the head), the forward selects' next values.

**Every source's way to an operand register, in v65** (levels are LUTs before the register; the routing is from
`fits/probeZ65_s2/paths.txt`, v65's worst chip seed, slow 100, worst path of each family):

| source | through | levels | routing / cells (ns) | slack |
|---|---|---|---|---|
| the head's number (hr_a / hr_b / hr_s) to a **shadow** | the file's 4:1 of the shadow words -> ot_*w -> ot_* -> nx_* | 4 | 4.5-4.7 / 2.0-2.3 | -0.20, -0.09, +0.26 |
| the shadow flag (ht_a) | fsh -> ot_xw -> ot_x -> nx | 4 | 4.5 / 2.0 | -0.28 |
| a shadow word itself | the 4:1 -> ot_xw -> ot_x -> nx | 4 | 3.7 / 2.6 | +0.10 |
| M1's rotate class (m1_rr), into y | m1_res -> oa_y -> ot_y -> nx | 4 | 3.6 / 2.1 | +0.78 here; -0.56 on seed 3 |
| the forward selects (fs_x / fs_y [3]: WB) | ot_*w -> ot_* -> nx | 3 | 4.4-4.8 / 1.8-2.2 | +0.28, -0.12 |
| M2's value (m2_res), into y | oa_y -> ot_y -> nx | 3 | 4.3 / 2.2 | +0.37 |
| WB's register | ot_xw -> ot_x -> nx | 3 | 4.3 / 1.7 | +0.42 |
| the head's number to the **MLAB** word | the kept address LUT -> the MLAB -> nx | 3 | (not among the worst on this seed) | |
| EX's sum (the loop) | the adder's chain -> nx | 2 | 3.1 / 2.7 | +0.67 |

- The family the three versions share at the floor, "hr_* -> op_*", is on this seed the **shadow's** path every time,
  not the MLAB's: four LUTs, the head's number choosing among the four TGPR shadow words inside the file, then two
  more AND-OR levels, then the choice. The MLAB's own read has only three and is not on the list.
- The four-level ways are the shadow's three and M1's rotate class into y. Everything else is three or two.
- The routing is 4.3-4.8 ns on all of them: the selects (fs_*, ht_*, hr_*) sit 10-17 LAB columns from the operand
  registers' LUTs on this seed, and a three-level path has no room for a hop of 1.9-2.6 ns.

**What v66 did and why it is not the form.** v66 brought every source to three levels by giving each port four kept
groups (ga, gb, gc, gd) and their OR: five LUTs a bit a port where v65 has three and two shared. It read 7 MHz worse
alone on three seeds. More LUTs around the operand registers cost more than the level bought.

**The form (v72): three levels from every source with no more LUTs than v65.** A bit of a port's "others" in two
LUTs and the shadow's 4:1, which v65 has too:

    W_p[i]  = fs_p[3] & wb_res[i]  |  fs_p[2] & m2_res[i]  |  fs_p[2] & m2_word[i] & m2_wm[i]        (6 inputs: registers)
    sh_p[i] = the 4:1 of the shadow words by hr_p[1:0]                                                  (6 inputs: registers; as now)
    ot_x[i] = W_x[i]  |  fsh_x & sh_x[i]  |  fs_x[1] & m1_res[i]                                        (5 inputs)
    ot_s[i] = the same
    ot_y[i] = W_y[i]  |  fsh_y & sh_y[i]  |  fs_y[1] & m1_res[i]  |  ob_y[i]                            (6 inputs; bits 0-4 also the amount: two LUTs there)

fsh_p = fs_p[4] & ht_p and m1_res = m1_rr | m1_rf | m1_cz are one shared LUT each, as now; ob_y (the immediate, LR,
CTR) is as now.

| source | v65 | v72 |
|---|---|---|
| the head's number / a shadow word, to a shadow | 4 | **3** (the 4:1 -> ot -> nx) |
| the shadow flag | 4 | **3** (fsh -> ot -> nx) |
| M1's rotate class into y | 4 | **3** (m1_res -> ot_y -> nx) |
| M1's result into x, s | 3 | 3 |
| WB's register, its select | 3 | 3 (W -> ot -> nx) |
| M2's value, the load word | 3 | 3 (W -> ot -> nx: M2's value is taken apart in W for every port, as v64 did for y) |
| M2's select into x, s | 2 | 3 (it joins in W; a register with 32 loads a port, 2.3 ns of slack to give at +0.37) |
| the file's MLAB word, the sum, EX's logic result | 3 / 2 / 2 | unchanged (they do not pass the "others") |

LUTs a bit: x and s three (the 4:1, W, ot: v65 has the 4:1, ot_xw, ot_x: three); y four and the amount's five (v65:
the 4:1, oa_y, ot_yw, ob_y, ot_y: five). Fewer than v65 by one a bit of y: about -16 ALM. No register added, no cycle,
the same values (asserted against v65's AND-OR, as v64 / v66 did; planted faults: WB's term out of W; the shadow's
select bits exchanged; YGR carried as the load word's gate out of W_y).

Expected: the three four-level families lose a LUT and a hop (about 0.9-1.3 ns on those paths: hr_* / ht_* -> op_* from
-0.28 / -0.20 to about +0.7 on this seed); the three-level ones do not move. That is the shadow's and the rotate
class's share of the floor. What it does not touch, and what is next on the same network if this measures: the
selects' distance from the operand LUTs (fs_y[3] -> ot_yw has one hop of 2.6 ns), which is a matter of where fs_* and
the head sit, and the head's own load (run_ah -> hr_b, four levels with a 2.0 ns first hop).

The base: v71 if the cycle form is carried, else v65. Six alone seeds first.

## 157. Interim readings from the queue: the multiply's blocks pinned at the edge; the FP islands unpinned, alone (2026-12-01)

**The multiply's three blocks pinned** (v65 with Mult0 / Add64 / Mult3 at DSP_X86_Y22 / 24 / 26, the edge column; `TAG=pe`,
`XQSF=`; the fit's report has them there): 139.8 / 135.8 / 139.4 / 136.0 / 141.3 / 137.6, **mean 138.3**, sd 2.2 (v65
137.6, sd 3.4). The unit's own families under +0.25 at 140: one (op_ym -> m1_pmd -0.01); the pipeline's 28 (v65: 51).
No gain in the mean; the spread is smaller and fewer pipeline families are near the bar. Pinning the blocks where the
pipeline can lie on one side of them does not give back the units' cost.

**The FP units as unpinned islands beside v65, alone** (`proto/ipipe65fp`: the double unit's 12-clock form in
`proto/dfit/dfmc_top.sv` with `proto/fpisl/mc12_isl.sdc`, the 8-stage single unit in `proto/fpisl/sfm_top.sv`; inputs
from a free-running shift register through the harnesses' own registers, outputs folded to one bit; 9,015-9,023 ALMs
alone against v65's 5,570-5,610, 8 DSP blocks against 3):

| seed | the whole, worst corner (MHz) | the islands' own worst at 140 (ns) | the pipeline's worst at 140 (ns) | pipeline paths under +0.6 |
|---|---|---|---|---|
| 1 | 112.3 | -1.56 (the single unit: r4 -> r5) | -0.26 (op_xb -> lk_any) | 122 |
| 2 | 108.0 | -1.92 (the single unit: r4 -> r5) | -1.13 (f2_w -> d.cls) | 299 |
| 3 | 107.1 | -2.17 (the single unit: r3 -> r4) | -0.64 (hz_q -> ht_a) | 268 |
| 4 | 113.2 | -1.69 (the single unit: r3 -> r4) | -0.92 (fsg_y -> op_yb) | 308 |
| 5 | 116.7 | -1.22 (the single unit: r3 -> r4) | -1.24 (op_yb -> crl_q) | 600 |
| 6 | 118.4 | -1.14 (the single unit: r3 -> r4) | -0.85 (wb_v -> h_pq) | 221 |

- With the FP units beside it and attached to nothing, the integer pipeline's own worst path alone goes from v65's
  -0.36 to +0.14 at 140 (six seeds) to **-0.26 to -1.24**: about 0.6 ns in the mean. That is the presence cost the FP
  issue's design starts from, and it is three times the multiply's and divider's.
- It is not a clean reading yet, for one reason I can name: **the single unit does not meet 140 in this harness by
  itself** (r3 -> r4's leading-zero count and r4 -> r5, -1.1 to -2.2 ns at 140 on every seed), so the fitter is working
  on the island's own failures while it places the pipeline. Before the pinned variant and the chip fits, the single
  unit's harness has to be checked against how the core drives it (the stage parameters SQ1-SQ5 it is built with in
  `wt/dmc`, and whether the 8-stage form is the one in this file with its defaults), or the island's own paths have
  to be taken out of the fitter's sight with a false path as a control.
- Two patterns of the double unit's multi-clock lines do not match under the island (`r_op[*]`, `*Mult*`), as section
  36 already had for the unit alone; the rest match.
- Not yet run: the pinned variant and the chip on seeds 1-3. They stay queued behind the operand work, as ordered.

## 158. The cycle's measurement form: nothing gained alone; v71 is not built (2026-12-01)

`proto/ipipe71m` (section 151: on v65; EX carries the operands into each DSP block's own input registers, M1 is the
multiply inside the block, M2 is the sum and the word into WB's register's choice, M2's register without the product;
the divider's quotient from its register), six alone seeds at 6.25 ns. The fit's DSP report has every block's input
and output registers "yes". The first launch never ran: I edited `tools/alone.sh` while its six instances waited at
the gate, and each failed on the half-read script; relaunched, no fit lost. (A wrong turn of handling: a script with
instances waiting is changed by a copy.)

| | seeds 1-6 (MHz) | mean | sd | under +0.25 at 140: the unit's own / the pipeline's families |
|---|---|---|---|---|
| v65 | 142.8 / 140.0 / 135.4 / 138.0 / 136.3 / 133.2 | 137.6 | 3.4 | 7 / 51 |
| **v71m, a cycle more** | 135.5 / 138.1 / 132.9 / 136.5 / 132.3 / 144.3 | **136.6** | 4.4 | **0** / 43 |
| both units pruned | 152.2 / 145.8 / 148.7 / 148.3 / 145.4 / 147.1 | 147.9 | 2.5 | 0 / 0 |

- The cycle does what it was drawn to do for the unit: none of the multiply's own paths is under +0.25 any more (v65:
  seven families, op_xm -> m1_phh at -0.10). **It gives the pipeline nothing**: the mean is v65's, the pipeline's
  families under the bar are the same ones (op_xb -> crl_q, fs_x -> op_xb / op_x, the file and the shadow flags into the
  operands, hz_q -> ht_*). Under the rule set for it (5 MHz alone before the proof and the chip) **v71 is not built and
  no cycle is added**: the decision allows a cycle; the measurement does not ask for one.
- This agrees with everything since section 148: the two units cost the pipeline by being there, and neither their
  couplings (65mi / mo / di / do, v65, v68, v69, v70), nor where their blocks sit (65pe), nor an extra cycle inside them
  (71m) changes that. What changed it was taking them out (64nd).
- The frame cost on file (+0.046 % / +0.172 % for a cycle each) is therefore not spent.

**Where the units' cost can still be looked for**, as measurements, none started: (a) the fit's own behaviour with a
second "centre" in the netlist: 64nd with an unrelated island of the multiply's size and no DSP (65xa was that for the
sum alone: free), against the same with the divider's 64 flip-flops and chain: is it a matter of ALM beside EX or of
what the logic is? (b) the pruned variant's placement against v65's from kept databases: which stage moves, and how
far, when the units are there (the head's load from run_ah was the family that showed it in the chip, section 153).

## 159. v72, the operand-input form: three levels reached, nothing gained alone (2026-12-01)

`proto/ipipe72` (`tools/mk72.py` on v65; section 156), six alone seeds at 6.25 ns. Not benched (it elaborates; its
assertions against v65's AND-OR and three planted faults, WMW, OSH and YGR, are in the file).

| | seeds 1-6 (MHz) | mean | sd | ALMs alone | pipeline families under +0.25 at 140 |
|---|---|---|---|---|---|
| v65 | 142.8 / 140.0 / 135.4 / 138.0 / 136.3 / 133.2 | 137.6 | 3.4 | 5,564-5,609 | 51 |
| **v72** | 139.1 / 128.7 / 139.9 / 133.9 / 132.6 / 133.1 | **134.6** | 4.2 | 5,602 | 76 |

- The form did what the paper said to the levels: the head's numbers and the shadow flags now reach the operand
  registers in three LUTs (v65: four). **They still fail, at three levels, with 4.8-5.1 ns of routing** (ht_a -> op_xb
  -0.40; hr_b -> op_yb / op_y -0.14 on a65... a72's lists), and the mean is 3 MHz under v65's, inside one and a half
  standard errors. M2's load word into the operands, which now passes the six-input group in every port, is under the
  bar on five seeds of six (m2_word -> op_y -0.37; v65: not on the list). **Not carried.**
- With v66 that is two forms that shortened the operand network's levels and measured no better or worse. The paths
  say why: at three LUTs these families carry 4.8-5.1 ns of routing, four hops of 1.2 ns, between cells that sit 3-8
  LABs apart on the fit I traced (hr_a at X46 Y14, the shadow's 4:1 at X48 Y17, the choice at X45 Y9: section 156's
  path dump). The hops are not long; each one costs about a nanosecond because it leaves its LAB's neighbourhood
  (section 141's table: 0.94 ns for a hop of 2-5 LABs). **At about 1 ns a hop a register-to-register path in this
  network has room for two LUTs, not three**, and no regrouping of six-input LUTs gets the "others" under three with
  their selects decided in the cycle itself.
- So what is left for the operand inputs at zero cycles is not the grouping. It is one of two things, neither built:
  1. **The selects decoded a cycle ahead into the "others" own form**, so that the others are one LUT of registers:
     a one-hot word per port (WB, M2's register, M2's load word, M1's value, each shadow, the immediate, LR, CTR) made
     where fs_* are made, from the same next-state terms. It moves a level from RR's cycle to the issue tracking's,
     whose own paths (run_a -> fs_*, hz_q -> the head) are at +0.0 to +0.6 on the fits on file: a real trade, to be
     priced on those paths first. This is the family of form sections 122-125 called "the selects from registers" and
     v60 overdid.
  2. **The hop itself**: why a hop between neighbouring LABs costs a nanosecond around the operand registers. The
     operand LUTs are the densest fan-in in the design (seven groups, each bit a choice of four with a shared code,
     the others' AND-ORs beside them): the measurement would be the routing a hop for these nets against the chip's
     average on a kept database, and one alone fit with the operand groups cut from seven to four (op_xa / op_ya / op_xm
     / op_ym served by their neighbours) to see what the copies themselves cost in congestion.

## 160. Desk work beside the fits: the routing a hop by network; the selects a cycle ahead, priced (2026-12-01)

**The routing a hop** (routing divided by levels + 1, every prototype path under +1.5 ns at slow 100 C, three chip seeds
pooled a version; from the kept fits' `probe_worst.txt`). The lists hold only paths near the clock, so these are the
hops of paths that matter, not the chip's average over everything.

| network | v48: paths, levels, ns a hop | 64nd | v65 |
|---|---|---|---|
| the others / the file into the operand registers | 577, 3.25, **0.95** | 563, 3.36, **0.92** | 756, 3.37, **0.97** |
| EX's loop into the operand registers | 11, 2.55, 1.07 | 55, 2.91, 0.98 | 38, 2.53, 1.08 |
| from the operand registers (compare, rotate, lookup, M1) | 220, 3.25, 1.01 | 276, 2.92, 1.06 | 606, 1.92, 1.19 |
| the head and the issue tracking | 440, 3.79, 0.80 | 452, 3.52, 0.78 | 734, 3.34, 0.92 |
| the front end | 517, 4.44, 0.69 | 217, 5.12, 0.61 | 514, 4.70, 0.71 |
| to or from a block RAM | 732, 2.24, 1.23 | 962, 2.32, 1.16 | 1,188, 2.23, 1.20 |
| everything else in the prototype | 3,442, 3.27, 0.96 | 2,743, 3.24, 0.97 | 5,710, 2.98, 1.10 |
| **all** | 5,939, 3.28, **0.96** | 5,268, 3.17, **0.97** | 9,546, 2.97, **1.07** |

- **A hop into the operand registers costs what a hop costs anywhere in the prototype**: 0.92-0.97 ns against 0.96-1.07
  overall. The operand network is not a congested corner; section 159's second question ("why a hop there costs a
  nanosecond") has the answer "because every hop of a near-critical path in this design does". The front end's deep
  paths have short hops (0.6-0.7: decode logic packed together); the RAM paths the longest (1.2).
- With the units (v65) the whole prototype's hop goes from 0.96-0.97 to 1.07 and the count of paths under +1.5 from
  5,300-5,900 to 9,500. That is the presence cost of sections 146-150 in one figure: **0.10 ns more on every hop**, not
  a few bad paths.
- A path in this design has about 6.4 ns after the register's and the clock's share (section 141). At 0.96 ns a hop
  and 0.45 ns a LUT that is three LUTs with four hops at +0.2, and two at +1.6; at 1.07 a hop three LUTs are at -0.2.
  That is the whole of the difference between v48 passing and v65 not.
- The six alone seeds with the operand groups cut from nine registers to five (x, xb, y, yb, s; `proto/ipipe65g4`) are
  queued behind the chip's seeds 4-6; by the table I expect nothing from them.

**The selects decoded a cycle ahead, priced** (section 159's first item; no RTL). The form: the "others" of each
port as one LUT of registers, by a one-hot word made where fs_* are made (about nine bits a port for five now: WB, M2's
register, M2's load word, M1's value, the four shadows, y's immediate / LR / CTR). It needs, in the issue tracking's
cycle, the decode of the new head's two low register bits and its shadow flag joined to the select's "the file is the
source" bit: one LUT more after fs_*'s present logic unless it fits a LUT that is there.

Paths into fs_* / fsg_* today (slow 100; worst, its levels, endpoints under +0.5 / under +1.0, of about 20 listed):

| fit | worst into fs_* | under +0.5 / +1.0 | worst into ht_* / hr_* (the head's load) |
|---|---|---|---|
| v48 s1 / s2 / s3 | +1.04 (6) / +0.01 (5) / +0.64 (6) | 0 / 0; 9 / 17; 0 / 3 | +1.39 / +0.23 / +0.38 |
| 64nd s1 / s2 / s3 | +0.66 (5) / +0.33 (4) / +0.65 (3) | 0 / 10; 2 / 13; 0 / 9 | +0.77 / +0.54 / +0.79 |
| v65 s1 / s2 / s3 | +0.44 (4) / +0.19 (4) / +0.20 (4) | 1 / 5; 2 / 13; 5 / 8 | +0.62 / -0.82 / -0.32 |

- A LUT and its hop are 0.45 + 0.95 = 1.4 ns. **Taken from these paths it puts the worst path into the selects under
  zero on all nine fits** (+1.04 becomes -0.36 on the best, +0.01 becomes -1.39 on the worst), with 3 to 17 select
  endpoints a fit failing. What it gives in exchange is the same 1.4 ns on the operand paths, which are at -0.3 to
  +0.4 on these fits.
- So as a straight move of one level it trades a failing family for a failing family. It is only worth building if
  the decode costs no level: that is the case exactly where fs_*'s last LUT has inputs to spare. fs_p[4]'s last LUT
  takes the slot's "uses a register" bit, the producer's distance test and the issue code; I have not counted its
  inputs per bit in the netlist, and that count, on a kept database, is the one thing to read before this is either
  dropped or drawn.

## 161. v65 in the chip on six seeds: none closes; the best is still seed 1 at -0.10 (2026-12-01)

Under the gate of 2026-12-01 a build is taken from a seed that closes, so seeds 4-6 of `wt/pZ65` were fitted beside
the first three (rest relaxed, 6.667 bar, signed off at 140; databases kept):

| seed | setup slow 100 / -40 (failing) | 100th / 300th worst | hold slow 100 / slow -40 / fast 100 / fast -40 | ALM |
|---|---|---|---|---|
| 1 | -0.103 (8) / -0.020 (1) | +0.191 / +0.536 | worst +0.111 | 5,191 |
| 2 | -0.825 (118) / -0.821 (64) | -0.041 / +0.257 | worst +0.118 | 5,221 |
| 3 | -0.558 (22) / -0.327 (12) | +0.310 / +0.489 | worst +0.123 | 5,196 |
| 4 | -0.195 (8) / -0.161 (8) | +0.323 / +0.555 | +0.275 / +0.254 / +0.146 / +0.091 | 5,201 |
| 5 | -0.306 (10) / **+0.030 (0)** | +0.498 / +0.737 | +0.336 / +0.267 / +0.178 / +0.126 | 5,209 |
| 6 | -0.528 (75) / -0.564 (31) | +0.035 / +0.381 | +0.212 / +0.105 / +0.093 / **-0.007** | 5,199 |

- **No seed of six closes.** Worst slow corner by seed: -0.10, -0.83, -0.56, -0.20, -0.31, -0.56; mean -0.43, the best
  -0.10. Seed 5 closes slow -40 (+0.03) and misses slow 100 by 0.31 on ten endpoints (qn -> il_pg, five levels with
  5.2 ns of routing; ht_a / hr_a -> op_x; run_e -> a data RAM). Seed 6 also misses hold by 0.007 at fast -40.
- Six seeds put v65's distance from the gate at 0.10 to 0.31 ns on its three best seeds. More seeds of the same RTL
  are a lottery with about one seed in three within 0.2 ns; they are not a way to the gate by themselves.

## 162. The operand groups cut to five; the FP presence test with the right single unit (2026-12-01)

**The operand registers cut from nine to five** (`proto/ipipe65g4`: op_xa / op_ya and op_xm / op_ym served by op_xb /
op_yb; a measurement, never benched; 5,559 ALMs alone): 133.0 / 136.0 / 130.8 / 140.3 / 136.0 / 134.3, **mean 135.1**, sd
3.2 (v65 137.6). hr_a -> op_xb is under +0.25 at 140 on five seeds of six, hr_b -> op_yb on five. The copies are not the
congestion; without them the rotator's copy carries the address's and the units' loads and its own inputs get worse.
With section 160's table that closes "the hop around the operand registers": it is the design's ordinary hop.

**The FP units: which single unit.** `wt/dmc` carries the double unit's 12-clock form and only the six-stage single
unit (ppc_fpu_sfma, latency 6). The eight-stage single unit is R202's `ppc_fpu_sfn` (`area-cpu/snap/sfn`, byte for byte
the unit delivered by the single-unit work there), which the core drives with SFQ0 = 1 and SFPL = 1 (LS 8); its package
is `wt/dmc`'s without one function and its leading-zero module is the same file. Section 157's reading used the
six-stage unit and is withdrawn as a reading of the FP side (it stands as "an island that fails by itself costs the
pipeline 0.6 ns").

The eight-stage unit alone at 140 (`proto/fpisl/sfn_top.sv`: every input from a register, every output into one;
`proto/fits/sfn140_s1..3`, tools/pfitx.sh): setup slow 100 / slow -40 **+0.828 / +0.521**, **-0.002 / -0.563**, **+0.909 /
+0.656** on seeds 1-3. It closes 140 with half a nanosecond on two seeds of three and misses slow -40 by 0.56 on the
third. So "closes 140 by itself" holds on a seed taken for it, not on every seed.

**The islands, unpinned, alone** (`proto/ipipe65fq`: the double unit's 12-clock form and the eight-stage single unit
beside v65, attached to nothing; `tools/fpsplit.py 65fq`; 8,921 ALMs alone, 8 DSP blocks; the alone clock is 6.25 ns, so
the islands' own figures are read at 140 like the pipeline's):

| seed | the whole (MHz) | the islands' own worst at 140 | the pipeline's own worst at 140 | pipeline paths under +0.6 |
|---|---|---|---|---|
| 1 | 126.7 | -0.69 (the single unit's last stage into its output register) | -0.31 (ht_a -> op_xb) | 194 |
| 2 | 125.9 | -0.72 (the same) | -0.70 (d.rd -> hz_q) | 149 |
| 3 | 112.1 | -1.78 (the same) | -0.46 (ht_a -> op_xb) | 283 |
| 4 | 127.7 | -0.51 (the same) | -0.66 (hr_a -> op_xb) | 316 |
| 5 | 122.1 | -0.98 (the same) | -0.78 (fs_y -> op_y) | 151 |
| 6 | 123.2 | -0.97 (the double unit's decode into its first shift) | -0.28 (qn -> imu_q) | 96 |

- **The pipeline's own worst path with the FP units present and unattached: -0.28 to -0.78, mean -0.53** (v65 alone:
  -0.36 to +0.14, mean -0.10 on the same six seeds). About **0.4 ns of presence cost**, twice the multiply's and the
  divider's together, for 3,350 ALM and five DSP blocks.
- In this free fit the fitter put the FP blocks at the far end of the chip from the pipeline (the FP units' DSP blocks
  in columns X 20 and X 32 at rows 65-75, the multiply's at X 32 rows 16-20), and the pipeline still pays.
- The islands themselves miss 140 here by 0.5 to 1.8 ns at their last stages, which the single unit alone does not: a
  6.25 ns clock on units built for 7.14, and the two units placed together.

**The islands pinned, alone.** The sites: one DSP column, the multiply's three blocks and directly above them the FP
units' five (the single unit's, then the double unit's four). Why there: the FP issue will hang off RR / EX's operand
and forwarding side, where the multiply's operand registers already are, so the FP blocks go where their operands
will come from, in the multiply's own column, stacked on one side of it, and the integer half has them at one edge
and not between its stages. Alone the column is X 32 at rows 16-30 (where the free fit of 65fq seed 1 put the
multiply, rows 16-20); in the chip X 32 at rows 47-61 (where probeZ65 seed 1, v65's best seed, put the multiply, rows
47-51; that region is the left-middle block of section 145). The double unit's four blocks are a macro (chained): the
first try pinned them in name order and the fitter refused ("conflicts with the constraint on the macro"); they keep
the order the free fit gave them, Mult1, Mult3, Mult2, Mult0 upward. The fits' DSP reports have every block at its
site. (`TAG=pq`, `XQSF=`; `tools/fpsplit.py 65fqpq`.)

| seed | the whole (MHz) | the islands' own worst at 140 | the pipeline's own worst at 140 | pipeline paths under +0.6 |
|---|---|---|---|---|
| 1 | 118.6 | -0.80 | -0.52 (fs_x -> op_xb) | 246 |
| 2 | 124.1 | -0.92 | -0.50 (hr_a -> op_xb) | 199 |
| 3 | 121.9 | -1.06 | -0.33 (hr_a -> op_xb) | 137 |
| 4 | 124.3 | -0.71 | -0.91 (fs_y -> op_yb) | 399 |
| 5 | 122.5 | -1.02 | -0.64 (f2_w -> d.cls) | 333 |
| 6 | 125.2 | -0.60 | -0.59 (fs_y -> op_yb) | 282 |

Pinned, the pipeline's own worst is -0.33 to -0.91, mean -0.58; unpinned -0.53. No difference alone.

**In the chip** (`wt/pZ65fq`, `wt/pZ65fqp`: `wt/pZ65` with the islands, the wrapper taking their folded output into its
mixing register, the double unit's multi-clock lines in the SDC and the islands left out of the fitter-only bar,
because a max_delay ranks above a multicycle; rest relaxed, signed off at 140; the chip 36,550-36,610 ALM, 87 %, LABs
4,123 of 4,191, 85 DSP; `tools/fpchip.py`; slow 100):

| | seed 1 | seed 2 | seed 3 |
|---|---|---|---|
| v65, no FP units: the pipeline's worst (failing endpoints) | -0.103 (8) | -0.825 (118) | -0.558 (22) |
| **unpinned**: the pipeline's own worst (its paths under 0 / under +0.5) | -0.560 (26 / 280) | -0.679 (19 / 344) | -1.053 (138 / 622) |
| unpinned: the islands' own worst | -1.570 | -0.813 | -0.739 |
| **pinned**: the pipeline's own worst (under 0 / under +0.5) | -0.605 (108 / 549) | -0.769 (146 / 760) | -0.745 (89 / 660) |
| pinned: the islands' own worst | -1.991 | -1.365 | -0.922 |
| whole prototype incl. islands, slow 100 / -40, unpinned | -1.570 / -1.439 | -0.813 / -0.756 | -1.053 / -0.973 |
| whole prototype incl. islands, slow 100 / -40, pinned | -1.991 / -1.727 | -1.365 / -1.489 | -0.922 / -1.123 |

Hold +0.082 or better in all six.

- **In the chip the FP units' presence takes the integer pipeline from -0.10 / -0.83 / -0.56 to -0.56 / -0.68 / -1.05**:
  the best seed loses 0.46 ns, the mean 0.27. With them present and attached to nothing, no seed is within half a
  nanosecond of the gate.
- **Pinning the blocks in one column beside the multiply does not help**: the worst is about the same (-0.61 / -0.77 /
  -0.75) and the pipeline has four to seven times as many paths under zero on two seeds (108 and 146 against 26 and
  19). The FP logic follows its blocks to the pipeline's side and takes the room the pipeline's own logic wants; left
  free, the fitter keeps the two apart (alone it put the FP blocks at the far end of the chip).
- **The islands do not close in the chip themselves**: the single unit's last stage into its output register (r6 ->
  the result, 8-10 levels) misses by 0.7 to 2.0 ns, though the unit alone has +0.5 to +0.9 on two seeds of three. In
  the real core that register is the double unit's output register and the path ends in the FP forwarding; this is
  the FP side's own first closure item.
- So the measurement the FP issue's design starts from: **the integer half must have about 0.5 ns in hand on its best
  seed before the FP units go in beside it**, and it has -0.10. The FP units' own last stage needs work of its own.
  Where the blocks are pinned is not a lever; keeping the FP logic away from the integer pipeline's operand side is
  what the free fit does and what a design should not undo by hanging the FP operands' selects on EX's.

## 163. The selects a cycle ahead: the LUT is full, dropped; what the integer half needs in hand (desk, 2026-12-01)

**The input count.** From v65's kept post-fit netlist (`fits/a65_s3_kept/simulation/modelsim/p.vo`, written by
quartus_eda): the LUT at the D input of each forward-select register and the inputs it uses.

| register | inputs used of the LUT at its D |
|---|---|
| fs_x[0..3], fs_y[0..3], fs_s[0..3] (EX's result, M1, M2, WB) | 5 each |
| fs_x[4], fs_y[4] (the register file is the source) | **6** |
| fs_s[4] | **7** |

- The selects for WB, M2, M1 and EX are one-hot registers already; the "others" need no decode for them, which is why
  v72 could make its group from registers. What "a cycle ahead" would add is the shadow's part alone: for each port,
  "the file is the source, and the head's register is a TGPR shadow, and it is shadow k", four bits, and "the file's
  MLAB word" as the fifth. Every one of them starts from fs_p[4]'s logic and needs the new head's shadow flag and two
  number bits beside it: three inputs more.
- **fs_p[4]'s LUT is full** (six inputs for x and y, seven for s). The decode does not fit; it is a LUT more and a hop
  on the path into the selects, which section 160 priced: 1.4 ns on paths that have +0.01 to +1.04, under zero on all
  nine kept fits. The head's own side is no better: the shadow flag and the number are loaded through the head's coded
  choice (run_ah -> issue_dk -> the code -> hn_r* -> hr_*, at -0.82 to +1.39).
- **Dropped.** With v66 and v72 that closes the zero-cycle forms on the operand "others": fewer levels in the cycle
  itself do not help (the hop is the cost), and the decode cannot be moved ahead without a level on a family that has
  no level to give.

**What the integer half needs in hand on its best seed for the finished CPU to reach the gate** (setup >= 0 on at
least one of seeds 1-3, at 140, rest relaxed). A desk sum of measured items; the last line is an estimate by a slope.

| item | what is measured | cost on the best seed |
|---|---|---|
| the FP units' presence (the double unit's 12-clock form, the eight-stage single unit; 3,350 ALM, five DSP blocks), attached to nothing | chip, v65's best seed: -0.103 -> -0.560 (unpinned; section 162). Mean of three seeds 0.27; alone, six seeds, 0.43 in the mean | **0.45 ns** |
| the FP issue, the FP register file's count, FPSCR and the load / store path (about 1,330 ALM by section 84's estimate), groups D (187) and F (358): about 1,900 ALM that are attached to RR / EX / WB | not built. By what attached logic has cost: the multiply and the divider, 330 ALM with three DSP blocks, cost 0.28 on the best seed (+0.181 -> -0.103) and 0.47 in the mean; the history of sections 23-62 is 0.35-0.40 ns a 1,000 ALM (section 142); the FP islands unattached 0.14 a 1,000 | 1,900 ALM at 0.14 to 0.40 a 1,000: **0.27 to 0.75 ns** |
| the gate itself | >= 0 | 0 |
| **in hand needed on the best seed, before the FP side goes in** | | **about +0.9 ns (+0.7 to +1.2)** |
| v65 today, best of six seeds | -0.103 | **short by about 1.0 ns (0.8 to 1.3)** |

- For scale: v48, the smallest complete-pipeline version on file, has +0.26 on its best seed; the pruned variant +0.18.
  Nothing this pipeline has been at any size is at +0.9.
- Not in the sum, because they are the FP side's own closure and not the integer half's margin: the single unit's
  last stage (section 164), the double unit's own paths in the chip (-0.6 to -1.0 at the islands' worst where it was
  the double unit), and whatever the FP issue's own selects cost once drawn. They have to close too.
- What would lower the number: an FP side that the fitter can keep away from the integer operand network (the free
  fits do that; the cost above is what remains even then), and fewer ALM in groups D / F and the issue than the
  estimates.

## 164. The single FP unit's last stage held in its drawn shape (sfn2): closes alone on three seeds and as an island (2026-12-01)

**What was wrong.** S7 of R202's ppc_fpu_sfn is written so that the rounding carry (c1) chooses between two finished
results at the end. In the chip fits it was not built that way: the worst path of probeZ65fq seed 1 runs r6_q.z -> c1 in
four LUTs -> the overflow flag -> the class -> the result's priority -> o_res, **ten LUTs** (`fits/probeZ65fq_s1/paths.txt`).
Synthesis had folded the carry into the overflow and class logic of both sides and through the result's priority
choice. The stage is not too deep as designed; it was restructured.

**The form** (`proto/fpisl/ppc_fpu_sfn2.sv`, module ppc_fpu_sfn2: R202's file with S7's end changed; nothing else):
- the cycle: S7, R6's registers into the output register (in the harness its own output register; in the core the
  double unit's output register). It shares the cycle with the rounding add (z & keep + one under inc7), the exponent
  candidates' choice and the special / zero / overflow priority of each side: those are as they were.
- "every kept bit is one" as a kept tree of three levels ending in the carry: ok7 in threes (eight LUTs), in fours
  (two), then c1 = inc7 & both & !d25.
- each side k finished and kept: its result (rk), its FPRF (fk, from its class and its own sign bit), its overflow flag,
  FR and FI (with the invalid override inside).
- then one 2:1 by c1 for the result, FPRF, OX, FR and FI.
- levels: R6 -> the tree -> c1 -> the 2:1: four LUTs on the carry's side; the add's side as before with the 2:1 last.
- no register added, no cycle; +76 ALM alone (1,124 against 1,048: the two sides' flags are no longer shared).

**The proof** (`proto/fpisl/tb_sfn2`: a miter, ppc_fpu_sfn as delivered and ppc_fpu_sfn2 on the same inputs, valid, tag,
result and every flag compared every clock; operands drawn as single values of every kind: normal, the denormal range,
near overflow, near the tiny boundary, zero, infinity, NaN, all-zeros / all-ones fractions, near-cancelling against the
last operand; every op code, every rounding mode, the enables a quarter of the time): four seeds x 3,000,000 clocks,
10,500,716 results compared, **0 mismatches**. Planted (SFN2_BREAK: the lowest three kept bits left out of the carry's
tree): stopped at once by the unit's own check of c1 against the add's top bit. The unit's FPU-bench verdict (MPFR)
carries by the miter, as R202's did.

**Alone at 140** (`proto/fits/sfn2_140_s1..3`, tools/pfitx.sh; setup slow 100 / slow -40):

| | seed 1 | seed 2 | seed 3 |
|---|---|---|---|
| ppc_fpu_sfn (delivered) | +0.828 / +0.521 | -0.002 / -0.563 | +0.909 / +0.656 |
| **ppc_fpu_sfn2** | +0.739 / +0.662 | **+0.641 / +0.497** | +0.460 / +0.476 |

All three seeds close with +0.46 or better; the seed that missed by 0.56 has +0.50.

**As an island in the chip** (`wt/pZ65fr` = `wt/pZ65fq` with sfn2; unpinned; seeds 1-3; slow 100; `tools/fpchip.py`):

| | seed 1 | seed 2 | seed 3 |
|---|---|---|---|
| the single unit's last stage (R6 -> out), delivered | -1.57 (10 LUTs) | -0.81 (9) | -0.74 (9) |
| **the same, sfn2** | **-0.15 (7)** | **+0.58 (6)** | **+0.47 (7)** |
| the islands' own worst, delivered | -1.570 | -0.813 | -0.739 |
| the islands' own worst, sfn2 | -0.183 (the single unit's S6) | +0.102 | -0.005 (the folded output bit) |
| the double unit's own worst, sfn2's fits | -0.10 | +0.51 | -0.01 |
| the integer pipeline's own worst, delivered / sfn2 | -0.560 / -0.510 | -0.679 / -0.821 | -1.053 / -0.836 |
| the whole prototype, slow 100 / -40, sfn2 | -0.510 / -0.522 | -0.821 / -0.650 | -0.836 / -0.902 |

Hold +0.120 or better.

- The last stage gains 1.2 to 1.4 ns in the chip and is no longer the FP side's worst path: with it, **the two FP
  units as islands are within 0.2 ns of 140 in the chip on all three seeds and close on one** (+0.10). What is left
  on the single unit is S6 (R5 -> R6, six LUTs: the tiny test into the rounding place's masks, -0.18 on one seed).
- The integer pipeline beside them is unchanged, as it should be: -0.51 / -0.82 / -0.84.
- sfn2 is the single unit to take into the FP issue. It costs 76 ALM against the delivered unit; the FP group's line
  (6,054, section 84) has the single unit at 820 against today's 1,205, so the group stays under.

## 165. A re-staged integer pipeline for 140: priced, not built (desk, 2026-12-01)

Desk work only: no RTL, no fit. Everything marked (est.) is an estimate; the cycle counts are a rigid count on the
replay traces by `tools/price65.py` (price63.py's method with the latency sets below and the wait window widened to
eight cycles; `model/price65.txt`), Daytona 2 race (7,167,394 busy cycles, 132,289 hard redirects) / Sega Rally 2
start (5,437,269, 61,152). "v65" in cycles is v62's latency set (fast 1, mid 2, late 3, load 3, compare's CR 1, a
record form's CR0 2, CA 1); it stands +2.61 % / +3.93 % over today's core by the same count (section 134).

**1. The rule and the split.** A LUT with its hop is about 1.4 ns here (0.45 + 0.96; 1.07 a hop with the units in,
section 160) and a path has 6.4 ns at 140 after the registers' and the clock's share (section 141). With +0.9 in
hand (section 163) that is 5.5 ns: two LUTs and three hops are 3.8-4.1 ns, three LUTs and four hops 5.2-5.6. So the
rule is two LUTs a stage, with three only where the hops are inside one LAB group. Stage by stage, what v65 has (LUTs
on its worst paths, from the kept fits' lists) and where it would be cut:

| stage | today (LUTs on the worst paths) | cut | what is delayed |
|---|---|---|---|
| fetch: the BTB / I RAM into pc_q and the slot selects | 3-5 (RAM -> pc_q, -> f2_k) | +1 stage | every redirect +1 |
| predecode (f2_w -> d.imm / d.sprn / d.cls / d.il2) | 6-7 | +1 stage (three would be the rule; the decode's hops are short, 0.6-0.7 ns, so two stages of 3-4) | every redirect +1 |
| the head's load and the issue decision (run_ah -> issue -> the code -> the head; s_st -> hz_q) | 4-6 | the decision registered: +1 | every redirect +1; the hold's release +1 |
| the operand choice (the file's read, the others, the coded choice) | 3-4 | +1 stage: the file and the others into a register P; the choice of P / EX's sum / EX's logic result stays at EX's input | every forward but EX's own +1; every redirect +1 |
| EX: the adder, the logic level | 2 (the loop: operand -> the chain -> the choice) | none | - |
| EX: the rotator and its mask / insert | 4-5 | 2 stages | rotate-class results +1 (with the choice's +1: usable 4 cycles after, today 2) |
| EX: the compare into the CR field; CR0 of a record form in M1 | 6-7; 4-5 | 2 stages each | a compare's CR 1 -> 2; CR0 2 -> 3 |
| EX: CA | 2 (the sum's carry); 7 (sraw / srawi's) | sraw's alone +1 | negligible (206 / 2,413 cycles) |
| the address: the 12-bit sum into the arrays and the MRU; the micro-TLB compare | 4-5 (op_ya -> lk_pw, op_xb -> lk_pv) | +1 stage (section 134's S4) | a load's word +1 |
| M1: the arrays' out into the way's word and the tag halves | 2 after the RAM's own 1.5-2 ns | none (or +1: the word through a register, S2) | (a load's word +1 more) |
| M2: the hit into the hold | 3 since v64 | the hold decided a cycle later | every lookup that is not good +1, and two uops taken back, not one |
| WB: the result's choice (the state's words, the fix, the fill) | 4-6 | +1 on WB's slow paths only | the wrong-way fix, the replay, the fill word +1 each |

**2. The price, a class at a time and whole** (operand waits against v65, % of the busy frame):

| piece | latency | Daytona 2 | Sega Rally 2 |
|---|---|---|---|
| the rotate class a cycle later | mid 2 -> 3 | +0.72 % | +2.08 % |
| ... two later | mid 2 -> 4 | +1.51 % | +4.31 % |
| the shifts by a register, mfspr of the system registers | late 3 -> 4 | +0.13 % | +0.03 % |
| a load's word a cycle later | load 3 -> 4 | +1.44 % | +1.99 % |
| ... two | load 3 -> 5 | +3.01 % | +4.33 % |
| ... three | load 3 -> 6 | +4.95 % | +6.91 % |
| a compare's CR to its branch | 1 -> 2 | +1.07 % | +1.64 % |
| a record form's CR0 to its branch | 2 -> 3 | +0.74 % | +0.47 % |
| LR / CTR and the other special sources | 1 -> 2 | +0.29 % | +0.34 % |
| CA | 1 -> 2 | +0.003 % | +0.04 % |
| the dependent ALU case (no bypass at EX's input) | fast 1 -> 2 | +3.49 % | +2.76 % |
| a redirect or a misprediction, each cycle more | measured by the xrh run (section 2): rigid 1.85 % / 1.12 %, calibrated | +0.81 % | +0.68 % |
| mfspr / mtspr | with "late" (mfspr) and the special sources; mtspr's refetch is a redirect | (in the rows above) | |
| the multiply, the divide | not re-staged here (section 151's price stands unused: +0.046 % / +0.172 % for a cycle each) | 0 | 0 |

| the whole | latency set | operand waits | redirects (est.) | the hold (est.) | **total over v65** | **over today's core** |
|---|---|---|---|---|---|---|
| RA: the operand choice split alone, EX's own bypass kept | fast 1, mid 3, late 4, load 4, others 2 | +2.46 % / +4.43 % | +1 cycle: +0.81 % / +0.68 % | 0 | **+3.3 % / +5.1 %** | +5.9 % / +9.0 % |
| RB: every stage at two LUTs, EX's own bypass kept | fast 1, mid 4, late 4, load 5, compare 2, CR0 3, others 2 | +6.50 % / +10.98 % | +3 cycles (fetch, predecode, the choice): +2.43 % / +2.04 %; +4 with the issue decision: +3.24 % / +2.72 % | +0.7 % / +0.3 % (about 25,000 lookups a frame that are not good, two cycles each on Daytona 2; half that on Sega Rally 2) | **+9.6 % / +13.3 %** (+10.4 % / +14.0 % with the fourth redirect cycle) | **+12.2 % / +17.3 %** |
| RC: RB and the load word through a register | ... load 6 | +8.42 % / +13.45 % | as RB | as RB | +11.6 % / +15.8 % | +14.2 % / +19.7 % |
| RD: RC with no bypass at EX's input | fast 2, mid 4, late 5, load 6, compare 2, CR0 3, CA 2 | +11.93 % / +16.19 % | as RB | as RB | +15.1 % / +18.5 % | +17.7 % / +22.5 % |

The pieces do not add linearly (two cycles on the load cost 2.1 times one; RB is 6.50 where its pieces sum to 6.4-7.5):
the table's "whole" rows are counted whole.

**3. The dependent-ALU case at one cycle.** It can stay, at two LUTs: EX's sum (the operand register, the adder's
LUT and chain) into the last LUT in front of the operand registers, which chooses between the pre-chosen operand
(the register P), the sum and EX's logic result. That is today's loop with the "others" and the file's word taken out
of it into the stage before, and it is what RA, RB and RC assume. Its cost is not cycles; it is that this loop is
then the pipeline's floor: on v65's worst chip seed it is operand -> the chain -> the choice -> operand, two LUTs with
3.1 ns of routing and 2.7 ns of cells, +0.67 at 140, a period of 6.47 ns. Dropping it (RD) costs +3.5 % / +2.8 % and
is the only way under that figure short of a faster adder.

**4. The clock it would allow (est.), and the frame.**
- Two LUTs and three hops with the registers' share: 0.74 + 0.90 + 2.9 to 3.2 = 4.5 to 4.9 ns. The paths that do not
  follow the rule set the floor: EX's loop 6.47 ns as placed today (154 MHz); a block RAM's output into two LUTs 5.4
  + 0.7 = 6.1 ns (164 MHz); the multiply's block 4.1 ns with a hop each side.
- So RB's clock is about **150-155 MHz at the worst corner on a good seed (est.)**, which at 140 is **+0.5 to +0.7 in
  hand, not the +0.9 section 163 asks for**; with the bypass dropped (RD) about 160-165 MHz (est.), +0.9 to +1.1.
- The chip has one system clock and it is 140 (the games need it; the split is on hold, D-52). A CPU that could run
  at 155 runs at 140. So in frame time the re-stage is its cycle cost and nothing comes back:

| against | RB at 140 | RD at 140 |
|---|---|---|
| today's core at 140 (on the board, 4 ns short on paper) | **+12.2 % / +17.3 % slower** | +17.7 % / +22.5 % slower |
| v65 at the clock its best chip seed closes (138 MHz: -0.10 at 140) | +8.1 % / +11.7 % slower | +13.5 % / +16.8 % slower |
| v65 at the clock its median seed closes (131 MHz: -0.5) | +2.6 % / +6.0 % slower | +7.7 % / +10.9 % slower |
| break-even clock against v65 at 138 / at 131, were the CPU on a clock of its own | 151 / 156 MHz; 144 / 148 MHz | 159 / 163; 151 / 155 |

  Only with the CPU on a clock of its own at its full 150-155 MHz would RB come level with v65 at 138, and it would
  still be 5-10 % behind today's core at 140 in cycles x period.

**5. What could win cycles back** (each against the same busy frame):

| item | gain | basis |
|---|---|---|
| the FP store slot (an FP store's data taken late) | -2.0 % / -2.9 % | the model, section 5; comes with the FP issue either way, so it is not the re-stage's to claim |
| a better direction predictor | about -1.3 % / -1.1 % (est.): a quarter fewer hard redirects at RB's penalty (v65's about five cycles and three more: 8 x 0.81 % / 0.68 % a cycle, a quarter of it) | the redirect calibration; the present table is the two-bit one of D-90, a gshare-class table is not measured on these traces |
| store-to-load forwarding in place of the replay | not priced: the traces on file do not mark a load that met a store ahead; it needs a count of loads within three uops of a store to the same word (est. under 0.5 %) | - |
| the multiply's and the divider's cycle not spent | +0.046 % / +0.172 % not paid (section 158) | measured |
| the TLB miss at 46 clocks against 58 | already in v65 | - |

Together about -3.3 % / -4.0 % (est.), of which -2.0 % / -2.9 % is the FP store slot that v65 gets too. Against RB's
+9.6 % / +13.3 % that leaves **+6.3 % / +9.3 % slower than v65 with the same win-backs**.

**6. ALM and work (est.).**
- ALM: three to four more stages of the uop (about 250 flip-flops each), the pre-chosen operand registers (3 x 32),
  the issue tracking for seven slots in flight where there are four (the distances from four bits to seven, the
  classes' ready tests, the store's late data cases), two more forward sources into the "others" of each port (the
  network that is the floor today), the rotator's and the compare's stage registers: **+600 to +900 ALM (est.)** on
  v65's 5,476. The projection goes from about 11,790 to about 12,400-12,700: 630-930 free against the 1,200 line. **It
  breaks the ALM line.**
- Work: the design note 2-3 days; the RTL 6-8 days (every stage of a 4,000-line file, the issue tracking and the
  forward selects rewritten); the bench 3-4 days (the reference model's values stand, but the latency loops, the
  cycle-equality proofs and the planted faults are all per-latency and start again); closure rounds on six seeds and
  the chip 5-8 days by the rate of v48-v65. **About three to four weeks (est.)**, before the FP side.

**Plainly.** The arithmetic says it does not pay.
- At the one 140 MHz clock the chip has, the re-stage is +9.6 % / +13.3 % of the busy frame over v65 (+12.2 % / +17.3 %
  over today's core) for the form that keeps the dependent-ALU case, and it buys +0.5 to +0.7 ns in hand (est.), not
  the +0.9 the finished CPU needs; the form that reaches +0.9 costs +15 % / +19 %.
- Its win-backs are mostly v65's too. Net it is 6-9 % slower than v65 with the same win-backs, costs 600-900 ALM over
  the line, and three to four weeks.
- The cheap partial (RA: the operand choice split alone, +3.3 % / +5.1 %) takes the "others" out of the cycle that is
  the floor today and leaves the compare into CR, the address into the MRU, the head's load and EX's loop where they
  are: by section 153's table that is perhaps 0.3 to 0.5 ns on the best seed (est.), about what removing the multiply
  and the divider gave, and still short of +0.9.
- What the same arithmetic says would pay, if it were on the table: nothing in the integer pipeline's staging. The
  0.9 ns is asked for by what is put beside the pipeline (the FP side, groups D and F), and section 162 measured that
  cost with the units attached to nothing. A margin of that size is cheaper to look for there (how much FP and D / F
  logic there is, and whether it can be kept from the operand side) than in 10 % of the frame.

## 166. The re-stage's ledger against today's core at 140: it does not balance (desk, 2026-12-01)

From what is already measured and priced (sections 2, 5, 21-23, 101, 134, 151, 164, 165; `model/price49.txt`,
`price63.txt`, `price65.txt`). No new fit. % of the busy frame, Daytona 2 race / Sega Rally 2 start; both cores at one
140 MHz clock, so cycles are frame time. A gain is in the ledger only if it has a price on these traces and only
if it is the rebuild's and not also today's core's. Section 165's "-1.3 % / -1.1 %" for a better predictor was my
guess; it is replaced here by what section 2's counts price.

**Costs**

| cost | Daytona 2 | Sega Rally 2 | basis | ALM |
|---|---|---|---|---|
| today's design's result classes (v65 against today's core) | +2.61 | +3.93 | counted (price63) | in v65 |
| the re-stage, operand waits (every stage at two LUTs, EX's own bypass kept: mid 4, late 4, load 5, compare 2, CR0 3, others 2) | +6.50 | +10.98 | counted (price65) | +600 to +900 (est.) |
| the re-stage, three more cycles a redirect (fetch, predecode, the operand choice) | +2.43 | +2.04 | xrh's RTL figure a cycle, x 3 | (in the above) |
| the re-stage, the hold decided a cycle later | +0.7 | +0.3 | est.: lookups that are not good x 2 cycles | (in the above) |
| **costs asked for: today's design plus the re-stage** | **+12.2** | **+17.3** | | |
| on file beside them, the finished CPU's own: the single FP unit at eight stages with no early forward | +3.96 | +3.73 | RTL run (R204), section 5 | -382 (unit) |
| costs with it | +16.2 | +21.0 | | |

**Gains that are the rebuild's alone and are priced**

| gain | Daytona 2 | Sega Rally 2 | basis | ALM | state |
|---|---|---|---|---|---|
| the FP store's data taken late (the store slot) | -2.0 to -2.9 | -2.0 to -2.9 | the model (R201), section 5 | with the FP issue (in its 1,330) | not built |
| an integer store's data taken late | -0.28 | -0.02 | trace count, section 2 | in v65 | built |
| the multiply without a hold, a divide's followers going ahead | -0.07 | -0.67 | counted (price49) | in v65 | built |
| the CPU side of a miss: the second cast-out buffer, the answer from the first beat, the request a clock sooner | -2.5 | not priced (the write-back wait it removes is 68,767 cycles there: 1.3 % at most) | desk at the measured slope of a clock a fill, board-like bench, sections 21-23 | cast-out buffers in v65; the rest about +30 (est.) | partly built |
| a better direction predictor than the 1,024 two-bit counters both cores have | -0.2 | -0.2 | section 2's counts: one counter a branch against the table is 0.25 / 0.03 at today's penalty, gshare 4,096 is worse on Daytona 2 and 0.19 better on Sega Rally 2; scaled by xrh and by the re-stage's longer penalty | one M10K | not built |
| **priced gains** | **-5.1 to -6.0** | **-2.9 to -3.8** | | | |
| the TLB miss at 46 clocks for 58 | -0.6 to -1.4 (est.: 3,800 misses a frame x 12 clocks; D-88's 6.8 % x 12 / 58) | not priced | estimate, not a trace count | in v65 | built |

**Named, with a ceiling but no price** (not counted): a BTB looked up by the pc for the soft redirects (today's core
loses 4.0 % / 1.5 % of the busy frame to them; how much of it the rebuild's front end already recovers is not
measured against the traces); store-to-load forwarding in place of the replay (no count on file); the indexed loads
whose page is not the base register's. Not the rebuild's alone, so not a win-back against today's core: the SDRAM
side and the bus (-3.5 to -5.5 % of Daytona 2's frame, sections 21-23) and the direction table already in main.

**The bottom line: net frame time at 140 against today's core at 140**

| | Daytona 2 | Sega Rally 2 |
|---|---|---|
| v65's design with the priced gains, no re-stage (+2.61 / +3.93 less the gains) | **-2.5 to -3.4** (faster) | **+0.1 to +1.0** (level) |
| **the re-stage with the priced gains** | **+6.2 to +7.1 slower** | **+13.5 to +14.4 slower** |
| ... counting the TLB estimate too | +4.8 to +6.5 slower | +13.5 to +14.4 slower |
| ... and every unpriced ceiling in full (soft redirects 4.0 / 1.5, store-to-load 0.5, Sega Rally 2's write-back wait 1.3) | +0.3 to +2.0 slower | +10.2 to +11.1 slower |
| with the FP unit's eight stages counted in the costs: v65's design / the re-stage, priced gains | +0.6 to +1.5 / +10.2 to +11.1 slower | +3.8 to +4.7 / +17.2 to +18.1 slower |

- **The ledger does not balance. The shortfall is 6.2 to 7.1 % of the busy frame on Daytona 2 and 13.5 to 14.4 % on
  Sega Rally 2**, with every gain that has a price. With every unpriced item taken at its ceiling Daytona 2 comes
  within 0.3 to 2.0 % and Sega Rally 2 is still 10 % short. Sega Rally 2's start line is rotate-and-mask and
  load-use code (the rotate two cycles later alone is +4.3 %, the load two cycles later +4.3 %), and nothing on the
  gain side is of that size there.
- **Without the re-stage the same gains do balance today's design**: v65's classes cost +2.6 % / +3.9 % and the priced
  gains are 5.1-6.0 % / 2.9-3.8 %: 2.5-3.4 % faster than today's core on Daytona 2 and level on Sega Rally 2 (0.6-1.5 % /
  3.8-4.7 % slower if the eight-stage FP unit's cost is put on the same side, which is section 5's ledger again).
  The re-stage spends that balance and 6 to 14 % more.
- So the re-stage fails the condition set for it, by a margin no listed item covers, and I would not build it.

**If it were built all the same: days, and how.** Not as one rewrite. One split a day, each a version on the one
before, each with G1's whole round (twenty minutes) where the cycle counts may change only by that split's class and
by exactly its cycle (the latency loops show it), and six alone seeds overnight:
1. the operand choice split (the pre-chosen operand register; mid, late, load and the others +1; one redirect cycle):
   it is one register group and the forward selects made a cycle earlier, from the terms they are made from now;
2. the compare and CR0 a stage later (the classes exist: the reader behind a record form already waits by class);
3. the address split from the lookup (load +1: the replay path already re-does the lookup from a register);
4. the rotator in two stages (mid +1: the class exists since ROTF 0);
5. the predecode and the fetch stage (two redirect cycles; no data path changes).
Five working days if each split's proof passes first time, on the evidence of v65 (a day: form, proof, fits) and
against the evidence of v51-v64 (a version a day for fourteen days without closing). Each day's six seeds say whether
the next split is worth its day; by section 165's count the first (+3.3 % / +5.1 %) is the only one whose gain in
slack I can argue for from the measurements, and it does not reach +0.9 by itself.

## 167. Decided: the re-stage dropped; the goal is a closed 135 MHz core (2026-12-01, evening)

(2026-12-01) decided:
- The re-stage is dropped (sections 165-166).
- **The goal is a closed 135 MHz core: one system clock, 7.407 ns, on the current design, base v65.**
- **G3**: in the chip, rest relaxed, CPU paths at 135, setup at least 0 at both slow corners and hold at least +0.05 ns,
  on at least one of seeds 1-3; all three reported. The full chip at 135 with nothing relaxed is reported whenever it
  is cheap. The 140 bar is retired in every form, for sections 165-166's reason: at one 140 MHz clock the integer
  half is 0.10 ns short on its best seed with nothing beside it and needs about 0.9 more for the FP side and groups D
  and F, and the only route measured to that margin costs 6-14 % of the frame against today's core.
- The order: (1) the eight-stage single FP unit's +3.96 % / +3.73 % (R204's RTL run: LS 8 with no early forward) taken
  back with zero cycles against today's FP timing, proved with the RTL run; (2) v65 with the FP units as islands
  (sfn2) at 135 in the chip on seeds 1-3; (3) the FP issue, then group D, then group F, lean and off the operand side,
  each closing at 135 under the gate before the next goes on, the FP store slot with the FP issue.

Where the fits on file already stand against 135 (v65's own paths; the difference of the two periods is 0.265 ns):
the full chip at 135 with nothing relaxed read -0.13 / +0.05 / -0.14 at the worst slow corner (section 154); the
relaxed-rest fits at 140 read -0.10 / -0.83 / -0.56 / -0.20 / -0.31 / -0.56, which at 135 would be +0.16 on seed 1 if the
fit were the same. The fits at 135 themselves are step 2.

## 168. Three holes against today's core that the ledgers did not charge (speed-study/STUDY.md; 2026-12-01)

`sm3-builds/speed-study/STUDY.md` (a desk study on the same two traces; read, not changed) found three places where
v65 as it stands is slower than today's core. None is in section 5's ledger or section 166's: both took the
prototype's front end and store log as equal to today's. They are gaps against today's core, so they fall under "no
cycle added against today's core" and are to be closed.

| hole | what v65 has | what today's core has | Daytona 2 | Sega Rally 2 | basis (the study's) |
|---|---|---|---|---|---|
| H1 the I-cache's size | 16 KiB: `idm [0:1023]` a way, `itm [0:127]` (the 603e's own) | 32 KiB (m3_system.sv ISB = 1, R121) | **+11 to +16 %** | **+1.4 %** | counted: a cache model on the retired pcs, 47,583 against 16,315 misses / 11,815 against 8,562; the low end R121's shadow cache |
| H2 returns | bclr / bcctr never predicted (`f2_pred` excludes blr): every taken return redirects from EX | the LR look-ahead and BTB register entries: 14,242 / 3,464 hard of 53,366 / 26,670 taken | **+3.0 %** (+3.8 rigid) | **+1.9 %** (+2.2 rigid) | counted, calibrated 0.79 / 0.86 |
| H3 a load one to three places behind a store to its bytes | the store log's two-cycle hold | nothing (the load leaves EX the clock after the store) | **+0.87 %** | **+0.95 %** | counted (a floor): 31,332 / 25,833 pairs |

The fixes the study sizes (its estimates): H1, ISB's geometry carried over: about +16 M10K (today's core already spends
them), +10-20 ALM, low timing risk (one more index bit, off the operand side; icbi writes two sets). H2, a return
stack of 8 (or 4), its target checked in EX: +80-120 ALM in an MLAB, medium risk on F2's redirect register. H3, the
store log's merge in one cycle: -0.44 % / -0.48 % (half the hole), +30-60 ALM, low risk; in none: the whole hole,
+100-150 ALM, high risk (it is M2's load word into the operands).

**The ledger corrected** (% of the busy frame against today's core at the same clock; section 166's rows with the
three holes charged; the 135 MHz clock itself is 3.7 % of period on top of every row):

| | Daytona 2 | Sega Rally 2 |
|---|---|---|
| v65's result classes | +2.61 | +3.93 |
| H1 + H2 + H3 as v65 stands | +14.9 to +19.9 | +4.25 |
| **v65 as it stands, before any gain** | **+17.5 to +22.5** | **+8.2** |
| with H1 and H2 closed and H3's merge in one cycle (leaves +0.43 / +0.47) | +3.0 | +4.4 |
| ... less section 166's priced gains (-5.1 to -6.0 / -2.9 to -3.8) | -2.1 to -3.0 | +0.6 to +1.5 |
| ... and at 135 against today's core at 140 (x 140 / 135) | +0.6 to +1.5 % slower | +4.3 to +5.3 % slower |

- Section 166's "v65's design with the priced gains is 2.5-3.4 % faster on Daytona 2 and level on Sega Rally 2" was
  wrong by the three holes: it holds only once they are closed, and then by 0.4-0.5 % less (H3's half).
- The order from here (decided): after the single FP unit's step, **H1 first** (cheap and the largest), reported with
  its gate row before anything else goes on; then H2 and H3; each zero-cycle against today's core and each measured at
  135 under the gate.

## 169. The single FP unit at 135: which latency closes; and the first 135 gate fits (2026-12-01)

**The single unit alone at 135 MHz** (tools/pfitx.sh, every input and output behind a register; setup slow 100 / slow
-40; `proto/fits/sfn2_135_s*`, `sfn2ls7_135_s*`, `sfma_135_s*`):

| unit | seed 1 | seed 2 | seed 3 | ALMs | its cycle cost against today's FP timing (RTL runs on the replay bench, area-cpu / R204) |
|---|---|---|---|---|---|
| eight stages (ppc_fpu_sfn2, Q0 = 1), no early forward | +1.289 / +1.166 | +1.254 / +0.952 | +0.575 / +0.226 | 1,123-1,126 | +3.96 % / +3.73 % |
| **seven stages (ppc_fpu_sfn2, Q0 = 0), no early forward** | **+0.749 / +0.623** | **+0.692 / +0.313** | **+0.479 / +0.125** | 1,127 | +2.43 % / +2.14 % |
| six stages (today's ppc_fpu_sfma; the harness has no early forward) | -0.590 / -0.724 | -0.755 / -1.089 | -0.976 / -0.737 | 1,191-1,202 | 0 with its early forward (it is today's unit); +0.84 % / +0.61 % without |

- **At 135 the seven-stage form closes alone on all three seeds** (R202 had it missing 140). That takes back 1.5 % of the
  eight-stage unit's cost with no new logic: the input register stage (Q0) is not needed at this clock.
- Today's six-stage unit does not close at 135: it fails on three of its stages, not one (the multiply from R1,
  -0.59; S4's select and counts, -0.98; S5, -0.59), by 0.6 to 1.1 ns. Bringing it to 135 is a rework of the unit, not a
  form on one stage.
- **What "zero cycles against today's FP timing" would need.** Today's timing is six stages with the early forward: a
  dependent issues five cycles after its producer. The early forward overlaps one stage only (the consumer's first
  stage runs beside the producer's rounding and takes the significand as that stage ends); it cannot overlap two,
  because two stages before the end the result is not normalised. So:
  - seven stages with an early forward: a dependent at six. By the runs on file that is the six-stage unit without
    its forward: **+0.84 % / +0.61 %**. Not zero.
  - zero needs a six-stage unit that closes at 135 (the rework above) with its forward, or a forward into the seven-stage
    unit's second stage, which nothing on file shows is possible.
  I have not built the early forward on ppc_fpu_sfn2; it is the unit's S1 run for both rounding carries and a select
  in front of its operands (ppc_fpu_sfma has the form under EF), and its proof is the FPU bench with the miter and
  the replay run. As it stands the honest figure for step 1 is: +2.43 % / +2.14 % now (seven stages), +0.84 % / +0.61 %
  with the forward built, zero not reachable from what is measured.

**The first gate fits at 135, with the FP islands** (`wt/pZ65frc`: `wt/pZ65fr` with the 135 MHz PLL of section 154,
the rest relaxed, the 6.667 bar in the fitter; `fits/probeG135f_s1..3`):

| | seed 1 | seed 2 | seed 3 |
|---|---|---|---|
| the prototype with the islands, setup slow 100 / -40 | -1.205 / -1.428 | -1.049 / -1.046 | -0.934 / -0.806 |
| the integer pipeline's own worst (slow 100) | -1.205: f2_w -> d.cls, **11 LUTs** | -1.049: f2_w -> d.g_add, 11 LUTs | -0.934: fs_x -> op_xb, 2 LUTs with 6.0 ns of routing |
| the FP islands' own worst | +0.495 | -0.418 (the single unit's S5) | (not the worst) |
| hold, worst corner | +0.098 | +0.087 | +0.013 |

- **These are worse than the same design at 140 (-0.51 / -0.82 / -0.84), and the reason is the synthesis, not the
  placement**: the predecode (f2_w -> d.cls / d.il2 / d.sprd / d.spw / d.g_add) is eleven LUTs deep in this build, five
  in the 140 builds and in section 154's 135 build of v65 without the islands. The timing-driven synthesis reads the
  clock; at 7.407 ns with 3,400 ALM more in the hierarchy it let the decode go deep. The fitter-only bar comes too
  late for that. A fit at 135 is not the 140 fit with 0.265 ns added.
- The remedy under test: the bar while synthesis runs as well (`wt/pZ65frc2`: the same two set_max_delay lines when
  the executable is quartus_map), seeds 1-3 (`fits/probeG135m_s*`), beside v65 without the islands at 135 with the
  rest relaxed (`wt/pZ65c`, `fits/probeG135_s*`). Section 170 when they are read.

## 170. The gate at 135: v65 passes on seed 2; with the FP islands the integer half is 0.21 short on its best seed (2026-12-01)

All in the chip, rest relaxed, the CPU's paths signed off at 135 MHz (7.407 ns), the fitter's bar 6.667 ns; the PLL as
section 154 (the VCO at 810 MHz).

**v65 without the FP side** (`wt/pZ65c`; `fits/probeG135_s1..3`; the bar in the fitter only):

| seed | setup slow 100 / -40 (failing) | 100th / 300th worst | hold slow 100 / slow -40 / fast 100 / fast -40 | ALM |
|---|---|---|---|---|
| 1 | -0.360 (3) / -0.394 (3) | +0.449 / +0.631 | +0.311 / +0.250 / +0.177 / +0.127 | 5,231 |
| **2** | **+0.069 (0) / +0.231 (0)** | +0.725 / +0.876 | +0.299 / +0.278 / +0.137 / **+0.106** | 5,201 |
| 3 | -0.348 (16) / -0.313 (17) | +0.376 / +0.765 | +0.336 / +0.291 / +0.178 / +0.129 | 5,246 |

**v65 passes G3 as decided on 2026-12-01 (evening): seed 2 closes at 135 with +0.07 / +0.23 and hold +0.106.** Seeds 1
and 3 miss by 0.35-0.39 (op_xb -> crl_q, six LUTs; exc_q -> imu_q). With section 154's full-chip reading (nothing
relaxed: -0.13 / +0.05 / -0.14) that is two fits of six at 135 that close for the integer half as it stands, both
on seed 2.

**v65 with the FP units as islands** (the double unit's 12-clock form, the reshaped eight-stage single unit;
`fits/probeG135f_s*` with the bar in the fitter only, `fits/probeG135m_s*` with it in synthesis too; slow 100 unless
said):

| | seed 1 | seed 2 | seed 3 |
|---|---|---|---|
| bar in the fitter only: the whole, slow 100 / -40 | -1.205 / -1.428 | -1.049 / -1.046 | -0.934 / -0.806 |
| ... the integer pipeline's own worst | -1.205 (the predecode, 11 LUTs) | -1.049 (the predecode, 11 LUTs) | -0.934 |
| **bar in synthesis too: the whole, slow 100 / -40** | -0.380 / -0.609 | -0.461 / -0.357 | -0.708 / -0.501 |
| **... the integer pipeline's own worst** | **-0.207** (run_q4 -> wb_dq4) | -0.461 (m2_v -> rp_on_q) | -0.708 (ex_v -> ex_crf_q) |
| ... its paths under 0 / under +0.5 | 7 / 103 | 13 / 102 | 26 / 313 |
| ... the FP islands' own worst | -0.380 (the single unit's last stage into the flags) | +0.245 | -0.241 (the single unit's S4) |
| hold, worst corner (bar in synthesis too) | +0.131 | +0.126 | +0.106 |

- **The margin asked for: with the FP side present and attached to nothing, the integer half at 135 is -0.21 on its
  best seed (-0.46, -0.71 on the others).** Against +0.07 without it on the best seed (not the same seed) that is
  about 0.3 ns of presence cost at 135, as at 140 (0.27 in the mean, 0.46 on the best seed).
- **The synthesis has to be held to the bar at 135.** With the bar in the fitter only, the timing-driven synthesis
  left the predecode eleven LUTs deep and the fits were 0.5 to 0.8 ns worse. With the same two set_max_delay lines
  also read by quartus_map the predecode is 7-8 LUTs (+0.57) and the readings above. From here the probe SDC applies
  the bar for both executables; the same will be needed in the real core's SDC at 135. (v65 without the islands,
  bar in the fitter only, has the predecode at 7 LUTs: the depth came with the larger hierarchy.)
- So at 135 the gate is met by the integer half alone, and not yet with the FP units beside it: 0.2 ns to find on
  the best seed before the FP issue's own logic is attached, which by section 163's slopes (0.14 to 0.40 ns a
  1,000 ALM of attached logic, about 1,900 ALM with groups D and F) asks for 0.3 to 0.75 more. **In hand needed at
  135 on the best seed before the FP side: about +0.6 to +1.0; v65 has +0.07.**

## 171. H1: the I-cache at 32 KiB as main's ISB = 1 (v73); passes G3 at 135 on seed 1 (2026-12-01)

`proto/ipipe73/ipipe.sv` is v65 with the first hole of section 168 closed: the I-cache has 256 sets of four ways, the
eighth index bit taken as main takes it (`rtl/cpu/ppc_icache.sv`, ISB = 1). No stage moved and nothing was removed.

- **What changed.** `idm` 2,048 words a way, `itm` and `imru` 256 entries; the fill carries its eighth bit (`fl_e`);
  every compare against the fill's set is eight bits wide; `tg_set` is eight bits (the D side uses the low seven).
  icbi writes its two sets on two consecutive cycles (`ic2_q` / `ic2_s`: the second set the cycle after the first, a
  fill holding it one cycle), as main's `ib2_q` does; the instruction itself takes no longer.
- **G1.** tb59 52 / 52, tb59k (TBK_UK, TBK_ISI) 52 / 52, wrong BTB targets 12 / 12, real mode 12 / 12, hashes 12 / 12,
  tb59k real 16 / 16, D-eviction 16 / 16, I-eviction 16 / 16 (`logs/full73b.out`, file md5 369fc06c). Planted faults,
  each failing 16 of 16: ISB_BREAK (the read index without its eighth bit), IC2_BREAK (the second set never written),
  ICB_BREAK, MDC_BREAK. The second-set writes are covered: 7,040 to 64,567 a run in the stress runs.
- **Two wrong turns in the checks, both mine.** The first form of the second-set check read the set a fixed number of
  edges after the first write; a fill or the bench's own tag write can land there in between, so it failed 2 of 52 and
  2 of 16 runs on a correct design. The second form checked only the edge after each write, and with it IC2_BREAK
  failed 0 of 16: the bench's golden compare does not see a missed invalidation, so the fault is caught by the
  assertions only. The form kept has both: the edge after every write of all four ways the set's four tags are invalid,
  and a first-set write owes the matching second-set write within three cycles whatever `ic2_q` says.
- **Cycles.** The latency loops are equal to v65's, pattern by pattern, under the same bench (`logs/lat73_v73.txt`,
  `lat73_v65t.txt`): the hit path and the miss path have not moved. The random runs' totals are not a measure (+0.3 %,
  -7.1 %, +17.9 %, +13.2 %, +10.3 %, +3.5 % by part): a different miss moves the interrupts, the runs take different
  paths (4,609 faults against 856 on the same seed), and 54 of 154 runs are cycle-equal. The gain on the games is the
  study's figure (+11 to +16 % / +1.4 % taken back); I have not re-measured it, my trace pricing has no I-cache in it.
- **Area.** Map 5,493 ALM (v65 5,476: +17). M10K in the chip 433 against 417 (+16 blocks, +174,080 bits): 78 % of 553
  in the probe; the finished core's M10K count is a study-level number (rule 16) and these 16 go on it.
- **Alone, six seeds at 6.25 ns** (`fits/a73_s1..6`): 134.0, 133.2, 132.3, 141.3, 139.5, 128.6 MHz; mean 134.8 (v65
  137.6; one fit's sd is 3 to 5 MHz, so the 2.8 is within one sd of a single fit and about 1.5 sd of the mean).
- **G3 at 135** (`wt/pZ73c`, `fits/probeG73_s1..3`; rest relaxed, the bar 6.667 ns in the fitter and in synthesis):

  | seed | slow 100 | slow -40 | failing | hold | ALM |
  |---|---|---|---|---|---|
  | 1 | **+0.029** | **+0.016** | 0 / 0 | +0.128 | 5,279 |
  | 2 | -0.263 | -0.289 | 1 / 1 | +0.127 | 5,304 |
  | 3 | -0.118 | -0.071 | 4 / 3 | +0.082 | 5,275 |

  **Passes on seed 1.** v65's row (170) had the bar in the fitter only, so the two rows are not like for like: v65
  +0.069 / +0.231 on seed 2, -0.36 and -0.35 on the others. The margin on the passing seed is thinner (+0.016 against
  +0.069); the other two seeds are better. The full chip at 135 with nothing relaxed was not run for v73.
- **Next:** H2 (return stack), then H3, on v73.

## 172. H2: the return stack (v74, then v78); it does not pass G3 at 135 on seeds 1-3 (2026-12-01)

`proto/ipipe78/ipipe.sv` is v73 with the second hole of section 168 closed. No stage moved, nothing removed.

- **What it is.** Eight entries of 30 bits in an MLAB (`rsm`), a pointer in fetch (`f_sp`). A branch with LK pushes the
  address after it; a bclr that is always taken pops and is sent to the popped address from F2 through the redirect
  register a predicted-taken branch already uses (two bubbles, not EX's redirect); bclrl does both in place. The
  predecode's four direction bits carry it in the pair b and bc never use together (1100 a return, 1110 any other
  bclr / bcctr, read only with LK). EX checks the address against LR (`ex_miss`): a wrong one is a redirect to LR, as
  an unpredicted return's was. The BTB gets no entry for a return and loses one that turned a return. The pointer is
  restored on a flush from a copy kept at EX (`e_sp`, an EX redirect) or at commit (`c_sp`, an exception); the
  entries are not repaired. Conditional bclr and bcctr stay unpredicted (the study's counts: 783 / 834 taken bcctr).
- **Two forms before this one.**
  - v74 worked the stack from F2's word. In the chip at 135 (`fits/probeG74_s1..3`): -0.363 / -0.318 (one path: the
    I-cache's tag compare -> f2_bad -> the pointer), -0.517 / -0.405, -0.118 / -0.069. Not carried.
  - v76 worked it from F3's registers (the uop one stage on: `d.lk`, `d.blr && d.pred`, `d.imm`). The latency bench's
    nested loop went from v74's 18 cycles to 22: a return in F2 right behind a call in F3 (a call the BTB turned,
    into a routine that starts with blr) read the stack before the push. v78 takes that address from F3's own
    register (`rs_rd`); its loops are v74's again. v76's fits were stopped unread.
- **G1** (`logs/full78.out`, `logs/rerun78.out`; the bench now has call / return blocks and store-then-load blocks,
  `proto/ipipe75/tb75.cpp`, `tb75k.cpp`, compiled with TB74R): tb 52 / 52, tbk 52 / 52, wrong BTB targets 12, real 12,
  hashes 12, tbk real 16, D- and I-eviction 16 + 16. In tb's 52 runs: 159,579 returns sent to the right address,
  85,939 to a wrong one (LR moved before the return, the far jumps through LR), 18,206 taken bclr / bcctr not
  predicted. Planted: RSC_BREAK (the address not checked against LR) fails 13 of 16, RST_BREAK (a wrong return sent to
  the next word) 10 of 16; ISB, IC2, MDC as before 16 of 16.
  - A fault of my bench, not of the design: the first store-then-load block could make a word store to an odd
    address. The model masks an unaligned address and the prototype has no misaligned split yet (group F), so two
    runs of 52 failed on DAR. The generator was corrected and the two parts run again.
- **Cycles** (`logs/lat75_v74.txt`, `lat75_v78.txt`: 43 loops): the 34 old loops and the store-then-load loops are
  equal to v73's; a leaf call and return 17 -> 14 cycles, a call inside a call 25 -> 18, one routine called twice
  26 -> 20: three cycles a predicted return. The games' figure is the study's count (-3.0 % / -1.9 %); not re-measured,
  the prototype has no bus port for the replay bench (it fetches from a 2,048-word stand-in), and the same holds for
  H1's figure.
- **Area.** Map 5,553 ALM (v73 5,493: +60). No M10K (433 as v73).
- **Alone** (v74's form, six seeds at 6.25 ns): 135.8, 142.5, 133.0, 134.2, 132.7, 130.7; mean 134.8 (v73 134.8).
- **G3 at 135** (`wt/pZ78c`, `fits/probeG78_s1..3`; rest relaxed, the bar in the fitter and in synthesis):

  | seed | slow 100 | slow -40 | failing | hold | worst path |
  |---|---|---|---|---|---|
  | 1 | -0.167 | -0.180 | 13 / 6 | +0.119 | ht_s -> op_s, the file -> op_y |
  | 2 | **+0.084** | **-0.059** | 0 / 1 | +0.133 | op_xa -> lk_pw (one path) |
  | 3 | -0.668 | -0.458 | 13 / 11 | +0.075 | run_ah -> hr_b |

  **Does not pass**: 0.059 ns short on its best seed, one path at -40. None of the failing paths is the stack's; they
  are the operand side and the hold, the families of sections 153 and 160. v73 passed with +0.016 in hand: the
  integer half stands on the line at 135 and sixty more ALMs move the seeds.

## 173. The single FP unit: seven stages with the early forward, on paper and as built (`proto/fpef`; 2026-12-01)

Decided 2026-12-01 (late): the seven-stage form of the reshaped unit with an early forward; the +0.84 % / +0.61 % left
against today's FP timing is accepted. Sections 169 and 170 have what was measured before.

**Where the cycle is.** Seven stages alone at 135 (`proto/fits/sfn2ls7_135_s1..3/worst.txt`), worst slack by the register
a path ends in: R1 +0.56 to +0.89, R2 +0.82 to +1.08, R3 +0.59 to +0.75, R4 +0.93 to +1.06, R5 +0.67 or better, S6 +0.48
(its tiny test, seed 3), the output +0.72 to +0.80. Every stage is 6.3 to 6.9 ns of the 7.407: no stage is short, so
nothing of S7 can be put in front of a consumer's S1 as it stands. A plain select of the output into the operands is
S7 and S1 in one cycle: about 12 LUTs and two carry chains. Not built.

**The design** (the form `ppc_fpu_sfma` has under EF, R117, moved to this unit's stages):
- The forward overlaps one stage: the consumer's S1 runs in the cycle the producer is in S7. A dependent issues six
  cycles behind its producer (LS - 1); any other reader takes the output register at seven.
- What shares that cycle: S7 itself (unchanged), and S1 twice.
  - S6 keeps in R6, for the consumer, the result's sign, its exponent field for both outcomes of S7's rounding carry
    (kc = c1 or c2), and the two fraction facts a class needs when the exponent is all ones (bit 22, not zero). This is
    S7's own order of cases worked a stage early: the candidates (kb + j - lz), the overflow and tiny tests and d are
    all made from R5's registers in S6. With d >= 24 "carry 0" is exactly "not rounded up", so the zero result needs
    no look at the increment. Levels added to S6: the 11-bit candidate add or the lz compares (they exist), then
    three levels of select. S6 had +0.48 or better.
  - S1 runs for carry 0 and carry 1 from R6's registers (one 2:1 an operand in front of it: the mark), and the carry
    chooses R1 at the end. kc is three levels from R6 (the kept-ones tree and the increment). One 2:1 added to S1.
  - The fraction's own places in R1 take S7's result as it forms: the multiplier's input registers and a NaN's payload
    directly; the addend through the pre-shift's 4:1 (its two select bits are that version's). One level behind S7's
    result for the addend, none for the others.
  - frB's trailing zeros (S2's sticky) cannot wait for the rounding add and a count behind it: rounded up, the count
    is the kept ones from the rounding place (the masked bits below it count); not rounded up, the kept bits' own
    zeros; both are counts on R6's registers, chosen by the increment. An overflow to the largest number has none.
- Valid for a producer issued with OE = UE = 0 (its result is then one value), as today's unit's.
- What it does not do: forward into S2. Two stages before the end the result is not normalised.

**As built**: `proto/fpef/ppc_fpu_sfn3.sv` (ppc_fpu_sfn2 with a parameter EF; Q0 = 0 and PL = 1 with it; in_sel, one
bit an operand). EF = 0 is ppc_fpu_sfn2. Checks in the unit: R6's sign and exponent for the carry that happens against
S7's result every clock; the fraction facts; the trailing-zero count where a sticky can read it; an S7 operand only
with S7 full and its producer without OE / UE. Planted: EFK_BREAK (the carry's version never chosen), EFT_BREAK (the
rounded-up count not taken).

## 174. H3: the store log's merge in one cycle (v79, v80); six seeds of v80 at 135, none passes (2026-12-01)

`proto/ipipe80/ipipe.sv` is v78 with the third hole of section 168 closed.

- **What changed.** A load found behind a logged store held the pipeline two cycles: S_FM1 chose the hitting way's word
  and each byte's source from WB's copies, S_FM2 merged. Now the word and the byte sources are chosen as the load
  leaves M2, in S_RUN: from M2's own four words, hit and address, against the three logged stores and the store in
  WB, which is the log's entry 0 after that edge if it leaves. S_FM1 is not entered; S_FM2 is as it was. The hold is
  one cycle. Not zero: zero puts the merge on M2's load word into the operands (the study's own remark).
  - v79 made the log's next state first and compared after it: wb_v -> st_go -> the next state -> the compare ->
    fb_sel was -0.088 in its seed 1. v80 compares each of the four stores from registers and joins "the store leaves"
    last.
- **G1** (`logs/full80.out`): tb 52 / 52, tbk 52 / 52, wrong BTB targets 12, real 12, hashes 12, tbk real 16, D- and
  I-eviction 16 + 16; 180,597 merges in tb's 52 runs (the bench's store-then-load blocks: a word, half or byte store,
  one store in three followed by a second to the same word, the load of a word, half or byte zero to two places
  behind). The merge and the word are also checked every time against WB's copies (two assertions). Planted:
  FMS_BREAK (the store leaving WB not seen) 15 of 16, FBS_BREAK (the lanes not looked at) 14, RAW_BREAK (way 0's word
  always) 10; RSC 11, RST 8, ISB / IC2 / MDC 16.
  - The first bench had too few adjacent pairs: FMS_BREAK failed 5 of 16. The blocks were made one in five of the
    program's blocks, two in three with the load right behind the store.
- **Cycles** (`logs/lat75_v80.txt`): the 37 other loops equal to v78's; the six store-then-load loops one cycle shorter
  each (11 -> 10; with a use of the loaded value 13 -> 12). The study's price for the two-cycle hold is +0.87 % /
  +0.95 %; half of it comes back (-0.44 % / -0.48 %, its figure, not re-measured).
- **Area.** Map: see the gate row (v78 5,553).
- **G3 at 135** (`wt/pZ80c`, `fits/probeG80_s1..6`; rest relaxed, the bar in the fitter and synthesis; six seeds because
  a build is taken from whichever seed closes):

  | seed | slow 100 | slow -40 | failing | hold | worst path |
  |---|---|---|---|---|---|
  | 1 | -0.331 | -0.331 | 9 / 9 | +0.093 | op_yb -> crl_q |
  | 2 | -0.370 | -0.283 | 27 / 18 | +0.118 | the divider's d_q -> d_rz |
  | 3 | -0.331 | -0.253 | 8 / 2 | +0.111 | op_x -> op_xb |
  | 4 | -0.411 | -0.380 | 31 / 25 | +0.110 | ex_v -> exq_b; lr_q -> redir_tgt_q (-0.362, eleven bits) |
  | 5 | -0.224 | -0.137 | 3 / 4 | +0.094 | m1_rf -> crl2_q |
  | 6 | -0.330 | -0.214 | 29 / 21 | +0.128 | wb.sz -> wb_dq4; wb_ea -> rpl_ea_q |

  **None passes; the best is 0.224 short.** Hold is positive on all six (v79's seed 2 read -0.049: that fit is not a
  build). v79 on seeds 1-3: -0.182 / -0.068, -0.500 / -0.311, -0.079 / +0.017.
  - Seed 4's second family is H2's own: LR against the stack's address sat in front of the redirect address
    register's enable. v81 loads that register whenever EX is live (it is read only the cycle after a miss).
- **The trend.** Best seed of three: v73 +0.016, v78 -0.059, v79 -0.079, v80 -0.224 (of six). Each hole closed costs a
  tenth of a nanosecond or so on a design that had none to give.

## 175. Where margin would come from at 135: the failing paths of fifteen fits by family (desk, 2026-12-01)

`tools/fam135.py` over `fits/probeG73_s1..3`, `probeG78_s1..3`, `probeG79_s1..3`, `probeG80_s1..6` (one passes): every
failing path at either slow corner put in one of six families; for each fit its worst family and what the fit would
read with that family gone (the worst of the others).

```

A into the operand registers         fails in  8 fits, the worst family in 2 (mean gain if gone -0.090), worst -0.331
B operand registers into EX / M1     fails in  9 fits, the worst family in 4 (mean gain if gone -0.114), worst -0.331
C the hold and the flush             fails in  7 fits, the worst family in 2 (mean gain if gone -0.308), worst -0.668
D fetch and predecode                fails in  6 fits, the worst family in 2 (mean gain if gone -0.086), worst -0.273
E multiply / divide                  fails in  3 fits, the worst family in 2 (mean gain if gone -0.111), worst -0.500
F the rest (M2 / WB)                 fails in  8 fits, the worst family in 2 (mean gain if gone -0.080), worst -0.362
```

- **No family carries the miss.** Fourteen failing fits; the worst family is the operand side in six (A into the
  operand registers two, B out of them into EX's and M1's registers four), the hold and the flush in two, fetch in two,
  the multiply / divide in two, M2 / WB in two. With the worst family gone a fit gains 0.08 to 0.11 ns in the mean and
  then fails on the next one. The floor is flat to a tenth of a nanosecond across the whole pipeline, which is what a
  timing-driven fit of a design at its limit looks like.
- **The one family that is worth more than a tenth when it is the worst: the hold and the flush** (C: run_ah ->
  hr_a / hr_b / h.imm, ex_v -> exq_b, m2.st / msr_q / lr_q -> flq). Two fits, -0.668 -> -0.101 and -0.411 -> -0.362; it
  fails in seven of the fourteen. It is also the cheapest to touch: the hold already has copies by bank (v62), and a
  further copy for the head's read registers (hr_a, hr_b, h.imm: about 100 registers) is one register and no logic,
  under 10 ALM. flq's inputs are the miss tests of EX and M2; v81's change takes LR's compare off the address register
  but not off flq.
- **The operand side (A and B) is the family that fails most often (in 12 of 14) and is never far down**, but it is
  the one already worked hardest (sections 147-163: seven register groups, coded selects, the hold copies; the
  selects a cycle ahead do not fit the LUT). B's repeating sinks are crl_q / cr_q / crl2_q (the CR logicals' and the
  record forms' bits from op_xb / op_yb / m1_rr / m1_rf: five fits) and lk_pv / lk_pw / lk_ue / lk_any (the lookup's
  registers from op_xa / op_xb: four fits). A copy of the operand bits those two sinks read (CR: the low bits of
  op_yb; the lookup: op_xa's page bits) is 20 to 40 registers each, 15 to 30 ALM, and by section 160's hop table a
  hop saved is 0.3 to 0.5 ns on those paths. Of everything on the operand side this is the most margin for the area.
- **Fetch** (D: qn -> imu_q / il_pg, exc_q -> imu_q, the RAM -> f2_k): 0.08 to 0.27. The MRU's early read (imu_q) takes
  the fetch enable and the flush in its address; a kept copy of its address select is a few ALM.
- **Multiply / divide** (E): seed noise on a block that is otherwise clear (section 151: a cycle there gains nothing).
- **What this says about order.** Ranked by margin for area: (1) the hold's copy for the head's registers, under 10 ALM,
  takes the largest single miss away where it occurs; (2) copies for the CR and the lookup sinks, 30 to 60 ALM, the
  most frequent family; (3) imu_q's address, a few ALM. All three together are a guess of 0.1 to 0.2 ns on the mean
  seed, which is the size of the miss on v78 and v79 and less than v80's. None of it is measured; each is one form
  and three seeds.


## 176. H2 and H3 each: the frame gain against the clock it costs (desk, 2026-12-01)

Asked: if the clock has to come down for them, is each worth keeping. Speed is clock times work per cycle, so a hole
closed is worth keeping when the cycles it takes back (in % of the busy frame) exceed the clock it costs (in % of the
period, 7.407 ns at 135: 0.1 ns is 1.35 %).

| | cycles taken back, Daytona 2 / Sega Rally 2 | where the figure is from | slack lost, slow 100, seeds 1-3: best seed; mean | as % of the period | net at that cost |
|---|---|---|---|---|---|
| H1, the 32 KiB I-cache (v65 -> v73) | 11 to 16 % / 1.4 % | the study's cache model on the retired pcs | none (v65 +0.069; v73 +0.029; the bar was in synthesis for v73 only) | 0 | +11 to +16 % / +1.4 % |
| H2, the return stack (v73 -> v78) | 3.0 % / 1.9 % | the study's count, calibrated on two RTL runs | 0.075 ns (+0.016 -> -0.059, worst corner); 0.13 ns (-0.117 -> -0.250) | 1.0 %; 1.8 % | +2.0 to +1.2 % / +0.9 to +0.1 % |
| H3, the merge in one cycle (v78 -> v79; -> v80) | 0.44 % / 0.48 % | the study's count (a floor) | v79: 0.02 ns best, 0.00 mean; v80: 0.27 ns best of three, 0.09 mean (0.17 best of six against v78's best of three) | 0 to 0.3 %; 1.3 to 3.7 % | +0.4 % at best; -0.9 to -3.2 % at v80's readings |

- **H1 is free and is the largest.** It stays whatever the clock.
- **H2 pays for itself.** At the tenth of a nanosecond it reads as costing, it returns two to three times that on
  Daytona 2 and about breaks even to +0.9 % on Sega Rally 2. At a lower clock it is still worth keeping: its gain is
  in cycles and does not shrink with the clock.
- **H3 does not pay for a tenth of a nanosecond.** 0.44 % / 0.48 % against 1.35 % of clock. It is worth keeping only
  if it is free, and whether it is free is inside the seed noise: v79 read level with v78, v80 (the same logic with
  the compare reshaped, meant to be easier) read 0.1 to 0.27 worse. One design's three seeds spread 0.75 ns here
  (v78: +0.084 to -0.668), so a difference of a tenth between two designs on three seeds each is not a measurement.
  If margin is short, H3 is the first to go: it comes out by a define (FM2C in v79 / v80 restores the two-cycle
  merge) and takes its 17 ALM with it.
- **What these figures are not.** None of the three gains is an RTL run of the prototype on the games (it has no
  bus port). The clock costs are differences of best seeds, three seeds a design. The ranking (H1, then H2, H3 last)
  does not depend on either caveat; the size of H3's cost does.

## 177. v81 (the redirect's address out from behind the miss) and v82 (the three margin items); v82 passes G3 at 135 on seed 1 (2026-12-01)

**v81** = v80 with `redir_tgt_q` loaded whenever EX is live, not only on a miss (it is read the cycle after a miss, and
EX is not live then): LR's compare with the stack's address no longer enables thirty address bits; it still sets the
flush. Bench whole (`logs/full81.out`: every part passing; planted RTG_BREAK, a wrong return's address not loaded, 11
of 16; the other eight as v80); latency loops equal to v80's. In the chip at 135 (`fits/probeG81_s1..3`): -0.364,
-0.740 / -0.853, -0.340 / -0.420; hold +0.119 or better. Worse than v80's three seeds by the reading, on other
families (the hold; M2 / WB): seed noise, not this change, but no gain shown either.

**v82** = v81 with section 175's three items (`proto/ipipe82/ipipe.sv`):
1. **A second copy of the head's hold** (`run_ai`, its own LUT `rn_i`, and the issue made from it, `issue_ek`) for two
   of the head's four load codes (hl0, hl1: the low half of the head and hr_a, hr_b). One register, one LUT.
2. **A fifth operand group** (`op_xc`, `op_yc`, loaded by a kept copy of the rotator group's 4:1) for the compare
   (c_eq, c_lt, c_gt) and the micro-TLB's page test (uhb, samepg). This is not the 30 to 60 ALM of section 175: the
   compare reads all 32 bits of both operands and the page test the top 20, so it is one whole copy, 64 registers
   behind 64 4:1 selects.
3. **The MRU's early read by its own kept address select** (`im_rm`, with the redirect's go made again from the
   registers, `fr_gm`).
- **G1** (`logs/full82.out`): tb 52 / 52, tbk 52 / 52, wrong BTB targets 12, real 12, hashes 12, tbk real 16, D- and
  I-eviction 16 + 16. Planted: RAI_BREAK (the second issue without the hold) 16 of 16, NXC_BREAK (a low bit turned on
  the compare's copy) 16, IRM_BREAK (the redirect's set not taken by the MRU's read) 16; the eight carried 8 to 16.
  Assertions: the ten copies of the hold equal; the compare's group equal to the rotator's; the MRU read a cycle
  early equal to the array (v62's). Latency: all 43 loops equal to v80's.
- **G3 at 135** (`wt/pZ82c`, `fits/probeG82_s1..3`; rest relaxed, the bar in the fitter and synthesis):

  | seed | slow 100 | slow -40 | failing | hold | worst family |
  |---|---|---|---|---|---|
  | 1 | **+0.114** | **+0.206** | 0 / 0 | +0.140 | - |
  | 2 | -0.676 | -0.688 | 9 / 9 | +0.083 | the CR's read into EX: ex_v -> exq_b (one path), then ex_v -> ex_crf_q -0.302 |
  | 3 | -0.255 | -0.280 | 3 / 5 | +0.105 | M2 / WB (-0.280), then the operand registers (-0.017) |

  **Passes on seed 1**, with the most in hand of any version at 135 (v65 +0.069, v73 +0.016). It carries H1, H2 and
  H3.
- **What the three items did, as far as three seeds say.** Seed 3 has one family left where v80's had three or more;
  the operand side is nearly clear on it (-0.017). Seed 2 fails on the hold and the flush by 0.69 all the same: but
  not on the head's registers: it is one path, ex_v -> exq_b (the CR bit a CR logical reads, taken from the forwarded CR as the head
  leaves for EX; v80's seed 4 had it at -0.411), then ex_v -> ex_crf_q beside it. My family table put these under
  "the hold and the flush" by the register's name; they are the CR's forward. No item touched them. So: the gate is
  passed; the head's hold no longer shows; the CR's read into EX is the next single path.
- **Area.** Map 5,625 ALM: +55 over v80 (5,570), of which the fifth operand group is nearly all; +132 over v73 for H2,
  H3 and the margin items together. In the chip 5,449 to 5,458. M10K 433, as v73.

## 178. The single FP unit with the early forward: four forms alone, and as an island in the chip (2026-12-01)

Section 173 has the design. `proto/fpef/ppc_fpu_sfn3.sv` is the fourth form; the first three are kept beside it
(`ppc_fpu_sfn3_a.sv`, `_b.sv`, `_c.sv`).

**Proof** (`proto/fpef/miter_ef.sv`, `main_ef.cpp`, `tools/mef.sh`): the unit against the reshaped eight-stage unit
(`ppc_fpu_sfn2`, Q0 = 1). An operand marked for the forward is, for the seven-stage unit, the result its S7 forms in
that cycle; the eight-stage unit is given that value as a plain operand; the seven-stage unit's valid, tag, value and
every flag, a clock later, against the eight-stage unit's, every clock. Operands of every single-format kind (zero,
infinity, NaN, the denormal range, near overflow, near the tiny boundary, near-cancelling, all-zero and all-one
fractions), all seven ops, every rounding mode, the control bits random one op in four. Six seeds of 4,000,000
cycles for each form: 24 M cycles, 21.0 M results, 7.46 M ops with a forwarded operand (4.25 M of them frB, 1.55 M
with two or three), **0 mismatches**, for each of the four forms. Planted (fourth form): EFK_BREAK (the carry's
version never chosen) 3,700 to 3,900 mismatches a seed; EFT_BREAK (the rounded-up trailing-zero count not taken)
stopped by the unit's own check on every seed. **Latency**: a forwarded operand is taken in the producer's seventh
cycle, so a dependent issues six cycles behind its producer; any other reader takes the output register at seven.

**Alone at 135** (`proto/fits/sfn3ef_135_s*`, `sfn3efb_*`, `sfn3efc_*`, `sfn3efd_*`; every input and output behind a
register; setup slow 100 / slow -40):

| form | seed 1 | seed 2 | seed 3 | ALMs |
|---|---|---|---|---|
| seven stages, no forward (169) | +0.749 / +0.623 | +0.692 / +0.313 | +0.479 / +0.125 | 1,127 |
| 1: the carry chooses R1 at the end of S1 | -0.330 / -0.661 | -0.656 / -0.553 | -0.214 / -0.614 | 1,382-1,392 |
| 2: only the amount's top bits chosen in S2 | -0.422 / -0.710 | -0.095 / -0.332 | -0.758 / -0.858 | 1,383-1,386 |
| 3: all of R1 kept twice, S2 chooses (today's unit's way) | -0.070 / -0.470 | **+0.698 / +0.644** | -0.123 / -0.088 | 1,597-1,601 |
| 4: only the fields the carry can change kept twice | -0.222 / -0.578 | -0.107 / -0.354 | +0.124 / -0.177 | 1,515-1,522 |

- The third form closes on one seed of three; the fourth, 80 ALM smaller, on none (0.18 short at -40 on its best).
  The misses are one to three paths: the forward's mark or the kept exponent through S1's 3:2 and add (the level
  the operand select adds in front of S1; the seven-stage unit without the forward had 0.56 to 0.89 there).
- The forward costs 390 to 470 ALM on the unit (S1 twice, the kept fields, two counts, R6's fields).

**As an island beside v80 in the chip at 135** (`wt/pZ80f`, `fits/probeG80g_s1..3`: v80, the double unit's 12-clock
island as in section 170, and the fourth form with its marks from the shift register; the islands fitted at the
clock, the pipeline under the bar in the fitter and synthesis). A first set of fits stopped in synthesis: my
generator had put the islands in the wrong module of the file.

| | seed 1 | seed 2 | seed 3 |
|---|---|---|---|
| the whole, slow 100 / -40 | -1.135 / -1.235 | -1.147 / -1.141 | -1.189 / -1.373 |
| the single unit's own worst | -1.135 | -1.147 | -1.189 |
| the integer pipeline's own worst | -0.095 | -0.471 | -0.302 |
| hold | +0.105 | +0.105 | +0.116 |

- **The unit does not close in the chip: 1.1 to 1.2 ns short**, and not on one family. By the register a path ends in
  (`probe_worst.txt`, slow 100, seeds 1 / 2 / 3):
  - the forwarded fraction's sinks, which the alone fits passed: the addend's pre-shift (R1's bq, both versions) -1.14 /
    -1.15 / -1.19; the multiplier's inputs -0.76 / -1.04 / -0.58; the addend -0.65 / -0.82 / -0.53; a NaN's payload
    -0.86 on seed 2. These are R6 -> S7's result -> the fraction -> R1: S7 whole in front of R1's registers, seven or
    eight levels to bq (one level behind the result, as section 173 named it), and six to the plain registers.
  - S7 itself into the output register -0.69 / -0.29 / (passes); the amount's top bits -0.61 / -0.46 / -0.89; R6's
    kept exponent -0.22 / -0.34 / -0.42 (the fields S6 now makes for the consumer).
  - stages the forward does not touch: S2's alignment -0.31 / - / -0.44, S4 -0.52 / - / -0.32. The reshaped unit
    without the forward was itself -0.38 / +0.25 / -0.24 as an island beside v65 (170): in the chip this unit is a few
    tenths short before the forward is added.
  - the double unit's island beside it: -0.31 / -0.46 / +0.05 (170: its own worst was not the islands' worst).
- **The pipeline is not hurt by the islands**: its own worst beside them (-0.095, -0.471, -0.302) is level with v80
  without them (-0.331, -0.370, -0.331).
- **What it would take** (not built): the forwarded fraction must not be S7's finished result. The rounding add's two
  outcomes are known a stage early in all but the increment (not rounded up: the kept bits; rounded up: the kept bits
  plus one at the place), so S6 can keep both sums in R6 and S7's part of the forward is one select by the increment
  and the special cases, two levels in front of R1's registers where there are now six to eight. That is an adder and
  about 50 registers more in S6, and S6's own exponent fields are already 0.2 to 0.4 short in the chip. With that
  and the unit's standing few tenths, I do not expect the seven-stage unit with the forward to close at 135 in the
  chip without more of the unit's stages being reworked; the alone fits (one seed of three, third form) flatter it.
- **The frame cost is not measured.** +0.84 % / +0.61 % is the run on file of today's six-stage unit without its
  forward: the same distance for a dependent, but every other reader of a single result a cycle earlier than here. A
  run needs this unit in the core with the core's own FP issue (its forward is switched off where SFN is set:
  `FEFE = ... && !SFN` in ppc_core.sv) on the replay bench. Until then it is a model figure, and an optimistic one.

## 179. The single FP unit's options side by side: in-chip slack at 135 and cycle cost (desk, 2026-12-01)

Only island fits on file are used for the in-chip column (the unit beside the integer prototype in the whole chip,
rest relaxed, the unit fitted at the 7.407 ns clock; slow 100, the unit's own worst path, from each fit's
`probe_worst.txt`). Where an option has not been run as an island at 135, the cell says so.

| option | in the chip at 135, the unit's own worst, seeds 1 / 2 / 3 | alone at 135, seeds 1 / 2 / 3 (slow 100 / -40) | cycle cost against today's FP timing, Daytona 2 / Sega Rally 2 | ALMs alone |
|---|---|---|---|---|
| the reshaped eight stages (`ppc_fpu_sfn2`, Q0 = 1), no forward | beside v65: -0.380 / **+0.245** / -0.241 (the bar in synthesis too, `fits/probeG135m_s*`); **+0.495** / -0.418 / -0.102 (the bar in the fitter only, `probeG135f_s*`). Closes on one seed of three in each set | +1.289 / +1.166, +1.254 / +0.952, +0.575 / +0.226 | +3.96 % / +3.73 % (RTL runs on the replay bench, on file) | 1,123-1,126 |
| seven stages (`ppc_fpu_sfn2`, Q0 = 0), no forward | beside v82: -0.174 / -0.008 / **+0.183** (the bar in synthesis too, `fits/probeG82h_s*`, tree `wt/pZ82g`; run 2026-12-02). Closes on one seed of three; three paths, one path, none failing | +0.749 / +0.623, +0.692 / +0.313, +0.479 / +0.125 | +2.43 % / +2.14 % (RTL runs, on file) | 1,127 |
| seven stages with the forward as built (`ppc_fpu_sfn3`, fourth form) | beside v80: -1.135 / -1.147 / -1.189 (`fits/probeG80g_s*`). Closes on none | -0.222 / -0.578, -0.107 / -0.354, +0.124 / -0.177 (third form: -0.070 / -0.470, +0.698 / +0.644, -0.123 / -0.088) | +0.84 % / +0.61 % as a model figure only (the run on file is today's six-stage unit without its forward; here every other reader of a single result is a cycle later, so the true cost is above this and below the row above) | 1,515-1,522 (third form 1,597-1,601) |
| ... with S6 keeping both outcomes of the rounding add (the rework of section 178) | **not built, not run** | not run | as the row above | my estimate +60 to +100 on the row above |

- **What the fits say.** The seven-stage unit without the forward is as good in the chip as the eight-stage one, or
  a little better: each closes on one seed of three, the seven-stage unit's two misses are 0.17 and 0.01 ns (its
  amount's top bits, the end of S1's add) where the eight-stage unit's were 0.24 to 0.42. My expectation that it
  would be no better than the eight-stage row was wrong on the side of caution: the stage it gives up is the
  operands' register, and in the chip S1 from the harness's registers is not what limits it. So the cycle the
  seven-stage form takes back (1.5 % of the frame on both games) costs nothing measurable at 135.
  - Beside it in those three fits the integer pipeline's own worst was -0.301 / -0.655 / -0.555 (v82 without islands:
    +0.114 / -0.676 / -0.255) and the double unit's island +0.176 / -0.723 / +0.496: the first run of the islands
    with a wrong parameter on the harness was stopped before it fitted (the tree's copy of the harness had no Q0).
- **For the rework I give no slack.** The forward's own sinks are 1.15 short now. Taking S7's result out from in front
  of them would bring those sinks toward the level of the rest of the unit, and in the island the rest of this unit
  is itself 0.3 to 0.9 short (the amount's top bits, R6's fields for the consumer, S2, S4). So the most the rework
  could reach is that level, which does not close. Closing would need those too.
- **Cycle cost against in-chip slack, as measured:** 3.96 % / 3.73 % and 2.43 % / 2.14 % each buy a unit that closes on
  one seed of three; 0.84 % / 0.61 % (model) is a unit 1.1 ns short. Of the options that exist, seven stages without
  the forward is the cheapest that closes.
- Not in the table because it was not asked for and has no 135 island fit: today's six-stage unit (alone at 135:
  -0.59 to -1.09 on three stages, section 169).

## 180. v82 in the whole chip at 135, nothing relaxed (2026-12-01)

`wt/pZ82c135` = v82's gate tree with the relaxed-rest lines taken out: every path at the 7.407 ns clock; the CPU's bar
of 6.667 ns in the fitter and in synthesis, as its gate tree. `fits/probeC82_s1..3`; `tools/chipfail.tcl`,
`tools/chipsum.py` -> `logs/chip135_v82.txt`. Section 154 is the same reading of v65 (its bar in the fitter only).

| | seed 1 | seed 2 | seed 3 | v65 (154) |
|---|---|---|---|---|
| the CPU's own paths, setup slow 100 / -40 | -0.161 / -0.193 (9 / 7 paths) | -0.295 / -0.319 (1 / 4) | -0.398 / -0.089 (2 / 1) | -0.007 / -0.132, +0.059 / +0.051, -0.142 / -0.081 |
| the CPU's own hold, worst corner | +0.163 | +0.141 | +0.103 | |
| the system clock, the whole chip, setup slow 100 / -40 | -1.600 / -1.730 | -2.183 / -2.294 | -1.775 / -1.811 | 1.8 to 2.3 short |
| ... total negative slack, slow 100 | -583 ns | -622 ns | -848 ns | |
| ... failing endpoints, slow 100 / -40 | 1,901 / 1,681 | 1,722 / 1,662 | 2,198 / 2,044 | |
| the divided clock | -0.058 / -0.292 | -0.006 / -0.289 | -0.079 / -0.314 | |
| hold, the whole chip | clean, +0.001 at slow -40 | clean, +0.076 or better | **four endpoints in the external memory's block, -0.035 / -0.055** | |

- **The CPU is 0.16 to 0.40 short with the chip around it unrelaxed**, on one to nine paths a seed. With the rest
  relaxed it passed on seed 1 (+0.114 / +0.206): the same seed is -0.161 / -0.193 here. The rest of the chip at the
  clock takes about a quarter of a nanosecond from the CPU, as it did from v65 (+0.069 relaxed, -0.007 to -0.142 here).
- **The chip's miss at 135 is the Real3D, as before**: the geometry unit 500 to 760 endpoints at -1.6 to -1.8, the
  rasteriser 550 to 610 at -1.3 to -1.5, then texture, command and memory units, the tile generator, and the DDR3 and
  SDRAM blocks at -1.1 to -1.6. Nothing of that is the CPU's and none of it moved with v82.
- Hold is clean on two seeds; seed 3 has four endpoints in the external memory block a few hundredths negative.
  Not a build.

## 181. What the FP units' presence costs the integer pipeline: the kept fits read first (2026-12-02)

Decided 2026-12-02: the single FP unit is the seven-stage reshaped form without the forward. Next target: the cost of
the FP units beside the pipeline (v82's seed 1 reads +0.114 alone and -0.301 with the islands).

**1. The pipeline's own worst path, with and without the islands** (worst corner; `tools/fam135p.py`, the islands' own
paths left out; all at 135, rest relaxed):

| | seed 1 | seed 2 | seed 3 | mean |
|---|---|---|---|---|
| v82 (`probeG82_s*`) | +0.114 | -0.688 | -0.280 | -0.285 |
| v82 with the islands, seven stages without the forward (`probeG82h_s*`) | -0.322 | -0.655 | -0.633 | -0.537 |
| v80 (`probeG80_s*`) | -0.331 | -0.370 | -0.331 | -0.344 |
| v80 with the islands, seven stages with the forward (`probeG80g_s*`) | -0.258 | -0.495 | -0.302 | -0.352 |
| v65 (`probeG135_s*`, the bar in the fitter only) | -0.394 | +0.069 | -0.348 | -0.224 |
| v65 with the islands, eight stages (`probeG135m_s*`, the bar in synthesis too) | -0.207 | -0.461 | -0.708 | -0.459 |

- The means move by -0.25, -0.01 and -0.23. One design's three seeds spread 0.3 to 0.8 ns, so the standard error of a
  difference of two three-seed means is about 0.25: **a cost of about 0.16 ns is what the three pairs average, and it
  is not established**. Seed for seed the islands help as often as they hurt (v80 seeds 1 and 3, v65 seed 1, v82
  seed 2 are better with them).
- **Which families go over with the islands present: no one family.** v82 with the islands fails on the hold's copies
  (-0.322), fetch (-0.301, -0.655), M2 / WB (-0.558, -0.633 on 19 and 41 paths), where v82 alone failed on the CR's read
  into EX and M2 / WB. v80 with the islands fails on fetch and the operand registers, as v80 alone. The operand side is
  not worse with the islands in any pair.

**2. Where the FP blocks sit** (`tools/ploc.tcl` on the kept databases, `tools/fploc.py` -> `logs/fploc.txt`; LAB
columns X 1-88, rows Y 1-80; the 5-95 % box of each side's registers):

| fit | the pipeline's box | the single unit's | the double unit's | FP registers inside the pipeline's box |
|---|---|---|---|---|
| v82 alone, seeds 1 / 2 / 3 | X 3-43 Y 2-20 (779 LABs); X 7-41 Y 4-25 (770); X 14-70 Y 2-15 (798) | - | - | - |
| v82 + islands, seed 1 | X 3-41 Y 30-48 (741) | X 72-88 Y 1-9 | X 59-87 Y 1-14 | 0 % |
| v82 + islands, seed 2 | X 9-47 Y 2-22 (819) | X 1-19 Y 46-54 | X 3-25 Y 35-46 | 0 % |
| v82 + islands, seed 3 | X 13-48 Y 52-70 (684) | X 33-48 Y 72-79 | X 3-31 Y 71-80 | 0 % |
| v80 + islands, seed 1 | X 26-76 Y 1-16 (816) | X 55-72 Y 15-23 | X 73-88 Y 3-22 | 20 % / 7 % (the boxes' edges) |
| v65 + islands, seed 1 | X 47-85 Y 1-17 (663) | X 1-20 Y 4-13 | X 10-37 Y 1-10 | 0 % |

- **The islands do not crowd the pipeline.** In five fits of six not one FP register lies inside the pipeline's box,
  and in three the units are in another part of the chip altogether. The pipeline's own box is the same size with them
  (684 to 819 LABs) as without (770 to 798). No group of the pipeline (fetch, head, operand registers, EX, M1, M2, WB)
  has any register in an FP unit's box.
- What does change is where the fitter puts the pipeline: with the islands it is in a different part of the chip in
  every pair (seed 1: rows 2-20 alone, rows 30-48 with them), against different DSP and M10K columns and a
  different neighbourhood of the relaxed rest. That is a different placement, not a squeezed one.
- **So the islands as built cannot show the cost that matters.** They touch nothing of the pipeline (their inputs come
  from a shift register, their outputs fold into one bit), so the fitter is free to put them anywhere and does. The
  real units will be tied to the pipeline: operands from the FP file and the bypass, the result and flags back, the
  issue's ready and tag, the store slot's data. Those ties are what will pull them against the pipeline, and no fit
  on file has them.

**3. What follows for the three forms asked for.**
- *The units pinned where they least crowd the pipeline*: the fitter already puts them clear of it; a pin would
  repeat what five of six fits did unasked. A pin gets a measured reason only when the units are tied to the
  pipeline. Not built.
- *What the pipeline needs from the FP side kept to a few registered signals*: nothing crosses today, so there is
  nothing to cut. It is the rule to build the FP issue by, and it can be measured before the issue exists by tying
  the islands to the pipeline the way the issue will: every signal across the boundary a register on both sides.
  Section 182 has the form.
- *The single unit's own misses on the amount's top bits*: real, small, and built: section 182.
- *First, whether there is a cost at all*: v82 and v82 with the islands on seeds 4-6 as well, so each mean is of six.

## 182. Two forms on paper, then built: the single unit's amount bits; the islands tied to the pipeline (2026-12-02)

**A. The single unit's own misses (`proto/fpd/ppc_fpu_sfn4.sv`, parameter PD).**
- *The path.* Seven stages as an island beside v82 missed on one place, three paths, one and none on the three seeds:
  the op's register -> the op's decode (frB an operand, frC an operand, subtract, negate) -> ec' chosen (frC's
  exponent, or 1.0's for fadds / fsubs) -> the 3:2 of ea, ec', ~eb -> the 13-bit add -> the amount's top six bits in R1.
  Five levels and the whole carry chain; the top bits are the chain's end.
- *The form.* The decode leaves the unit's first stage. Whoever registers the op registers its four facts beside it
  (`in_dec`); the unit with PD = 1 does not read the op. One LUT of four inputs moves from S1 into the cycle before,
  where the issuer has the op as it chooses the uop. Four registers instead of the op's four. No stage is added: the
  op was a register input already. Levels on the path: four and the chain.
- *What it is not.* The amount's add is not split and nothing moves into S2 (S2 had 0.8 to 1.1 alone; a 6-bit add in
  front of its alignment selects would spend that).
- *Proof.* `proto/fpd/miter_pd.sv`: the unit with the decode in front of its input register against the seven-stage
  unit decoding for itself, the same operands of every kind, valid, tag, value and flags every clock (`tools/mpd.sh`);
  planted PD_BREAK (fmsubs taken as fmadds).
- *Measured as* the island beside v82, seeds 1-6 (`wt/pZ82p`, `fits/probeG82p_s*`).

**B. The islands tied to the pipeline (`proto/ipipe82t`, a measurement, not a version).**
- *Why.* Section 181: untied, the fitter puts the units anywhere, so the fits on file say nothing about the units
  where the FP issue will hold them.
- *The form.* Every operand of both units is a pipeline register (WB's and M2's results, EX's two operands, M1's y,
  the store data: where FP loads, stores and moves will meet the integer side) straight into the harness's own input
  register; every result goes into a register on the pipeline's side before anything reads it. Register to register
  both ways, at the clock, no logic on the boundary: the rule "what the pipeline needs from the FP side is a few
  registered signals", applied in full. 192 operand bits in, 204 result bits back. The pipeline's registers each gain
  one or two loads.
- *What it measures.* The pipeline's own worst with the units pulled against it, against v82 with the untied islands
  and v82 alone: the cost of presence when the boundary is as clean as it can be. If that cost is small, the rule is
  the fix and the issue is built to it; if it is large, the units have to be pinned away and the boundary given a
  second register, and the fit says by how much.
- *Measured as* seeds 1-3 (`wt/pZ82t`, `fits/probeG82t_s*`), with `tools/fploc.py` for where the units end up.

## 183. The FP units' presence: fifteen more fits; the cost is real and it is the predecode's synthesis (2026-12-02)

All at 135, rest relaxed, beside v82; `tools/isl.py` -> `logs/isl82.txt` (slow 100, from each fit's `probe_worst.txt`: the
pipeline's own worst with the islands' paths left out, each unit's own worst, the deepest of the predecode's paths
F2's word -> d.*). Section 181's "not established" is withdrawn: with six seeds alone and fifteen with islands it is.

| fit | the pipeline's own worst | paths < 0 | the single unit | the double unit | predecode: worst, levels | hold |
|---|---|---|---|---|---|---|
| **v82 alone** s1 | +0.114 | 0 | - | - | +0.494, 7 | +0.140 |
| s2 | -0.676 | 9 | - | - | +0.014, 7 | +0.099 |
| s3 | -0.255 | 3 | - | - | +0.457, 7 | +0.105 |
| s4 (new) | -0.051 (-0.101 at -40) | 11 | - | - | +0.657, 7 | +0.125 |
| s5 (new) | -0.081 | 2 | - | - | +0.454, 7 | +0.125 |
| s6 (new) | -0.023 (-0.046 at -40) | 2 | - | - | +0.630, 7 | +0.105 |
| **+ islands, the seven-stage unit** (`probeG82h`) s1 | -0.301 | 14 | -0.174 | +0.176 | +0.288, 11 | +0.110 |
| s2 | -0.655 | 15 | -0.008 | -0.723 | -0.655, 13 | +0.121 |
| s3 | -0.555 | 38 | +0.183 | +0.496 | -0.141, 13 | +0.104 |
| **+ islands, the unit with the op decoded ahead** (`probeG82p`) s1 | -0.339 | 8 | -0.764 | +0.503 | -0.250, 13 | +0.096 |
| s2 | -1.538 | 26 | -0.550 | +0.436 | -1.538, 11 | +0.104 |
| s3 | -0.513 | 11 | -0.306 | +0.138 | -0.513, 13 | +0.104 |
| s4 | -0.739 | 48 | -0.621 | +0.616 | -0.532, 10 | +0.111 |
| s5 | -0.882 | 76 | +0.068 | -0.192 | -0.882, 12 | +0.118 |
| s6 | -0.555 | 62 | -0.843 | +0.160 | -0.467, 12 | +0.115 |
| **+ islands tied to the pipeline** (`probeG82t`) s1 | -0.430 | 34 | -1.254 | -1.003 | -0.248, 12 | +0.051 |
| s2 | -0.190 | 28 | -0.412 | -0.244 | -0.063, 11 | +0.101 |
| s3 | -0.558 | 87 | -0.972 | -0.864 | -0.149, 12 | +0.119 |
| **+ islands, the synthesis-time bar rewritten** (`probeG82q`) s1 | -0.408 | 5 | -0.256 | +0.287 | -0.408, 11 | +0.125 |
| s2 | -0.612 | 53 | -0.528 | +0.934 | +0.125, 8 | +0.114 |
| s3 | -0.609 | 15 | +0.066 | +0.941 | -0.609, 11 | +0.106 |

**What the table says.**
- **The cost of the islands to the pipeline is about 0.4 ns, and it is real.** v82 alone, six seeds: mean -0.16, median
  -0.07, five of six within 0.26 of closing and three within 0.1. With islands of any kind, fifteen fits: mean -0.58,
  none closer than -0.19.
- **The visible mechanism is the predecode, and it is made in synthesis.** Its deepest path is 7 levels in all six
  fits without islands and 10 to 13 in fourteen of fifteen with them (8 once), and in seven of the fifteen it is the
  pipeline's worst path outright. Read node by node (`tools/pathnodes.tcl`, `fits/probeG82p_s2/pathnodes.txt` against
  `probeG82_s2`): the same register, d.sprd, behind 11 synthesized cells with the islands in the design (a chain of
  three compares, three levels of a wide NOR, three more compares, two selects) and behind 7 without. The names are
  the synthesis's own, not the fitter's resynthesis. The timing-driven synthesis gives the predecode a slower, smaller
  form when the FP units are in the design.
- **It is not placement.** Section 181 stands: untied, the units sit clear of the pipeline.
- **My explanation by the constraint's form was wrong.** I supposed the bar was not taking effect in synthesis where
  the islands are cut out of it, and rewrote it for synthesis as the trees without islands have it: the predecode is
  still 11 levels on two seeds of three and the pipeline no better (-0.41 / -0.61 / -0.61). Not carried. Why the
  synthesis chooses the deep form with the units present I have not established; the next thing to try is to take
  the choice away from it (below).

**The three forms asked for.**
1. **The single unit's amount bits (the op decoded ahead of the unit, `ppc_fpu_sfn4`): no gain; not carried.** Proved
   (miter against the seven-stage unit, 24 M cycles, 21 M results, 0 mismatches; my first planted fault was inert, the
   harness ties the op off and the fault read it; the second, the subtract and the negate exchanged, is 462,000
   mismatches a seed). As an island its own worst on six seeds is -0.764, -0.550, -0.306, -0.621, +0.068, -0.843: it
   closes on one of six, and the amount's top bits still fail on four (-0.317, -0.175, -0.621, -0.033). The plain
   seven-stage unit read -0.174 / -0.008 / +0.183 (179) and -0.256 / -0.528 / +0.066 here: over all twelve fits of
   the two forms the unit closes on three and its own worst wanders over a nanosecond with the seed. **Section 179's
   row for the seven-stage unit (-0.174 / -0.008 / +0.183) was the kind end of that spread**; the other three seeds
   of the same unit are -0.256, -0.528, +0.066. The unit as an island is a few tenths short more often than not.
2. **A few registered signals across the boundary (the islands tied register to register, `probeG82t`).** With 192
   operand bits in from the pipeline's registers and 204 result bits back into registers on its side:
   - the pipeline's own worst is -0.430 / -0.190 / -0.558, no worse than with untied islands (mean -0.39 against
     -0.60): **tying the units to the pipeline through registers costs the pipeline nothing more than their presence
     does.** No boundary path fails in either direction (all above +1.5).
   - the units pay: the single unit -1.254 / -0.412 / -0.972 and the double -1.003 / -0.244 / -0.864 where untied
     they were -0.17 to +0.94. Pulled to the pipeline they spread (`tools/fploc.py`: the single unit's box 200 to 418
     LABs against 128 to 171 untied, 4 to 54 % of its registers inside the pipeline's box).
   - so the rule holds for the pipeline's side; on the units' side one register is not enough room, and the operands
     want a second register stage (on the unit's side, where it can sit with the unit) or the units a place of their
     own. Hold on seed 1 fell to +0.051, the gate's line.
3. **The units pinned away**: not built, as agreed. The tied fits now give it a reason of a kind: tied, the units
   are dragged into the pipeline's box and lose a nanosecond. A region for each unit beside the pipeline with a
   second operand register on the unit's side is the form that follows, after the predecode.

**Next, in order of what the fits say is worth the most** (none built):
- hold the predecode's shape so the synthesis cannot re-form it deep when the FP units arrive: its class tests as
  kept terms (as the single unit's S7 was held in section 163), measured as the island tree again. This is the 0.4 ns.
- then the units' second operand register and their regions, with the tied form as the measure.

## 184. Item 1: the predecode's SPR classes held in shape (v83); and why the synthesis deepens it, not found (2026-12-02)

**What is deep.** Every deep predecode path of the island fits (to d.sprd, d.cls, d.il2, d.spw) runs through one thing:
the SPR number's index (`sprx`: eighteen constants and the BAT range, default 7), formed whole and then compared with
7 to say "this is a register mfspr reads through the SPR path" or "one mtspr writes through it". With the FP units in
the design the synthesis makes that eleven cells deep; without them seven (183).

**The form (`proto/ipipe83/ipipe.sv`, v82 + this).** The two class bits are made straight from the SPR number's two
halves, each half against its sets in one LUT (ten kept terms), joined in one more: `f2_srd`, `f2_spw`, two levels from
F2's word, every term `keep`. The index itself (d.sprn) is still sprx; the two classes no longer wait for it.
Nothing else of the decode is touched.
- **Proof.** The two classes against sprx for all 1,024 SPR numbers: no difference (the tables worked through in
  Python, and an assertion in the file on every word in F2). Bench whole (`logs/full83.out`: tb 52 / 52, tbk 52 / 52,
  bt 12, real 12, hashes 12, tbk real 16, D- and I-eviction 16 + 16); planted SRD_BREAK (XER's number left out of the
  class) fails 16 of 16; the eight carried 8 to 16; all 43 latency loops equal to v82's. No cycle.
- **Area.** Map 5,630 ALM (v82 5,625: +5). In the chip 5,408 to 5,436.

**Measured** (135, rest relaxed, the bar in the fitter and synthesis; `fits/probeG83_s*`, `probeG83g_s*`):

| | seed 1 | seed 2 | seed 3 | predecode: levels; worst |
|---|---|---|---|---|
| v83 alone, the pipeline's worst (slow 100 / -40) | -0.272 / -0.168 | -0.389 | -0.040 / -0.053 | 7, 7, 7; +0.054, +0.571, +0.707 |
| v83 with the islands (the seven-stage unit), the pipeline's own worst | **+0.085** | -0.636 | -0.889 | 9, 8, 8; +0.626, +0.346, -0.234 |
| ... the single unit / the double unit | -0.270 / +0.222 | -0.040 / +0.891 | +0.045 / -0.169 | |
| v82 with the islands, for comparison (183) | -0.301 | -0.655 | -0.555 | 11, 13, 13; +0.288, -0.655, -0.141 |

- **The chain is gone and the predecode is no longer the pipeline's worst path with the units present** (it was in
  seven island fits of fifteen). It is eight or nine levels, not seven: the levels left are the decode's own (the
  class, the size, the index), none of them the SPR compare, and all but one path are positive.
- **One island seed now passes on the pipeline's side (+0.085), which none of v82's fifteen did.** The other two fail
  elsewhere: the MRU's early read (fr_c0 -> imu_q, -0.636) and the flush from M2 (m2.xf -> flq, -0.889). The mean with
  islands is where it was (-0.48 against -0.50). Holding the predecode took the predecode out; it did not take the
  0.4 ns out.
- **v82 alone is not made worse**: v83 alone reads -0.272, -0.389, -0.040 against v82's six seeds +0.114 to -0.688
  (mean -0.16). Inside the spread; no seed of the three passes.

**Why the synthesis picks the deep form: not found.** What was learned cheaply:
- It is the synthesis, not the fitter (the cells on the path carry the synthesis's names) and the same RTL gives the
  pipeline 7,124 ALUTs of its own without islands and 7,181 to 7,210 with them: the deep form is not a smaller one.
- The synthesis does read the constraints (two island trees with different synthesis-time lines, from identical RTL,
  come out 13,639 ALUTs under the pipeline's hierarchy against the original island tree's 13,252). But relaxing the
  islands' own paths during synthesis (`wt/pZ82r`: four clocks on them, for the synthesis only) and putting them under
  the bar (`wt/pZ82q`) give the same netlist and the same fit to the last digit on the seed run of both, with the
  predecode at 8 levels on that seed and 11 on the others. So "the synthesis spends its speed on the FP units' long
  paths" is neither shown nor ruled out, and the constraint is not a lever I can steer it with.
- What works is structure in the RTL that it may not re-form. For the FP issue that means: logic of the integer side
  that is near the line and written as "build the whole value, then test it" should be written as kept terms before
  the FP units go in. The predecode's SPR index was the one such place the fits pointed at; the next two the island
  fits point at are the MRU's early read and the flush from M2.

## 185. Item 2: a second operand register on the units' side; regions are not to be had (2026-12-02)

**The form (`proto/ipipe83u`, a measurement).** Section 182's tied islands on v83, with one more register on every
operand: the pipeline's register -> a boundary register (`tq_*`, kept, free to sit between) -> the harness's input
register beside the unit. Results as before (the harness's output register, then one on the pipeline's side).
- **Regions: not available.** I gave each unit a floating region sized by the fitter. Quartus 17 Lite answers
  "Current license file does not support LogicLock regions" and removes them; the fit with them is the fit without, to
  the digit (`probeG83u_s2` = `probeG83t_s2`). The two other region fits were stopped. Holding a unit in a place under
  this licence means location assignments by cell, which section 144 found does not survive the fitter. Not built.

**Measured** (`fits/probeG83t_s1..3`; beside it section 183's tied form with one register, which was on v82 with the
decoded-op unit, so the units' columns compare a little unlike with unlike):

| | seed 1 | seed 2 | seed 3 |
|---|---|---|---|
| the pipeline's own worst, two registers | -0.392 | -1.746 | -0.080 |
| ... one register (183) | -0.430 | -0.190 | -0.558 |
| the single unit, two registers | -0.397 | -1.175 | -0.887 |
| ... one register | -1.254 | -0.412 | -0.972 |
| the double unit, two registers | -0.087 | -0.430 | -0.114 |
| ... one register | -1.003 | -0.244 | -0.864 |
| boundary paths either way | above +1.5 | above +1.5 | above +1.5 |
| hold | +0.114 | +0.119 | +0.129 |

- **The double unit gains from the second register** (mean -0.70 -> -0.21). **The single unit does not, on these three
  seeds** (mean -0.88 -> -0.82): its own island spread is a nanosecond (183), and three seeds cannot show a few tenths
  on it.
- **The pipeline is where it was, with one outlier that is H3's**: seed 2's -1.746 is M2's page-valid -> the hit ->
  the store log's compare -> fb_sel, seven levels with 5.3 ns of routing (ten paths). The same sink is -0.24 on seed 1
  and -0.46 in v83's island seed 3. Without it seed 2 reads -0.60. H3's byte-source choice as the load leaves M2 is
  the most fragile thing I have added; section 176 already ranks it first to go, and FM2C takes it out.
- Hold rose with the second register (+0.114 or better; one register had +0.051 on a seed).
- **So for the FP issue:** two registers on each operand between the pipeline and a unit, one on the way back on each
  side; no region to rely on.

## 186. v84: the MRU's early read and M2's flush as kept terms; H3 measured on and off, alone and with the islands (2026-12-02)

**What v84 is** (`proto/ipipe84/ipipe.sv`, v83 + two forms; no stage moved, nothing removed):
1. **The MRU's early read** (section 184's fr_c0 -> imu_q, -0.636 in `probeG83g_s2`): the read is made at each of the three
   addresses the next fetch can have (the pc, the redirect's, the flush's), each from registers, with its write bypass,
   and the flush and the redirect's go choose among the three finished values last (`imu_vp`, `imu_vr`, `imu_vf`, kept).
   Three read ports need three copies of the array: `imru_r` and `imru_f` are written as `imru` is.
2. **M2's flush** (section 184's m2.xf -> flq_d, -0.889 in `probeG83g_s3`): "M2 flushes" (a fault or a sync) for the
   flush's registers alone, in two kept terms of registers: the uop's own part (`m2_k1`, `m2_km`, `m2_kn`, `m2_ku`)
   registered as the uop enters M2, joined in M2 with what M2 finds (`m2_fs`).
- **The four variants built and fitted** (the variant is read from the trees, not the names: `wt/pZ84c` etc. hold
  `proto/ipipe84*` byte for byte):

  | fits | RTL | H3 | FP islands |
  |---|---|---|---|
  | `probeG84_s*` (`wt/pZ84c`) | `ipipe84` | on (the merge in one cycle) | none |
  | `probeG84n_s*` (`wt/pZ84nc`) | `ipipe84n` (`define FM2C`) | off (the two-cycle merge, as v78) | none |
  | `probeG84g_s*` (`wt/pZ84g`) | `ipipe84g` = `ipipe84` + the islands | on | the double unit (12-clock form) and the seven-stage single unit (`sfn2_top`, Q0 = 0) |
  | `probeG84ng_s*` (`wt/pZ84ng`) | `ipipe84ng` = `ipipe84n` + the islands | off | as above |

  (`ipipe84f` / `ipipe84nf` are the islands with the forward form `sfn3`; not fitted and not used.)
- **G1** (`logs/full84.out`; `logs/full84n.out` + `full84n2.out`, the second because full75.sh took "84n" for a number
  and ran its short form first): v84 and v84n each tb 52 / 52, tbk 52 / 52, bt 12, real 12, hashes 12, tbk real 16,
  D- and I-eviction 16 + 16. Planted, new: IMF_BREAK (the flush's copy not written on a way's correction) 10 of 16,
  MKU_BREAK (an SPR write to the MMU not a sync) 12 of 16, each caught first by its assertion (the MRU read a cycle
  early against the array; M2's flush by its kept form against the fault and the sync); carried FMS 15, FBS 14 / 16,
  RAW 10 / 12, RSC 11 / 13, RST 8 / 10, ISB, IC2, MDC 16 (v84 / v84n). Latency: v84's 43 loops equal to v83's;
  v84n's equal to v78's (the six store-then-load loops one cycle longer than v84's: 10 -> 11, 12 -> 13).
- **Area.** In the chip 5,596-5,612 ALM (v84) and 5,581-5,585 (v84n) against v83's 5,408-5,436: **+170 to +190, and nearly
  all of it is the MRU's two copies**: each 256 x 2 bits is eight MLABs, 84-85 ALM in the fit report
  (`altdpram:imru_r_rtl_0`, `imru_f_rtl_0`), where I had counted them as a few ALM. This is the first form that
  moves the ALM line by itself; the projection is in the next section with the map figures.

**Measured** (135, rest relaxed, the bar in the fitter and synthesis; `tools/h3tab.py`: the whole probe at the two slow
corners with failing counts, the integer pipeline's own worst at both slow corners with the islands' paths left out,
each unit's own worst at slow 100, hold at the worst corner):

| fit | the whole, slow 100 / -40 (failing) | the pipeline's own, slow 100 / -40 | single unit | double unit | hold | ALM (chip) |
|---|---|---|---|---|---|---|
| v84 (H3 on) s1 | -0.225 (13) / -0.276 (17) | as the whole | - | - | +0.118 | 5,612 |
| s2 | -0.143 (43) / -0.146 (16) | as the whole | - | - | +0.124 | 5,597 |
| s3 | -0.674 (35) / -0.613 (22) | as the whole | - | - | +0.140 | 5,596 |
| v84n (H3 off) s1 | -0.179 (3) / -0.184 (2) | as the whole | - | - | +0.143 | 5,581 |
| s2 | -0.318 (2) / -0.136 (2) | as the whole | - | - | +0.068 | 5,584 |
| s3 | **-0.097 (2) / +0.139 (0)** | as the whole | - | - | +0.121 | 5,585 |
| v84g (H3 on, islands) s1 | -0.411 (31) / -0.503 (48) | -0.411 / -0.503 | -0.074 | +0.681 | +0.123 | 9,199 |
| s2 | -0.351 (11) / -0.305 (5) | **-0.169 / -0.211** | -0.192 | +0.238 | +0.113 | 9,210 |
| s3 | -0.645 (42) / -0.901 (58) | -0.270 / -0.347 | -0.645 | +0.648 | +0.132 | 9,218 |
| v84ng (H3 off, islands) s1 | -0.782 (18) / -0.642 (54) | -0.175 / -0.417 | -0.421 | -0.782 | +0.123 | 9,291 |
| s2 | -0.534 (39) / -0.550 (37) | -0.534 / -0.531 | -0.213 | -0.364 | +0.101 | 9,329 |
| s3 | -0.192 (14) / -0.385 (11) | **-0.122 / -0.115** | -0.192 | -0.041 | +0.116 | 9,276 |
| v83 alone (184) | -0.272 / -0.168, -0.389 / -0.366, -0.040 / -0.053 | | | | +0.113 or better | 5,408-5,436 |
| v83 with islands (184) | | pass, -0.636 / -0.484, -0.889 / -0.795 | -0.270, -0.040, +0.045 | +0.222, +0.891, -0.169 | +0.120 or better | 9,017-9,043 |

- **No variant passes G3 on any of seeds 1-3**, alone or with the islands. The closest: v84n alone seed 3, 0.097 short
  at slow 100 (two paths, the head's register -> op_x) and clean at -40.
- **H3 on against off** (worst corner, mean of three; best seed):

  | | H3 on | H3 off |
  |---|---|---|
  | alone | -0.365; -0.146 | **-0.200; -0.097** |
  | with the islands, the pipeline's own | -0.354; -0.211 | -0.358; -0.122 |
  | with the islands, the whole | -0.585; -0.351 | -0.572; -0.385 |

  Alone, H3 off reads 0.05 better on the best seed and 0.17 in the mean, and H3's byte-source choice (fb_sel) is the
  worst path of v84's seed 2 and the worst at -40 of seed 1. With the islands the two are level (H3's fb_sel still
  fails on v84g seed 3 at -40, and the fits with H3 off fail at the same depth on other families). One fit's spread here
  is 0.3 to 0.6 ns, so the standard error of a difference of two three-seed means is about 0.2: the 0.17 is a
  lean, not a measurement. What H3 is worth is section 176's 0.44 % / 0.48 % of the busy frame, which is 0.033 ns of
  the period at 135. Every reading of H3's cost on file (v79, v80, v83u's -1.746, now v84) is that size or larger; none is
  smaller. **H3 stays held for the author's decision**; the define keeps both forms built.
- **What the two forms did.** Neither old path shows again (imu_q fails once, -0.179 on v84n seed 1, through the
  write bypass, not the address; flq not at all). With the islands the pipeline's own mean is better than v83's
  (-0.354 / -0.358 against -0.508) but the seed that passed on v83 (+0.085) does not pass here: the pressure moved on.
  Alone, v84 is not better than v83 (mean -0.365 against -0.238; v84n -0.200).
- **Where the pipeline now fails, the twelve fits** (`tools/fam135p.py`, `tools/pipe2.py`): the replay's start from
  S_RUN (m2_v / m2_oka / m2_exc -> rp_q, rp_on_q, five to seven levels) is the worst family of v84g seed 2 and v84ng seed 3,
  the two best island fits, and fails on v84 seed 1; without it those two read -0.065 / -0.027 and -0.075 / -0.082.
  Then H3's fb_sel (four fits), the operand registers' inputs (every fit, to -0.534: the register file's shadow ->
  op_ya), the CR's record-form bits from M1 (m1_rr / op_yc -> crl_q / crl2_q: five fits) and single paths of fetch.
- **The single FP unit fails in all six island fits** (-0.074 to -0.645), and its most frequent path, in seven island fits
  of ten since v82 (to -0.44), is one place: the harness's op register -> the decode -> ec' -> the 3:2 -> the amount's add
  -> its top bits in R1 (`r_op -> r1_q.shh`, five levels with the chain). The double unit fails in three of six. So a
  version with the FP units present needs the units' own paths closed as well as the pipeline's: on the best island fit
  the pipeline is 0.12 short and the single unit 0.19.

## 187. v85 (the replay's start as kept terms) passes G3 at 135 on seed 2; the single unit's amount by two adds (sfn5); H3 on and off again (2026-12-02)

**v85** = v84 + the replay's start from S_RUN as kept terms (`proto/ipipe85`; H3 out: `ipipe85n`). In S_RUN, an eviction
going ahead loads rp_q (WB's address) and raises rp_on_q; that enable was !m2_bad && !m2_dw && ev_go inside the state
case, five to seven levels from M2's registers (m2_v / m2_oka / m2_exc). Now `rp_p` (S_RUN, the eviction taken, no
divide wait: registers, as the hold's rn_p) and `rp_go` = rp_p && !(m2_qu && m2_bl) (the lookup's part two levels from
M2's registers, as the hold's copies take it) are kept, and the two registers are loaded by rp_go below the case.
Three levels. The cycle is M2's; it shares the cycle with the hold's copies, which read the same two kept terms.
- **G1** (`logs/full85.out`, `logs/full85n.out`): v85 and v85n each tb 52 / 52, tbk 52 / 52, bt 12, real 12, hashes 12,
  tbk real 16, D- and I-eviction 16 + 16; **cycle counts equal to v84 / v84n on all 188 runs each**; the 43 latency
  loops equal. Planted RPG_BREAK (M2's qualifiers left out of the start) 12 of 16 in both, caught first by the new
  assertion (the start by its kept form against the state's own terms); a second assertion holds that the replay is
  never on in S_RUN, which the form relies on. The carried faults as v84 / v84n.

**`ppc_fpu_sfn5`** (`proto/fpas`: the seven-stage single unit with the parameter AS). The amount (ea + ec' - eb, its top
bits in R1) was the single unit's most frequent failing path in the island fits (186). With AS the amount is made
twice from the exponents themselves, once with frC's exponent (a three-input add) and once with 1.0's (two inputs,
the constant folded), and the op's choice (has_c) is taken after the adds. The op's register no longer runs through
the decode and the select in front of the chain; the 3:2 form stays for the amount's low bits. Same cycle (S1), no
stage, +1 13-bit add.
- **Proof** (`tools/mas.sh`, `proto/fpas/miter_as.sv`: sfn5 against sfn2 with Q0 = 0, valid, tag, value and every flag
  every clock, the drivers of section 182): six seeds x 4,000,000 cycles, **21.0 M results, 0 mismatches**. Planted:
  AS_BREAK (fadds' constant one too many) stopped at once on 6 of 6 by the unit's own alignment check; AS2_BREAK (the
  three-input add's top bits 128 too many, which the unit's checks cannot see) **16 of 16 seeds, about 797,000
  mismatches a seed, caught by the miter alone**.

**Two wrong turns of mine in the island trees, both found before any reading was used.**
1. I made v85's island files by applying v84's island diff with `patch`. Its context lines matched 14 lines too early,
   inside a block the synthesis does not see, and the islands were pruned (the fit's `fp_o` "has no driver"). The
   three fits that ran (`fits/probeG85x_s*`, renamed from probeG85g5) are v85's integer pipeline alone in effect:
   -0.228 / -0.317 (hold **-0.016**), **+0.040 / +0.278** (hold +0.134), -0.285 / -0.298. They are not the gate's
   fits of v85 (another tree) and are not counted. From here the island files come from `tools/mkisl.py` only.
2. The probe SDC leaves the islands out of the synthesis- and fitter-time bar by entity name (`sfn2_top:u_fs`); with
   `sfn5_top` the single unit would have been fitted to 6.667 ns. Caught before the fits started; the trees' line names
   both (`wt/pZ85g5`, `wt/pZ85ng5`), and the fits were made again from the corrected trees.
- **Area.** In the chip 5,578-5,615 ALM (v85), 5,567-5,588 (v85n); the map can no longer stand for the line (186).

**Measured** (135, rest relaxed, the bar in the fitter and synthesis; `tools/h3tab.py`; the island fits carry sfn5 in place of
sfn2, with the double unit as before):

| fit | the whole, slow 100 / -40 (failing) | the pipeline's own, slow 100 / -40 | single unit | double unit | hold | ALM (chip) |
|---|---|---|---|---|---|---|
| v85 (H3 on) s1 | -0.228 (29) / -0.317 (17) | as the whole | - | - | **-0.016** (fast -40: rpa_q -> the D-TLB's RAM input) | 5,578 |
| **s2** | **+0.040 (0) / +0.278 (0)** | as the whole | - | - | **+0.134** | 5,615 |
| s3 | -0.285 (3) / -0.298 (4) | as the whole | - | - | +0.116 | 5,611 |
| v85n (H3 off) s1 | -0.323 (12) / -0.467 (9) | as the whole | - | - | +0.111 | 5,575 |
| s2 | -0.509 (3) / -0.396 (2) | as the whole | - | - | +0.125 | 5,567 |
| s3 | -0.373 (21) / -0.370 (19) | as the whole | - | - | +0.118 | 5,588 |
| v85 + islands (`probeG85i`) s1 | -0.595 (123) / -0.459 (70) | -0.595 / -0.459 | +0.186 | +0.834 | +0.091 | 9,215 |
| s2 | -0.406 (4) / -0.705 (76) | **pass / -0.101** | -0.406 | +0.318 | +0.121 | 9,233 |
| s3 | -0.503 (41) / -0.457 (40) | -0.503 / -0.457 | +0.034 | +0.847 | +0.112 | 9,207 |
| v85n + islands (`probeG85ni`) s1 | -0.407 (21) / -0.492 (24) | -0.083 / -0.032 | -0.265 | -0.407 | +0.122 | 9,261 |
| s2 | -0.341 (29) / -0.323 (25) | -0.276 / -0.277 | -0.341 | -0.082 | +0.111 | 9,310 |
| s3 | -0.252 (36) / -0.417 (36) | **pass / pass** | -0.252 | +0.467 | +0.129 | 9,314 |

- **v85 passes G3 at 135 on seed 2**: +0.040 / +0.278, no failing path, hold +0.134. It carries H1, H2, H3 and every margin
  form since v82. Seeds 1 and 3 miss by 0.32 and 0.30; seed 1's hold at fast -40 is -0.016 (one path into the D-TLB's
  RAM), which would fail the hold bar on its own.
- **The fit is deterministic.** `probeG85x_s*` (the tree whose islands were pruned) read the same three lines to the
  last digit and the same ALM as `probeG85_s*`: the pruned harness leaves the same netlist. A seed's reading is a
  property of the netlist, so "noise" between versions is the netlist's change moving the placement, not chance in one
  netlist.
- **H3 again** (worst corner, mean of three; best seed):

  | | H3 on | H3 off |
  |---|---|---|
  | alone | **-0.192; +0.040 (passes)** | -0.450; -0.373 |
  | with the islands, the pipeline's own | -0.400; -0.101 | **-0.120; pass** |
  | with the islands, the whole | -0.601; -0.503 | **-0.417; -0.341** |

  On v84 H3 off read better alone and level with the islands; on v85, two kept LUTs later, H3 on reads 0.26 better alone
  and H3 off 0.28 better with the islands. Over the two versions and twelve pairs of fits the sign changes with the
  netlist: **I cannot measure H3's cost at three seeds**; it is smaller than the spread of one design (0.3 to 0.6 ns) and
  might be zero. Its worth is 0.033 ns of period (section 176). It stays held for the author.
- **The replay's start** shows once (v85 + islands seed 1, m2_v -> rp_on_q -0.54, five levels through the divide's
  wait term: irq_take is its own node), against v84's three. **The single unit**: the amount's top bits fail in none of
  the six island fits (they failed in seven of ten before); sfn5 closes on two of the six (+0.186, +0.034) and the unit's
  worst moved to other stages: S4's clamped anchor kc from R3's E0 (-0.406, six levels), S4's first group (-0.341,
  seven), S3's product into T2 (-0.252, one level and the chain from the DSP), S7 (-0.265). **The double unit** fails on
  two (rkb from q_q / q_tag, -0.407; -0.082).
- **The nearest to the goal: v85n with the islands, seed 3**: the pipeline passes both corners (hold +0.129), the double
  unit +0.467, and the single unit is 0.252 short on one path (the DSP's product into S3's add). On v85 + islands seed 2 the
  pipeline is 0.101 short at -40 (one path, op_xc -> crl_q) and the single unit 0.406 (kc).
- **Two more forms in the single unit, from these fits** (`ppc_fpu_sfn5`, parameters KC and GR, both on in the v86 island
  trees). KC: S4's clamped anchor kc (E0 + 199, clamped to [-26, 75]) has its add and both range tests made in S3 from
  R2's E0 (R3 only copies E0), three registers and a byte; S4 keeps only the choice. GR: S4's first group with a one is
  found on T1 and on T2 apart (kept tests and priority), and neg's copy chooses between the two finished numbers last.
  Neither moves a stage. **Proof**: the miter against sfn2 (Q0 = 0) with AS, KC and GR on, six seeds, 21.0 M results, 0
  mismatches (`logs/mas5.txt`). Planted: GR_BREAK (T2's first group never 0) 16 of 16, the unit's own S5 count check;
  KC_BREAK (the anchor's low bit turned) 15 of 15 seeds run, about 28,800 mismatches a seed, the miter alone; KC2_BREAK
  (the low clamp at -20) 16 of 16, about 3,700 a seed, the miter alone (`logs/mas4.txt`, `mas5.txt`). A first KC fault at
  the high bound (76 for 75) gave 0 mismatches in 21 M results: at the bound the two clamps give the same byte, and above it
  I did not establish whether kc = 76 can ever read differently from 75; I replaced the fault rather than claim either.
  (Seeds 10-16 of one KC run printed nothing: two runs of the same fault shared an object folder and the first deleted
  it under the second. The later run of seeds 1-6 is on file.)

## 188. v86 (the MRU's early read in two copies) and the units' kc / group forms: nothing passes; the whole's best seed moves (2026-12-02)

**v86** = v85 with v84's third MRU copy taken out (`proto/ipipe86`; H3 out `ipipe86n`). The flush is a register, so the
pc's and the flush's addresses share one read behind a kept select of registers (`imu_aa`); the redirect's address keeps
its copy (`imru_r`) and the go chooses last. Same value every cycle (the MRU-read assertion against the array).
- **G1** (`logs/full86.out`, `full86n.out`): each tb 52 / 52, tbk 52 / 52, bt 12, real 12, hashes 12, tbk real 16, D- and
  I-eviction 16 + 16; **cycle counts equal to v85 / v85n on every run**; latency equal. Planted IMR_BREAK (the redirect's
  copy not written on a way's correction) 10 of 16, the assertion first; the carried as v85.
- **Area.** Map 5,642 ALM (`logs/pmap86.txt`; it does not count MLABs); in the chip 5,527-5,555 (v86), 5,489-5,516 (v86n):
  **-50 to -88 against v85**, the eight MLABs and their write.
- The island trees of v86 carry sfn5 with AS, KC and GR (187).

| fit | the whole, slow 100 / -40 (failing) | the pipeline's own | single unit | double unit | hold | ALM (chip) |
|---|---|---|---|---|---|---|
| v86 (H3 on) s1 / s2 / s3 | -0.315 (46) / -0.189 (44); -0.296 (18) / -0.235 (5); -0.463 (22) / -0.316 (11) | as the whole | - | - | +0.133, +0.095, +0.087 | 5,527-5,555 |
| v86n (H3 off) s1 / s2 / s3 | -0.273 (1) / -0.240 (1); **-0.050 (6) / -0.060 (5)**; -0.206 (25) / -0.400 (23) | as the whole | - | - | +0.105, +0.110, +0.110 | 5,489-5,516 |
| v86 + islands s1 | -1.089 (22) / -0.915 (39) | -0.332 / -0.385 | +0.050 | **-1.089** | +0.115 | 9,152 |
| s2 | -0.253 (15) / -0.268 (41) | -0.253 / -0.268 | -0.114 | +0.690 | +0.119 | 9,110 |
| s3 | -0.354 (23) / -0.311 (30) | -0.354 / -0.311 | -0.235 | +0.126 | +0.112 | 9,107 |
| v86n + islands s1 | **-0.164 (9) / -0.107 (4)** | -0.164 / -0.107 | -0.010 | +0.225 | +0.119 | 9,210 |
| s2 | -1.053 (57) / -0.995 (77) | -1.053 / -0.995 (f2_v -> imu_q, 56 paths) | -0.725 | +0.202 | +0.096 | 9,218 |
| s3 | -0.385 (4) / -0.396 (3) | **pass / pass** | -0.385 | +0.099 | +0.098 | 9,213 |

- **v86 does not pass**, alone or with the islands; v85 passed alone on seed 2 and v86 (85 ALM smaller, the same logic
  elsewhere) does not on any seed. **The nearest whole fit with the FP units present is v86n + islands seed 1: -0.164 /
  -0.107**, the pipeline (ht_s -> op_s; and fr_cnt at -40, which is the bench's injected-wait counter) and the single unit
  (-0.010) both just short. With H3 off and the islands, seed 3 has a clean pipeline in v85 and v86 both.
- **What v86's MRU form did**: on v86n + islands seed 2 its bypass (f2_v -> the write's compare against the selected
  address -> imu_q) is the worst family, -1.05 on 56 paths. The compare against a selected address put the address select
  in front of it, a level v84's three copies did not have. The 85 ALM are real; the level costs on some netlists.
- **The single unit with KC and GR**: neither kc nor the first group fails in the six fits; the unit's worst moved on
  again, to S6 (r5_q.lz -> r6_q.x, r5_q.gt0 -> r6_q.one) and S7 into the flags (r6_q.sign / sd.special -> o_fl, -0.385),
  -0.725 once. Each form removed its own path and the next stage's appeared at about the same depth: the unit is at its
  floor at 135 in the chip, -0.4 to +0.2 by seed, like the pipeline. The double unit failed once badly (-1.089, v86 s1).

**Where this leaves the step** (the gate table's rows from v83 on; worst corner, seeds 1 / 2 / 3):

| version | alone | with the islands, the whole | the pipeline's own with the islands |
|---|---|---|---|
| v83 | -0.272, -0.389, -0.053 | -0.501, -0.636, -0.889 | pass, -0.636, -0.889 |
| v84 / v84n | -0.276, **-0.146**, -0.674 / -0.184, -0.318, **-0.097** | -0.503, -0.351, -0.901 / -0.782, -0.550, -0.385 | -0.503, -0.211, -0.347 / -0.417, -0.534, -0.122 |
| v85 / v85n | -0.317, **+0.040 (passes)**, -0.298 / -0.467, -0.509, -0.373 | -0.595, -0.705, -0.503 / -0.492, -0.341, -0.417 | -0.595, -0.101, -0.503 / -0.083, -0.277, **pass** |
| v86 / v86n | -0.315, -0.296, -0.463 / -0.273, -0.060, -0.400 | -1.089, -0.268, -0.354 / **-0.164**, -1.053, -0.396 | -0.385, -0.268, -0.354 / -0.164, -1.053, **pass** |

- **The plan's rule ("two versions in a row that do not move G3"): G3 is not passed with the units present, but it
  moves.** The whole's best seed with the islands, at the worst corner: v83 -0.501, v84 -0.351, v85 -0.341, v86 **-0.164**;
  the single unit closes on none of six island fits with sfn2 (v84) and on three of twelve with sfn5 (+0.186, +0.034,
  +0.050), with -0.010 a fourth. So the work goes on. Alone, v85 passes on one seed and v86 gives it back.
- **What the twenty-four fits of this step say about the method.** (1) A seed's reading is a property of the netlist
  (187: two trees with the same netlist read the same to the digit), and any change anywhere moves every seed by 0.1 to
  0.6 ns: v86 removed eight MLABs from fetch and seed 2 alone moved from +0.040 to -0.296. (2) Each kept-term form removes
  its own path and the next appears at about the same depth on that seed: the replay, the MRU, M2's flush, the CR
  compare, fetch's tags, H3's fb_sel, the operand registers, the divider; in the single unit the amount, kc, the group,
  then S6 and S7. (3) With the FP units present the whole needs three things at once on one seed (the pipeline, the
  single unit, the double unit), each with a floor of about -0.4 to +0.2: the chance that all three land at zero or above
  on one of three seeds is small, and nothing in this step raised any of the three floors. Alone, the pipeline has passed on
  two of twenty-seven fits since v82 (v82 s1, v85 s2).
- **For the author** (none of it built or fitted):
  - The H3 decision (186, 187): its cost does not resolve at three seeds; it is worth 0.033 ns.
  - Whether the bar should be met by a seed sweep rather than seeds 1-3 (a method change, not mine to make: it is the
    gate's wording), since the reading is the netlist's and seeds 4-6 are as legitimate a build as 1-3.
  - Or a margin item that moves the floor rather than a path: the measured candidates are few. The re-stage was priced
    and dropped (165, 166). The FP units' second operand register on their own side (185) has not been tried with the
    seven-stage unit and the sfn5 forms; it is the next item of the order (the FP issue), and the instruction's design
    for it.
  - Two small items ready on paper, not built: the bench's injected-wait counter (fr_cnt / fr_c0) loaded without F2's
    hit (it exists only in the probe; it failed in three fits, to -0.39), and v86's MRU bypass compare made against the
    registered addresses (both flush's and pc's compares made, the flush choosing between finished compares) to take back
    the level v86 added.

## 189. v87 (the injected wait without F2's hit; the MRU compares from registers): no island fit passes (2026-12-02)

**v87** = v86 + the two items section 188 had on paper (`proto/ipipe87`; H3 out `ipipe87n`):
1. The bench's injected wait (fr_cnt, fr_c0) is loaded without waiting for which F2 / F3 event it is. They are read only
   while fr_q is up and fr_q rises only on an event; with no redirect pending they take the value an event would give
   (an injected miss always makes F2's word bad; F3's wrong target and a soft redirect wait none), with one pending they
   count down as before. Checked every cycle a redirect is pending against v86's chained form, kept beside it in the
   bench. (This logic exists only for the bench's injection; in the real core it is constant.)
2. The MRU bypass's compare made against both registered addresses (pc's and the flush's), the flush (a register)
   choosing between the two finished compares; v86 compared against the selected address.
- **G1** (`logs/full87.out`): tb 52 / 52, tbk 52 / 52, bt 12, real 12, hashes 12, tbk real 16, D- and I-eviction 16 + 16;
  **cycle counts equal to v86 on every run**; latency equal. Planted IME_BREAK (the flush's compare not taken) 15 of 16,
  the MRU assertion first. **Planted FRK_BREAK (F3's wrong target taken as a wait) is weak: 0 of 16 in the plain runs and
  2 of 16 with wrong BTB targets injected (`logs/sim_v87_FRK_bt.txt`)**, caught each time by the new check: the fault
  needs an injected I-miss in F2 in the same cycle as a wrong BTB target in F3, which the bench makes rarely. Below the
  8 of 16 standard; recorded as a gap, not passed over. The carried faults as v86.
- **Area.** Map 5,605 (`logs/pmap87.txt`); in the chip with the islands 9,131-9,248.

| fit | the whole, slow 100 / -40 (failing) | the pipeline's own | single unit | double unit | hold |
|---|---|---|---|---|---|
| v87 + islands s1 | -0.488 (55) / -0.378 (30) | -0.488 / -0.373 (exc_q -> imu_q) | -0.305 | -0.468 | +0.118 |
| s2 | -0.455 (31) / -0.848 (15) | -0.338 / -0.255 | -0.455 | +0.176 | +0.148 |
| s3 | -0.351 (22) / -0.394 (18) | -0.351 / -0.394 | -0.104 | +0.913 | +0.111 |
| v87n + islands s1 | -0.644 (47) / -0.672 (27) | -0.644 / -0.672 (op_xc -> lk_pv) | +0.052 | +0.124 | +0.116 |
| s2 | -0.398 (5) / -0.428 (16) | -0.208 / -0.160 | -0.398 | +0.202 | +0.120 |
| s3 | -0.231 (44) / -0.293 (25) | -0.231 / -0.293 | +0.028 | +0.196 | +0.074 |

- **No fit passes.** The whole's best seed: v83 -0.501, v84 -0.351, v85 -0.341, v86 -0.164, **v87 -0.293**: v87 gives back
  half of v86's step. The single unit closes on two of six (+0.052, +0.028), the double on five of six.
- **The two forms**: fr_cnt does not appear in the six fits; the MRU's read does once (exc_q -> imu_q, -0.488: the flush's
  side of the address, not the compare). Both did what they were for and the floor moved elsewhere, as in every round of
  this step.
- **I stop here and report** (the plan's rule: two versions, v86 and v87, after the last one that moved the whole by
  more than a few hundredths, and four rounds of the same method). Section 188's list for the author stands; v85 remains
  the version that passes G3 alone, on seed 2.

## 190. The offenders ranked over every gate fit of v84-v87; the highest is the single FP unit, and in it S7 (2026-12-02)

Decided 2026-12-02 (after 189): slack closes before anything moves on; the FP issue, group D and group F wait. Find the
highest offender and make it better, by its structure, not another single-path kept term.

**Method** (`tools/rank.py`; `logs/rank_isl.txt`, `rank_isl5.txt`, `rank_isl_st.txt`, `rank_isl5_st.txt`, `rank_alone.txt`).
Every endpoint with negative slack at slow 100 in each fit's `probe_worst.txt` (one path an endpoint: slack, levels,
routing, cell); slow -40 from `fail_sys_sn40.txt`. A family is (source register, sink register) with bits and duplicates
folded; a block is the part of the design its sink belongs to. "Worst" = the number of fits whose worst path is in it;
"fails" = the number of fits with any failing endpoint in it; TNS = the sum over failing endpoints of all those fits.
The island set is all 24 island fits of v84-v87 (H3 on and off, seeds 1-3; v84's with sfn2, the rest with sfn5); the
alone set is the 18 alone fits of v84-v86.

**By block, with the FP islands (24 fits)**:

| block | worst | fails | TNS (ns) | endpoints | worst (ns) |
|---|---|---|---|---|---|
| **the single FP unit, all stages** | **9** | **19** | -17.46 | 126 | -0.725 |
| exception entry / commit (WB -> SRR1, the TLB LRU bits) | 2 | 8 | -24.31 | 130 | -0.595 |
| fetch, other than the MRU (the I-cache's RAM addresses, tags, fill flags, pc) | 0 | 11 | -11.94 | 82 | -0.524 |
| the double FP unit | 3 | 7 | -11.31 | 36 | -1.089 |
| flush / replay / miss state | 0 | 7 | -8.45 | 58 | -0.541 |
| operand registers (into) | 3 | 14 | -8.40 | 63 | -0.534 |
| the store log's merge (H3, or FM1 with it off) | 0 | 9 | -7.59 | 43 | -0.505 |
| M1 / M2 / WB data and control | 0 | 12 | -7.20 | 56 | -0.479 |
| CR / XER bits (record forms, the compare, the carry) | 3 | 16 | -6.29 | 38 | -0.411 |
| hold / head / issue | 0 | 10 | -4.21 | 31 | -0.423 |
| D-cache arrays and their writes | 0 | 7 | -3.17 | 44 | -0.417 |
| fetch: the MRU's early read | 2 | 5 | -2.64 | 7 | -1.053 |
| the D-side lookup from EX (micro-TLB) | 2 | 9 | -2.44 | 11 | -0.644 |
| multiply / divide | 0 | 4 | -0.87 | 7 | -0.276 |
| predecode | 0 | 6 | -0.54 | 7 | -0.184 |

The sfn5 fits alone (v85-v87, 18): the single unit worst in 6, fails in 13, TNS -12.40; next the exception entry (2 / 8 /
-24.31, all of it two wide buses in two fits), the double unit (2 / 4 / -6.40), the CR bits (2 / 10), the operands (2 / 9),
the MRU read (2 / 5), the lookup (2 / 9).

**Alone (18 fits)**: operand registers (into) worst in 5, fails in 12, TNS -5.12; fetch (other) 3 / 9 / -3.99; the store
log merge 2 / 5 / -3.39; hold / head 2 / 7; CR bits 2 / 8; multiply / divide 0 / 4 / -8.56 (one fit, 48 endpoints).

**The families with the most TNS (islands)**: wb_exc -> dlru (32 bits, one fit, -8.95, 3 levels, 5.3 ns routing);
run_e -> srr1_q (one fit, -8.87, 4 levels); q_q / q_tag -> rkb (the double unit, four fits each, to -1.089, 5-7 levels);
g_m1.pm -> r3_q.t2 (the single unit's product into S3's add, two fits, 42 endpoints, 1 level and the chain); wb_ea / wb_v /
m2_ea -> fb_sel (H3 or FM1); r_op -> r1_q.shh (gone since sfn5).

**The single unit by stage, sfn5 fits (18)**: S7 (R6 -> the result and flags register) worst in 3, fails in 11, TNS -4.25,
6-8 levels: r6_q.sd.special -> o_res (five fits, -0.725), r6_q.sign -> o_res / o_fl (seven, -0.398), r6_q.sd.rmode, r6_q.g,
r6_q.d25 -> o_res; then S3 (the product into T2, 1 / 2 / -3.88), S4 (kc and the group: 2 / 2, gone with KC / GR), S6 (0 / 3,
r5_q.gt0 / sd.special / lz -> r6_q.one / keep / x, 6 levels), S2 (0 / 3).

**The highest offender is the single FP unit, and in it S7.** Across fits it is the worst path more often than any other
block (9 of 24; 6 of 18 with sfn5) and fails in four fits of five. In S7 every failing path runs from one of R6's mode,
sign, special or guard registers through the rounding increment into the 29-bit add of the fraction, then the result's
priority and the carry's choice: the increment sits in front of the add.

## 191. Fix 1: the single unit's S7 restructured (sfn5, parameter SR) (2026-12-02)

**On paper first.**
- *The cycle.* S7: R6 -> the result (64 bits), the flags and the class -> the output register (in the island the harness's;
  in the core the result register the FP issue reads). What shares it: the rounding increment, the fraction's add (29
  bits), the exponent candidates' choice (bsel), the five-way result priority (special, zero, overflow, flush to zero,
  normal), FPRF, FR / FI / OX, and sfn2's final 2:1 by the rounding carry (c1) between two finished results.
- *What is deep.* The increment inc7 is a function of seven registers (rmode's two bits, sign, special, g, x, lsb): two
  levels. It gates the add's second input, so every path from those seven runs increment -> chain -> result priority ->
  the carry's 2:1: six to eight levels. special also feeds the increment only to zero it, though a special result never
  reads the fraction.
- *The form.* (1) S6 registers two mode bits from R5's rmode and sign: rne (round to nearest) and rup (round away from
  zero: +inf with a positive sign, -inf with a negative one). The increment is then one LUT of five registers (rne, rup,
  g, x, lsb). S6's new logic is one LUT a bit from R5 registers, beside S6's existing paths (which start at lz, gt0, the
  special flag): no S6 path is lengthened. (2) special leaves the increment; FR gets ~special explicitly (the only reader
  that relied on the zeroed increment); c1 may now be 1 on a special, which only chooses between two copies of the same
  special result (both sides' result, class, overflow and FI are equal when special: checked by the miter). (3) Both
  fractions are made from registers: fa0 = z & keep (no add) and fa1 = fa0 + one (the add with no gate in front), and the
  increment chooses between them after the chain.
- *Levels after.* g / x / lsb / rne / rup -> inc7 (1) -> the fraction's 2:1 (2) -> the result priority (3-4) -> c1's 2:1
  (4-5); special -> the priority (1-2) -> c1's 2:1; z / keep / one -> the chain -> the 2:1 -> the priority -> c1's 2:1.
  Two levels off every family the ranking names, none added elsewhere.
- *Cycles.* None: the same stages, the same latency, the same values (the miter is the proof).
- *ALM.* Two registers in R6; the 2:1 on 23 fraction bits; the add loses its gate (about level): about +15 ALM in the
  chip, inside the FP units' figure, no MLAB, no M10K.
- **Proof** (`tools/mas.sh`, `logs/mas6.txt`): sfn5 with AS, KC, GR and SR against sfn2 (Q0 = 0), six seeds, 21.0 M results, **0
  mismatches**. Planted SR_BREAK (-inf's sign taken as +inf's in rup) 16 of 16, about 474,000 mismatches a seed; SR2_BREAK
  (always the incremented fraction) 16 of 16, about 1,480,000 a seed; both caught by the miter alone.
- **Measured** (`wt/pZ85s`: v85 + the islands, sfn5 with AS / KC / GR / SR, H3 on as in v85; `fits/probeG85s_s1..3`):

  | fit | the whole, slow 100 / -40 (failing) | the pipeline's own | single unit (slow 100) | double unit | hold |
  |---|---|---|---|---|---|
  | s1 | -0.461 (36) / -0.754 (29) | -0.444 / -0.446 | -0.461 (S5: r4_q.grp -> r5_q.gt0) | +0.601 | +0.101 |
  | s2 | -0.237 (27) / -0.494 (8) | -0.237 / -0.063 | -0.064 (S5; -0.494 at -40, the same path) | +0.088 | +0.053 |
  | s3 | -0.364 (13) / -0.416 (9) | -0.364 / -0.416 | **+0.407** | +0.534 | +0.122 |
  | v85 + islands, sfn5 AS only (187), for comparison | | -0.595 / -0.459, pass / -0.101, -0.503 / -0.457 | +0.186, -0.406, +0.034 | +0.834, +0.318, +0.847 | |

  **S7 fails in none of the three fits** (it failed in eleven of eighteen). The single unit's worst moved to S5 (lz's group ->
  dd's sign tests, gt0 / gt25: five levels and two chains) on two seeds and the unit closes on the third with +0.407. The
  pipeline (unchanged v85) is now the larger miss on every seed: -0.444, -0.237, -0.416. **No fit passes G3**; the gate's
  reading is now the pipeline's.
- **Fix 1b, built and proved, not fitted: S6's masks (sfn5 SK).** keep / one for the count's own place made from R5's dd
  alone, the two fixed masks constant, the tiny / far tests (one LUT each from R5's registers) choosing last: three
  levels where six were (the S6 family of 190). Miter 21.0 M results, 0 mismatches; planted SK_BREAK (d = 25's one a place
  low) 16 of 16, the unit's own lookahead check (`logs/mas7.txt`). It is on in `proto/fpas` now; the next island tree
  takes it.
- **The bench gap of FRK_BREAK closed**: a new bench part (`v*ist`: an injected I-miss in one fetch in four with wrong BTB
  targets, 16 seeds; added to `tools/full85.sh`) catches it 14 of 16 (`logs/sim_v87_FRK_st.txt`, the new check every
  time) where the old parts caught it 2 of 16; v87 itself passes the part 16 of 16.

## 192. The next offender: the operand registers' inputs; the fix on paper (not built) (2026-12-02)

**The ranking again, all 45 fits** (`logs/rank_all45.txt`: the 24 island fits of v84-v87, v85 + SR's three, the 18 alone):
the single unit (all stages) worst in 10, fails in 21; **the operand registers (into) worst in 8, fails in 27, TNS -18.8 ns**;
the CR / XER bits 5 / 25; fetch (other) 4 / 21; hold / head 3 / 19; the MRU read 3 / 12; the double unit 3 / 7. With the
single unit's S7 gone, the pipeline's operand inputs are the block that is worst most often and fails most often.

**What the operand family is made of** (124 failing endpoints, 45 fits; `tools/rank.py` and the breakdown in the
scratch of this session, by source):

| source | endpoints | fits | TNS | worst | levels | routing / cell |
|---|---|---|---|---|---|---|
| the head (ht_a / hr_a / ht_b / hr_b / ht_s) | 60 | 17 | -8.89 | -0.460 | 3.9 | 4.71 / 2.23 |
| M2's value (m2_word, m2_res) | 23 | 8 | -4.07 | -0.489 | 3.6 | 5.20 / 1.75 |
| WB's value (wb_res) | 13 | 5 | -1.60 | -0.333 | 3.0 | 4.99 / 1.89 |
| the register file's MLAB read | 8 | 4 | -1.60 | -0.534 | 4.0 | 4.75 / 2.38 |
| the forward selects (fs_*) | 8 | 4 | -1.18 | -0.420 | 3.6 | 4.88 / 2.03 |

By sink: op_x 30, op_xb 28, op_y 23, op_yb 12, op_xc 9, op_s 7, op_ya 6. The largest single source is **ht_a** (26
endpoints): the "TGPR shadow" flag, which makes fsh_x, which makes **en_x, one kept 2-bit select shared by all five x
groups** (x, xb, xc, xa, xm: 32 + 32 + 32 + 12 + 32 bits), and ot_x, one kept value shared by them too. The levels are three
or four; the time is routing: one select and one MLAB word fan out to five groups that sit beside five different
consumers (the ALU, the rotator, the compare, the lookup's adder, the DSPs).

**The structure the paths ask for: each operand group self-contained beside its consumer.**
- *The cycle.* RR (the issue cycle): the head's registers (hr_* the file's address, ht_* the shadow flag, fs_* / fsg / fx the
  forward selects, all loaded a cycle ahead by the head's load code) -> the file's MLAB read and the forwards' AND-OR ->
  the group's 4:1 -> the operand register. Shared with nothing else in the group; the head's load (the previous cycle)
  gets more register loads.
- *The form.* Per group g (x, xb, xc, xm, xa; y, yb, yc, ym, ya; s): its own copy of the select registers (fs_g, fsg_g,
  fx_g, ht_g, `preserve`, loaded with the same D as today's), its own en_g and ot_g LUTs, and for the groups that fail on
  the read (x, xb, y, yb; the others keep today's shared copy) its own MLAB copy of the file with its own copy of the
  address register (hr_g). Each group's inputs then have a fan-out of its own 32 bits, and the fitter can put a group's
  registers, its select copies and its MLAB beside its consumer.
- *Levels.* Unchanged by construction (three to four); the routing a hop is what it buys: from one shared node feeding
  160 LUTs across the pipeline to one node a group.
- *Cycles.* None: the same registers loaded the same cycle with the same values.
- *ALM, chip figures.* Four more MLAB copies of the 32 x 32 file (two MLABs each: about 80 ALM), about 60 more registers
  (the select and address copies: about 30 ALM), the en / ot LUTs per group (about 20): **about +130 ALM in the chip**.
  The line: v85 in the chip is 5,578-5,615; the projection kept with chip figures for what is built is about 1,400 free
  (186: the map's figures leave MLABs out); +130 leaves about 1,270, above the 1,200 line but close. This is the point at
  which the line has to be recounted from the chip for the whole projection before building.
- *Proof planned.* Assertions that every group's select copies equal the originals every cycle and every group's
  operand equals today's nx_*; planted faults on one copy's load (a select copy, an address copy, an MLAB copy's
  write); the whole bench with the new `ist` part; cycles equal to v85.
- **Not built in this session.** The next for the single unit is S5 (lz's group -> gt0 / gt25): the per-group candidates
  of dd (g x 16 - kc + c[g]) made in parallel and chosen by the group last.

## 193. The operand inputs read node by node: section 192's form is the wrong form; v88 instead (2026-12-02)

**The ALM line recounted from chip figures first** (fit reports of `fits/probeG85_s*` and `probeG85s_s*`, "ALMs needed"
by entity):

| line | chip ALM | source |
|---|---|---|
| the integer half, v85 | 5,578-5,615 | `probeG85_s1..3` (alone); with the islands the same logic reads 5,655-5,692, the difference being the measurement harness (fz_l, the fold) |
| the double FP unit (`ppc_fpu_fma` in `dfmc_top`) | 2,368-2,383 | `probeG85s_s1..3` (the harness's own 141-143 left out) |
| the single FP unit (`ppc_fpu_sfn5`) | 961-970 | the same (the harness's own 48 left out) |
| the FP units' rest (conversions, divider, frsqrte), unchanged forms | 890 | today's 4,120 - 2,025 - 1,205 (section 84) |
| the FP issue, FPR file, FPSCR, FP load / store | 1,330 | estimate (section 84, +/- 400; 471 of it today's fitted entities) |
| group D, group F (held to today's) | 187 + 358 | section 84, map figures (no chip figure exists) |
| top-level glue | 280 | section 79 |
| **the finished CPU** | **about 12,013** (worst of each range) | **about 1,315 free against 13,328**, 115 over the 1,200 line |

Section 192's form at its own estimate (+130) leaves about 1,185: on the line or just under it. Its estimate also leaves out
the "own ot" it names: x's others are two LUTs a bit (64 a 32-bit group), y's four (128), and four more x groups and four
more y groups would be about 650 LUTs, about 330 ALM more. With them the form breaks the line by about 300.

**The fit's own paths, node by node** (`tools/opnodes.tcl` on the kept `probeG85s_s1`: the forty worst paths into op_*, each
cell and hop with its fan-out). The worst, ht_a -> op_x[23] at -0.444:

    ht_a  --1.757-->  fsh_x (LUT, fan-out 32)  --2.141-->  ot_xw[23]  --0.238-->  ot_x[23]  --0.237-->  nx_xb[23]  --0.599-->  op_x[23]
          cells 0.487 + 0.082 + 0.478 + 0.507, setup 0.613

- **en_x is on none of the forty.** Section 192 read the family as en_x's fan-out to five groups; the time is in fsh_x, the
  shadow's select fs_x[4] && ht_a, which the synthesis made one LUT shared by en_x and the 32 bits of ot_xw. That LUT
  and its two hops are 4.4 ns of the 7.4. fs_s[4] -> op_s (-0.420) is the same shape through fsh_s; ot_x itself has a
  fan-out of three (the groups' choices already share it).
- **M2's value into y** (m2_res -> op_yb -0.283, -> op_ym -0.260): m2_res -> m2_val (fan-out 6) -> oa_y -> ot_y -> nx_yb.
  v64 wrote oa_y from m2_res and m2_word apart so that y would not pass m2_val; the synthesis recognised m2_val inside it
  and shared it back. Four levels where v64 drew three.
- So section 192's per-group copies of the select registers would leave both paths as they are: a group's own fsh would
  still be a LUT with 32 loads in front of its own ot. Only copying ot per group would localise them, and that is the
  +330 that breaks the line. **I do not build section 192's form.**

**The form built instead, v88** (`proto/ipipe88`): the two shared LUTs taken out of the operand inputs, each by making the
input a register.
- *The shadow's select as a register.* fh_x / fh_y / fh_s are loaded in the same branch, the same cycle, as fs_x / fs_y /
  fs_s, by the same function (fsel's file term) with the uop's new shadow bit in place of its reads-a-register bit:
  fh_p = fsel4(dd, t_p, f) = fs_p[4] && ht_p. The shadow bits ta / tb / ts (the slot reads a GPR, MSR[TGPR], the register
  0-3) are made as F3 loads from F2's decode, and recomputed for a step's rS (lmw / stmw count it). So fh_p's D has
  fs_p[4]'s shape and inputs (section 163's objection, that the decode does not fit in fs_p[4]'s full LUT, does not
  arise: nothing is decoded there). ht_a / ht_b / ht_s are left only for the assertion; the synthesis removes them.
- *y's M2 term from its own copy of M2's register* (m2_ry, dont_merge, the same D as m2_res): nothing else reads it, so
  m2_val cannot be shared into oa_y.
- *The cycle.* RR, as before; the new loads are in the issue tracking's cycle (fh_p beside fs_p) and in F3 (the uop's
  three bits from F2's registers: two LUTs). *Levels.* The shadow select -> op: four LUTs to three (fh -> ot_pw -> ot_p ->
  nx), the 1.76 ns hop and a LUT gone. M2 into y: four to three. Nothing else lengthened: fs_p's D unchanged; fh_p's D
  is fs_p[4]'s copy.
- *Cycles.* None: the same registers chosen in the same cycle with the same values (asserted every issue).
- *ALM.* Three bits through the queue, the head and EX (about 10 registers and an MLAB column at most), three fh
  registers, 32 for m2_ry, less ht_a / ht_b / ht_s: **about +20 to +35 in the chip**. The line stays about 1,280 free.
- *Proof.* Assertions: fh_p == fs_p[4] && ht_p at every issue; m2_ry == m2_res every cycle. Planted: TGB (the s bit tested
  on rS[4:3]), FHQ (x's select from ua), HST (a step's rS bit not recomputed), MRY (y's copy without the product's word);
  SHR and YGR carried. A counter (COV88): shadow reads at issue 100-9,999 a run on 7 of 8 first runs; **a step's rS as a
  shadow never occurs in the bench** (no lmw / stmw inside a TGPR handler), so HST cannot be caught there: that branch is
  the same expression as the head's own ht_s load (hn_rs = hs.rs), equal by construction, and not exercised.
- *First look* (`logs/sim_v88_cov.txt`, 4 seeds x ROTF 0 / 1): 8 of 8 pass, every cycle count equal to v85's.
- Also launched before v88, so that SK is measured on its own: `wt/pZ85k` = `pZ85s` with sfn5 SK on (`fits/probeG85k_s*`).

**SK measured** (`wt/pZ85k` = pZ85s + sfn5 SK; `fits/probeG85k_s1..3`; 135, rest relaxed, the bar in synthesis and the fitter;
`tools/h3tab.py`):

| fit | the whole, slow 100 / -40 (failing) | the pipeline's own | single unit | double unit | hold | ALM (probe, chip) |
|---|---|---|---|---|---|---|
| s1 | -1.126 (24) / -0.974 (27) | -0.295 / -0.206 | **+0.088** | -1.126 (q_tag -> rkb, 7 levels) | +0.121 | 9,201 |
| s2 | -0.218 (10) / -0.230 (9) | -0.218 / -0.230 | **+0.274** | +0.898 | +0.123 | 9,201 |
| s3 | -0.474 (44) / -0.569 (25) | -0.474 / -0.569 | **+0.189** | +0.361 | +0.104 | 9,195 |

- **The single unit closes on all three seeds** for the first time (SR alone: -0.461, -0.064, +0.407). S6 fails on none.
- The pipeline is the miss on every seed, and the operand inputs lead it on two: s3 m2_res -> op_y -0.474 and -> op_yb
  -0.35 (four levels: the m2_val family v88 takes apart), s2 wb_res -> op_xb -0.218 (three levels), s1 ht_a -> op_xc / op_xm
  -0.19 (the fsh family). The double unit's q_tag -> rkb is back on s1 (-1.126), as on v86 s1.

**GT, the single unit's S5 (next queued; built and proved while v88's bench ran).** dd = 16 grp + c[grp] - kc, so dd > 0 is
{g, c[g]} > kc and dd > 25 is {g, c[g]} > kc + 25: one 8-bit compare a group from R4's registers (signed by the top bit
turned), the group choosing last; kc + 25 is its own add from E0 in S3 (k3_v25) and clamped in S4 as kc is (r4_q.k25).
Levels from r4_q.grp: five and two chains -> two LUTs; from kc / c: a compare's chain and two LUTs. dd itself is left as
it was (+1.43 or better on every fit). ALM: ten 8-bit compares, an 8-bit add and 16 registers, about +25. Proof
(`logs/mas8.txt`, `mas8b.txt`): miter against sfn2, 21.0 M results, 0 mismatches; planted GT (kc taken for kc + 25) 16 of
16, GT2 (group 1 takes group 0's test) 16 of 16; GT3 (group 3 takes group 2's) 0 of 16: the bench's operands almost
never cancel 48 places with kc where the two groups' tests differ (COVGT, two seeds: group 1 against group 0 and group 4 against group 3 over 1,000 times each, group 2 against group 1 at least once a seed, group 3 against group 2 never). Every group's test is the same
expression in a loop, so group 3 is covered by construction, not by the stimulus. GT goes into v88's tree with SK.

**Bench pass v88** (`logs/full88.out`): tb 52, tbk 52, bt 12, real 12, hashes 12, tbk real 16, D- and I-eviction 16 + 16, ist 16:
all pass; **cycle counts equal to v85 on every run** (204 runs, v85's ist run for it, `logs/sim_v85ist.txt`); the 43 latency
loops equal (`logs/lat88_diff.txt` empty). Planted: TGB 11, FHQ 16, MRY 16 of 16, each caught first by its assertion; SHR and
YGR carried 16 / 16; the eleven carried from v85 as v85 (8 to 16). **HST 1 of 16: weak.** A step of lmw / stmw whose rS is a
TGPR shadow occurs about once in sixteen runs (stmw r0-r2 inside a TLB-miss handler); when it occurs the assertion catches
it at once. The branch is the head's own ht_s expression (hs.rs) and is equal by construction; a directed case would be
needed to make it strong.

## 194. v88 and GT measured with the islands: the single unit closes; the operand family stays, at three levels (2026-12-02)

**Measured** (`wt/pZ88` = v88 + the islands, sfn5 with SR, SK and GT, H3 on; `fits/probeG88_s1..3`; 135, rest relaxed, the bar
in synthesis and the fitter):

| fit | the whole, slow 100 / -40 (failing) | the pipeline's own | single unit | double unit | hold | ALM: pipeline / single (chip) |
|---|---|---|---|---|---|---|
| s1 | -0.898 (103) / -0.726 (140) | -0.898 / -0.726 | +0.126 | +0.962 | +0.107 | 5,661 / 984 |
| s2 | -0.392 (24) / -0.248 (8) | -0.392 / -0.248 | +0.391 | -0.185 | +0.121 | 5,629 / 982 |
| s3 | -0.812 (62) / -0.583 (49) | -0.812 / -0.583 | +0.216 | +0.566 | +0.133 | 5,700 / 978 |
| v85 + SK (193), for comparison | | -0.295, -0.218, -0.474 | +0.088, +0.274, +0.189 | -1.126, +0.898, +0.361 | | 5,648-5,668 / 957-960 |

- **No fit passes G3.** The single unit closes on all six fits since SK (+0.088 to +0.391); with GT its S5 fails on none
  (+0.126 / +0.391 / +0.216 against SK's +0.088 / +0.274 / +0.189). GT costs +22 ALM in the chip (978-984 against 957-960).
- **v88 did what it was drawn to do and the pipeline did not get better.** The shadow family is gone (ht_a / fs_s[4] -> op_*
  fail on none of three; four in SK's), M2's word into y is three levels; v88's ALM is +6 in the mean. But the operand
  registers still fail on every seed, now at three levels with 5.1-6.0 ns of routing: fs_x[3] (WB's select) -> ot_xw ->
  ot_x -> nx -> op_xb -0.660 (5.85 ns routing), m2_word -> op_x / op_xb -0.392 / -0.360, wb_res -> op_xc / op_xm -0.313,
  and the pipeline's own worst is worse than v85 + SK's on all three seeds (mean -0.70 against -0.33). fh_x's own D failed
  once (-0.482, hp -> fh_x, five levels, s1) where fs_x[4]'s did not: the copy is placed apart from its twin.
- This is v72's result again (section 150's table, 2026-12-01): taking a level out of the operand network does not move it,
  because the time is in the hops, about 1.5-2 ns each around the operand registers. Three zero-cycle forms on these paths
  are now measured, each doing what its paper said and none closing: v66 (grouping), v72 (three levels from every source),
  v88 (every select a register, no shared LUT). **v88 is not carried.**

**The ranking on the nine sfn5 fits since SR** (`logs/rank_isl9.txt`; G85s, G85k, G88):

| block | worst | fails | TNS (ns) | worst (ns) |
|---|---|---|---|---|
| operand registers (into) | 3 | 7 | -15.06 | -0.660 |
| the double FP unit (the operand pre-count, q_tag / sb -> rkb, 6-7 levels) | 1 | 2 | -8.57 | -1.126 |
| fetch, other (f3_v -> fr_pc, qn -> il_pg / fr_cnt) | 1 | 5 | -7.95 | -0.514 |
| hold / head / issue (run_ai -> hr_a, m2_v -> h_pq) | 1 | 4 | -7.40 | -0.711 |
| M1 / M2 / WB data | 0 | 5 | -7.27 | -0.678 |
| CR / XER bits (op_yc -> crl_q) | 1 | 6 | -4.08 | -0.812 |
| the single FP unit | 1 (S5, SR's fit) | 2 | -0.53 | -0.461 |

**Where this leaves the instruction's loop.** The highest offender is still the operand registers' inputs, and every
zero-cycle form of them on file has been measured without a gain; what is left for them (section 165) is the operand choice
split over two stages, which costs a cycle on every dependent pair (+3.3 % / +5.1 % of the busy frame by the model). By the
author's rule that is a stop: I report rather than build it. The double unit's pre-count is the next block by TNS and is
deep (six to seven levels, a structural candidate at zero cycles inside the unit), but it fails in two fits of nine and
the pipeline fails in all nine: fixing it alone cannot pass G3.

**The ALM line after this round** (chip): pipeline 5,629-5,700 (v88) / 5,648-5,668 (v85 + SK), single unit 978-984 with GT,
double 2,370-2,378; the finished CPU at the worst of each range with v85 (not v88) and GT: about 12,022 with v85's alone figure (5,615), 12,075 with its figure beside the islands (5,668, the harness's fz_l and fold included): **about 1,250-1,305 free**, 50-105 over the 1,200 line.

## 195. The operand inputs by hop, not by level: the shadow out of the read, WB at two LUTs, M2's registers copied for the network (design note, 2026-12-02)

**Method.** `tools/opnl.tcl` (opnodes.tcl with each point's location) on the kept `probeG85k_s1..3` and `probeG88_s2`: the 120
worst paths into op_*, point by point; `tools/opnlsum.py FIT` lists each path's hops (LABs travelled / ns) and the mean of
each hop in order by source family. Outputs `fits/<fit>/opnl.txt`.

**What the hops say** (mean distance / delay of each hop in order, first hop = the source register to its first LUT):

| fit | family (levels) | worst | hop 1 | hop 2 | hop 3 | hop 4 | hop 5 |
|---|---|---|---|---|---|---|---|
| G85k s2 (v85's best) | wb_res -> op (3) | -0.218 | **20.2 / 2.24** | 9.4 / 1.50 | 0.9 / 0.45 | 0.3 / 0.35 | |
| | m2_word -> op (3) | +0.061 | 9.2 / 1.52 | 5.8 / 1.70 | 3.2 / 0.85 | 1.2 / 0.42 | |
| | hr_a -> op, through the shadow's 4:1 (4) | +0.095 | 6.5 / 1.32 | 4.2 / 1.10 | 5.6 / 1.11 | 0.7 / 0.36 | 0.8 / 0.48 |
| G85k s1 | ht_a -> fsh -> op (4) | -0.190 | 0.0 / 0.28 | 5.6 / 1.31 | 7.5 / 1.34 | 2.6 / 0.84 | 0.3 / 0.40 |
| | the shadow flops (u_rf sh) -> op (4) | -0.066 | 4.1 / 1.10 | 5.4 / 1.01 | 3.3 / 0.84 | 3.6 / 1.22 | |
| | hr_a -> op, the shadow's 4:1 (4) | -0.011 | 4.1 / 1.15 | 1.7 / 0.57 | 7.1 / 1.19 | 3.4 / 1.09 | 0.9 / 0.43 |
| G85k s3 | m2_res -> m2_val -> oa_y -> ot_y -> nx (4) | -0.474 | 10.0 / 1.45 | 5.3 / 1.06 | 2.8 / 1.05 | 4.1 / 1.05 | |
| | fs_y[4] -> fsh_y -> ot_yw -> ot_y -> nx (4) | -0.232 | 4.0 / 0.71 | 2.9 / 1.22 | 3.6 / 0.88 | 6.6 / 1.34 | |
| | h.yctr -> ob_y -> ot_y -> nx (3) | -0.099 | 5.0 / 1.46 | 12.0 / 2.11 | 7.1 / 1.38 | 0.0 / 0.12 | |
| G88 s2 | m2_word -> m2_val -> ot_x -> nx (3) | -0.392 | **20.7 / 2.00** | 6.2 / 1.43 | 8.2 / 1.10 | 0.3 / 0.28 | |
| | m1_rf / m1_cz -> m1_res -> oa_y -> ot_y -> nx (4) | -0.239 | 1.0 / 0.44 | 10.0 / 2.03 | 3.0 / 0.69 | 12.0 / 1.18 | |
| | wb_res -> op (3) | +0.384 | **29.8 / 2.26** | 5.4 / 0.94 | 3.6 / 0.66 | 0.2 / 0.45 | |

- **The operand cluster itself is compact; the sources are not.** On the worst paths the last two hops (ot -> nx -> op) are
  0-1 LAB, 0.2-0.6 ns. The time is in the first one or two: WB's result register sits 19-30 LABs from the operand LUTs
  (X29 against X48-53 on G85k s2), M2's word 9-22. They sit by the D-cache's RAM columns and the store path, which are
  their other loads and their D inputs.
- **Four families of the twelve go through the TGPR shadow** (fsh, the shadow flops, the head's numbers through the
  shadow's 4:1): they are the worst on s1 and among the worst on s3. v88 took the select out (fh_p) and left the 4:1
  of the shadow words on the read.
- **M2 into y is four levels in v85** (the synthesis shares m2_val into oa_y, as section 193 found), and M1 into y is four
  in v88 (m1_res, a shared LUT, in front of oa_y).
- The D-side slack of each source register (worst into it, the same six fits): m2_word +0.92 to +1.49 (the RAM's word,
  one to three LUTs); m2_res +0.27 to +0.46 (-0.68 on G88 s1); wb_res +0.03 to +0.52 (-0.28 on G88 s1); fs_x / fs_y +0.04
  to +1.34. So a copy of M2's word can move a nanosecond towards the operands and pay for it on its own D path; a copy
  of wb_res cannot (its D path is as tight as the operand path, and the fitter's own duplicates of it sit beside the
  original, X29_Y6).
- **The flush's bubble, measured** (`proto/ipipe89m`, v85 with a counter; tb 8 runs, tbk 8 runs, 12 to 10,072 TGPR changes a
  run): from exc_q (cycle c; MSR is written at its end) the first issue is at c + 4 at the earliest, on every run; the
  first file write after a TGPR change at least seven cycles after it. The drain blocks issue in c + 1, c + 2; fetch
  delivers no earlier than c + 4.

**Candidates, each priced and proved on paper.**

*A. The shadow out of the read: the TGPR bank swapped into the file's rows at the flush (chosen).*
- The form. MLAB rows 0-3 always hold the *active* bank's GPR0-3 (TGPR0-3 while MSR[TGPR] = 1); the four flip-flop words
  hold the inactive bank. Every write to r0-r3 goes to the MLAB rows, whichever bank. When a flush changes MSR[TGPR], the
  rows and the flops are exchanged, one row a cycle, through the flops as a shift register: in each swap cycle row k
  is written from sh0 while port s reads row k (its old word), and sh0 <= sh1, sh1 <= sh2, sh2 <= sh3, sh3 <= the old
  word. After four cycles the rows hold the new bank in order and the flops the old one in order.
- The cycle. The four swap cycles are c (the exc_q cycle), c + 1, c + 2, c + 3; the first issue that can read a row is at
  c + 4, and it reads rows written at the end of c + 3 (written-last-edge, read-now, as every file read after a WB write
  today). To start in c the change must be known as a register in c: tgc_q, loaded in the same branch as exc_q with
  "MSR[TGPR] after this flush != MSR[TGPR] now", from the same terms MSR's write uses (path 1, M2 -> WB: a fault with a
  TLB-miss cause sets it, rfi clears it, mtmsr takes m2_y's bit, any other sync keeps it; path 2, the held WB uop's
  translation fault: t_cq a TLB-miss cause and not the alignment case). The drain is made 3 instead of 2 for that flush,
  so issue is blocked in c + 3 by construction as well as by the fetch (measured: never an issue there).
- Zero cycles: no stage, no stall in steady running; the only change to issue is the drain's third cycle after a
  TGPR-changing flush, in which no issue occurred on any run. Proof by the bench: cycle counts equal to v85 on every run.
- Today's behaviour and the manual (section 2-1, MSR[TGPR]): "When this bit is set, all instruction accesses to GPR0-GPR3
  are mapped to TGPR0-TGPR3"; set by the three TLB-miss exceptions, cleared by rfi (SRR1's saved bit is not restored by
  this core's rfi mask), and mtmsr may change it (the ISI path of 4.5.12 clears it by software). Every change is at a
  flush (MSR is written only in the exc_q branch), so no uop in flight straddles it. The values seen by every read are
  the same as today's; only where they are kept changes.
- What it removes from RR: the three shadow 4:1 LUT columns (96 LUTs), fsh_x / fsh_y / fsh_s, ht_a / ht_b / ht_s and their
  load in the head, the shadow term in en_* and in ot_*w. ot_xw / ot_yw / ot_sw become WB's AND alone and join the next
  LUT: **WB's value and its select reach the operand registers in two LUTs** (wb_res -> ot -> nx), not three; the four
  shadow families are gone.
- What it adds: the MLAB's write data becomes swap ? sh0 : wb_res (one LUT; today none), the write address's kept LUT takes
  two more inputs (same level), port s's address LUT two more (same level), sh3's D is port s's word, tgc_q and a 2-bit
  count, the drain's third value.
- Hops removed on the measured paths: G85k s2's wb_res -> op_xb (-0.218): ot_xw's cell (0.53) and the 1.47 ns hop
  ot_xw -> ot_x; the path becomes wb_res -> ot_x -> nx -> op. Expected about +1.0 to +1.5 ns on that family. G85k s1's four
  shadow families (-0.19, -0.07, -0.01) disappear. G85k s3's fs_y[4] -> fsh_y family (-0.23) disappears.
- ALM (chip): -96 LUTs of the 4:1, -64 of ot_xw / ot_sw merged, about -27 of ot_yw merged, +32 for the write data, about
  +10 control: **about -70 to -90 ALM**.

*B. M2's word and value for the network from copies of their own (m2_wx of m2_word, m2_rx of m2_res, dont_merge).*
- m2_word's D path has +0.9 to +1.5 ns: a copy read only by the operand LUTs can be placed a nanosecond nearer them.
  m2_rx's D is tighter (+0.27); it is copied so that no M2 LUT is shared with WB's or the store's (section 193).
- Levels: M2 into x / s: m2 copy -> om_x (fl & (m2_rx | m2_wx & m2_wm)) -> ot_x -> nx; into y: -> om_y -> ot_y -> nx: three.
  v85's four-level M2-into-y family is three by construction.
- ALM: 64 registers, about +25 to +35 in the chip. Expected: the m2_word family's first hop (20.7 LABs / 2.0 ns on G88 s2)
  shortened by up to the D path's slack, about +0.5 to +0.9 ns on it.

*C. The others rebuilt round the freed inputs.* With the shadow gone x's and s's others are one LUT of six inputs:
ot_x = om_x | fs1 & (m1_rr | m1_rf) | fs3 & wb_res for bits 6-31 (M1 into x / s in two LUTs there; bits 0-5 add cntlzw's
count and keep three); y: ot_y = om_y | ob_y | m1_y | fs3 & wb_res (| the amount on bits 0-4), m1_y its own kept LUT, so
M1 into y is three (v88: four). Every source at three LUTs or fewer; WB at two everywhere; the file's word at two and
the MLAB as now. No register, no cycle; asserted against v85's AND-OR.

*D. Not chosen, with the reason.*
- *A copy of wb_res beside the operands*: its D path is as tight as the path it would relieve (+0.03 to +0.52), and the
  fitter's own duplicate sits at the original. Moves the hop, does not remove it.
- *The file written as the uop enters WB* (no WB forward at all): wrong. A load held in WB whose translation then faults
  (ft_q / fa_q) becomes the exception with its destination unwritten; an early write would have destroyed the old
  value. Also WB's own writers (the fill's word, the reverse, the quotient, the fix) change wb_res while it waits.
- *Forwarding into the consumers*: every consumer of op_* has less slack than RR (the compare into CR, the lookup, the
  rotator into M1 fail on their own); a 2:1 in front of them moves the miss there.
- *A per-group "others"*: section 192's +330 ALM. If A-C do not close, two copies of ot per port for the worst groups
  (x / xb against xc / xa / xm) is about +50 and fits inside A's saving.
- *Location assignments*: section 144 (worse by 1.3-1.7 ns pinned); the cluster moves by seed, so a pin of a source to an
  absolute site has nothing fixed to be near.

**What it will not touch.** On the best fit (G85k s2) the next failing endpoints outside the operands are H3's fb_sel
(-0.131), the MRU's imu_q (-0.044), the carry ca_q (-0.040) and the lookup's lk_ue (-0.004) (section 175's flat floor). A
fit passes G3 only if those land at or above zero on the same seed.

**The build.** v89 = v85 + A + B + C (B behind `NOM2X` so it can be taken out). Proof: the shadow's check rewritten
against a 64-entry file indexed by MSR[TGPR] as seen by the uop; assertions that the swap never overlaps an issue or a
WB write, that tgc_q equals MSR's change, that the rows' bank equals MSR[TGPR] outside a swap, that every operand choice
equals v85's AND-OR (the shadow term now read from the reference); planted faults on the swap's order, its start, the
prediction, the write data and the copies; the whole of `tools/full85.sh` including `ist`; cycle counts and latency loops
equal to v85.

## 196. v89 built (`proto/ipipe89`, `tools/mk89.py` on v85; bench `tools/full89.sh`; islands `proto/ipipe89f`, tree `wt/pZ89`) (2026-12-02)

**The form, as built** (section 195's A + B + C):
- `cf_regfile89`: 5-bit reads; rows 0-3 hold the bank MSR[TGPR] names; the four flip-flop words the other bank. A swap cycle
  writes row sw_k from sh[0] while port s reads the row's old word into sh[3], the flops shifting down. The write address's
  kept LUT and port s's address LUT take the swap's row (same level); the write data is swap ? sh[0] : wb_res (one LUT).
- tgc_q, "this flush changes MSR[TGPR]", is loaded in both branches that set exc_q, from the terms MSR's write uses
  (M2 -> WB: a fault with a TLB-miss cause 2-5 sets, any other fault and rfi clear, mtmsr takes m2_y[17], another sync keeps;
  the held WB uop's translation fault: t_cq a TLB-miss cause and not fa_q). The swap's cycles: tgc_q's (the flush's own,
  c), then sw_q with sw_k = 1, 2, 3 (c + 1 .. c + 3); bank_q flips at the end.
- **Issue is held for the swap by drain0_q alone** (sw_blk = tgc_q || (sw_q && sw_k != 3): rows still to be written after
  this cycle): drain0_q is not set while sw_blk, so the earliest issue is c + 4, reading rows written at the end of c + 3.
  No term is added to `issue` itself.
- The shadow's terms are gone from en_*, ot_*w, fsh_*; ht_* are left unread (the synthesis removes them). x / s: ot = om
  (M2's group from the copies) | fs1 & m1_res | fs3 & wb_res, one kept LUT; y: ot_y = om_y | m1o_y | ob_y | fs3 & wb_res |
  the amount. m2_rx / m2_wx (dont_merge) are loaded with m2_res's and m2_word's D; `NOM2X` takes them out.

**What differs from the swap tried before section 137** (an RTL trial on v63/v64, stopped by the bench: "the first issue
after a TGPR change comes three cycles into the four-cycle swap", needing an interlock of up to two cycles a change, about
0.21 % of D2's busy frame). That swap started when MSR had changed, at c + 1, so its rows were written through c + 4 while
the fetch delivers the first uop at c + 4. This one starts in the flush's own cycle c, because the change is foretold
as a register made with exc_q, and so ends at c + 3. Both the measurement (the first issue after any exc_q is at c + 4 at
the earliest, `proto/ipipe89m`, 16 runs) and the swap's own counter agree: **issues held back by the swap alone: 0** on
every run so far (the count compares drain0_q with v85's drain rule run beside it).

**A wrong turn, recorded.** The first build held issue by making the drain three instead of two for a TGPR-changing flush.
That changed tb seed 1's cycle counts (ROTF 0: 1,522,987 against v85's 3,262,921; ROTF 1: 2,749,179 against 2,756,611): the
drain counts only while run_a is up, so a hold in the cycles after such a flush moved the drain's end past the fetch's
first uop, a cycle lost; after one such cycle the bench's timed events (decrementer, external interrupts) fall elsewhere
and the run diverges. The drain is back to two and the swap holds drain0_q directly; seeds 1-2 of tb and tbk then equal
v85 cycle for cycle.

**Proof** (`logs/full89.out`; the coverage in `logs/cov_*`, `COV89`).
- Assertions (all under VERILATOR): the change foretold equals MSR's change a cycle later; no issue during the swap (any
  issue, so no read of rows 0-3 mid-swap); no register write during it; no exception's flush during it; the rows' bank equals
  MSR[TGPR] outside a swap; the register file's word on every port, outside a swap, equals a 64-entry file of both banks at
  {bank, row}; the four flops equal the other bank's four; x's, s's and y's others equal v85's AND-OR with the shadow's term
  gone; M2's copies equal M2's registers every cycle; the operand choice's AND-OR as before.
- Coverage on the first runs (tbk seeds 1-2, ROTF 0 / 1): 2,038 / 4,250 / 10,072 / 4,232 swaps a run, of every kind: a TLB
  miss's entry (681 / 5 / 3,368 / 5), rfi out of a handler (686 / 5 / 3,381 / 5), mtmsr (666 / 4,051 / 3,304 / 4,042), an
  exception taken with TGPR set (5 / 189 / 19 / 180: the nested case, TGPR cleared at the entry, and its rfi returns to the
  handler with TGPR cleared, as today's core and section 2-1 of the manual have rfi clear it); the nearest flush after a
  swap's start is eight cycles, the nearest issue four; the first issue after a swap reads r0-r3 9-14 times a run.
- Planted: SWL (the swap started a cycle late, the old form: an issue reads mid-swap), SWO (the shift out of order), SWD
  (row 3's swap written with WB's register), TGR (rfi foretold as keeping TGPR), SWB (issue not held for the swap), M2X
  (the copy's bit 7 lost), WBX (WB's term out of x's others), YGR and RFW in the new form, and v85's ten carried.

**Bench result (`logs/full89.out`): G1 passes.** tb 52, tbk 52, bt 12, real 12, hashes 12, tbk real 16, D- and I-eviction 16 + 16,
ist 16: all pass; **cycle counts equal to v85 on every one of the 204 runs** (each part's `retired in N cycles` compared
with v85's logs); the 43 latency loops equal (`logs/lat89_diff.txt` empty).
Planted (16 runs each): SWO 16, SWD 16, TGR 16, M2X 16, WBX 16, YGR 16, RFW 16; the carried FMS 15, FBS 14, RAW 10, RSC 11,
RST 8, ISB 16, IC2 16, MDC 16, IMF 10, MKU 12.
- **SWL, first form: 0 of 16, and why.** As first planted, the swap ran a cycle late and the issue hold (sw_blk) followed the
  swap's own registers, so the hold moved with it: correct values, a cycle lost per swap, no read mid-swap. That is the
  interlock of section 137's form, not its failure. Replanted so that the hold keeps the designed schedule (c to c + 2)
  while the swap runs c + 1 to c + 4, as the first trial did: **16 of 16, every one caught by "an issue during the TGPR
  swap"** at the first issue after the first swap (`logs/sim_v89_SWL_BREAK.txt`). The assertion is the check that no read
  of rows 0-3 (no issue at all) happens mid-swap.
- **SWB (issue not held for the swap): 0 of 16, unobservable by construction.** The fetch never delivers the first uop
  before c + 4 (section 195's measurement, and "issues held by the swap alone: 0" on every run), so the hold never acts;
  it is there so that a faster restart in a later version cannot read a half-swapped row. A directed case would need a
  restart faster than the pipeline has.

## 197. v89 measured with the islands: the two families it was drawn for are gone, the pipeline is worse; v89b (2026-12-02)

**Measured** (`wt/pZ89` = pZ88's tree, sfn5 SK + GT, H3 on, with v89's island file; `fits/probeG89_s1..3`; 135, rest relaxed,
the bar in synthesis and the fitter; `tools/h3tab.py`):

| fit | the whole, slow 100 / -40 (failing) | the pipeline's own | single unit | double unit | hold | probe ALM (chip) |
|---|---|---|---|---|---|---|
| s1 | -1.089 (177) / -1.017 (141) | -1.089 / -1.017 | +0.178 | +0.489 | -0.013 (dtw_d -> the D tag RAM) | 9,137 |
| s2 | -0.576 (91) / -0.790 (69) | -0.576 / -0.790 | -0.047 | +0.795 | +0.118 | 9,127 |
| s3 | -0.891 (123) / -0.633 (76) | -0.891 / -0.633 | +0.071 | +0.025 | +0.115 | 9,135 |
| v85 + SK (193) | | -0.295, -0.218, -0.474 | +0.088, +0.274, +0.189 | -1.126, +0.898, +0.361 | | 9,195-9,201 |

- **What it was drawn for, it did.** wb_res into the operands fails on none of three fits and is not in the list under +0.3
  (it led v85 + SK's best seed at -0.218); no shadow family exists (ht_*, the shadow flops, the head's numbers through the
  4:1: four families on v85 + SK's s1). **The area fell 60-75 ALM** in the probe (9,127-9,137 against 9,195-9,201).
- **The pipeline is worse on all three seeds** (-1.09, -0.58, -0.89 against -0.30, -0.22, -0.47). Read by family:
  - *Made by the change, three:* (1) m1_kg -> m2_rx and m2_res (-1.09, s1): the copy of M2's value shares m2_res's D logic
    and pulled it; m2_res's D had +0.27 to +0.46 (section 195 said so) and the copy -> op_x is still -0.37 on s2. The copy
    of m2_res was a mistake by my own table. (2) hr_s -> op_s (-0.65, 18 endpoints, s1) and tgc_q -> op_s (-0.46, 27, s3):
    port s's read address took the swap's row, so the swap's start, a register with about 200 loads (the flops' enable,
    the write data's 32 LUTs, the addresses), sits on the read of op_s. (3) tgc_q -> the shadow flops (-0.51, 14, s3), the
    same fan-out.
  - *The flat floor, as section 175 has it:* the predecode (f2_w -> d.cls / d.g_add / d.il2, -0.58 / -0.59), CR from M1
    (m1_rr / m2_res -> crl2_q -0.54 / -0.59), the lookup (op_xc -> lk_ue / lk_pv -0.45), the MRU (f2_pc -> imu_q -0.43), H3
    (m2_hwb -> fb_sel -0.42), the I-cache's busy into its RAM (ix_busy -> the I RAM -0.89, s3), the immediate into y
    (h.imm / h.uimm -> op_y -0.51 to -0.69, three LUTs, ob_y -> ot_y -> nx) and the sum's gate into y (fsg_y -> op_y -0.40).
- So the swap and WB's two LUTs remove what they were for, and the fit puts the miss elsewhere at the same size or
  larger: the same outcome as v66, v72 and v88. Of the three side effects, all are fixable without touching the form.

**v89b** (`proto/ipipe89b`, on v89): m2_rx taken out (M2's register itself; m2_wx, whose D path has +0.9 to +1.5, kept);
the swap's old row read from a fourth MLAB copy (mem_w, written with every write, read at sw_k alone: a register address,
no LUT) so port s's address is a plain buffer as in v85; the swap's start and run in a second register pair (tgc_f,
sw_f, dont_merge) for the shadow flops' enable, so tgc_q drives only the MLAB side and the drain. Cost: two MLABs
(about 20 ALM) and two registers. First look: tb and tbk seeds 1-2, ROTF 0 / 1, all pass, cycles equal to v89 (and so
v85); elaborates in Quartus 17. Bench `tools/full89b.sh`, fits `tools/q89b.sh` (`wt/pZ89b`, `fits/probeG89b_s*`).

## 198. v89b: G1 passes; with the islands the operand inputs stop leading, the gate is not passed (2026-12-02)

**Bench (`logs/full89b.out`): G1 passes.** tb 52, tbk 52, bt 12, real 12, hashes 12, tbk real 16, D- and I-eviction 16 + 16, ist
16: all pass; **cycle counts equal to v85 on every run** (each part's counts compared with v85's logs); the 43 latency loops
equal (`logs/lat89b_diff.txt` empty). Planted: SWL 16 (every one by "an issue during the TGPR swap"), SWO 16, SWD 16, TGR 16,
M2X 16, WBX 16, YGR 16, RFW 16; SWB 0 (unobservable, section 196); the carried FMS 15, FBS 14, RAW 10, RSC 11, RST 8, ISB 16,
IC2 16, MDC 16, IMF 10, MKU 12. Swap coverage as v89's (every kind on every tbk run; no issue held by the swap alone).

**Measured** (`wt/pZ89b`, sfn5 SK + GT, H3 on; `fits/probeG89b_s1..3`; 135, rest relaxed, the bar in synthesis and the fitter):

| fit | the whole, slow 100 / -40 (failing) | the pipeline's own | single unit | double unit | hold | probe ALM |
|---|---|---|---|---|---|---|
| s1 | -0.484 (15) / -0.432 (22) | -0.386 / -0.432 | +0.069 | -0.484 (q_exc -> rkb) | +0.127 | 9,168 |
| s2 | -0.330 (24) / -0.334 (18) | -0.330 / -0.334 | +0.261 | +0.430 | +0.108 | 9,202 |
| s3 | **-0.271 (2) / -0.281 (5)** | **-0.271 / -0.173** | +0.008 (-0.088 at -40) | +0.026 (-0.281 at -40) | +0.102 | 9,140 |
| v85 + SK (193) | | -0.295, -0.218, -0.474 | +0.088, +0.274, +0.189 | -1.126, +0.898, +0.361 | | 9,195-9,201 |
| v89 (197) | | -1.089, -0.576, -0.891 | | | | 9,127-9,137 |

The pipeline alone, read from `probe_worst.txt` (islands left out; failing endpoints, TNS, the 100th and 300th worst):

| fit | failing / TNS | into op_*: failing / TNS | 100th / 300th |
|---|---|---|---|
| v85 + SK s1 / s2 / s3 | 14 / -2.39, 10 / -0.92, 44 / -6.34 | 7 / -0.87, 5 / -0.66, 11 / -1.59 | +0.36 / +0.62, +0.35 / +0.65, +0.13 / +0.36 |
| v89b s1 / s2 / s3 | 9 / -1.27, 24 / -4.04, **2 / -0.28** | **1 / -0.15, 3 / -0.73, 0 / 0** | +0.38 / +0.60, +0.17 / +0.51, **+0.50 / +0.71** |

- **The operand inputs stop leading.** Their TNS over three seeds goes from -3.12 to -0.88 ns; on s3 none fails; what is left is
  hr_b -> op_y (-0.15, the MLAB's read, three levels, s1) and fs_y -> op_y / op_yb (-0.31, s2). No WB, shadow or M2-copy
  family on any seed.
- **The pipeline's worst is where it was** (mean -0.329 against v85 + SK's -0.329), as the flat floor (section 175) says it would
  be: what fails now is the double unit's q_exc -> rkb (s1), fetch (f2_v -> fr_pc -0.39, f2_ph -> tw_set -0.33), the replay's
  start and the hold (d_run -> rp_on_q -0.29, m2_hwa -> run_c / run_d -0.23), the predecode's interrupt terms (ip_q -> ev_k
  -0.29), the lookup (op_xa -> lk_pw -0.17) and the CR's restore on a flush (flq -> cr_q, s3).
- **s3 is the best placement on file at every rank** (100th +0.50, 300th +0.71; v85 + SK's best +0.36 / +0.65). The pipeline
  fails there on two endpoints at slow 100 (flq -> cr_q[30] -0.271, five levels; wb_exc -> h_pq -0.01) and one at -40 (flq ->
  cr_q -0.173); the islands fail at -40 only (the double unit's r_dec -> r1_shc -0.281, three endpoints; the single unit's
  g_m1.pm -> n3a -0.088).
- ALM: the probe 9,140-9,202 against v85 + SK's 9,195-9,201, about -30 in the mean (the swap's two extra MLABs included). The line
  is not moved; if anything it gains.
- v89 -> v89b is the lesson of section 195's own table: a copy whose D path has under half a nanosecond (m2_rx) costs what it
  was meant to give, and a high-fan-out control register on a read address costs the read.

**Where this leaves the operand network.** A, C and the m2_word copy are carried as the form of the operand inputs: zero
cycles (cycle counts equal on every run), less area, the WB and shadow families gone, the family's TNS down by 70 % on
these seeds. It does not pass G3 by itself: the floor is now set by blocks outside the operand network, each failing on one
seed of three (175, 190). The leads read from these fits, none built:
1. flq -> cr_q (s3's only pipeline family at both corners): the flush's restore of CR from the committed copy behind M1's
   CR write; a kept copy of flq for cr_q's enable, or the restore's select as a register made with flq. One path, s3 only.
2. The double unit's r_dec -> r1_shc (s3 at -40, -0.281) and q_exc -> rkb (s1): the unit's operand pre-count, already ranked
   second by TNS in section 194.
3. fs_y -> op_y (s2): the select's own first hop (5.3 ns of routing, three levels).

## 199. The next four, read node by node on v89b's fits; the forms on paper (2026-12-02, evening)

Decided 2026-12-02 (evening): carry on from v89b with the same method, in order: flq -> cr_q, the double unit's pre-count,
fs_y -> op_y, wb_exc -> h_pq. Zero cycles; measured together if the fixes are local. `tools/tonl.tcl` (the worst paths into
named keepers, node by node, with locations, at a chosen corner) and `tools/tonlsum.py`; outputs `fits/probeG89b_s*/tonl100.txt`,
`tonl40.txt`.

**1. flq -> cr_q[30]** (s3 -0.271 slow 100, -0.173 at -40; five LUTs): flq (fan-out 56) -1.15-> ex_live (fan-out 23) -1.03-> cr_e[0]
-0.87-> crn[30] -1.28-> CR0's override -0.73-> the restore's choice -> cr_q. ex_live = ex_v && !flush is one LUT shared by 23
readers; cr_e[f] = ex_live && ex.mtc && fxm(ex)[7-f] is the next.
- *Form.* exm_q[f], "EX holds a live mtcrf writing field f", a register loaded where ex_v is (issue && !m2_hb && h.mtc &&
  fxm(h)[7-f]) and cleared where ex_v is (the exception's flush, the redirect); flq_c, a copy of flq for the CR alone
  (dont_merge, set where flq is). cr_e[f] = exm_q[f] && !flq_c: one LUT of two registers. ex_m0 (field 0) the same.
- *Cycle.* EX -> M1's CR write, as now; the new registers are loaded in the cycles ex_v and flq are. No cycle.
- *Levels.* flq -> cr_q five -> four; the ex_live hop and cell gone (about 1.2 ns).
- *Proof.* Asserted every cycle: exm_q == ex_v && ex.mtc && fxm(ex) by field; flq_c == flq. Planted: EXM (exm_q not cleared on
  the redirect), FLC (cr_e without the flush).
- *ALM.* Nine registers, a few LUTs fewer (cr_e from registers).

**2. The double unit's pre-count.** (a) r_dec[2] -> r1_shc (s3 at -40: -0.281, the two-clock path, ten levels): r_dec -1.57->
single_e -> bnrm (fan-out 35) -> the add of so_t (Add8, Add10: two chains) -> the 3:2 -> sh_raw's add (Add12) -> the clamp ->
sh -> r1_shc. bnrm ("frB is normalised": b_e0 & (single_e | ctl[5]) & ~cvt) is made from the op's decode inside the unit.
- *Form.* bnrm decoded a cycle ahead beside the operands, as section 49/50 did for the op's decode (r_dec) and section 48 for
  the counts: a new PRE port in_bn, made where in_dec is (in dfmc_top from s_op / s_single / s_ctl and frB's
  exponent-zero test kb[10]; in ppc_fpu_fast from the same terms of mh_*). Inside: bnrm = PRE ? in_bn : as now.
- *Levels.* r_dec -> single_e -> bnrm: two LUTs and a 1.57 ns hop off the front of the ten. The two-clock path keeps its cycle;
  the stage that loads the operand registers gets one LUT beside the 11-bit exponent test, in parallel with the 53-bit
  count it already has (not after it).
- *Proof.* A check inside the unit compares in_bn with bnrm made from the operand at every issue (the PRE check's form); tb_fpu
  (MC + PRE) seeds 1-3; planted BN (in_bn without ctl[5]).
- (b) q_exc[2] -> rkb (s1 slow 100, -0.484): read node by node it is sb -> frB's 53-bit count -> rkb. The fitter merged the
  harness's injection register q_exc[2] with sb's bit (both loaded from the same tap of the shift register), so frB's
  source sat at the injection port's side (X63) and not by the count (X77). That is the measurement harness, not the
  unit: the harness's source registers get dont_merge so each input is its own register, as the core's sources will be.

**3. fs_y[2] -> op_y** (s2 -0.307, three LUTs): fs_y[2] (M2's select, fan-out 32) -2.12-> om_y -2.19-> ot_y -> nx_yb. om_y (v89's
fl_y & (m2_res | m2_wx & m2_wm)) sits by M2's registers, 15 LABs from ot_y; the select goes the long way through it.
- *Form.* M2's value for the operands made once, without a select (om_v = m2_res | m2_wx & m2_wm, kept, fan-out three), and
  every port's M2 select joined in its own last LUT: ot_x = fl_x & om_v | fs1 & m1_res | fs3 & wb_res (six inputs), ot_s the same,
  ot_y = fl_y & om_v | m1o_y | ob_y | fs3 & wb_res (| the amount on bits 0-4).
- *Levels.* Every forward select (fs_*[3], fs_*[2]) -> ot -> nx: two. M2's registers -> om_v -> ot -> nx: three, as now. Sixty-four
  LUTs fewer (three om_* to one).
- *Proof.* The others' AND-OR assertions as before; planted OMY (y's M2 gate from fl_x).

**4. wb_exc -> h_pq** (s3 -0.009, seven LUTs): wb_exc -> hbw (wb_v && !wb_exc && wb.spw) -> the takeover's SPR compare (wb.sprn ==
13 or 9 by last_i_q) -> its select (fan-out 38) -> hn_c's two LUTs -> h_pq (HASH1 / HASH2's parts, read in M1).
- *Form.* "WB holds an mtspr to SPR k" and "M2 holds one" for the five SPRs the hash reads (8, 9, 12, 13, 15) as registers
  loaded with wb and m2 (wsp_q, msp_q). The takeover's select is then wb_v && !wb_exc && (last_i_q ? wsp13 : wsp9): one LUT.
- *Levels.* Seven -> five. *Proof:* asserted every cycle (wsp_q == wb.spw && wb.sprn == k; msp_q the same for M2); planted HSP
  (WB's SPR 13 bit loaded from SPR 12). Ten registers.

**ALM, all four:** about +25 registers and a few LUTs, -64 LUTs from item 3: about -20 in the chip. **Cycles:** none anywhere.

## 200. v89c and the double unit's normalise bit ahead: built (`proto/ipipe89c`, `tools/mk89c.py`; `proto/dfpre`; tree `wt/pZ89c`) (2026-12-02, evening)

- v89c = v89b + section 199's items 1, 3 and 4 (exm_q / flq_c; om_v with the selects last; msp_q / wsp_q). First look (tb, tbk
  seeds 1-2, ROTF 0 / 1): all pass, cycles equal to v89b; elaborates in Quartus 17. Whole bench `tools/full89c.sh`.
- The double unit (item 2): `proto/dfpre/ppc_fpu_fma.sv` (PRE port in_bn; bnrm = PRE ? in_bn : as before; a check against the
  operand at every issue), `dfmc_top.sv` (r_bn made with r_dec from s_op / s_single / s_ctl and kb[10]; sa / sb / sc dont_merge),
  `ppc_fpu_fast.sv` (the bench's wrapper: mh_bn from the same terms). FPU bench tree `wt/dmcbn` (wt/dmc with the two files),
  `tools/fpbn.sh`. tb_fpu (MC + PRE) seed 1: 0 failures, latency 12, the counts as wt/dmc's.
- **The probe SDC takes r_bn into the double unit's two-clock group** (the r-registers to R1, setup 2 / hold 1), like r_dec:
  it is loaded on the op alone with the operands (`wt/pZ89c/Model3.sdc`, lines 138-139). Without that line the bit would be
  timed at one clock against a two-clock path.

## 201. v89c measured with the islands: the four families are gone; the floor moves again; no seed passes (2026-12-02, evening)

**Proof.**
- The whole bench (`logs/full89c.out`): tb 52, tbk 52, bt 12, real 12, hashes 12, tbk real 16, D- and I-eviction 16 + 16, ist 16, all
  pass; **cycle counts equal to v85 on every run**; 43 latency loops equal (`logs/lat89c_diff.txt` empty).
- Planted, 16 runs each: OMY 16 (y's others' assertion), HSP 10 (the hash's SPR-match assertion), the v89 / v89b set and the
  carried ones as v89b's (SWL 16 ... MKU 12).
- **FLC (a flushed mtcrf in EX written): 0 of 16 as first run; 10 of 16 after an assertion was added** that the field enables
  equal v89b's (ex_live && ex.mtc && fxm) every cycle. The model cannot see it on this bench: a live mtcrf in EX at a flush occurs
  4-31 times a run (`COV89C`), **always at an exception's flush, where the CR's restore from the committed copy overwrites the
  same cycle; never at a redirect** (a wrong-path mtcrf right behind a mispredicted branch), the one case the kill decides. That
  case is not exercised by v85's bench either: a gap, recorded. The six FLC runs not caught had no mtcrf in EX at any flush.
- **EXM (exm_q not cleared by the redirect): 0 of 16, unobservable.** The redirect's clear matters only when EX is held as the
  redirect comes (otherwise run_b's load writes zero, issue being off in a flush); "a live mtcrf in EX at a redirect in a hold"
  occurs 0 times. The register is asserted equal to ex_v && ex.mtc && fxm(ex) every cycle, so any divergence would stop the run.
- The double unit (`logs/fpub_bn.sum`, `fpub_bnb.sum`, `fpub_bnref.sum`): tb_fpu MC + PRE seeds 1-3, 0 failures, latency 12, the
  checked counts identical to wt/dmc's run (1,109,671 / 1,109,884 / 1,109,901); planted BN 2 of 2, by the unit's check.

**Measured** (`wt/pZ89c`, sfn5 SK + GT, H3 on, the double unit with in_bn and its harness sources unmerged; `fits/probeG89c_s1..3`):

| fit | the whole, slow 100 / -40 (failing) | the pipeline's own | single unit | double unit | hold |
|---|---|---|---|---|---|
| s1 | -0.312 (19) / -0.194 (55) | -0.268 / -0.122 | +0.005 (-0.194 at -40, S7) | +0.128 | +0.125 |
| s2 | -0.276 (20) / -0.149 (39) | -0.276 / -0.092 | -0.038 (-0.149 at -40, S7) | +0.232 | +0.111 |
| s3 | -0.613 (31) / -0.692 (59) | -0.613 / -0.692 | +0.080 | +0.415 | +0.104 |
| v89b (198) | | -0.386, -0.330, -0.271 | +0.069, +0.261, +0.008 | -0.484, +0.430, +0.026 (-0.281 at -40) | |

| fit | pipeline failing / TNS | 100th / 300th |
|---|---|---|
| v89b s1 / s2 / s3 | 9 / -1.27, 24 / -4.04, 2 / -0.28 | +0.38 / +0.60, +0.17 / +0.51, +0.50 / +0.71 |
| v89c s1 / s2 / s3 | 18 / -2.07, 19 / -3.40, 31 / -4.75 | +0.16 / +0.32, +0.30 / +0.59, +0.28 / +0.51 |

- **All four families are gone on all three seeds**: flq -> cr_q, wb_exc -> h_pq, fs_y -> op_y and the double unit's pre-count
  (the unit closes on all three at slow 100, +0.128 to +0.415, and at -40; the harness fold o_res -> fp_o, -0.31 on s1, is the
  measurement's own output register).
- **No seed passes.** What fails now: s1 wb_y -> pf_pg / pf_pa (the walk's page from an SPR write, -0.27), qn -> pc_q (-0.19), run_a
  -> s_l3; s2 m2_v -> exc_tgt_q (-0.28), fr_q -> il_pg (15 endpoints, -0.19), vt_q -> rp_on_q, crl2_q -> crl_q; s3 the front end
  (f2_ph -> fr_pc -0.61, f2_w -> d.sprn nine levels -0.55, f2_h7 -> imu_q / fl_dly), m1_rr -> m2_crv (-0.40). The single unit's S7
  (r6_q.rne / r6_q.g -> o_res) fails at -40 on s1 and s2 (-0.19, -0.15).
- s3 went from the best placement on file (v89b) to the worst of these three; s1 and s2 improved. The mean of the pipeline's own
  worst is -0.386 against v89b's -0.329. That is section 144's and 175's finding once more, now on v89-v89c: each family taken
  out is real (none of the eight comes back), and the fit gives the margin to the next family at the same size.
- ALM (chip, the pipeline without the islands): v89c 5,607-5,648 against v89b 5,571-5,635 (about +25: the new registers, M2's
  value once saved less than drawn); the double unit's harness +57 (the unmerged sources, measurement only); the unit itself
  unchanged. The line is where v85 left it, about 1,250-1,300 free.

**Stopped: the four leads are used.** None needs a cycle; none breaks the ALM line. The families now failing are each on one seed
of three and none is on two, so there is no next lead in the sense of section 199's list; I report rather than take them one by one.

## 202. Decided: v89c is the base; a seed sweep 4-9, then the families failing on several seeds (2026-12-02, night)

Decided by the core's author: (1) the base is v89c; (2) a seed sweep of v89c with the FP islands at 135, seeds 4-9, three at a
time, every seed at both slow corners with hold, stopping at once if one passes G3; (3) then the failing families ranked over
seeds 1-9 (`tools/rank.py`), and the ones that fail on several seeds fixed by their structure (zero cycles, on paper first,
the same proof), measured on seeds 1-3 and the closest of 4-9.

## 203. v89c on nine seeds; the families ranked over nine; the forms for the ones on several seeds (2026-12-02, night)

**The sweep** (`wt/pZ89c`, `tools/q89s.sh`, `fits/probeG89c_s1..9`; 135, rest relaxed, the bar in synthesis and the fitter):

| seed | the whole, slow 100 / -40 (failing) | the pipeline's own | single unit | double unit | hold |
|---|---|---|---|---|---|
| 1 | -0.312 (19) / -0.194 (55) | -0.268 / -0.122 | +0.005 | +0.128 | +0.125 |
| 2 | -0.276 (20) / -0.149 (39) | -0.276 / -0.092 | -0.038 | +0.232 | +0.111 |
| 3 | -0.613 (31) / -0.692 (59) | -0.613 / -0.692 | +0.080 | +0.415 | +0.104 |
| 4 | **-0.235 (17) / -0.274 (19)** | -0.235 / -0.274 | +0.027 | +0.783 | +0.114 |
| 5 | -0.652 (19) / -0.569 (20) | -0.652 / -0.569 | -0.486 | -0.120 | +0.109 |
| 6 | -0.425 (41) / -0.439 (54) | -0.425 / -0.439 | -0.049 | +0.904 | +0.092 |
| 7 | -0.522 (72) / -0.602 (97) | -0.522 / -0.602 | -0.311 | -0.251 | +0.093 |
| 8 | -0.923 (99) / -0.837 (99) | -0.923 / -0.837 | -0.521 | -0.634 | +0.120 |
| 9 | **-0.247 (13) / -0.309 (31)** | -0.247 / -0.309 | +0.216 | -0.247 | +0.125 |

No seed passes G3. The closest: 4, 9, 2, 1.

**By sink over the nine, either slow corner** (`tools/sinkfits.py`, `logs/sinkfits_v89c9.txt`; `tools/rank.py`, `logs/rank_v89c9.txt`):

| sink | seeds failing | worst 100 / -40 | from |
|---|---|---|---|
| the single unit's S3 (r3_q.t2 / t1 / n3a / sign) | **6** (1, 3, 6, 7, 8, 9); TNS -30.5 | -0.521 / -0.712 | g_m1.pm, the product, one LUT and the chain |
| op_y (and op_xb / op_yb) | 5 | -0.923 / -0.769 | m2_res, h.yctr, h.rot / h.slow, ex_tt |
| fb_sel (H3) | 5 | -0.591 / -0.618 | m2_pv, m2_hwa / hwb, wb_ea |
| the single unit's S7 (o_res, o_fl) | 4 (+2) | -0.486 / -0.491 | r6_q.x, r6_q.g |
| crl_q | 4 | -0.425 / -0.426 | crl2_q, op_xc / op_yc |
| f2_k, pc_q | 4 each | -0.23 / -0.35, -0.19 / -0.12 | imu_q / the I RAM, qn |
| exc_tgt_q, imu_q, cr_q, wb_dq4, m1_rr | 3 each | -0.22 to -0.38 | |
| exm_q (v89c's own register) | 1 (-0.423, 9 endpoints) | | m2_stl: issue in its D |

**The forms, in the order the table gives (zero cycles each):**

*A. S3: the product straight into the add (sfn5 parameter PC, `proto/fpcs`).* The path is pm (the DSP's output register,
R2) -> the product's gate (r2_q.pon ? pm : 0, a LUT) -> the 50-bit add -> the carry select -> r3_q. The gate goes after the add:
T1 and T2 are made from the ungated product, and with no live product T1 = addend + effsub (a 76-bit increment from R2's
registers, in parallel) and T2 = addend; pon chooses in the carry select's LUT (five inputs on the top bits, three below).
The chain then starts at the DSP's output. Same stage, same values (the miter against sfn2); about +40 ALM (the 76-bit
increment). The DSP's own hop stays (Q0 = 1 would move it, and is a stage: not allowed).

*B. S7: three finished results, the increment choosing last (sfn5 parameter TR).* r6_q.g / x -> inc7 -> rzero7 / the fraction's
2:1 / FR -> the result's priority -> the carry's 2:1: five or six LUTs. The increment's three outcomes are made apart from
registers: no increment (k = 0, fraction fa0, rzero = rtz, c2 = 0), increment without the carry (k = 0, fa1, c2 = d25), increment
with the carry (k = 1, fa1); the last LUT takes the three with inc7 and the carry's kept test (ones & ~d25). g / x -> inc7 ->
the result: two LUTs. FI keeps g | x in its own term. About +45 ALM (a third 64-bit result and its flags).

*C. exm_q without issue in its D (v89d).* exm_q[f] holds ex.mtc && fxm(ex)'s bit, loaded with ex (run_b) and nothing else; the
live test moves to cr_e = exm_q[f] && ex_v && !flq_c (one LUT of three registers). m2_stl -> exm_q goes; cr_e stays one LUT.

Not taken in this round, with the reason: op_y from m2_res (its D path has under +0.3, a copy cost more than it gave in v89);
fb_sel (H3's byte choice: its compare takes M2's hit, seven levels; a form by ways needs the miss case read first, next if
A-C measure); crl_q (the compare into CR, six levels, on the list since v48).

## 204. v89d with the single unit's PC and TR: proved, measured on five seeds, worse; over the ALM line; stopped (2026-12-02, night)

**What changed, for the merge into the function track** (diffs in `patches/v89/`):
- `proto/ipipe89d/ipipe.sv` against v89c (`patches/v89/ipipe_v89c_to_v89d.diff`, `tools/mk89d.py`): exm_q loaded with ex alone
  (h.mtc && fxm(h), under run_b), no clear in the exception and redirect branches, ex_v joined in cr_e and ex_m0; the
  assertion compares exm_q with ex.mtc && fxm(ex) while ex_v; EXM_BREAK now plants the fields in the wrong order.
- `proto/fpcs/ppc_fpu_sfn5.sv` against `proto/fpas` (`patches/v89/sfn5_fpas_to_fpcs.diff`): parameters PC (S3's adds from the
  ungated product, the gate in the carry select, T1 = addend + effsub and T2 = addend with no live product) and TR (S7's three
  finished sides g_fin[0..2], chosen by inc7 and cc7 = ones7 & ~d25); `sfn5_top.sv` passes them.
- For reference, the earlier merges: `patches/v89/ipipe_v85_to_v89c.diff` (the whole of v89-v89c on v85), and the double
  unit's `ppc_fpu_fma_dmc_to_dfpre.diff`, `ppc_fpu_fast_dmc_to_dfpre.diff`, `dfmc_top_dfit_to_dfpre.diff`; the island SDC needs
  `*dfmc_top:u_fd|r_bn` beside `r_dec` in its two-clock lines.

**Proof.**
- The single unit (`tools/mcs.sh`, `logs/mcs1.txt`, `mcs2.txt`): the miter against sfn2 (Q0 = 0) with PC and TR on, six seeds,
  21.0 M results, **0 mismatches**; planted PC (no product: effsub's +1 left out) 4 of 4 by the unit's S3 check, TR (the
  carry's side never taken) 4 of 4 by the miter alone (about 15,700 mismatches a seed).
- v89d's whole bench (`logs/full89d.out`): all parts pass, **cycle counts equal to v85 on every run**, latency equal; EXM 16 of
  16 (assertion), FLC 10, OMY 16, HSP 10, the rest as v89c.

**Measured** (`wt/pZ89d` = pZ89c + v89d + sfn5 PC / TR; `fits/probeG89d_s1..4, s9`):

| seed | the whole, slow 100 / -40 (failing) | the pipeline's own | single unit | double unit | hold | v89c's pipeline (203) |
|---|---|---|---|---|---|---|
| 1 | -1.023 (57) / -0.948 (28) | -1.023 / -0.948 | -0.601 (S4: r3_q.t1 -> r4_q.grp) | -0.118 | +0.120 | -0.268 |
| 2 | -1.162 (25) / -1.027 (26) | -1.162 / -1.027 | -0.083 | -0.905 (rkc -> r1_shc) | +0.123 | -0.276 |
| 3 | -0.248 (10) / -0.294 (6) | -0.248 / -0.294 | +0.143 | +0.850 | +0.131 | -0.613 |
| 4 | -0.717 (72) / -0.682 (58) | -0.717 / -0.682 | -0.233 | -0.662 (r_dec -> r1_shc) | +0.126 | -0.235 |
| 9 | -0.390 (41) / -0.389 (46) | -0.390 / -0.389 | -0.275 | -0.087 | +0.099 | -0.247 |

- **Worse on four seeds of five** (mean of the pipeline's own worst -0.708 against v89c's -0.337 on the same seeds). S3's product
  family is down to one corner on three seeds (r3_q.t2 at -40, -0.173 at worst; it was on six of nine at up to -0.712) and S7's
  o_res fails on none; the single unit then fails in S4 (r3_q.t1 -> r4_q.grp, -0.601, s1). What fails besides: the front end
  (f2_ph -> fr_cnt -1.16, imu_q -> f2_k -1.02), the D RAM into m2_word (-0.71), the double unit's two-clock amount again (rkc /
  r_dec -> r1_shc, -0.91 / -0.66, ten nanoseconds of routing: the unit moved), op_y / op_yb from m2_res and the immediates
  (four seeds), the lookup (lk_pw, three), and flq / flq_c / flq_d from msr_q and ex.tgt (three: the flush's three copies share
  one D).
- **ALM.** The single unit 1,137-1,144 in the probe against v89c's 1,024-1,039: **about +105** (PC's 76-bit increment and TR's
  third result, against +85 drawn). The pipeline about 5,600 (v89c about 5,628). The finished CPU at the worst of each range:
  about 12,150, **about 1,175 free: under the 1,200 line by about 25**. By the plan's rule that is held for a decision.
- **Not carried: PC and TR** (proved, and their own families went, but the fits are worse and the area is over the line).
  v89d's exm_q form (C) is cheaper than v89c's and removed the m2_stl -> exm_q family; it was measured only together with PC
  and TR, so it is not separately shown to help. **The base stays v89c.**

**Stopped and reported** (the instruction's two stops both hold: the round's fixes break the ALM line, and the multi-seed
leads that remain are either taken (S3, S7) or not zero-cycle-cheap here: op_y from m2_res needs M2's result nearer, the
lookup and the front end each fail on two or three seeds with different sources). Wrong turn of this round: S7's third result
priced at +45 ALM cost about +60; with PC the unit grew by +105.
