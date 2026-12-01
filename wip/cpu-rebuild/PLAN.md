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
| G3 in chip | the probe in the chip, paths with both ends outside the CPU relaxed (probe SDC only), CPU paths fitted and read at 140 | **the pass** (2026-11-30): setup >= +0.25 ns at slow 100 and slow -40, hold >= +0.05 ns, on seeds 1-3. Old bars, carried over: setup and hold closed at every corner (first form); 157 MHz with the fit at 6.25 ns (sections 129-130) |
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

