# cpu-func: the FP arithmetic units (cf_fpu_units)

2026-12-02. The rebuilt CPU's FP arithmetic block, `rtl/cf_fpu_units.sv`: the job and ports of today's
`rtl/cpu/ppc_fpu_fast.sv` with the closure track's 140 MHz units in it. Desk and bench only: nothing fitted, nothing
on the board, nothing committed. Nothing under `rtl/` or `cpu-rebuild/` edited.

## What I built

| file | what | from |
|---|---|---|
| `rtl/cf_fpu_units.sv` | `cf_fpu_units` (the block) and `cf_fpu_cvt` | new; `cf_fpu_cvt` is today's `ppc_fpu_cvt` with its name changed |
| `rtl/cf_fpu_fma.sv` | the double unit, used with MC = 1, PRE = 1 | `cpu-rebuild/proto/dfpre/ppc_fpu_fma.sv`, module renamed only |
| `rtl/cf_fpu_sfn5.sv` | the single unit, used with Q0 = 0 (seven stages), other parameters at their defaults | `cpu-rebuild/proto/fpas/ppc_fpu_sfn5.sv`, module renamed only |
| `rtl/cf_fpu_pre.sv` | an operand's exponent tests and leading-zero counts (PRE) | `cpu-rebuild/wt/pZ89c/rtl/cpu/ppc_fpu_pre.sv`, module renamed only |
| `fpu/fpu_tb_top.sv`, `tb_fpu.cpp`, `ppc_fpu_ref.h` | the unit bench | `sim/fpu/`; the top instantiates `cf_fpu_units` (no EF ports); tb_fpu.cpp gains a watchdog (below), nothing else |
| `fpu/miter_top.sv`, `miter.cpp` | the miter against today's `ppc_fpu_fast` | new |
| `fpu/cf_fpu_units.sdc` | the double unit's multi-clock lines for a full-chip SDC | rewritten from `cpu-rebuild/wt/pZ89c/Model3.sdc` |
| `tools/fpub.sh`, `fpub_ref.sh`, `miter.sh`, `plant.sh`, `all.sh` | the runs | `fpub.sh` from `cpu-rebuild/tools/fpub.sh` |

Used read-only from `rtl/cpu`: `ppc_fpu_pkg`, `ppc_fpu_lzc`, `ppc_fpu_div`, `ppc_fpu_rsqe` (and for the benches
`ppc_pkg`, `ppc_fpu_misc`, `ppc_fpu_ldst`, `ppc_fpu_fpscr`; for the miter's reference `ppc_fpu_fast`, `ppc_fpu_fma`,
`ppc_fpu_sfma`). The closure track's `fma_dec` (in its `ppc_fpu_pkg`, not in today's) is a function inside
`cf_fpu_units` (`dec_of`), so today's package serves unchanged.

