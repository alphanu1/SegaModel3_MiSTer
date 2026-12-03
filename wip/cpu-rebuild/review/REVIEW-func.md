# Review of the CPU rebuild as it stands (cpu-func: f27 with cf_fpx b1), 2026-12-03

Scope: whether what is built follows the design I scoped (`cpu-rebuild/NOTES.md` sections 1-5, 79, 84, 151-170;
`cpu-rebuild/PLAN.md`), what each departure costs, whether the scope can still be reached, what has not been looked at,
and whether the method is sound. I read both NOTES files, PLAN.md, my two earlier reviews, `cpu-func/rtl` (ipipe.sv,
cf_cpu.sv, cf_fpx.sv, frz/cf_fpx_b1.sv, the units), today's `rtl/cpu`, and the fits and logs named below. I changed
nothing under `cpu-func/` or `cpu-rebuild/`. cpu-func was being worked on while I read it: section 22 of its notes is
named in its handover and is not in the file yet, so b1's figures here are read from its logs and fits.

My own work is in `sm3-builds/cpu-review/`: `tools/rfit.sh`, `tools/batch.sh`, `tools/names.tcl`; `fits/rR_s2`,
`fits/rRF_s2`, `fits/rT_s2` (the one batch of three fits, section 3.3); `fits/q_names` (a copy of cB1_s1 for one
read-only timing query that printed the lead paths node by node).

Every figure is marked measured (with its file) or estimate. Percentages of cycles are of today's busy frame,
Daytona 2 race / Sega Rally 2 start, in that order.

## The short answer

- **The integer pipeline is the one I scoped. What was put around it between 2026-12-02 and 2026-12-03 is not, and
  none of it went through a gate.** By cost: the D side (+8.9 % / +4.6 % of cycles: write-validate and the fill's
  length, which my scope never had, and the page guess, which was mine and cost a fifth of Daytona 2's frame until
  today); the FP issue's issue side (the units' first stage run in the issue cycle behind the FPR file's read: the
  lead path in every placed fit, worth up to about 2.4 ns, measured); and about 1,330 ALM more non-FP logic than I
  estimated.
- **The scope as decided is not reachable, on any of its three parts.**
  - Cycles: +13.7 % / +11.9 % now (measured). Reachable without timing risk: about +5 to +9 % / +4 to +8 %
    (estimate). Decided: +2.4 % / +2.1 %. My classes were never zero, and two of the gains in my ledger were losses
    when measured.
  - Timing: the CPU's own worst is -5.2 to -5.3 / -5.6 to -5.75 ns at 135 with b1 (measured, three seeds). With the
    rest of the chip relaxed it is no better: -5.65 / -6.19 (measured, my fit). With the FP issue's issue-cycle
    paths taken out of timing altogether it is -3.20 / -3.43 (measured, my fit; an upper bound), and paths of three
    levels still fail by 2.3 ns. That last figure is the chip's fill. No form of the CPU closes 135 at 97 % full.
  - Area: the chip is 40,517-40,675 ALM with b1 (measured), 96.7-97.1 %: inside the 40,710 line by 35-193 and over
    96 % by 283-441. 94-96 % is not reachable with this CPU.
- **On paper b1 is behind today's core**: a worst path of 12.6-13.1 ns against 11.2 (measured), and 12-14 % more
  cycles. With the issue side redone it comes to about level with today's, 700-900 ALM smaller. It is not the
  faster, closed core I scoped, and I should say so plainly: the premise that the finished CPU would hold the
  margin the integer half had was mine, section 163 of my own notes priced what the rest would cost (0.35-0.40 ns
  a 1,000 ALM), and the measurement is that price and a little more.
- **What has to give**: "closed" (replace it with "no longer than today's core's worst path by the same fit"),
  with it the reason for 135, and about 3-6 points of cycles. Section 3.4 has the order, and a point after the
  first step of RTL at which to stop if the issue side does not deliver.
- **The method failed in one way that explains the rest**: the gates were written for a bench-form prototype, and
  the complete CPU was finished outside them, with the replay and the full-chip fit run last instead of first.

## 1. The figures as given, checked against their files

| figure | as given | on file | |
|---|---|---|---|
| busy a frame against today's core, same clock | +13.7 % / +11.9 % | +13.7 % / +11.9 % (`cpu-func/logs/speed_b1.txt`, `acct_b1_d2r_4302.txt`, `acct_b1_sr2r_5620.txt`) | measured, b1; a1 and f27 read +13.6 % / +12.8 % |
| new at 135 against today's at 140 | +18.3 % / +16.2 % | 1.1527 against 0.9743, 0.8317 against 0.7155 (`speed_b1.txt`) | measured |
| the CPU in the chip with a1 | 12,876-12,947 ALM; today's 13,528 | 12,947 / 12,936 / 12,876 (cA1_s1..3 fit reports); 13,528 (`sys140/fits/all1_s1`) | measured |
| the chip with a1 | 40,862-40,938 of 41,910; 4,182-4,186 of 4,191 LABs | the same (cA1_s1..3 `result.txt`) | measured |
| CPU setup with a1 at 135 | -8.5 to -9.6 ns | -8.517 / -8.553, -9.480 / -9.415, -9.560 / -9.619 (slow 100 / -40; `cpu.txt`) | measured |
| the integer pipeline alone in the whole chip at 135 | +0.059 on seed 2 | +0.059 / +0.051 (closure notes 154); the chip there had today's CPU out, about 33,000 ALM (79 %; v62n's probe chip is 32,795) | measured; the fill is an estimate |

The b1 fits finished while I was reading (`cpu-func-brd/fits/cB1_s1..3`, all with `done.txt`). They are the state I
review:

| fit | chip ALM / 41,910 | LABs / 4,191 | M10K / 553 | the CPU | cf_fpx own | CPU own setup, slow 100 / -40 | failing CPU endpoints | CPU hold, worst corner |
|---|---:|---:|---:|---:|---:|---|---:|---:|
| cB1_s1 | 40,517 (96.7 %) | 4,186 | 548 | 12,650 | 657 | -5.328 / -5.752 | 6,135 / 5,324 | +0.160 |
| cB1_s2 | 40,675 (97.1 %) | 4,188 | 548 | 12,673 | 646 | -5.158 / -5.710 | 4,450 / 4,053 | +0.123 |
| cB1_s3 | 40,553 (96.8 %) | 4,186 | 548 | 12,633 | 636 | -5.169 / -5.635 | 5,030 / 4,433 | +0.124 |
| today's chip at 140 (all1_s1) | 41,417 (98.8 %) | 4,191 | 536 | 13,528 | | -4.022 (u_core), -4.096 (u_dc) / -3.967 | 8,605 | not read (the system clock's least hold in that fit is -0.254) |

