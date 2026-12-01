# CPU rebuild: the plan and its gates

This file is binding for every step of the rebuild. Every version's report starts with its row in the gate table below.
A step that does not pass its gates does not move on.

## Goal
The new 603e closes at 140 MHz in the chip (G3 with its margin). Until 2026-11-30 the goal also had the CPU on its own
at 160 MHz as the target; that is now a record only (G2). Zero added cycles against today's core, today's behaviour, no group bigger than
today's.

## Decided 2026-11-30, after the design review
- The CPU must close 140 MHz in the chip; anything slower isn't usable, because the games need 140. G3 is the pass:
  setup at least +0.25 ns at both slow corners, hold at least +0.05 ns, seeds 1-3. G2 (alone) is recorded
  only; reference v48 alone 144.2 / 144.8 / 146.0 MHz.
- Speed is compared 140 against 140. The re-staged classes cost +2.6 % / +3.9 % cycles against today's core; that
  has to be won back (the FP store slot and other cycle gains) to at least match today's core at 140.

## Gates, for every version
| gate | what | pass |
|---|---|---|
| G1 bench | tb (52 runs), tbk (52), real mode 12, wrong BTB 12, D/I eviction 16 each, latency loops; planted fault per change >= 8 of 16 | all pass; cycle counts equal to the previous version except where a decision says otherwise |
| G2 alone | the CPU fitted on its own (section 32 flow), constraint 6.25 ns, seeds 1-3 | recorded only, not a pass (2026-11-30); reference v48 alone 144.2 / 144.8 / 146.0 MHz worst corner. Old bar, carried over: >= 157 MHz at every corner on every seed |
| G3 in chip | the probe in the chip, paths with both ends outside the CPU relaxed (probe SDC only), CPU paths fitted (6.667 ns bar) and read at 135 (7.407 ns) | **the pass** (2026-12-01, evening): at 135, setup >= 0 at slow 100 and slow -40, hold >= +0.05 ns, on at least one of seeds 1-3; all three reported. Retired the same day: the same at 140 (NOTES 165-166). Retired (2026-11-30 to 2026-12-01): setup >= +0.25 ns at both slow corners, hold >= +0.05 ns, on seeds 1-3: never met by any version, v48 included (NOTES 152). Old bars, carried over: setup and hold closed at every corner (first form); 157 MHz with the fit at 6.25 ns (sections 129-130) |
| G4 area | Quartus 17 map, ROTF 0 | each group at or under today's; the total recorded |

## Order
1. Integer half (now v61): pass G1-G4.
2. Group F, then group D, then the FP issue: each added only on a version that passes G1-G4, and each passes them again.
3. The new CPU in the full chip in place of today's; Real3D and the system side closed at 140 after it.
4. Board test with today's system side and Real3D.

## Decided 2026-12-01
- A cycle may be added to the multiply and to the divider, to be won back later elsewhere. Nothing else gets a cycle.
  Price (rigid, % of the busy frame, Daytona 2 / Sega Rally 2): the multiply a class later +0.037 / +0.097, the divider
  a cycle later +0.009 / +0.075; together +0.046 / +0.172. NOTES 151.
- The FP issue: closes at 140 with no cycle added against today's core's FP timing; the FP store slot is the planned
  cycle gain. Before it is designed, the FP units' presence beside the integer half is measured (islands, six seeds
  alone, then the chip on seeds 1-3). NOTES 151-152.

- **G3 from 2026-12-01:** in the chip, rest relaxed, CPU paths at 140, setup at least 0 at both slow corners and hold at
  least +0.05 ns, **on at least one of seeds 1-3**. All three seeds are reported every time. The bar of 2026-11-30
  ("+0.25 on all three") is retired and carried over in the gate table: no version, v48 included, ever met it (NOTES
  152: v48 under today's method reads +0.261 / -0.220 / +0.008 at its worst slow corner).
  Under the new bar: v48 passes (seed 1: +0.277 / +0.261, hold +0.120); v64 without its multiply and divider passes
  (seed 1: +0.181 / +0.195, hold +0.142); v65 does not (best seed -0.103 / -0.020); v64 does not (-0.097 / -0.038).
- **The next main thrust: the operand registers' inputs** (NOTES 153's floor): the register file's read from the head's
  numbers, the forward selects and M2's value into op_x / op_xb / op_xa / op_y / op_yb / op_ya / op_s. Zero cycles.
  Designed as a whole on paper first (the cycle, what shares it, levels, routing), then six alone seeds, then the chip.
  Order: v71's measurement first; the operand work on v71 if it is carried, else on v65; the FP presence test (pinned
  and unpinned) after it.