Inside `cf_fpu_units`:
- **Double unit** `cf_fpu_fma` (MC = 1, PRE = 1, IT = SH4 = 0). Its operands, op, single bit, controls and tag sit in
  registers `dr_*` loaded on a double op alone (`f_valid & ~f_fast & ~f_cvt`), with each operand's tests and counts
  (`cf_fpu_pre` on f_ad / f_bd / f_cd), frB's normalise bit and the op's decode made in the issue cycle and loaded
  beside them, as `dfmc_top` has them (its `r*` registers). `dr_v` is the unit's `in_valid`. With DS = 3 the
  registers stand still for the two clocks MC's first path takes. This replaces dfpre's `mh_*` / `dh_*` select, which
  held the operands for the benches only. `dr_op` is a plain 4-bit vector (as dfmc_top's `r_op`), cast at the unit.
- **Single unit** `cf_fpu_sfn5` (Q0 = 0, LS = 7) in place of `ppc_fpu_sfma`; no early forward (the EF ports and
  today's rule 6 gone).
- **frsqrte** `ppc_fpu_rsqe` with QA = QC = 1, DLY = 2 (LS - 5, today's formula), latency 7.
- **Divider** `ppc_fpu_div` (RSQRT = 0) and **conversion port** `cf_fpu_cvt` (CV = 4), as today.
- The write-port schedule `due` (13 bits), `f_fast_ok`, `f_cvt_ok`, `f_dbl_ok` (DS = 3, fixed) as today's, for the new
  latencies.

## Latencies (cycles, f_valid / the hand-over to out_valid)

| path | today's ppc_fpu_fast | cf_fpu_units | how known |
|---|---|---|---|
| double unit (f_fast = f_cvt = 0) | 12 | **13** (operand register + cf_fpu_fma's 12) | bench "multiply-add latency" 12 / 13 |
| single unit (f_fast, not frsqrte) | 6 | **7** | bench "fast port latency" 6 / 7 |
| frsqrte estimate (f_fast) | 6 | **7** | matched to LS (RDLY = 2); the miter and the bench's order check |
| conversion port (f_cvt) | 4 | 4 | unchanged |
| divide: hand-over to result (FDD) | 7 | 7 | unchanged |
| divide: d_start to result, idle unit, normal operands | fdiv 66, fdivs 38, fres 38 | fdiv 66, fdivs 38, fres 38 | bench, both |
| divide: d_start to result, minimum (special operands) | 9 | 9 | bench, both |
| double op issue to S4b (FDP) | 5 | 6 | only for the optional divide test (rule 4) |
| double unit issue spacing | 3 (DS = 3) | 3 (fixed) | |

## Port list

Parameters: TAGW (6), P1A ... P7 (1; MC needs P3 = P6A = 1), CV (4; 0 sends conversions to the double unit). Gone
against `ppc_fpu_fast`: SQ1 ... SQ5, EF, SF, DS (fixed at 3), and the ports f_sel, f_aq, f_bq, f_cq, f_ax, f_bx, f_cx.

| port | dir | timing |
|---|---|---|
| clk, rst | in | |
| f_valid | in | an op issues this cycle (one a cycle); everything below on the f_* port is read in this cycle only |
| f_op, f_single, f_ctl[7:0], f_tag | in | issue cycle; for a double op they go into `dr_*` at its end, so they should come from registers |
| f_fast | in | fpu_fast_route() of the op (may be formed a cycle early, for these operand values); result at t + 7 |
| f_cvt | in | frsp / fctiw / fctiwz to the conversion port, never with f_fast; result at t + 4 |
| f_a, f_b, f_c | in | issue cycle: the single unit, the estimate pipe, the conversion port, the route |
| f_ad, f_bd, f_cd | in | issue cycle: the double unit (the same values as f_a ... when a double op goes); a 53-bit leading-zero count and the exponent tests sit between them and `dr_*`; result at t + 13 |
| f_fast_ok | out | from registers: a fast op may issue this cycle (nothing due 7 or more ahead, divider idle) |
| f_cvt_ok | out | from registers: a conversion may issue this cycle (nothing due 4 or more ahead, divider idle) |
| f_dbl_ok | out | from registers: a double op may issue (none in the two cycles before) |
| d_start, d_op, d_single, d_ctl, d_a, d_b, d_tag | in | as today: one cycle, divider idle |
| d_busy | out | as today: d_start until the divider is idle again |
| d_inj_req | out | as today: the divider asks to hand over; its last cycle is the hand-over, the result FDD = 7 cycles later |
| out_valid, out_tag, out_div, out_res, out_flags | out | the one result port (cf_fpu_fma's output register), results in issue order |

## Issue rules for the core

As in the header of `cf_fpu_units.sv` (that text is the reference); the changes against today's:
- fr_at is 13 bits (LD); a double op marks fr_at[12], a fast op fr_at[6], a conversion fr_at[3], a divide
  fr_at[FDD - 2] = fr_at[5] from the cycle after its hand-over (unchanged).
- A fast op waits while anything is due 7 or more cycles ahead (ffbl_q with LS = 7), a conversion 4 or more (as
  today), a double op on f_dbl_ok (as today with DS = 3; dbk_q).
- Divides: no f_* op in the divide's EX cycle, its d_start cycle, or until the cycle after d_inj_req falls (today's
  fblk_q). With this unit that is enough: **the "older double op past S4b" test (fpre_q / FPRE) is not needed.** The
  MC unit's hand-over waits while any op is between R1 and R4 (mc_busy), and an op issued two or more cycles before
  d_start is in R1 by the earliest hand-over decision (the cycle after d_start). Kept, it is harmless
  (fr_at[12:8], FDP = 6). Bench below.
- No early forward: today's FEF / f_sel path has no counterpart.
- f_ad ... f_cd, f_op, f_single, f_ctl, f_tag should leave registers in the core: the operand register's input path
  starts with cf_fpu_pre's 53-bit count (dfmc_top had a source register per operand, `dont_merge`).

## Bench results (all on the final RTL)

**Unit bench** (`tools/fpub.sh final 400000 "1 2 3"`: tb_fpu against the reference model and MPFR, FAST 1, CV 4, DS 3;
directed cases, then 400,000 random pipeline ops with divides, then 400,000 combinational ops):

| seed | directed | checked | failures | fast ops | twins compared | route mismatches |
|---|---|---|---|---|---|---|
| 1 | 152,317 | 1,113,816 | 0 | 93,674 | 132,803 | 0 |
| 2 | 152,317 | 1,113,212 | 0 | 93,596 | 132,362 | 0 |
| 3 | 152,317 | 1,113,730 | 0 | 93,615 | 132,857 | 0 |

Today's ppc_fpu_fast on the same bench (seed 1, `tools/fpub_ref.sh`): 1,108,906 checked, 0 failures, latencies 12 / 6.

**Miter** (`tools/miter.sh`: cf_fpu_units against today's ppc_fpu_fast with FAST 1, CV 4, DS 3, EF off; one stream,
issue only where both units' ok signals allow, the core's divide rules; each unit's results against the issue order,
the two streams against each other: tag, out_div, all 64 result bits written or not, the 32 flag bits):

| run | results compared | mismatches | order errors | cycles | fast (frsqrte) | conversions | double | divides | results not written |
|---|---|---|---|---|---|---|---|---|---|
| s1, issue 85 % | 1,500,003 | 0 | 0 | 7,588,898 | 614,194 (169,646) | 147,654 | 653,071 | 85,084 | 78,204 |
| s2, 85 % | 1,500,003 | 0 | 0 | 7,625,121 | 614,199 (169,601) | 147,785 | 652,003 | 86,016 | 78,184 |
| s3, 85 % | 1,500,002 | 0 | 0 | 7,619,714 | 614,196 (169,935) | 147,640 | 652,111 | 86,055 | 78,618 |
| s4, 85 % | 1,500,004 | 0 | 0 | 7,600,454 | 615,034 (169,253) | 146,833 | 652,708 | 85,429 | 78,147 |
| s5, 100 % | 1,000,001 | 0 | 0 | 4,749,439 | 411,487 (113,268) | 99,059 | 437,528 | 51,927 | 52,355 |
| s6, 40 % | 1,000,002 | 0 | 0 | 7,509,320 | 391,820 (107,919) | 93,582 | 416,364 | 98,236 | 52,003 |

8,000,015 results, 0 mismatches, 0 order errors. Operands: zeros, infinities, QNaNs, SNaNs, double denormals, single
values (single denormals among them), exponents at single's and double's limits and fctiw's range, near-cancelling
pairs, random doubles; f_ctl all eight bits random half the time, otherwise each of VE OE UE ZE XE NI at 25 % with a
random rounding mode. 10 % of eligible single ops sent to the double unit (allowed by rule 1), 85 % of conversions to
the conversion port (frsp only with UE = 0).

**The divide test (rule 4).** Miter with the test off (divides start as soon as the f_* block allows), only the new
unit's order checked: seeds 1, 2 x 300,000 results, about 69,000 divides, 0 order errors. The same with today's unit
checked too: today's reorders at cycle 42 (a special-operand fdiv handed over in front of an older double op), so the
check has teeth and the test stays needed for today's unit.

**Planted faults** (`tools/plant.sh`; each with CF_NOCHK, which takes out cf_fpu_units' own schedule check
`out_valid == due[0]`, so the benches catch them; unit bench 16 seeds x 20,000 ops, miter 16 seeds x 50,000 results):

| fault | what | unit bench | miter |
|---|---|---|---|
| CF_DOP_BREAK | the double unit's operand registers loaded every cycle | 16 / 16 (FAIL pipe: wrong values) | 16 / 16 (value mismatches) |
| CF_RSQ_BREAK | the estimate pipe one register short (a fast-port stage skipped: frsqrte at 6) | 16 / 16 | 16 / 16 |
| CF_ORD_BREAK | f_fast_ok lets a fast op through with a result due 7 ahead (order / port clash) | 16 / 16 | 0 / 16 |
| CF_LAT_BREAK | the schedule marks a double op at 12, the operand register's cycle forgotten | 16 / 16 | 16 / 16 |

RSQ, ORD and LAT were stopped by cf_fpu_fma's own `result port clash` $error (a sim check already in the unit). With
that check not stopping the run (`NOSTOP=1`, +verilator+error+limit), so that only the benches' C++ checks count:
RSQ 16 / 16 (unit bench) and 16 / 16 (miter), ORD 10 / 16 and 0 / 16,
LAT 13 / 16 and 16 / 16. The unit bench catches them as `FAIL results lost` (a clash drops one of the two results);
the miter as order errors and mismatches. Every fault is caught in at least 10 of 16 runs by at least one bench. The miter cannot see ORD: it issues only where both units allow, and today's f_fast_ok (LS = 6) is
the stricter one in exactly the cycles the fault opens.

## quartus_map (Quartus Prime Lite 17.0.0 Build 595)

Scratch project `qa/cf_qa` (5CSEBA6U23I7, the rtl/cpu packages and the four new files), under the Quartus lock and a
7 GB scope, no other map running beside one fit:
- `--analyze_file` on cf_fpu_pre.sv, cf_fpu_fma.sv, cf_fpu_sfn5.sv, cf_fpu_units.sv: each successful, 0 errors, the one
  warning NUM_PARALLEL_PROCESSORS.
- `--analysis_and_elaboration` with cf_fpu_units on top: successful, 0 errors, 21 warnings, none in cf_fpu_units.sv
  (unused objects and three 15-to-14-bit truncations, all in the copied cf_fpu_fma / cf_fpu_sfn5, as in the closure
  track's files). No fit run.

## SDC lines for the double unit

From `cpu-rebuild/wt/pZ89c/Model3.sdc` (its "ppc_fpu_fma MC" lines, `mc12.sdc`): dfmc_top's operand registers `r*` are
here `cf_fpu_units:*|dr_*`, the unit `cf_fpu_fma:u_fma`. Also in `fpu/cf_fpu_units.sdc`.

```tcl
# cf_fpu_fma MC: operand registers -> R1 2 clocks, R1 -> R3 2, R3 -> R4 2, R4 -> R6a 3, R6a -> R8 3
set cf_fpu_dop [get_keepers -nowarn {*cf_fpu_units:*|dr_a[*] *cf_fpu_units:*|dr_b[*] *cf_fpu_units:*|dr_c[*] *cf_fpu_units:*|dr_op[*] *cf_fpu_units:*|dr_single *cf_fpu_units:*|dr_ctl[*] *cf_fpu_units:*|dr_tag[*] *cf_fpu_units:*|dr_ka[*] *cf_fpu_units:*|dr_kb[*] *cf_fpu_units:*|dr_kc[*] *cf_fpu_units:*|dr_dec[*] *cf_fpu_units:*|dr_bn}]
set cf_fpu_r1  [get_keepers -nowarn {*cf_fpu_fma:u_fma|*r1_alo* *cf_fpu_fma:u_fma|*r1_ahi* *cf_fpu_fma:u_fma|*r1_pon* *cf_fpu_fma:u_fma|*r1_clo* *cf_fpu_fma:u_fma|*r1_chi* *cf_fpu_fma:u_fma|*r1_b[* *cf_fpu_fma:u_fma|*r1_sh* *cf_fpu_fma:u_fma|*r1_e0* *cf_fpu_fma:u_fma|*r1_sp* *cf_fpu_fma:u_fma|*r1_sb* *cf_fpu_fma:u_fma|*r1_effsub* *cf_fpu_fma:u_fma|*r1_sd* *cf_fpu_fma:u_fma|*Mult*}]
set cf_fpu_r3  [get_keepers -nowarn {*cf_fpu_fma:u_fma|*r3_q*}]
set cf_fpu_r4  [get_keepers -nowarn {*cf_fpu_fma:u_fma|r4.*}]
set cf_fpu_r6a [get_keepers -nowarn {*cf_fpu_fma:u_fma|q6* *cf_fpu_fma:u_fma|m6q* *cf_fpu_fma:u_fma|n2q* *cf_fpu_fma:u_fma|shl6*}]
set cf_fpu_r8  [get_keepers -nowarn {*cf_fpu_fma:u_fma|out_res* *cf_fpu_fma:u_fma|out_flags* *cf_fpu_fma:u_fma|out_tag* *cf_fpu_fma:u_fma|out_div*}]
set_multicycle_path -setup 2 -from $cf_fpu_dop -to $cf_fpu_r1
set_multicycle_path -hold 1  -from $cf_fpu_dop -to $cf_fpu_r1
set_multicycle_path -setup 2 -from $cf_fpu_r1  -to $cf_fpu_r3
set_multicycle_path -hold 1  -from $cf_fpu_r1  -to $cf_fpu_r3
set_multicycle_path -setup 2 -from $cf_fpu_r3  -to $cf_fpu_r4
set_multicycle_path -hold 1  -from $cf_fpu_r3  -to $cf_fpu_r4
set_multicycle_path -setup 3 -from $cf_fpu_r4  -to $cf_fpu_r6a
set_multicycle_path -hold 2  -from $cf_fpu_r4  -to $cf_fpu_r6a
set_multicycle_path -setup 3 -from $cf_fpu_r6a -to $cf_fpu_r8
set_multicycle_path -hold 2  -from $cf_fpu_r6a -to $cf_fpu_r8
```

To check at the first fit: that every collection is non-empty (mcpchk-style), and that no set_max_delay (the
fitter-only bar) covers these paths: it ranks above a multicycle, so the unit has to stay out of it as the closure
track's `m3_fpk` keeps its islands out. The `dr_*` registers sit in cf_fpu_units, outside cf_fpu_fma's
`ADV_NETLIST_OPT_ALLOWED NEVER_ALLOW`, exactly as dfmc_top's `r*` did in the fitted form; the project has
PHYSICAL_SYNTHESIS_REGISTER_RETIMING ON, so a retimed or renamed `dr_*` would fall out of the constraint. If that
happens, the attribute on cf_fpu_units (or the registers in a module of their own with it) is the fix. The fast port's
results enter the same output register through x_* in one clock; the R6a -> R8 multicycle is from the double unit's
own R6a only.

## Differences from today's unit

- Latencies 13 / 7 / 7 / 4 against 12 / 6 / 6 / 4 (double / single / frsqrte / conversion): one cycle more on the
  double unit (its operand register) and on the fast port (sfn5 with Q0 = 0).
- No early forward (EF): today's `f_sel` sources and rule 6 gone.
- DS is fixed at 3 (MC needs it); SQ*, SF gone.
- Divides need no "older op past S4b" test (rule 4).
- Same results bit for bit, values (written or not) and flags: 8 million results in the miter.

## Wrong turns and things found on the way

- **A sim check fired at time 0.** cf_fpu_fma checks its exponent sums against the raw exponents in every cycle, not
  only on a valid op; with PRE the sums use `in_kb[10]` (the registered count), which at start-up (registers at zero,
  counts at zero) disagrees with an exponent of zero. dfpre's wrapper never saw this (its counts were combinational
  from the operand it showed), dfmc_top was fitted, never simulated with the check. First fix tried: loading `dr_*` in
  reset too -- it still fired at the first edge, and it would have put rst into the enable of about 230 registers for
  a simulation check. Kept instead: a translate_off `initial` giving the registers zero and the counts of zero (0x5C0).
- **dr_op as an enum register**: changed to a plain 4-bit vector cast at the unit, as dfmc_top has it, so Quartus has
  no enumerated register it might re-encode (and the SDC's `dr_op[*]` names hold).
- **The unit bench's 41,000-cycle divide.** In its directed phase the bench issues an op every cycle, double ops among
  them every third cycle, during divides. The MC hand-over waits while any op is in R1 ... R4 (mc_busy), so with double
  ops every third cycle it never goes until the directed double ops run out: fdiv start to result max 41,495 cycles
  (today's unit on the same bench: 120). The results are right and in order; under the core's rule 4 (no f_* op while
  a divide is out) the front is empty by the earliest hand-over or drains within five cycles (desk reading of
  mc_busy; the miter follows rule 4 and its divides all finished, but I did not time them there). This is the closure track's MC unit as it was, not something the operand register added.
- **The divide test.** I first wrote rule 4 as today's (a divide waits until every older double op is past S4b, FDP
  one more for the operand register). Reading cf_fpu_fma's hand-over (take waits on mc_busy) showed that with MC the
  f_* block alone keeps the order; the miter with the test off confirmed it (above). The rule now says the test is
  not needed and harmless if kept.
- **The unit bench could hang.** With a planted clash a result is lost; in the directed phase tb_fpu then waits for
  it for ever (its loop runs until every tag is back). My copy has a watchdog: no result for 100,000 cycles with tags
  outstanding is `FAIL results lost`. The 3 x 400,000 runs above are with this copy (same counts as without it).
- **A miter bias.** My first miter re-drew an op's route (fast / conversion / double) on every retry, so ops waiting on
  f_cvt_ok drifted to the double unit (5 % conversions against about 10 % meant). The route is now drawn once per op.