All measured (`result.txt`, `cpu.txt`, the fit reports through `tools/ent.py`). Two things to read off this table
before anything else:

- **On paper, in the full chip, b1 is behind today's core.** Today's worst CPU path is 7.142 + 4.096 = 11.24 ns
  (measured, one seed, at 140). b1's is 7.407 + 5.16 to 5.33 = 12.57 to 12.74 ns at slow 100 and 13.04 to 13.16 at
  slow -40 (measured, three seeds, at 135). With 13.7 % / 11.9 % more cycles on top, the frame on paper is 25-29 %
  longer than today's (estimate from those figures; different clocks and one seed against three, so read it as a
  size, not a digit). I tried to get today's core by the same method in the same tree for a like-for-like reading;
  that fit did not place (section 3.3).
- **These fits read the chip's fill as much as the CPU's logic.** In cB1_s1..3, 1,325 to 2,274 of the CPU's failing
  endpoints have three logic levels or fewer; they fail by up to 2.3-2.8 ns with 5.2-5.7 ns of routing each
  (measured: `cpu_worst.txt`, levels and routing columns). Three-level paths with 5.1-6.0 ns of routing were the
  single worst family of the closure track's probes; here they are a third of the list. Section 3.3 measures
  whether that is the rest of the chip competing (it is not) or the fill (it is).

## 2. Does what is built follow the scoped design?

The integer pipeline does. F0-F3, the queue, RR, EX, M1, M2, WB, the result classes, the registered hold and route B
are v89c's, and BUS = 0 still gives v89c's cycle counts on all nine bench sets (measured: `logs/proof_b1.txt`). What
does not follow the scope is everything that went on around it between 2026-12-02 and 2026-12-03, and three things
the scope itself never had.

### 2.1 The departures, with their cost

Cycles are measured on the replays at a 200 MHz bench clock for b1 (`acct_b1_d2r_4302.txt`, `acct_b1_sr2r_5620.txt`)
unless marked. ALM are chip figures from the fit reports. "ns" is the CPU's own worst setup at 135 in the named fit.