## Decided 2026-12-01 (evening): the goal is a closed 135 MHz core

**Decision, 2026-12-01 (late): the single FP unit.** Seven stages (the reshaped `sfn2` form, Q0 = 0) with the early
forward. The +0.84 % / +0.61 % that stays against today's FP timing is accepted and goes on the win-back list. Order:
after H2's gate row; H3 after it. Proof wanted: a miter against the reshaped eight-stage unit (values and flags every
clock, every single-format kind), the latency at the stated cycles, the frame cost from an RTL run if the trace bench
can run it (else the model figure, said so); alone at 135 on three seeds; then an island beside the latest CPU version
in the chip at 135 on seeds 1-3, the bar in synthesis and the fitter.

- The re-stage is dropped (NOTES 165-166: +9.6 % / +13.3 % of the busy frame over v65 for less margin than the finished
  CPU needs; its ledger against today's core is 6-14 % short).
- **The goal is a closed 135 MHz core: one system clock, 7.407 ns, on the current design, base v65.**
- **G3 from here:** in the chip, rest relaxed, CPU paths at 135, setup at least 0 at both slow corners and hold at
  least +0.05 ns, on at least one of seeds 1-3; all three reported. The full-chip-at-135 reading (nothing relaxed) is
  reported whenever it is cheap. **The 140 bar is retired** (every form of it), for sections 165-166's reason.
- Order: (1) the eight-stage single FP unit's +3.96 % / +3.73 % taken back with zero cycles against today's FP
  timing (the early forward, or the form that returns today's FP latency), proved with the RTL run; (2) v65 with the
  FP units as islands (the reshaped single unit, sfn2) at 135 in the chip, seeds 1-3: the integer half's margin with
  the FP side present; (3) the FP issue, group D, group F, lean and off the operand side, each closing at 135 under
  the gate before the next goes on; the FP store slot goes in with the FP issue.

## What moves on without asking (decided 2026-11-30)
- A version that passes G1-G4 moves on to the next step without waiting.
- Small ALM increases are fine without asking, provided the projected total for the finished CPU still leaves about
  1,200 ALM free against today's CPU (13,328). Today's projection: about 11,700, so about 1,600 free, about 400
  spare for timing. Every report carries the updated projection.
- Held for a decision, with no building: any added cycle, any change that would take the projection under 1,200
  free, any change to a bar or method, any change of behaviour against today's core or the manual.

## Rules for the work
- Fit before building on a version. A bench pass alone never moves the work on.
- If two versions in a row do not move G2 or G3, stop and change the method; report before building more.
- Before writing a form: the cycle it lives in and what else sits in that cycle.
- A measurement method or a bar changes only with a written decision, and the old bar is carried over.

## Gate table
| version | G1 | G2 alone, MHz (worst corner, seeds 1/2/3) | G3 in chip at 140, worst ns (seeds 1/2/3) | G4 map ALM | note |
|---|---|---|---|---|---|
| v9 | pass | 153-160, mean 157 (slow 100 at 6.061 ns); worst corner 155.6 / 152.9 / 157.7 | closed (+0.01 to +0.27, plain probe) | | integer only. Reference: relaxed rest in chip fitted at 6.25, seed 1: -0.641 / -0.511 ns slow 100 / -40, 145.1 MHz worst corner (probeP9r) |
| v48 | pass | not measured | closed on three seeds (plain probe) | | Reference: relaxed rest in chip fitted at 6.25, seed 1: -0.803 / -0.600 ns, 141.8 MHz worst corner (probeP48r) |
| v61 | pass | 130.4 / 129.2 / 131.4 (6.25 ns: s1 -1.421 / -1.115, s2 -1.488 / -1.454, s3 -1.097 / -1.358 slow 100 / -40) | -0.29 / -0.48 / -0.23 (relaxed rest, fitted at 140) | 5,371 | hold network done; G2 fails by 26-28 MHz. Relaxed rest read at 6.25 (TimeQuest only, fit at 140): 134.5 / 131.1 / 135.6 MHz worst corner |
| v62 | pass (cycles equal to v61f, the RPA readback being the one change; latency loops equal; every planted fault 8-16 of 16; all but MRS and part of RPB caught first by an equivalence assertion; with the assertions silenced the model catches 4-8 of 8 for all but IMU, CRW, IPQ, MEE, which have no visible effect and only the assertions see) | 131.8 / 133.2 / 140.7 (6.25 ns: s1 -1.330 / -1.335, s2 -1.258 / -1.108, s3 -0.856 / -0.808 slow 100 / -40) | fitted at 6.25: -1.105 / -1.238 / -1.375 (136.0 / 130.3 / 131.1 MHz worst corner); at 140 -0.21 / -0.53 / -0.48; hold +0.071 or better | 5,388 (+17); projection about 11,717, about 1,611 free, about 411 spare | fails G2 and G3. G2 moved +1.4 / +4.0 / +9.3 MHz; G3 better on seed 1, worse on seeds 2 and 3. NOTES 132-133: G2 at 157 not expected with zero added cycles on the present road |
| v63m | pass (cycles and latency equal to v62; BLM / DBM / SGM / DPM 16 of 16, caught first by the MLAB checks; model alone 8 / 2 / 8 / 6 of 8) | 137.3 / 139.4 / 132.9 (s1 -1.018 / -1.032, s2 -0.925 / -0.763, s3 -1.251 / -1.273) | seed 1 only, fitted at 6.25: -1.255 / -1.247 (133.2 MHz; v62 s1 136.0); at 140 -0.36; hold +0.128 or better | 5,325 (-63 on v62); fitted 5,526-5,561 (-45 to -63), MLAB bits 6,660 (+356), M10K unchanged; projection about 11,654, about 474 spare | measurement only (the footprint route): the BAT lower halves, SPRGs and micro-TLB pages in MLABs. Inside the seed spread alone, worse on the one chip seed. NOTES 135 |
| v62 + RAM sites (probeZ62f) | not run (RTL unchanged) | not run | -0.879 / -0.468 / -0.557 slow 100; -0.748 / -0.544 / -0.374 slow -40; hold +0.090 or better | unchanged | measurement only: 79 M10K pinned to columns 26 / 38 / 41 / 49 / 58. No gain (v62 unpinned -0.21 to -0.57). NOTES 140-141 |
| (S1a-S4, priced) | - | not built: no single cycle form gives more than about 1.4 MHz on v62's fits | | | each a net frame loss of 0.6-9.9 % against v62; a +20 MHz form would gain 5-13 %. NOTES 134 |
| v62n (measurement) | - (RTL as v62 with the products zeroed; not a version) | - | seed 1, fitted at 140: -0.188 / -0.275 at slow 100 / -40 (5 / 3 failing); hold +0.102 or better. Fails the +0.25 margin by 0.44 / 0.53 | chip 32,795 ALM, 77 DSP | the multiply's pull under the relaxed method: about 0.1 ns or less against v62 read at 140 (-0.212 / -0.171, from a 6.25 fit). NOTES 136 |
| v62 at 140 (measurement) | - | - | seed 1 (probeZ62t), fitted and read at 140: -0.572 / -0.231 at slow 100 / -40 (3 / 2 failing); hold +0.044 at fast -40 (under +0.05). Fails | 5,388 | the like-for-like reference for v64. NOTES 139 |
| v64 | pass (cycles and latency equal to v62; YGR 10, HTB 16, RNC 12, HBK 12 of 16, assertion first; model alone YGR / HTB 6 of 8) | not measured (record only) | at 140: s1 -0.944 / -0.849, s2 -0.669 / -0.520, s3 -0.549 / -0.736 (slow 100 / -40); hold +0.115 or better. **Fails** by 0.77-1.19 ns | 5,383 (-5); projection about 11,695, about 433 spare | the M2 word -> y form and the hit-into-hold form built; the shadow family stopped (no zero-cycle form built: the swap needs a cycle, the early read is held); keeps taken back (no measurable ALM). New families on every seed. NOTES 137-139 |
| v64 with the fitter-only bar (measurement) | - (RTL unchanged) | alone, as a record: 139.1 / 133.0 / 132.2 | fitted at 6.667, signed off at 140: s1 -0.097 / -0.038, s2 -0.952 / -0.609, s3 -0.471 / -0.313; hold +0.100 or better. Fitted at 6.250, s1: -0.328 / -0.194. v62 at 6.667: s1 -0.741 / -0.804, s2 -0.332 / -0.237. **Fails** | 5,383 | the bar is ON only in quartus_fit and the sign-off relationship is 7.142 ns (checked); it does not move the gate: the readings span -0.10 to -0.95 whatever the bar. NOTES 143. Placement pinned (three ways), six settings, the RAM sites: nothing outside that spread. NOTES 144-145 |
| v64 without multiply and divider (measurement, `ipipe64nd`) | - (not a version) | 152.2 / 145.8 / 148.7 (at 140: +0.57 / +0.29 / +0.42) | not fitted in the chip | alone 5,295-5,310 | the loss since v48 is the two units as hooked up; v54 128.8-135.4, v58 135.7-137.6 alone. NOTES 146 |
| v65 | pass (all runs; cycles equal to v64 on every one of 188 runs; latency loops equal; MDC 16 of 16, assertion first; YGR 10, HTB 16 carried; MDC with the assertions silenced not run) | 142.8 / 140.0 / 135.4 | fitted at 6.667, signed off at 140: s1 -0.103 / -0.020, s2 -0.825 / -0.821, s3 -0.558 / -0.327; hold +0.111 or better. **Fails** by 0.35-1.08 ns | 5,476 (+93; fitted +25); projection about 11,788, about 1,540 free, about 340 spare | the multiply and the divider on operand registers of their own (op_xm / op_ym). +4.6 MHz alone in the mean, nothing in the chip. The base. NOTES 147 |
| v66 | not benched (elaborates; assertions and two planted faults in the file) | 136.9 / 127.8 / 131.4 | not fitted | alone +40 | the operands' "others" in three LUTs by groups: 7 MHz worse than v65 in the mean. Not carried. NOTES 147 |
| v65, six alone seeds; MDC with assertions silenced | G1 gap closed: MDC 8 of 8 with all 83 assertions silenced (the model's compare of a multiply's or divide's result) | 142.8 / 140.0 / 135.4 / 138.0 / 136.3 / 133.2, mean 137.6 | as above | as above | both units pruned: 152.2 / 145.8 / 148.7 / 148.3 / 145.4 / 147.1 (mean 147.9; +0.27 or better at 140 on all six). Both as unattached islands: mean 138.7, every family under the bar the pipeline's: presence, not coupling. NOTES 148 |
| v67 | not benched | seed 1: 133.2 | not fitted | - | the low product made signed so two products might share a DSP block: still three blocks. Dropped. NOTES 149 |
| v68 | not benched (the named DSP block is outside the bench: Verilator builds v65's products) | 135.5 / 134.2 / 133.7 / 142.0 / 133.1 / 144.2, mean 137.1 | not fitted | alone 5,585 | the multiply in two DSP blocks (xl * yl and xh * yh the two halves of one `cyclonev_mac`, accepted and packed by Quartus). No gain against v65's 137.6. Not carried. NOTES 149 |
| v48 under today's method (calibration, `wt/pZ48o`) | - (RTL unchanged) | 144.2 / 144.8 / 146.0 (the review's) | fitted at 6.667, signed off at 140: s1 +0.277 / +0.261, s2 -0.220 / -0.133, s3 +0.066 / +0.008; hold +0.120 or better. **Fails the +0.25 bar on two seeds of three** | chip 4,476-4,495 | the last version that closed in the real chip does not pass G3 as written. NOTES 152 |
| v64 with multiply and divider pruned, in the chip (measurement, `wt/pZ64nd`) | - (not a version) | 152.2 / 145.8 / 148.7 / 148.3 / 145.4 / 147.1 | s1 +0.181 / +0.195, s2 -0.242 / -0.351, s3 +0.090 / +0.065; hold -0.075 on s2. **Fails** | chip 4,862-4,887 | the most any form on the two units could give: v48's readings, seed for seed. NOTES 150, 152 |
| v66-v70 (forms on the two units, zero cycles) | none benched | v69 mean 132.7 (blocks' input registers loaded at issue: 5 MHz worse); v70 mean 137.1 (no LUT in front of the blocks: no gain) | not fitted | - | not carried. NOTES 149-150 |
| v65 at 135 MHz, the whole chip, nothing relaxed (measurement, `wt/pZ65c135`; the VCO at 810 MHz) | - (RTL unchanged) | - | the prototype's own paths at 7.407 ns: s1 -0.007 / -0.132 (1 / 2 failing), s2 +0.059 / +0.051 (0), s3 -0.142 / -0.081 (11 / 5); hold +0.131 or better at every corner. The chip: system clock -1.79 / -2.08 / -1.94 at slow 100 (1,774 / 2,270 / 1,794 failing endpoints: u_rast 547-731, u_geo 421-585, then u_tg, u_r3mem, u_r3tex, u_r3cmd, u_scsi, u_ddr3, u_sdram, u_dreg; u_bus 17-34); the scaler's clock -0.23 to -0.34 at slow -40; hold met on every clock | chip 5,192-5,211 | the first 135 reading. The CPU is within 0.15 ns of closed; Real3D is 1.8-2.3 ns short. NOTES 154 |
| v71m (the cycle's measurement form: the multiply a class later with its DSPs registered at both ends and the sum a stage of its own; the divider's quotient from its register) | not benched (a timing form) | 135.5 / 138.1 / 132.9 / 136.5 / 132.3 / 144.3, mean 136.6 (v65 137.6; both pruned 147.9) | not fitted | alone 5,504 | the unit's own paths clear (0 families under +0.25, v65 7); the pipeline unchanged. Under 5 MHz: **v71 is not built, no cycle is added**; the priced +0.046 % / +0.172 % is not spent. NOTES 151, 158 |
| v65 with its three DSP blocks pinned at the edge column (measurement) | - | 139.8 / 135.8 / 139.4 / 136.0 / 141.3 / 137.6, mean 138.3 | not fitted | - | no gain in the mean. NOTES 157 |
| v65 with the FP units as unpinned islands (measurement, alone only so far) | - | the whole 112.3 / 108.0 / 107.1 / 113.2 / 116.7 / 118.4; the integer pipeline's own worst at 140: -0.26 / -1.13 / -0.64 / -0.92 / -1.24 / -0.85 ns | not fitted yet | alone 9,015-9,023, 8 DSP | about 0.6 ns of presence cost; not clean: the single unit's harness fails 140 by itself (-1.1 to -2.2). Pinned variant and chip fits queued behind the operand work. NOTES 157 |
| v72 (the operands' "others" by rule: three LUTs from every source, no more LUTs than v65; `tools/mk72.py` on v65) | not benched (elaborates; assertions and planted WMW, OSH, YGR in the file) | 139.1 / 128.7 / 139.9 / 133.9 / 132.6 / 133.1, mean 134.6 (v65 137.6) | not fitted | alone 5,602 | the levels came down as designed (the shadow's and the head's paths 4 -> 3) and the paths still fail with 4.8-5.1 ns of routing; 3 MHz under v65. **Not carried.** At about 1 ns a hop the network has room for two LUTs, not three. NOTES 156, 159 |
| v65 in the chip, seeds 4-6 (with 1-3: six seeds) | pass (as above) | 137.6 mean of six | s1 -0.103 / -0.020, s2 -0.825 / -0.821, s3 -0.558 / -0.327, s4 -0.195 / -0.161, s5 -0.306 / +0.030, s6 -0.528 / -0.564; hold +0.091 or better on s1-s5, -0.007 on s6. **No seed closes; fails the gate of 2026-12-01 by 0.10 on its best seed** | chip 5,191-5,221 | NOTES 161 |
| v65 with the operand registers cut from nine to five (measurement) | - | 133.0 / 136.0 / 130.8 / 140.3 / 136.0 / 134.3, mean 135.1 | not fitted | alone 5,559 | no gain; the copies are not the congestion. NOTES 162 |
| v65 with the FP units as islands, the eight-stage single unit (measurement; `proto/ipipe65fq`, `wt/pZ65fq`, `wt/pZ65fqp`) | - | the pipeline's own worst at 140, six seeds: unpinned -0.31 / -0.70 / -0.46 / -0.66 / -0.78 / -0.28 (mean -0.53); pinned in one column beside the multiply -0.52 / -0.50 / -0.33 / -0.91 / -0.64 / -0.59 (mean -0.58); v65 mean -0.10 | chip, slow 100, the pipeline's own worst: unpinned -0.560 / -0.679 / -1.053; pinned -0.605 / -0.769 / -0.745 (v65: -0.103 / -0.825 / -0.558). The islands' own worst -0.74 to -1.99. Hold +0.082 or better | alone 8,921; chip 8,750-8,770 for the prototype, 36,550-36,610 the chip | presence costs the integer half 0.4 ns alone and 0.27 in the chip's mean (0.46 on the best seed); pinning does not help; the single unit's last stage does not close in the chip (alone: +0.83 / -0.56 / +0.66 at its worst slow corner). NOTES 162 |
| the selects decoded a cycle ahead (desk) | - | - | - | - | not built: the LUT at fs_p[4]'s D is full (6 / 6 / 7 inputs), the shadow's decode needs three more; a level there is 1.4 ns on paths with +0.01 to +1.04. Dropped. NOTES 163 |
| ppc_fpu_sfn2 (the eight-stage single FP unit with its last stage held in shape; `proto/fpisl/ppc_fpu_sfn2.sv`) | miter against the delivered unit: 4 x 3,000,000 clocks, 10.5 M results, 0 mismatches; planted SFN2_BREAK stopped at once | the unit alone at 140, slow 100 / -40: +0.739 / +0.662, +0.641 / +0.497, +0.460 / +0.476 (delivered: +0.828 / +0.521, -0.002 / -0.563, +0.909 / +0.656) | as an island beside v65, the last stage: -0.15 / +0.58 / +0.47 (delivered -1.57 / -0.81 / -0.74); the FP islands' own worst -0.183 / +0.102 / -0.005; the integer pipeline beside them -0.510 / -0.821 / -0.836; hold +0.120 or better | unit alone 1,124 (+76) | zero cycles. The single unit for the FP issue. NOTES 164 |
| (desk) the integer half's margin for the finished CPU | - | - | needs about +0.9 ns (+0.7 to +1.2) in hand on its best seed before the FP side goes in: 0.45 for the FP units' presence (measured), 0.27-0.75 for about 1,900 ALM of FP issue and groups D / F at 0.14-0.40 ns a 1,000 ALM. v65 has -0.10; v48 had +0.26 | - | NOTES 163 |
| (desk) a re-staged integer pipeline for 140 | - | - | - | est. +600 to +900 ALM: over the line | priced, not built: every stage at two LUTs with EX's bypass kept costs +9.6 % / +13.3 % of the busy frame over v65 (+12.2 % / +17.3 % over today's core), buys +0.5 to +0.7 ns at 140 (est.), three to four weeks. The operand choice split alone: +3.3 % / +5.1 %. It does not pay at one 140 MHz clock. NOTES 165 |
| (desk) the re-stage's ledger against today's core at 140 | - | - | - | - | costs +12.2 % / +17.3 % (today's design +2.6 / +3.9, the re-stage +9.6 / +13.3); priced gains that are the rebuild's alone -5.1 to -6.0 / -2.9 to -3.8 (FP store slot, integer store data late, multiply without a hold, the CPU side of a miss, a better direction table). **Does not balance: 6.2-7.1 % / 13.5-14.4 % slower than today's core.** Without the re-stage the same gains leave v65's design 2.5-3.4 % faster on Daytona 2 and level on Sega Rally 2. NOTES 166 |
| **v65 at 135 (the gate of 2026-12-01 evening)** | pass (as above) | 137.6 mean of six at 6.25 ns | rest relaxed, signed off at 135: s1 -0.360 / -0.394, **s2 +0.069 / +0.231**, s3 -0.348 / -0.313; hold +0.106 or better. **Passes G3 at 135 on seed 2.** Full chip at 135, nothing relaxed (NOTES 154): -0.007 / -0.132, +0.059 / +0.051, -0.142 / -0.081 | 5,476; chip 5,201-5,246 | NOTES 170 |
| v65 with the FP units as islands at 135 (measurement; sfn2; the bar in synthesis too) | - | - | the whole: s1 -0.380 / -0.609, s2 -0.461 / -0.357, s3 -0.708 / -0.501; the integer pipeline's own worst -0.207 / -0.461 / -0.708; the islands' own -0.380 / +0.245 / -0.241; hold +0.106 or better. With the bar in the fitter only: -1.205 / -1.049 / -0.934 (the predecode synthesized 11 LUTs deep) | chip 8,820-8,855 | the integer half is 0.21 short on its best seed with the FP side present. The bar must be read by quartus_map at 135. NOTES 169-170 |
| the single FP unit alone at 135 (measurement) | - | sfn2 eight stages +1.289 / +1.166, +1.254 / +0.952, +0.575 / +0.226; sfn2 seven stages +0.749 / +0.623, +0.692 / +0.313, +0.479 / +0.125; today's six-stage unit -0.590 / -0.724, -0.755 / -1.089, -0.976 / -0.737 | - | 1,123-1,202 | seven stages close at 135: +2.43 % / +2.14 % against today's FP timing (RTL runs on file) for the eight-stage unit's +3.96 % / +3.73 %; with an early forward +0.84 % / +0.61 % (not built); zero not reachable from what is measured. NOTES 169 |
| **v73 = v65 + H1, the I-cache at 32 KiB (256 sets, as main's ISB = 1)** | pass: tb59 52, tb59k 52, bt 12, real 12, hashes 12, tb59k real 16, D- and I-eviction 16 + 16; planted ISB / IC2 / ICB / MDC each 16 of 16; latency loops equal to v65's | 134.8 mean of six at 6.25 ns (134.0, 133.2, 132.3, 141.3, 139.5, 128.6) | rest relaxed, signed off at 135, the bar in the fitter and in synthesis: **s1 +0.029 / +0.016**, s2 -0.263 / -0.289, s3 -0.118 / -0.071; hold +0.082 or better. **Passes G3 at 135 on seed 1.** Full chip at 135 not run | 5,493 (+17); chip 5,275-5,304; M10K +16 blocks (433 against 417) | NOTES 171 |
| v78 = v73 + H2, the return stack (8 entries, MLAB; pushed / popped from F3, target checked in EX) | pass: tb 52, tbk 52, bt 12, real 12, hashes 12, tbk real 16, D- and I-eviction 16 + 16 (bench with call / return blocks); planted RSC 13, RST 10 of 16; 34 old latency loops equal, a predicted return 3 cycles shorter | 134.8 mean of six (v74's form) | rest relaxed, 135, the bar in the fitter and synthesis: s1 -0.167 / -0.180, **s2 +0.084 / -0.059**, s3 -0.668 / -0.458; hold +0.075 or better. **Fails G3 by 0.059 on its best seed** (one path, operand side; none through the stack). v74 (from F2): -0.363, -0.517, -0.118 | 5,553 (+60); chip 5,336-5,385; M10K as v73 | NOTES 172 |
| v80 = v78 + H3, the store log's merge in one cycle (the word and each byte's source chosen as the load leaves M2) | pass: tb 52, tbk 52, bt 12, real 12, hashes 12, tbk real 16, D- and I-eviction 16 + 16 (bench with store-then-load blocks: 180,597 merges); planted FMS 15, FBS 14, RAW 10, RSC 11, RST 8 of 16; a store-then-load loop one cycle shorter, the other 37 loops equal | - | rest relaxed, 135, the bar in the fitter and synthesis, **six seeds**: -0.331 / -0.331, -0.370 / -0.283, -0.331 / -0.253, -0.411 / -0.380, **-0.224 / -0.137**, -0.330 / -0.214; hold +0.093 or better. **Fails G3: 0.224 short on its best of six.** v79 (first form) seeds 1-3: -0.182, -0.500 (hold -0.049), -0.079 / +0.017 | MAPALM; chip 5,370-5,410 | NOTES 174, 175 |