| # | departure | came in | cycles | chip ALM | ns |
|---|---|---|---|---|---|
| 1 | **The FP issue as a result queue** (eight entries in program order, a hold register, two senders) in place of section 84's form | cpu-func 5, 2026-12-02 / 03; not gated, first fitted after it was complete | FP bucket +3.9 / +2.9 with a1 and with b1 (the decided seven-stage unit is +2.43 / +2.14 of it) | own logic 2,377 (f27: the chip did not fit, 42,841 needed); 827-870 + 222 MLAB cells (a1); **636-657 (b1)**. Section 84 allowed about 850 | not placed (f27); -8.5 to -9.6 (a1); **-5.2 to -5.3 / -5.6 to -5.75 (b1)** |
| 1b | **Unit ops sent from RR** (URS; the double unit's operand register loaded at issue) so that the units' first stage runs in the issue cycle behind the FPR file's read | cpu-func 4 and 10, 2026-12-02 / 03, to win back latency | buys one cycle a single-unit op and one a double op (rprof8 -> rprof9: 0.883 -> 0.859 / 0.633 -> 0.614 together with the forward into RR, 3.5 % / 3.8 %) | about 60 (92 LUT cells at map, cpu-func 20) | **this is the lead path in every placed fit**: 12 levels in b1, 13-16 in a1 |
| 1c | **No per-FPR count** (section 51 and 84: 11 bits beside each FPR, written from the producer's last stage, carried on the forwards) | never built; b1's paper (cpu-func 21) leaves it out on the argument that the file's read does not lead | none | the pre-counts are 38-40 ALM and the estimate pipe's zero test and count sit in the issue cycle instead | h.rb -> the file -> the estimate pipe's first register 9-10 levels (-4.7 to -5.2); -> the double unit's pre-counts 8 levels (-3.4 to -4.1), measured in cB1 |
| 2 | **Load-use one cycle longer than today's** (lwz then add: 4.1 cycles a loop against 3.1) | v1-v3, 2026-11-27 / 28. **This is my design's class** (section 2: "load-use 3", +1.15 / +1.34 by count, +1.07 / +1.44 in RTL) | the load-use bucket is 89 k / 77 k cycles a frame (3.7 % / 4.4 %, the whole wait, not the difference). All integer hazards together are +2.6 / +4.4 over today's | none; it is what lets the load's word come from M2's registers | none measured; "back to 3" puts the predicted way's word from the block RAM into the operand registers in M1, the family that led v1 and v2 |
| 3 | **Write-validate not built** (today's WV, D-60: a store miss in work RAM allocates without a read) | never in my scope: the words do not occur in `cpu-rebuild/NOTES.md`. Absent since the prototype's D-cache (v15, 2026-11-28); first priced in cpu-func 10 | today's core with WV off: +1.9 / +1.6 (measured there). Here D fills are 14,000 / 7,600 a frame against 10,900 / 5,900. The posted store miss (f27) took back 0.4-0.5 | not built; estimate +80 to +150 (a U bit a byte in the lanes' ninth bit, no M10K) | not built |
| 3b | **A fill is 33-37 clocks against today's 28-30** (S_RDC, S_FB, S_FS, the word, S_RN, S_FIX; today restarts early) | the prototype's fill path (v15-v18); my ledger had "the CPU side of a miss" as a **gain** of 2.5 (section 166, desk) | with 3: the D side is +8.9 / +4.6 over today's (micro-TLB refills that go on to a fill 6.1 / 0, D miss path 1.3 / 4.1, other slow paths 1.3 / 0.5, DTLB detection 0.2 / 0) | none | none |
| 4 | **The FP store slot not built** (a store's frS must be written before the store issues) | the main win-back in my ledger (section 5: -2.0 to -2.9, a desk figure); planned "with the FP issue" (PLAN 2026-12-01); left out in cpu-func 5 and again in b1 | "store's frS not ready" 61 k / 50 k cycles a frame, 2.6 % / 2.9 %: the gain is still on the table and its size is now measured | not built; estimate +60 to +100 | not built |
| 5 | **A double's load or store is two word steps** (update forms two uops since v38) | cpu-func 5, 2026-12-02. Not in the scope either way | issue +1.7 / +1.2 (40 k / 20 k more uops than instructions; the doubles are about +1.0 / +0.8 of it, estimate) | saves a 64-bit load path | none |
| 6 | **Exceptions flush from WB through S_FIX and refetch through nine stages** | v30-v36 (2026-11-28); my ledger had the TLB miss "at 46 clocks for 58" as a **gain** of 0.6-1.4 (section 166, an estimate) | exceptions / syncs / flush +0.8 / +0.4 (18 k / 7 k). The DTLB miss round trip is 36 clocks against today's 25 (was 44; `diff/ulat.sh`, minimal handler) | none | none |
| 7 | **The data translation's form**: the page taken from the base register's micro-TLB match (the guess), with BAT blocks and real mode spending micro-TLB entries | the guess is mine, v3 (2026-11-27, section 3), for the clock. Replaced by today's scheme in this pipeline's stages (TLBX, f22-f26w, 2026-12-03) | the guess cost 20.4 % / 13.2 % (rprof9: replays 177 k / 92 k, refills 308 k / 139 k) and nobody saw it for 86 versions because the bench kept to four pages. Now: a micro-TLB miss costs one cycle (today's two) | -430 against the guess (pT2 against pT0) | the BUS = 1 pipeline in the probe, rest relaxed, no FP: -0.61 to -0.77 (guess) -> -2.46 to -3.34 (first TLBX) -> **-1.35 to -1.92 / -1.55 to -2.23 (f26w)**; six zero-cycle forms listed, none built |
| 8 | **The double unit's multi-clock form** | sections 31-50 (2026-11-28), accepted in the FP total on 2026-11-29 at 2,805 ALM. As scoped | 12 clocks from EX, as today's; a dependent double is 13 against today's 12 (the forward goes into RR, not into the unit's port), about +0.3 % (estimate: 1 / 13 of 97 k) | 2,531-2,594 against today's 2,035: +496 to +559, inside what was accepted | closed as an island beside v89c (three seeds). In cB1 its own paths read -2.3 to -3.5, and -2.3 with the rest relaxed: the fill, not the unit |

Departures that were not in the list I was asked about:

| # | departure | came in | cost |
|---|---|---|---|
| 9 | **The non-FP side is about 1,330 ALM over my estimate.** Section 84: 4,124 built + 280 glue + A 376 + B 130 + C 203 + D 187 + F 358 = 5,658. Measured in cB1: the CPU less cf_fpx = 6,976-7,026 | about 600-700 in the closure track (v48 4,448-4,470 -> v89c 5,607-5,648 against a budget of 460-580 for multiply, divide and group C: H1-H3, the MRU's copies at 170, the operand and hold copies); about 550-800 in the function track (v89c -> about 7,000 against 545 for D and F, and the bus port) | today's non-FP side is about 7,380 by the same split (estimate: it rests on the stub figure for today's flat FP issue), so the rebuild frees about 380 there, not 1,700 |
| 10 | **The projection of 11,700 never held cf_fpx's own logic** (cpu-func 16 says so) | the projection was the probe's pipeline plus the units | the first complete fit was 14,237, 2,100 over the line |
| 11 | **Single writes are not posted** (today's core posts them); the misaligned split is done by throwing the line out and two single accesses (40-60 clocks) | cpu-func 3 and 8 | other D slow paths +1.3 / +0.5; small on these two games, not measured on a game with heavy I/O writes |
| 12 | **mtsrin then mfsrin returns the new value** | decided 2026-12-03 for the manual | none; a known difference in the differential bench |

What is as scoped and holds: FP as one group. cf_fpx with its units is 5,624-5,697 ALM in cB1 (measured), under my
estimate of 5,845 and under today's 6,054. b1 did what a1 could not: the issue's own logic is 636-657 against section
84's 850.

### 2.2 The eight, one paragraph each

**The FP issue.** Section 84 asked for today's method (a result written to the file as it comes, a busy bit an FPR,
forwards from registers) with the per-FPR count, three 64-bit forwards and no thirteenth clock. Sections 182-185 of
the closure notes added the rule the fits had taught: the units are fed from registers, and logic of the integer side
is kept off the units' operand side. The queue kept none of that. b1 is the right correction on the write side: no
queue, pend bits, one WB-side register, the side store off every issue path. On the issue side b1 still has the
function track's form, and that is where the timing is. I read cB1_s1's lead path node by node
(`fits/q_names/names.txt`):

  h.st -> the file's read number (frS or frA, one LUT) -> the file's MLAB (the "is a single" bit) -> the route ->
  "the unit can take it" -> fz -> issue -> the unit port's op (chosen between the head's and EX's by rr_go) -> the
  single unit's has_c -> two exponent adds -> r1_q.e0p: 12 levels, 6.4 ns of cells, 6.1 of routing, -5.328.

So the issue decision itself is in front of the single unit's first-stage data, behind an MLAB read, in one clock.
The second family is the same start through fz into the head's own registers (h.st -> h.rd, 12 levels, -3.98), and
the third is the file's value through RR's choice into the estimate pipe's zero test (10 levels, -4.7). The single
unit closed at 135 as an island with +0.09 to +0.27 **from a register** (closure notes 193); it has nothing to give
to an MLAB read, a three-way choice and the issue logic in front of it.

**Load-use.** Mine, priced in section 2 and carried in every ledger since. PLAN's "zero added cycles" never matched
it; I said so in the design review and the plan then recorded the classes as "to be won back". They have not been:
the win-backs I named were the store slot (not built), the miss path and the TLB miss (both measured as losses).

**Write-validate.** My omission. Today's core has had it since D-60 and I scoped the prototype's D-cache from the
603e's fill without it. It is not 603e behaviour (the parameter's own comment: "0: as the 603e"), but the comparison
is against today's core, so it belongs.

**The FP store slot.** The one large gain my ledger rested on is unbuilt, and b1's paper leaves it out again. Its
size is now a measured bucket (2.6 % / 2.9 %), not a desk figure.

**Two-step doubles.** A reasonable function-track choice that nobody priced before building. The price is about one
issue slot a double access.

**Exceptions.** Structural: nine stages to refill, the flush taken from WB. My ledger claimed the TLB miss as a gain
on the count of clocks in the handler's entry; the round trip measured on both cores says 36 against 25.

**The data translation.** The largest single finding of the function track, and it is against my design: the guess
was never a cycle saving, it cost a fifth of Daytona 2's frame, and my bench could not see it. TLBX is today's
scheme and is correct in cycles. It cost 0.7-1.5 ns in the probe and that is still owed.

**The double unit.** As scoped and smaller than accepted. The one loose end is the pre-count in the issue cycle,
which is what the per-FPR count was for.

## 3. Is the scope still reachable?

### 3.1 Cycles

Where the +13.7 % / +11.9 % is (measured buckets; the split of the integer hazards into "my classes" and the rest
uses section 2's rigid counts with the rotate in the loop, ROTF = 1 as cf_cpu builds it, so that line is an estimate):

| | Daytona 2 | Sega Rally 2 | |
|---|---:|---:|---|
| decided: the seven-stage single unit | +2.43 | +2.14 | RTL figures on file (closure notes 169) |
| decided: a cycle on multiply and divide | 0 | 0 | not spent (v71 was not built); the bucket is -0.1 / -0.9 |
| my result classes (load-use, CR0 into a branch, late shifts, less the integer store's late data) | +1.85 | +1.91 | estimate (section 2's counts) |
| integer hazards beyond them (the put-back head after a hold: "none found" 49 k / 29 k) | +0.75 | +2.5 | measured total less the line above |
| FP beyond the decided unit (the store's frS, FPSCR ops waiting for the units to drain, the double's dependent) | +1.5 | +0.8 | measured |
| more uops than instructions | +1.7 | +1.2 | measured |
| the D side (fills, their length, micro-TLB misses that go on to a fill, slow paths) | +8.9 | +4.6 | measured |
| exceptions, syncs, flushes | +0.8 | +0.4 | measured |
| the front end | -4.1 | -0.8 | measured |
| **total** | **+13.7** | **+11.9** | measured |

What can come back, in the order of how sure I am:

| item | Daytona 2 | Sega Rally 2 | basis | needs |
|---|---:|---:|---|---|
| the FP store slot | -2.0 to -2.6 | -2.0 to -2.9 | the measured bucket is the ceiling; the old desk figure the floor | +60 to +100 ALM (estimate); off the issue path |
| write-validate in full | -1.5 to -3.5 | -1.1 to -3.0 | floor: today's core's own price less what the posted store took; ceiling: 3,100 / 1,700 fewer fills a frame at this core's fill length | +80 to +150 ALM (estimate), no M10K |
| the fill at today's length (the walk's "no way" straight to S_RDC, S_RDC folded into S_RUN's edge, the early restart) | -1.0 to -2.3 | -0.8 to -1.7 | 2 to 5 clocks a fill on 10,900-14,000 / 5,900-7,600 fills (estimate) | about 0 ALM; the WB machine's timing |
| **after these three** | **+5 to +9** | **+4 to +8** | estimate | |
| load-use at today's | -1.1 | -1.5 | RTL figures on file | margin the operand network does not have |
| the put-back head's cycle | -1 to -2 | -1 to -1.7 | the bucket's size | the same network |
| a double access in one step | about -1.0 | about -0.8 | estimate | a 64-bit load path: a second read of the data RAMs (16 M10K; 5 are free) or a second cycle hidden in M1 |

**Zero added cycles apart from the decided items is not reachable on this pipeline, and was not when I scoped it.**
My own section 5 had the net at +2.4 to +4.5 / +0.5 to +2.7 with the direction table and the store slot. The
direction table went into both cores, two of my priced gains were losses when measured, and three of today's
features (write-validate, the posted store, the early restart) were never in the ledger. What is reachable with work
that adds no timing risk is about **+5 to +9 % / +4 to +8 % at the same clock** (estimate), which is +9 to +13 % /
+8 to +12 % with the new CPU at 135 against today's at 140. The scoped figure was about 6 %.

### 3.2 Area

| | ALM | |
|---|---:|---|
| the line: about 1,200 free | chip 40,710 or less | PLAN 2026-12-03 |
| b1 | 40,517 / 40,675 / 40,553 | measured: **inside the line by 35 to 193**, at 96.7-97.1 % |
| 96 % of the chip | 40,234 | b1 is 283 to 441 over |
| 94 % | 39,395 | b1 is 1,120 to 1,280 over |
| still to come (store slot, write-validate, section 3.4's forms) | +150 to +400 | estimate |

The line is met today and will be lost again by the work that is still owed, unless area comes out with it. 94-96 %
is not reachable with this CPU: the non-FP side would have to give back about 1,100 of the 1,330 it is over my
estimate, and most of that was put in to close timing. About 96.5-97.5 % is where it ends (estimate). What is on file
to take out: the synthesis bar (about 255 in the chip, measured before a1 on a fit that did not place, so its timing
effect is unknown); fctiw / fctiwz out of the double unit (about 25, measured at map); the MRU's third copy (50-88,
measured v86 against v85); the double unit's adders shared (up to 470, a design of its own, high risk).

### 3.3 Timing: the batch of three fits

One batch, three fits at once, seed 2, each a copy of cB1_s2's folder (the same sources to the byte, the same
project, 135 MHz, dual) with only the SDC's end changed (`tools/rfit.sh`; nothing but quartus_sh and quartus_sta
was run; no more than three Quartus jobs at any time, none of anyone else's running when I started).

| fit | what | chip ALM | LABs / 4,191 | the CPU | CPU own setup, slow 100 / -40 | failing CPU endpoints | CPU hold, worst corner |
|---|---|---:|---:|---:|---|---:|---:|
| cB1_s2 (cpu-func's) | b1, nothing relaxed | 40,675 | 4,188 | 12,673 | -5.158 / -5.710 | 4,450 / 4,053 | +0.123 |
| **rR_s2** | b1, **the rest relaxed**: every path with both ends outside the CPU given two clocks (the closure notes' method) | 40,803 | 4,191 | 12,654 | **-5.648 / -6.188** | 4,716 / 4,260 | +0.122 |
| **rRF_s2** | rR, and **the FP issue's issue-cycle families taken out of timing**: every path into the units' first registers (601 registers: the single unit's r1, the estimate pipe's ra, the double unit's operand register and pre-counts) and every path through fz (97 pins) | 40,737 | 4,187 | 12,631 | **-3.198 / -3.428** | 2,977 / 2,391 | +0.099 |
| rT_s2 | rR's method with **today's CPU** in the same tree | 41,487 needed | **4,193 needed: did not place** | 13,247 | none | | |

All measured (`fits/*/result.txt`, `cpu.txt`, `cpu_worst.txt`, the fit reports). One seed each: I use only
differences of a nanosecond or more.

What they say:

1. **Relaxing the rest of the chip does not help the CPU.** -5.65 / -6.19 against -5.16 / -5.71. The full-chip
   reading is not Real3D's failing paths crowding the CPU out; it is the CPU's own figure in this chip. So the gate
   as decided reads what it means to read, and my worry in section 1 is answered in part: the competition is not the
   cause.
2. **The fill is.** With the rest relaxed, 968 of the CPU's failing endpoints still have three levels or fewer and
   fail by up to 2.31 ns, with 5.4 ns of routing in the mean; every depth from two levels to eight carries 5.3-5.5 ns
   of routing (rR_s2's `cpu_worst.txt`). In rRF_s2 it is 822 endpoints to -2.25. A 12,650 ALM CPU in a chip with
   every LAB used cannot be drawn together, whatever the constraints on the rest. **No form of the CPU's logic closes
   135 in a chip this full: a three-level path is 2.3 ns short.**
3. **The FP issue's issue side is worth about 2.4 ns of the worst slack** (-5.65 -> -3.20; -6.19 -> -3.43) and 1,740
   failing endpoints. That is an upper bound: the families are gone from timing altogether, where a rebuilt issue
   side still has a register, a choice and a first stage. In rR_s2 the lead is the forward itself: the units'
   output register -> RR's choice -> the single unit's first stage, 12 levels, -5.65; then h.st -> the multiplier's
   operand register (9 levels, -5.09); then the output register -> the route -> fz -> the head's registers (9-12
   levels, -3.8 to -4.5, 467 endpoints).
4. **What is left when the FP issue is out is the function track's pipeline, at -3.2.** rRF_s2's list (worst first):
   wb_res -> W's single bit (cf_fpx: lfs's conversion behind WB's result, 11 levels, -3.20); lk_bn -> m2_okb /
   m2_hwb / m2_oka (the BAT's page chosen in M1 in front of the tag compare, 6 levels, -3.17); wb_ea -> du_age, du_pa,
   du_wg (the micro-TLB's write, 6-11 levels, -3.07, 100 endpoints); rpl_ea_q -> lk_bat / lk_bn (the BAT compare,
   9-10 levels, -3.05); lr_q -> flq; run_e -> ip_q; the tag RAM -> vt_q; wb_sd -> pf_pa (the prefill, 4 levels,
   -2.38); f2_w -> d.cls (the predecode, **13 levels**). The first group is b1's own; the next four are TLBX's
   families 1-3 of cpu-func 14, unbuilt; the last is a regression (section 4, item 8).
5. **This is about what the closure notes' own slope said it would be.** Section 163 priced attached logic at
   0.35-0.40 ns a 1,000 ALM (unattached, 0.14) and said the integer half needed about +0.9 ns in hand before the
   rest went on. With the FP islands it had -0.2 to -0.6 (v89c, nine seeds; the best -0.235 / -0.274). Since then
   about 3,400 ALM have been added to the CPU (9,240 in the island probe, 12,650 now) and the islands' 3,350 ALM have
   become attached: 1.9-2.3 ns by that slope, so -2.1 to -2.9 expected, against -3.2 measured with the issue side
   left out of the count. The 0.3-1.1 ns beyond the slope is the fill going from 87 % to 97 %, or the slope being
   steeper up here; one fit cannot say which. The reading is a surprise against the plan, which went on without the
   margin. It is not one against section 163.
6. **The reference is still missing.** rT_s2 needed 4,193 LABs of 4,191 (41,487 ALM) and the fitter stopped.
   Today's chip sits on that edge anyway (all1_s1: 4,191 of 4,191). I had left the tree's synthesis bar (6.667 ns
   on every CPU path, in quartus_map) on, which today's core has never been built with; whether the bar or the
   tree's other differences from all1 took it two LABs over, one fit cannot say. I should have fitted it without
   the bar (`M3_NOBAR=1`), and that is the first fit to run next. So today's core by this method at 135 is not on
   file. What is on file is all1_s1 at 140 with nothing relaxed: -4.02 to -4.10, an 11.2 ns worst path, which
   would be -3.8 at 135.

On paper, as worst-path delay at slow 100 C in the full chip:

| | worst CPU path | as a clock | |
|---|---:|---:|---|
| today's core (all1_s1, at 140, nothing relaxed, one seed) | 11.24 ns | 89.0 MHz | measured |
| b1 (cB1_s1..3, nothing relaxed) | 12.57-12.74 ns | 78.5-79.6 MHz | measured |
| b1, the rest relaxed (rR_s2) | 13.06 ns | 76.6 MHz | measured |
| b1 with the FP issue's issue-cycle families out (rRF_s2) | 10.61 ns | 94.3 MHz | measured; an upper bound for any rebuilt issue side |

Today's core runs on my board at 140 with 11.2 ns on paper. If the board gives b1 the same ratio, its 12.6-13.1 ns
would run near 120-125 MHz (estimate, and a weak one: one ratio from one board). I would not expect b1 as it stands
to hold 135 on the board, and I would not load it to find out before the issue side is redone.

### 3.4 What is reachable, what has to give, and the order

**The scope as decided is not reachable. Each of its three parts fails for its own reason:**

| part | as scoped | where it is (measured) | what is reachable (estimate) | why |
|---|---|---|---|---|
| cycles | the decided items only: about +2.4 / +2.1 at the same clock, about 6 % slower than today's core at 140 | +13.7 / +11.9; +18.3 / +16.2 at 135 against 140 | **+5 to +9 / +4 to +8** at the same clock with work that adds no timing risk | my classes were never zero; two of my ledger's gains were losses; write-validate and the fill's length were not in it |
| timing | the CPU's own slack 0 or better at both slow corners at 135 in the full chip | -5.2 to -5.3 / -5.6 to -5.75; with the rest relaxed -5.65 / -6.19 | **about -2.5 to -3.5 at 135 in this chip** (the measured upper bound for the issue side is -3.20 / -3.43; the pipeline's own forms might add 0.5-1.0) | three-level paths are 2.3 ns short at this fill; the complete CPU carries about 7,000 ALM the closed pipeline did not |
| area | the chip at 94-96 %, about 1,200 free | 96.7-97.1 %; inside the 40,710 line by 35-193 | **96.5-97.5 %**, on or just over the line | the non-FP side is about 1,330 over my estimate, most of it timing forms and the function additions |

**What would have to give.** I see three things, and they are decisions, not engineering:

1. **"Closed".** A closed 135 in the full chip needs two things outside the CPU: Real3D closed at 135 (it is
   2.5-3.8 ns short in cB1 and was 1.8-2.3 short in a roomy chip), and room. The only closed reading on file was at
   about 79 % fill with 5,200 ALM of CPU. If "closed" gives, the bar that can be met and still means something is:
   **the CPU's own worst path in the full chip no longer than today's core's by the same fit.** Today's is 11.2 ns
   (one seed, at 140), which is -3.8 at 135. b1 is 12.6-13.1 ns. The issue side redone is worth up to 2.4 ns, so
   this bar is reachable (estimate).
2. **135.** The clock was lowered from 140 because the integer pipeline closed at 135. If nothing closes in this
   chip, 135 buys nothing by itself, and it costs 3.7 % of every frame. Once the CPU's paths are no longer than
   today's, the clock is the board's to decide, and the D2 guide-attract check is the test.
3. **The cycles.** About +5 to +9 / +4 to +8 against today's core, where the decision was +2.4 / +2.1. Anything
   closer needs load-use at today's and the put-back head's cycle, both in the operand network, which has no margin
   to give at this fill.

**What the rebuild is then worth, said plainly.** With the issue side redone and the cycle work done, the rebuilt
CPU would be about level with today's core on paper (paths up to 6 % shorter if the whole upper bound is had, 5-9 %
more cycles), 700-900 ALM smaller in the chip (measured today: 40,517-40,675 against 41,417), and correct in four
places where today's is not (stwcx. without the reservation, FP unavailable's priority, the segment register read,
seed 104's sthx). It would not be the faster, closed core I scoped. Its speed case rests on room: if Real3D's
rewrite frees a few thousand ALM, this pipeline can use them (it closed at 79 % fill) and today's core cannot (it
closes near 100 MHz alone). That is a real argument, and it is a bet on the chip, not a result.

**The shortest correct order.** Each step has its three readings; estimates unless a file is named. Slack is the
CPU's own worst at 135, slow 100, in the full chip.

| # | step | cycles (D2 / SR2) | chip ALM | slack | proof |
|---|---|---|---|---|---|
| 0 | where it is: f27 + b1 | +13.7 / +11.9 | 40,517-40,675 | -5.2 to -5.3 (measured) | b1's round is not finished (section 5, item 7) |
| 1 | **The reference row, no RTL.** Today's core in tree135 without the bar (`M3_NOBAR=1`), seeds 1-3, nothing relaxed. Then b1 without the bar on one seed, and cf_cpu alone at 135 (`area/amap.sh ... fit`) as a record of what the design does with room | 0 | 0 | gives today's figure at 135 by the gate's own method (I expect about -3.8 from all1_s1), and the bar's price in a placed fit | none needed |
| 2 | **The FP issue's issue side as section 84 and sections 182-185 had it: the units fed from registers.** (a) The single unit and the estimate pipe sent from EX's operand registers, as the conversion port and the divider already are, with today's port forward (one two-way choice in front of the first stage, its select a register made in RR); a dependent issues the cycle before the result by the units' own schedule. (b) The double unit's operand register loaded beside EX's from RR's choice, with no logic in front of it: the class from FPRF, the pre-count only for a denormal operand. (c) The head's FP numbers as fields; the units' op from the head, not through issue; fz from registers. (d) **The FP store slot in the same pass**: it takes the store's frS wait out of fz | chain lengths as b1's (fadds 7, fadd 13): 0. The store slot: -2.0 to -2.6 / -2.0 to -2.9 | -40 to +80, and +60 to +100 for the slot | toward the measured upper bound -3.2: I expect -3.3 to -3.8. The single unit's first stage behind one choice is the risk: it had +0.09 to +0.27 from a register as an island | the units' miter, the differential round, planted faults for each forward and for the slot, the replays |
| 2x | **Stop and decide here.** If step 2 does not bring the CPU's own worst to today's reference or better, the rebuild has no timing case in this chip. If it does, load it on the board | | | | the board |
| 3 | **The D side to today's cycles**: write-validate in full; the walk's "no way" straight to S_RDC; S_RDC folded into S_RUN's edge; the early restart. With them, in the same state machine, the forms that lead rRF_s2's list: the micro-TLB's write (the "has an entry" compare a cycle ahead), the BAT's page and mask chosen as the lookup's registers load, the BAT compare's two-sum form, the prefill a cycle later | -2.5 to -5.8 / -1.9 to -4.7 | +130 to +250 | +0.5 to +1.0 on the pipeline's own floor: -2.5 to -3.3 | the differential round with the tlb, tlbs, tlbx mixes; the bus bench; the replays |
| 4 | **Small and free**: the predecode's SPR classes back to v83's kept terms in BUS builds; W's single bit made as W loads; fctiw / fctiwz out of the double unit | 0 | -25 to 0 | takes two of the remaining lead families off | the bench sets; the miter |
| 5 | **Area by fit**: each timing copy taken out alone and fitted (the MRU's third copy, the operand copies, the four ways' words carried to WB, the bar). Keep what the fit shows is free | 0 | -150 to -500 | within the seeds' spread, or the item stays | cycles equal on every bench set |
| | **where that ends** | **+5 to +9 / +4 to +8** | **40,400-40,900 (96.4-97.6 %)** | **-2.5 to -3.5: 92-101 MHz on paper against today's 89** | |

What I would not do: another round of per-path forms on the integer pipeline before step 2x; load-use back to 3;
the double unit's adders shared. Each costs margin that this chip does not have, and none changes the answer at 2x.

## 4. Where improvements can be made that nobody has looked at

Each is from the RTL, a fit's path report or the accounting; none is built. Sizes are estimates unless a file is
named.

**In the FP issue (all zero cycles):**

1. **The result's class is already made: FPRF.** The per-FPR count was left out because "on a forward the count has
   to be made from o_res in that cycle either way". It does not. Every unit result leaves its unit with FPRF in its
   flags (zero, denormal, infinity, NaN, normal, and the sign), made in the unit's last stage. Kept beside the value
   in the output register and in three or four more bits of the file's MLABs, it replaces the estimate pipe's zero
   test (five levels, `Equal2` in the path report), the single unit's operand classes and the test that decides
   whether the double unit's pre-count is needed at all. The WB side's values (loads, moves) get theirs as W loads,
   a cycle before W can be forwarded. The count itself is only non-zero for a denormal operand: that op can take
   one more clock in RR while one shared count runs. To check on the replays first: how many unit operands a frame
   are denormal (I expect none on these two games; if so the extra clock never happens there).
   Estimate: -30 to -60 ALM (two of the three pre-counts and the classes' logic go), 5-6 levels off the estimate
   pipe's and the double unit's issue-cycle paths.
2. **The unit port's op comes through the issue decision.** `f_op = rr_go ? h.fk : ex.fk`, and rr_go is `iss && ...`,
   so fz and issue are in front of the single unit's first-stage data (the path above). The single unit, the estimate
   pipe and the double unit are only ever sent from RR in b1: give them the head's op, single bit and tag directly and
   keep the choice for the conversion port alone. Only the valid bit needs the issue. Three to four levels off the
   lead path for no logic.
3. **The file's read number has a LUT in front of the MLAB** (`f_a(h) = h.st ? h.rd : h.ra`; `ra_k` in the path:
   0.80 ns of routing and 0.38 of cell before the address in cB1_s1). Make the FP A number a field of the head, chosen
   as the head loads (five registers), as the integer file's numbers are.
4. **fz needs the route, and the route needs the file's read.** "The unit can take it" is asked of the unit the op
   will go to, which is known only from the operands' single bits. When both units can take an op the route does not
   matter. Whether a rule without the route ("a unit op issues only when both can take one") costs anything is one
   counter on the replays: the whole "unit slot busy" bucket is 13 k / 29 k cycles a frame (0.5 % / 1.7 %), and the
   rule can only add to the part of it where one unit is busy and the op is for the other. If that is near zero it
   takes the MLAB read out of the hold on the head. If not, it is a cycle item and a decision.

**In the pipeline:**

5. **"Fetch: other empty" is the largest bucket after issue, the FP waits and the D misses: 197 k / 86 k cycles a
   frame, 8.3 % / 4.9 %** (measured, `acct_b1_*`), and it has never been split by cause. Today's equivalent
   (bubbles) is 240 k / 89 k, so the rebuild is ahead on Daytona 2 and level on Sega Rally 2, which is why nobody
   looked. It is taken branches that the BTB does not have or delivers late, and the queue running dry after a hold.
   Split it in the profile block (BTB miss, BTB hit with a bubble, return, the first uop after a hold) before
   deciding anything: it is the one place left where the rebuild could gain cycles on today's core rather than give
   fewer back.
6. **FPSCR instructions wait for every unit to drain: 42 k cycles a frame on Daytona 2 (1.8 %), 0 on Sega Rally 2**
   (measured, b1). Today's core has the same rule. A write that only changes the control bits (the rounding mode
   around a conversion, which is what game code does) does not depend on older results' flags, which are sticky.
   Both cores could take it; it would be a gain against today's. Needs a look at which FPSCR instructions Daytona 2
   runs.
7. **The group D and F additions lead the pipeline's own list and are all off the hot path**: wb_y / wb_sd -> pf_pa,
   pf_pg (the prefill's page, five levels, -3.4 to -4.1 in cB1: the worst of the pipeline's own on seed 1), m2_wok
   -> the dirty bits' bypass, wb.sprn -> the HID0 sweep. The prefill happens at an rfi's flush and the refetch takes
   four cycles or more: its page can be taken from a register a cycle later at no cost. These are the same kind as cpu-func 14's
   six forms and belong in that pass.
8. **The predecode's SPR classes are back to the form v83 took out.** `d2.sprd = BUS ? sprc_r(f2_w[20:11]) : f2_srd`
   (ipipe.sv 1235, and 1256 for the write class): in BUS builds the class is made from the SPR's index and then
   tested, the "build the whole value, then test it" shape that the synthesis made eleven levels deep until v83
   wrote it as kept terms (closure notes 184). In rR_s2 f2_w -> d.sprd and d.cls are 13 levels at -4.0; in rRF_s2
   still 13 levels at -2.3 (measured). The kept terms need the new group D numbers added to them, nothing more.
9. **Timing forms that were bought for a chip with room.** The operand registers' copies (665 LUT cells, 330
   registers at map, cpu-func 18), the four ways' words carried to WB (549 LUT cells, 371 registers), the MRU's
   three copies (about 260 ALM of MLAB in cB1), the hold's copies. Each was measured worth 0.05-0.3 ns in a probe at
   79-87 % fill. At 97 % their ALM may cost more than they give. This can only be measured by fitting without each,
   and it should be: it is the one source of several hundred ALM that touches no behaviour and no cycle.

**In the measurement:**

10. **The synthesis bar.** 6.667 ns on every CPU path in synthesis costs about 165 ALM in the CPU and 255 in the chip
   (measured, cF26wnb_s1). It was calibrated on the bench-form pipeline (closure notes 169: the predecode came out
   eleven LUTs deep without it). Nobody has a placed fit of the complete CPU without it.
11. **Today's core has never been fitted by the method the rebuild is judged by.** My third fit was meant to be the
    first and did not place (section 3.3, point 6). Until it is, every slack figure of the rebuild is read against
    zero, and zero is not what today's core has.

## 5. The method

**What is sound now.**
- The proof of function. The differential bench against today's core (1,300 programs a round over eight mixes), the
  planted faults, the bench sets at v89c's cycle counts and the replays with Real3D's words compared are the right
  instruments, and they found real bugs in my pipeline that 89 versions of my own bench had not (the AA bit ignored,
  FP unavailable's priority, stwcx. without the reservation, a micro-TLB entry replaced under the uop in M1).
- The speed measurement. Busy a frame on the replays against today's core, at 200 and as the board has it, with the
  accounting by bucket, is the measurement the whole rebuild should have been steered by from the start.
- b1's paper (cpu-func 21). It starts from the scope's row, reads today's core, names each difference and counts
  levels before any RTL. That is the form every block should have had.

**What is not sound, and what I would change.**

1. **The gates were written for a prototype and the CPU was finished outside them.** PLAN's order is "group F, then
   group D, then the FP issue: each added only on a version that passes G1-G4, and each passes them again". What
   happened: the closure track took the bench-form integer pipeline through about forty versions (v48 to v89d) for
   moves of 0.1-0.3 ns, and the function track then added the bus ports, groups D and F, the translation and the whole
   FP issue, about 7,000 ALM, in two days with no fit and no area figure until all of it was in. The first fit did not
   place. *Change:* there is one base, and it is the complete CPU on the real ports. No block goes in without its
   own three readings (below) taken before the next block starts.
2. **The replay came last.** It first ran on 2026-12-03 and at once showed +39 % / +31 %. Everything it found (the
   guess's cost, write-validate, the fill's length, the two-step doubles) was there to be found on 2026-11-28 with a
   slow, complete CPU. My ledgers were counts and desk figures, and my own section 5 says so. Two of the gains in
   them had the wrong sign. *Change:* a figure enters a ledger only from a replay run, or it is carried in a separate
   column headed "not measured" that is never summed with the measured one.
3. **Three readings for every change, in one table, against one reference row.** Busy a frame on both replays;
   the chip's ALM; the CPU's slack. The reference row is today's core by the same three methods in the same tree.
   A change is judged against that row and against the row before it. Area had no such row (the projection of 11,700
   was a sum that left out cf_fpx's own logic), and slack had no reference at all.
4. **The slack gate reads the right thing and is missing its reference.** I expected the full-chip reading to be
   Real3D's failures crowding the CPU, and it is not: with the rest relaxed the CPU reads the same or worse (section
   3.3). So keep the gate's fit as it is. What it lacks: (a) today's core by the same fit in the same tree, as the
   row every reading is set against; (b) the count of failing endpoints with three levels or fewer and their
   routing, in every report, because that number is the fill and no CPU work moves it (822-968 endpoints to -2.3 on
   seed 2); (c) the CPU alone at 135 as a record, so the design's own figure is known apart from the chip's. And say
   in the plan that "closed in the full chip" cannot pass by CPU work alone at this fill.
5. **A budget a block, checked at the map.** Section 84 has a figure for every group. The queue was 2,826 LUT cells
   at map against a budget of about 850 ALM for the whole issue; a map of cf_cpu alone takes minutes
   (`area/amap.sh`). *Change:* each block's first map is compared with its row before anything else is built on it,
   and a block over its row stops the line.
6. **"Zero cycles" was checked against the version before, not against today's core.** G1's "cycle counts equal to
   the previous version" kept about forty versions equal to each other while the design was a quarter to a third
   behind today's on game code.
   *Change:* G1 carries the latency loops against today's core (cpu-func 10's table: the fadds chain, lwz then add,
   the eight-page loops, the DTLB round trip) and the two replays, every time.
7. **Open items are carried forward instead of closed.** Planted faults caught on 0 of 16 (ASV in a1; FSW and BWP in
   b1's round so far); the one failing bus-bench run (seed 14) explained by argument, not by a run; UGX switched off
   because "the integer bench finds a wrong word from an lwbrx through it; not yet understood"; a sys program that
   differs in b1's round. UGX is the one I would not leave: a wrong word through the fix path that nobody
   understands is a statement about the fix path, not about UGX. *Change:* a version with an unexplained bench
   failure or a planted fault under 8 of 16 is not fitted and not built on.
8. **Sega Rally 2's Real3D words are not a proof** (cpu-func 17 found it: today's own core leaves its stream when
   only its clock changes). Keep it as a warning light only, and add a third replay whose stream does not move with
   speed, so the proof does not rest on Daytona 2 alone.
9. **The scope is read before a block is written, not after it fails.** The queue was written without section 84;
   b1's paper reads it, and still drops its one unusual requirement (the count) on an argument its own fit
   refutes. *Change:* the block's row in the scope is quoted at the head of its section in the notes, and
   leaving any part of it out is a held decision, not a paragraph.

## What I did not do

- I built and proved no RTL. Every form in sections 3.4 and 4 is on paper, with levels counted from the RTL and from
  one fit's path report.
- My batch gave two readings, not three. The third, today's core by the same method, did not place: two LABs
  over, with the tree's synthesis bar left on, which I should have taken off (section 3.3, point 6). The reference
  row is still missing and is the first thing to fit.
- The two fits that placed are one seed each (seed 2). The differences I draw from them are a nanosecond or more;
  anything under 0.5 ns between them is inside the seeds' spread and I do not use it. rRF_s2 is an upper bound by
  construction: it removes the issue-cycle families from timing, where a rebuilt issue side shortens them.
- I did not re-run a replay or the differential bench. Cycle figures are cpu-func's logs as they stand.
- I did not read b1's proof to the end, because it was not finished: `logs/proof_b1.txt` has one sys program
  differing (seed 15033, 6.87 M instructions against 5.19 M) and four of tlbx, and `logs/plant_b1.out` has two planted
  faults caught on 0 of 16 (FSW, BWP). Those are open in cpu-func, not findings of mine.
- Nothing here has been near the board.

## Correction (2026-12-03, evening): the fill is not shown to be the limit

I read the short failing paths in rRF_s2 again by where they end, not by depth alone. Most of them start or end
at a hard block: the multiply's DSPs (m1_phh, m1_pmd: 69 endpoints, one level, about 4.0 ns in the DSP and
4.8 ns of route), FP operands read from MLABs into the next register (fa_q, fb_q, the FPR file, qm_c: about 30, up
to 7.2 ns of route), the D-cache's M10K addressing and the snoop / BAT lookup (dm_addr, rpa_q, db_brpn: about 80),
and the translation and load-alignment paths (lk_ea, m2_y, m2_pv, op_y: about 40). Long routes on those paths say
the logic sits far from the block columns or fans out widely. They do not show that a full chip cannot close: other
cores on this part close 100-140 MHz at 99 % full. So the "-2.5 to -3.5 ns in this chip" end point in section 2 and
the "that number is the fill and no CPU work moves it" in section 4 are withdrawn as not established. The design
answer is the same as for the FP issue: a register at the block's edge (the multiply's DSPs registered at both
ends, the decided multiply cycle; MLAB and M10K reads registered before their logic), then a fit to read what is left.
