**R208 (draft) — The 603e at 140 MHz, the rebuild (D-81, D-87): the "10% a nanosecond" exchange rate is
how the cuts were chosen and measured, not the fabric's, but the fabric's own price is real and I cannot yet show a
core that closes with margin and is no slower than main. 44% of the CPU's failing endpoints at 140 MHz have their
worst path through a hold or advance net; a pipeline whose one hold is a register, whose forwarding selects come from
registers and whose special registers are restored rather than gated has none of that family. Its first working
prototype (an integer subset, checked against a reference model) took nine rounds: 117-148 MHz alone for the first
five, 153-160 MHz once the load's way was taken on trust and checked a stage late (load-use 3 kept) and the adder's
sum joined the operand select at the last LUT. Inside the full chip at 97% it closes 140 MHz at every corner on the
seed fitted (+0.27 / +0.34 ns, hold +0.15), with the rotate-and-mask a cycle behind add and logical (+0.65% / +2.02%
measured, for 12% of the period). The whole re-staging costs about +8 to +9.4% of the race and start-line frames in cycles, the single FP unit's
eight stages (+4.0% / +3.7%) the largest part. What can pay for it is not stages: every third conditional branch
ends in a hard redirect today (6.1% / 4.5% of the busy frame), and a table of 1,024 two-bit counters would leave a
third of them. With that table and the FP store taken late, the design is about +2.4 to +4.5% (Daytona 2 race) and
+0.5 to +2.7% (Sega Rally 2 start line) more cycles than main. Dynamic direction was D-30's question again; under
D-90 the table is now built into today's core as a switch (DIRN) and measured: -3.36% on Daytona 2's race frame and
-3.21% on Sega Rally 2's start line for one M10K, results unchanged.**

Work in `sm3-builds/cpu-rebuild/` (`tree/` dba80c1; `spk/base_s1` the CPU alone with its database; `tools/` the census,
the trace model and the fit scripts; `model/` their outputs; `proto/ipipe`, `ipipe2`, `ipipe3` the prototype's three
versions and its bench; `proto/fits/` every fit; `NOTES.md` every step). Rests on D-30, D-48, D-50, D-57, D-58,
D-81, D-82, D-86, D-87, D-88; R61, R63, R105, R108, R129, R140, R172-R175, R188, R192-R196, R200-R202, R204
(drafts); review140's traces and model; the 603e manual's tables 6-5 / 6-6 for what a latency may be. Desk, bench and
fits only: nothing on the board.

*What I believed:*
- R196 / R204: the CPU's shortfall at 140 MHz is everywhere (three to nine levels, 5-5.5 ns of route), cycle-free work
  gives tenths of a nanosecond, and stages cost about as much as the clock gives: +5.1% / +5.4% bought 0.5 ns.
- R196's what-if: holds and commits from registers take 23% off the TNS, so control is a fifth of the failure.
- That a pipeline written to the three-to-four level rule would fit near 165 MHz alone, as alu0 and dl0 suggested.

*What I know now:*

**1. Where the depth comes from** (`spk/base_s1`: ppc_cpu of dba80c1 alone at 140 MHz, -2.852 / -3.293 ns, 7,085
failing endpoints; each endpoint's worst path by the nets it passes through, `tools/census.py`):

| mechanism (first match) | endpoints | TNS | levels | route ns |
|---|---|---|---|---|
| through a hold / advance net (MEM's, EX's, the queue's, fetch's) | 43.8% | 43.7% | 4.4 | 5.39 |
| core <-> FPU: operand select, bypass, results | 13.5% | 12.0% | 3.5 | 5.70 |
| I-cache RAM or lookup | 10.3% | 13.0% | 4.8 | 5.00 |
| FPU internal | 9.9% | 7.5% | 4.2 | 3.82 |
| D-cache RAM or lookup | 7.2% | 6.0% | 4.9 | 5.10 |
| commits, kills, hazards, queue-head decode, forwarding, translation, muldiv, other | 15.3% | 17.8% | | |

The hold chain is the largest family by a factor of three, and it is this core's structure: an answer from the
D-cache decides MEM's hold, which decides EX's, the queue's and fetch's in the same cycle. R196's 23% was what the TNS
loses when those nets come from registers; most of those endpoints have a second failing path behind the first.

**2. The exchange rate.** R204's +5.1% / +5.4% for -0.5 ns is two families cut (the single unit's stages, the load's
word) out of seven. The worst slack moves only when the last family is cut, so a rate read off a partial set says
nothing about the whole. The whole, priced family by family:

| family | what replaces it | cycles D2 race / SR2 start | source |
|---|---|---|---|
| the hold chain | one registered hold, decided the cycle before it acts; a replayed lookup | one cycle a D-cache miss or replay at most: +1.3% / +0.4% | desk (28 k events a D2 frame) |
| commits gated late (m.dbany) | CR, XER[CA], LR, CTR written in EX, committed copies in WB, restored on a flush | +0.16% / 0 (serialising writes) | desk, R196 |
| hazards and forward selects from compares | program-order distances made at predecode, stage positions tracked | 0 with the predecode bits kept beside the I-cache's words | prototype |
| the queue head's decode into EX | predecode in front of the queue | 0 | prototype |
| translation beside EX's adder | the page from the base register's micro-TLB match, checked in the lookup stage | 0 on a hit in the base's page; indexed accesses into large tables need more (open) | prototype, part |
| the D-cache's decisions after its M10Ks | a three-stage load | +1.12% / +1.57% | RTL (R204) |
| the I-cache's decisions after its M10Ks | two more fetch stages | +0.81% / +0.68% a stage on hard redirects, about +0.3% soft | RTL (R196 xrh), est. |
| a record form's CR0 behind the result | CR0 from M1's register: a bc right behind waits a cycle | +0.68% / +0.46% | trace count |
| shifts by a register, cntlzw | two-cycle results | +0.30% / +0.13% | trace count |
| the rotate-and-mask in the forwarding loop | (optional) a cycle later | +0.50% / +1.88% | trace count |
| the FPU's stages | R202's unit: LS 8, no early forward | +3.96% / +3.73% | RTL (R204) |

About +8 to +9.4% for the whole CPU, against the 4.1-4.3 ns it has to find: 2% a nanosecond if it closes, not 10.
Three of the families (the hold chain, the commits, the selects: about half of the failing endpoints) cost almost
nothing in cycles. Two are the fabric's and no arrangement avoids them: an M10K's output leaves room for about two LUT levels
(so the caches' answers need a stage each), and the FPU's 40-47 ns of logic.

**3. What can pay** (review140's traces, 1bf55dd, warm frames 2-4; `tools/imodel.py`; outcomes from the retirement pcs):
- Hard redirects behind a conditional branch: Daytona 2 86,862 of 259,696 bc (33.4%) at 5.0 cycles each, 6.10% of the
  busy frame; Sega Rally 2 55,652 of 165,819 (33.6%) at 4.4, 4.53%. A table of 1,024 two-bit counters indexed by the
  pc (2,048 bits) leaves 26,231 (10.1%) and 9,609 (5.8%).
- With two more fetch stages and the table, the redirect cycles come to about -2.2% / -3.2% against main by rigid
  count; scaled by how xrh's RTL run compares with its count (0.44 / 0.61), -1.0% / -1.9%. Without the table the same
  two stages are +1.6% / +1.4%. Not measured in RTL.
- The FP store taken late through a store buffer (the kit's 1e): about -2% on both (R201's model), more at LS 8
  (review140: 2.2-2.9). An integer store's data taken late: -0.28% / -0.02%.
- Net, with the rotate in the loop: +2.4 to +4.5% (Daytona 2 race), +0.5 to +2.7% (Sega Rally 2 start line) more
  cycles than main. Parity needs more: the single unit at seven stages (-1.5 / -1.6, if it closes), soft redirects
  (4.0% / 1.5% of the busy frame today), the TLB miss path (D-88). None of that is shown.

The rigid count's calibration: load-use 3 counts +1.15% / +1.34% where the RTL gave +1.07% / +1.44%; a cycle on every
hard redirect counts +1.85% / +1.12% where the RTL gave +0.81% / +0.68%.

**4. The design.** F0 (the pc from registers: sequential, predicted, redirect) / F1 (the I-cache's arrays out, tags
compared) / F2 (way, the predecode bits stored with the word at fill, prediction) / queue (distances) / RR (GPR MLAB
read, operand select, issue) / EX (ALU loop, EA into the D arrays, branch resolve, speculative special registers) /
M1 (arrays out, tags against the registered page, per-way alignment, the hold decided) / M2 (way select into the
forward) / WB (GPR write, committed copies). Result classes: add and logical forward from EX; loads, shifts by a
register and multiplies from M2; the rotate-and-mask in either. Every stage from EX on moves on one registered bit.
A store writes from a buffer after its hit is known, its data taken as late as the write (which is the FP store
slot). The FPU hangs off RR / EX as today, with R202's single unit.

**5. The prototype** (`proto/ipipe3/ipipe.sv`: the stages above from the queue to WB with a stub front end, an
integer subset, speculative and committed CR / CA / LR / CTR, a fault flush, a replayed lookup; no FPU, MMU,
interrupts, update forms or fill). The bench runs random programs against a reference model, every retirement
checked: 32 runs of 400,000 retirements with misses and faults injected, all PASS; nine of ten planted faults caught
(planted in v1, whose bench it is).

| version | the hold | rotate | constraint | Fmax slow 100 C | setup slow 100 / -40 C | ALM |
|---|---|---|---|---|---|---|
| v1 | a register, from the 16-pair tag compare in M1 | in the loop | 165 | 124.1 | -1.999 / -2.038 | 2,144 |
| v1 | | a cycle later | 165 | 119.6 | -2.299 / -2.554 | 2,171 |
| v2 | two LUTs after M2's registers into every enable | in the loop | 165 | 126.3 | -1.858 / -1.714 | 2,410 |
| v2 | | a cycle later | 165 | 135.5 | -1.317 / -1.403 | 2,403 |
| v3 | a register, from four tags against a registered page | a cycle later | 150 | **147.7** (seeds 2, 3: 147.8, 142.9) | -0.104 / +0.046 (-0.101 / -0.026; -0.330 / -0.237) | 2,302 |
| v3 | | in the loop | 150 | 139.8 | -0.486 / -0.312 | 2,304 |
| v3 | | a cycle later | 165 | 145.0 | -0.835 / -0.738 | 2,300 |

- v2's hold through two LUTs made 1,812 endpoints fail where v1 had 683: the core's largest family, reproduced in
  2,400 ALM by one net. With the hold a register again and the compare shallower, v3 has 2 failing endpoints at 150.
- v3's remaining worst paths at 165 are two to five levels with 3.5-4.8 ns of route: M2's way select into the operand
  registers, the compare into the CR, and run_q itself into the queue (two levels, 4.3 ns of route). What is left is
  fan-out and placement, not depth: the queue as flip-flops (850 of them), one run_q for 1,700 enables.
- The rotate in the loop costs 8 MHz; out of it, +0.5% / +1.9% in cycles.

**6. Area** (desk). The prototype says nothing about the core's total. What leaves: LU2's early word (-60 ALM in the
chip, R204), the early forward and the old single unit (-243 with sfn, R204), about 150 hold and commit copies. What
comes: the committed copies and the slot tracker (about 200 registers), a store buffer (+250-400, R193), the counter
table (one M10K or two MLABs), wider queue entries. No larger than today is likely; smaller than R204's -400 is not
shown.

**7. The direction table in today's core (D-90)** (`patches/dirn.patch` against a7ff0b1: ppc_pkg.sv, ppc_core.sv,
ppc_cpu.sv; ppc_core DIRN, off by default, ppc_cpu from the macro M3_DIRN). One M10K of 1,024 two-bit entries read
at the request's address. An entry counts how often its branch went against the static rule; the prediction of a
conditional bc is the rule's, reversed while the entry is 2 or 3, so a table of zeros is the rule. The entry rides
with the word through the queue (pd_t dv) and is rewritten a cycle after the branch leaves EX. The look-ahead, the
BTB's check and EX's resolve are as they were.

| replay bench, warm frames 2-4 | D2 race 4302 | SR2 start 5620 |
|---|---|---|
| main a7ff0b1, bench clock 130 | 1.0243 | 0.7652 |
| DIRN = 1024, bench clock 130 | frame 2: 0.9991 (-2.60%); the frame now ends inside one vblank and the game's pacing takes the next | 0.7406 (-3.21%) |
| main / DIRN = 1024, bench clock 120 (both over a vblank) | 1.0339 / 0.9992 (**-3.36%**) | |

Daytona 2's redirect cycles fall 43,634 -> 20,419 a frame and its fetch bubbles 237,488 -> 167,514; Sega Rally 2's
20,316 -> 3,769 and 90,564 -> 40,043. Part of it is taken back where the game waits on hardware (Daytona 2 polls
its DMA and the Real3D 21,000 instructions a frame more). My count had said -4.26% / -3.74% rigid and -1.9% / -2.3%
scaled; the RTL is between.

Only timing moves: with DIRN = 0 the replay's frame rows are main's; with DIRN = 1024 Daytona 2's Real3D word stream
is main's; test_cpu (200 seeds), its --loops, --fpchain and --rdy 30 profiles and test_cpu_sub (ISB 0 and 1) pass
against the ISS; and with the predicted direction of every conditional bc flipped at random test_cpu and --loops
still pass (200 seeds each). ppc_cpu alone at 140 MHz, seed 1: -3.302 / -3.075 ns against main's -2.852 / -3.293,
13,878 against 13,898 ALM, +32 registers, +1 M10K; the table's own paths fail by 1.0 ns at most (EX's hold into two
flip-flops), none near the worst.

The FP store slot is not built in today's core (NOTES §7: the answer order on the data port, the D-cache's store
buffer being a one-cycle stage, and the address compare on EX's sum). Its price stays the model's, about -2%.

**8. The prototype to the chip** (NOTES §8-14; `proto/ipipe4` ... `ipipe9`, `fits/probe9_s1`).

| version | what changed | Fmax alone, slow 100 C (constraint) |
|---|---|---|
| v4 | the queue behind its head in MLAB, the hold in five copies | 148.0 (150), 137.1 (165) |
| v5 | forward selects made a cycle ahead and registered; the micro-TLB match registered, the page chosen in M1; a compare's CR field a stage after its result | 140.0 (150), 136.5 (165) |
| v6 | route B: M1 registers the MRU way's aligned word and the tag compare's first level; M2 forwards that word and finishes the compare; a wrong way or a miss is known as the load leaves M2, the hold falls from registers, the uop issued in that cycle goes back to the queue's head, and the load gets its word in WB | 140.0 (150), 136.4 (165) |
| v7 | the sum joins the operand select at the last LUT by a gate made ahead; the carry-in a register made at issue | 151.1 / 158.1 (150), 157.7 / 154.1 (165) |
| v8 | WB's four words kept aligned, the head's register fields copied for the GPR file, alignment by selects made ahead | 159.1 / 157.1 / 154.8 (165) |
| v9 | the tag compare one level after the arrays | 157.4 / 152.9 / 160.0 (165) |

- Why route B: on main (a7ff0b1, replay bench) the set's MRU way is the hitting way for 90.7% of Daytona 2's cached
  loads and 92.2% of Sega Rally 2's; another way hits 7,700 and 4,730 times a frame, a miss 6,950 and 5,700. A wrong
  way costs two to three cycles (today's core pays two): +0.7 to +1.0% / +0.6 to +0.9% in all, nothing to +0.35%
  against main. A four-stage load (load-use 4) counted +1.4% / +1.9% on top of load-use 3.
- Proof: each of v6-v9 passes 38 runs of 400,000 retirements with misses, faults and turned predicted ways injected;
  8 of 8 planted faults in the new mechanisms caught (planted in v6).
- In the chip (`fits/probe9_s1`: a7ff0b1 with v9 as a block of its own fed from a mixing register, its paths at
  7.143 ns; the CPU's single unit, conversion port, BTB and larger I-cache off to make room; 140 MHz, dual, seed 1;
  40,822 ALM, 4,191 / 4,191 LABs, the rest failing by 3.9 ns): the block's 5,230 endpoints have setup +0.267 /
  +0.343 ns at the slow corners and hold +0.153 or more; 26 are under +0.5 ns. Alone it had 0.6-0.9 ns at 140: the
  chip took 0.3-0.6 ns.
- The rotate-and-mask a cycle later, in RTL on the replay bench (one term in today's lu_e): 1.0243 -> 1.0310 (+0.65%)
  on Daytona 2's race, 0.7652 -> 0.7807 (+2.02%) on Sega Rally 2's start line. With it in the loop the same
  pipeline is 138.9 MHz alone and does not close 140; out of it, 157. Taken.

**9. The replay bench understated memory** (NOTES §17-19). The bench's SDRAMs were built without what Model3.sv
turns on for 140 MHz (tRCD / tRP of three clocks, the capture register on its own clock with one more behind it, a
register stage on the pins, the second SDRAM's extra capture register): a line fill's first beat came 16.8-17.3
clocks after the CPU port's request where the contributor's board reads about 23. With those options on both SDRAMs
(`rep/bench_brd`, the standard from here: "board-like bench"; earlier figures are "plain bench") it is 20.3-21.0
clocks and Daytona 2's race frame is 3.0-3.2% longer at the same clock; by the same slope (0.9% of the frame a clock)
the plain bench was about 5% short of the board. I have not found the last two clocks; the board measured has one
SDRAM. New baselines at a 140 MHz bench clock: main a7ff0b1 1.0643 / 0.7831, with the direction table (afb2e8f,
M3_DIRN = 1024) 1.0385 / 0.7591 (-2.42% / -3.06%; at 120 MHz -2.97% / -3.19%). Of an uncontended D miss's 25 clocks
from lookup to the pipeline moving, 4 are the CPU's (two to the request, one for the registered answer, one to
restart), about 2 the bus's and about 18.5 the SDRAM side's; 28% of D fills also wait behind another transaction on
the CPU's one port (mean +4 clocks a fill).

**10. The miss path** (NOTES §19-23; board-like bench). A heavier Daytona 2 frame is in the set: d2h_7288, from
the same scripted race's heaviest sustained stretch (794 k instructions a loop against 4302's 749 k): main 1.1320
(1.051 of a vblank at 140 MHz), with the table 1.1014 (-2.70%). A switch in today's D-cache that sends a fill with a
clean victim ahead of a pending write-back (FBW, `patches/fbw.patch`, off) is worth -0.14% / -0.17% / -0.05% (4302 /
d2h / SR2): the fill that waits nearly always has a dirty victim and needs the one cast-out buffer. A ready D miss
waits most behind a write-back (about 1.5% of 4302's frame), then behind the I-cache's fill on the shared port
(1.2%) and the fill before it (0.9%). On the SDRAM side a fill to a closed row is 23 clocks to its first beat: one of
bus hand-off each way, four from the port's request to the first pin command, four of precharge, four of activate,
nine from the first READ to the word. Each clock on every fill is about 0.9% of the race frame.

**11. The prototype with both caches** (NOTES §16, §24-29; `proto/ipipe10` ... `ipipe18`). On top of v9:

| version | what went in | Fmax alone, slow 100 C: 165 (seeds 1, 2); 150 | ALM |
|---|---|---|---|
| v10 | the I-cache's lookup as the D side's (the MRU way's word and the compare's first level registered, checked in F2), the direction table, a predicted-taken redirect | 158.3, 151.5; 155.3 | 2,455 |
| v11-v12 | the I-cache's fill (critical word first, fetch restarting as that word is written, the rest streaming) and a BTB keyed by the word before the branch (no bubble on a right entry) | 133-141; 141-142 | 2,516 |
| v13-v14 | F2 made shallow: the prediction from four predecode bits kept with the word, one target adder, the BTB's target checked in F3 | 158.4, 147.5; 149.8 | 2,443 |
| v15 | the D-cache's fill (the critical word into WB's register, the hold up two clocks later, the rest streaming), a dirty bit a line, two cast-out buffers written back when no fill is on the bus | 146.3, 149.6; 150.7 | 2,789 |
| v16 | a line thrown out on request (dcbf / dcbi / a snoop's path) | 150.8, 143.9; 143.8 | 2,860 |
| v17 | a log of the last three stores: a load behind a store to its word gets the bytes in two held cycles, not a replay | 139.2, 145.7; 156.2 | 2,989 |
| v18 | a store issues without the data it stores and takes it one or two stages later | 146.1, 146.4; 147.1 | 3,075 |
| v19 | section 12's first two changes | 146.5, 147.7; 150.9 | 3,104 |
| v20 | section 12's next three | 144.5, 143.9; 146.8 | 3,085 |

- Every version passes the random-program bench against the reference model (38 to 52 runs of 400,000 retirements
  with misses, faults, turned ways, I-cache and D-cache evictions injected). Every protection has a planted fault that
  the bench catches, after the bench was strengthened three times for ones it did not reach (the replay of the uop in
  M2 after a fill; the store log emptied when a line changes hands; a load three places behind a store). One
  protection (a fill waiting for its own line in a cast-out buffer) turned out unreachable by the write-back's own
  rule; I took it out and left the invariant as a simulation check.
- The cycle-neutral rule held: none of v10-v18 adds a wait to a hit. What they add is on misses and wrong guesses
  (a wrong way two to three cycles, a BTB's wrong target one cycle more than a wrong turn).
- Not priced on the replay frames: these live in the prototype, which runs the bench's programs. On those, the BTB
  is 3.5% fewer cycles than none and the store log 7-13% fewer than a replay.

**12. The prototype with both caches inside the chip** (NOTES §31-38; `wt/probe18`, `wt/probe21`). The method of
section 8 on 3fbcbc2, dual, release, 98% ALM and every LAB in use; the old CPU cut down as before and, because the
prototype's memories would not fit beside it, the sound link off (454 M10K against the chip's 537).

| fit | the probe's own paths, slow 100 / -40 C | failing endpoints |
|---|---|---|
| v18, seed 1 (probe18) | -0.596 / -0.719 | 71 / 30 |
| v18, seed 1, the old CPU's own paths given two clocks (probe18b) | -1.067 / -0.814 | 62 / 53 |
| v20, seed 1 (probe20b) | -0.178 / -0.162 | 16 / 18 |
| v20, seed 2 (probe20b) | -0.485 / -0.317 | 23 / 14 |
| v21, seed 1, a little more ballast off (probe21b) | -1.316 / -1.364, hold -0.108 | 109 / 66 |
| v21, the old CPU taken out (a stand-in of its ports), 71% ALM, seed 1 (probeX) | +0.108 / -0.048 | 0 / 1 |
| ... seed 2 | -0.082 / -0.152 | 2 / 5 |
| v22, old CPU out, seeds 1, 2 (probeX22) | +0.415 / +0.275; +0.043 / +0.119 | 0 |
| v23, old CPU out, seeds 1, 2, 3 (probeX23) | +0.272 / +0.038; +0.121 / +0.140; +0.509 / +0.411 | 0 |
| v24, old CPU out, on main 61d5786, seeds 1, 2 (probeZ24) | -0.045 / -0.077; -2.150 / -2.001 (one endpoint) | 1 / 2; 1 / 1 |

- v18 did not close 140 in the chip. v9 (integer only, 153-160 MHz alone) had, by +0.01 to +0.27 ns. I had taken
  v15-v18's 139-156 MHz alone as near enough and gone on; it was not.
- v19-v21 take the in-chip families one by one, none with a cycle (the bench's cycle counts are v18's to the
  cycle): the "reads a register" bits decoded as a word enters the I-cache and kept with it (40-bit words); the uop
  behind a faulting one dropped as it enters M2, so the hold does not read the fault flag; the BTB's target checked
  in F2 without the add's carry chain (pc + d == K bit by bit); the eviction's set and way loaded ahead of M2's
  verdict; the dirty bit through a register; WB's raw word chosen a cycle later from registers. Each has a
  planted fault the bench or a simulation check catches. One (the drop behind a fault) changes nothing a program
  sees, only a bus access it never makes, so results could not catch its fault; it has a check of its own.
- **None of the five fits closes, by 0.2 to 1.3 ns, and the figure moves by about a nanosecond between fits of
  nearly the same block** (v21 is v20 plus 128 flip-flops). So these fits do not show that v19-v21's changes
  helped in the chip; I first wrote that v20 was 0.4-0.9 ns better, and v21's fit took that away. What fails is
  distance: paths of 2-5 logic levels with 4-6.6 ns of interconnect, in a chip with every LAB in use (4,190-4,191
  of 4,191). v9 (2,200 ALM) had closed there with +0.01 to +0.27 ns, no margin either.
- A placement region for the block is not available: Quartus Lite 17 removes LogicLock regions (tried; the fit was
  identical to the last digit).
- With the old CPU out the block is at the line (+0.11 to -0.15 ns, at most five endpoints, hold positive): room
  is worth about a nanosecond to it and does not give margin. Even at 71% ALM the fitter used 96% of the LABs.
- v22 (the fetch enable as one LUT, the redirect's pc loaded without waiting for which event, the wait count's
  zero as a register) and v23 (the fetch limit at six, which also takes 3.5% of the bench's cycles off: the limit of
  five protected nothing, found because its planted fault passed) close every corner with the old CPU out on five
  fits of five, by +0.04 to +0.51 ns. v24 (the head's load without the flush) on the next main does not: -0.05 ns
  on one seed and a single endpoint at -2.15 ns on the other with everything else 0.45 ns clear. No margin yet.
- So the limit in the full chip is room first, and the design then needs another half nanosecond of its own: D-87's "area is freed first" is the condition
  for this design to close, and the probe cannot show closure while the chip is full. The honest state: the
  integer pipeline with both caches is 144-151 MHz alone (3,100 ALM) and 0.2-1.3 ns short of 140 in a full chip.
- M10K: the prototype's own memories are 46 (I data 16, I tags 4, D data 16, D tags 4, dirty bits 4, BTB 1,
  direction table 1; its fit's 66 include 20 of the bench's). Today's caches are 38 and the core's own 11. The
  dirty bits should cost none (-4). M10K binds as hard as ALM (537 / 553), so the new core's own memories have
  about 3-7 blocks before the total grows.

**13. The double FP unit at 140 without a stage** (NOTES §31, §33, §36, §38; `wt/dmc`, `proto/dfit`). Alone at a 150
MHz constraint today's unit is 119.0 MHz (main's iterative front, 2,135 ALM) or 129.8 MHz (the pipelined front,
2,744 ALM), failing in every stage: by stages it needs 15-16 (review140's +0.66% / +1.08% a stage).
- The unit already takes one op in three cycles (DS = 3). With each data register loaded on its own op only, a
  stage's inputs stand for three clocks, so the registers between can go and the logic becomes five paths of two or
  three clocks: operands -> R1 (2), R1 -> R3 (2), R3 -> R4 (2), R4 -> R6a (3), R6a -> R8 (3). The valid chain keeps
  its 12 registers: **latency 12, as today**. The divider's hand-over waits while R4 has been or will be loaded
  within three clocks. Built as ppc_fpu_fma's parameter MC in a tree copy.
- tb_fpu, the core's form, six seeds x 400,000: 0 failures. Planted faults: the hand-over's wait off (stopped by the
  spacing check, and wrong results without it), the operand hold off (wrong results), R6a loaded every cycle
  (wrong results). R1's load enable is not a protection (with the operands standing it reloads the same value).
- Fitted alone at a 140 MHz clock with the multi-clock constraints, four fits (two seeds, before and after the
  alignment sum was made one carry chain): slow 100 C +0.700, -0.015, -0.641, -0.024 ns; -40 C +0.105, -0.509,
  -0.761, -0.637. Only the first group fails (operands -> R1: the leading-zero counts, the exponent sums, the
  amount; 1 to 16 endpoints); every other group passes a 150 MHz clock. About 2,800 ALM: +670 over the iterative
  front. Not closed with margin: the first group needs rework, or a third clock (a cycle, held for a decision).
- The first group reworked within two clocks (PRE): each operand's exponent tests and leading-zero counts are made
  in the cycle that loads its register and kept beside it (11 bits an operand). tb_fpu three seeds, 0 failures; its
  planted fault fails. Fits alone at 140: +0.470 / +0.037 (seed 2, 0 failing), -0.507 / -0.306 (seed 1, three
  endpoints: the divider's hand-over select into R4's stopper bit, one clock); at 150 the first group is -0.21,
  i.e. +0.74 at 140. Two of six fits at 140 close every corner alone. The limit is now R4's stopper bit.
- Then: the stopper decoded by side with the hand-over's select last; the alignment amount straight from the raw
  exponents (two 3:2 levels and one add for three carry chains); the op's decode brought in with the operands.
  Each on tb_fpu with a planted fault caught. Last round, four seeds alone at 140: every multi-clock group clear
  (+0.27 to +0.64 ns at slow 100 C); two seeds close every corner; the other two miss by 0.11-0.15 ns on the
  53-bit count I placed between the operand's source and its register, a one-clock path that belongs with the FP
  register's value (11 bits beside each FPR, made at the producer), not in front of the unit. About 2,805 ALM.
- (2026-11-28) decided: no thirteenth clock for this unit.
- An 11-clock cut (the last group in two clocks) fails by 3.4 ns; not available without rework.
- Conditions it puts on the core: the unit's operands in registers loaded on a double op alone (a select that
  holds them is one clock in hardware, not two: my first form, caught on the desk); the constraints by register
  name in Model3.sdc; netlist optimisations off for the unit (register retiming moved registers into the
  multi-clock paths, out of the constraints' reach, in my second fit round).

**14. Decision, 2026-11-28: sign-extending loads a stage later** (NOTES §58, §62-63; `proto/ipipe31`). What stays at
the top of the pipeline's timing fit after fit is load-use 3's own loop: the D RAM's output through the predicted
way's select and the alignment into M2's word, then into the operand registers. Two ways to give it room were
priced from the replay traces' load mix (D2 race 4302 / SR2 start 5620; integer loads are 10.3% / 13.1% of uops:
lwz 64 / 83%, lbz 21 / 12%, lhz 8 / 4%, lha 3.7 / 1.6%, byte-reversed 2.5 / 0.06%):

| | sign-extending loads a stage later | the predicted way in the RAM's address |
|---|---|---|
| cycles, D2 / SR2 | at most +0.10% / +0.07% (+0.19% / +0.07% with the byte-reversed loads) | +0.35 to +0.69% / +0.28 to +0.57% |
| slack on the path, estimated | 0.4-0.6 ns | 0.5-0.8 ns |
| other | one class bit | a new path in EX (add -> MRU -> RAM address); the wrong-way fix reads again; 100-150 ALM back |

The first was taken (decided 2026-11-28); the second stays held as the fallback. Built and measured:
- lha is a class of its own, ready from WB; M1's word is always zero-extended and the sign is filled into WB's
  register; a store waits for such data instead of taking it late. Bench 52 of 52 (and with wrong BTB targets, and
  in real mode); a consumer taking the value from M2 fails 2 of 16 runs, a store leaving ahead of the data is
  stopped by its check in 2 of 16.
- In the chip (old CPU out, 61d5786, the same two seeds): the path's worst slack went from +0.36 / +0.63 ns at 4
  levels to +0.74 / +1.20 ns at 3. +13 ALM.
- Cycles on the bench's programs (a sign-extending load every fiftieth uop, used at once half the time: several
  times the games' rate): +0.11% to +0.82% by run type. The games' figure needs the core; the traces bound it at
  +0.10% / +0.07%.
- The byte-reversed loads and lhax join the class when the core's full decode goes in.

**15. The prototype grows toward the core: MMU, SPRs, exceptions, cracked forms** (NOTES §40-76; `proto/ipipe25` ...
`ipipe38`, benches `tb25` ... `tb38`). Each addition was proven on the bench against a C++ model with planted
faults that the bench had to catch, elaborated in Quartus 17, then fitted in the chip with the old CPU taken out
(a stub in its place; the probe's own paths held to 7.143 ns).
- The MMU as the 603e manual has it (D-58, D-88): four IBATs and four DBATs, sixteen segment registers, two 64-entry
  two-way TLBs in M10K, the software table search (DMISS DCMP IMISS ICMP HASH1 HASH2 RPA, SRR1's CR0 / KEY / I /
  WAY / store bits, TGPR's shadow registers, tlbld tlbli tlbie), a four-entry data micro-TLB and a one-entry fetch
  micro-TLB in front, a three-cycle slow lookup behind. No bigger TLB and no hidden one.
- Clocks per TLB miss with a 15-instruction handler: 12.8 to the exception and 32.9 from it to the retried
  instruction (v34; v33's first form was 69.0). Today's core measures 58 with the games' handler; the two are not
  the same handler, so this is an indication, not a comparison. Four things bought the 36 cycles: real-mode MMU
  writes without a refetch, the fetch entry loaded at exception entry, the saved fetch entry restored at rfi, and
  tlbld filling the data micro-TLB.
- SPRs and exceptions: SRR0/1, SPRG0-3, MSR, DSISR, DAR, DEC, SDR1; DSI, ISI, the three TLB misses, sc, the program
  exception for an illegal word, the external interrupt and the decrementer (taken in place of the uop in M2).
- Update forms, lmw / stmw and the indexed byte / half forms (v38): cracked at the queue's head as today's core
  cracks them in decode, stmw's later registers forwarded by tags made at the push (no drain, no cycle). An
  interrupt is not taken between an instruction's uops.
- One real fault of mine found by the bench on the way (v33): an MMU write committed as its uop left WB while the
  flush it causes could be held by a D-cache eviction; the write now goes in the flush's own cycle.

Room and margin in the chip, old CPU out (ALM of the prototype alone; today's whole integer side is at most 8,210):

| version | adds | ALM | own M10K | probe's own worst setup at slow 100 / -40 C, by seed (ns) |
|---|---|---|---|---|
| v23 | both caches, fetch limit six | 2,814 | 46 | closes on five fits (3fbcbc2) |
| v25 | data MMU | 2,985 | 50 | at the line |
| v28 | instruction MMU | 3,137 | 54 | at the line |
| v30 | SPR increment 1 | 3,356 | 53 | at the line |
| v31 | sign-extending loads a stage later | 3,369 | 53 | |
| v32 | three fetch candidates made ahead | 3,456 | 53 | |
| v33 | SPR increment 2, the table search | 3,840 | 54 | off the line |
| v35 | bus and TLB output registers | 3,869 | 54 | +0.138 / -0.010; +0.004 / +0.082; -0.940 / -1.006 |
| v37 | interrupts, sc, program exception; segment read registered | 4,024 | 54 | **+0.242 / +0.199; +0.462 / +0.351; +0.364 / +0.221** |
| v38 | update forms, lmw / stmw, indexed byte / half | 4,124 | 54 | +0.248 / +0.415; +0.257 / +0.435; **-0.004 / -0.048** |
| v39 | addic., addze / addme / subfze / subfme | (bench only, not probed) | | |
| v40 | the operand select as a coded four-way choice (zero cycles) | 4,121 / 4,129 / 4,175 | 54 | **+0.211 / +0.024; +0.236 / +0.287; +0.184 / +0.140** |
| v41 | CR logicals, mcrf, mfcr, mtcrf, bcctr (three CR field ports) | 4,459 / 4,439 / 4,470 | 54 | -0.006 / +0.003; -0.118 / -0.054; -0.338 / -0.072 |
| v42 | XER: SO, OV, the OE forms, mcrxr, mfxer / mtxer | (bench only; synthesis 4,643 alone) | | |
| v43 | group B in today's shape (two ports, BT under a mask), on v42 | 4,435 / 4,431 / 4,430 | 54 | -0.079 / +0.105; +0.065 / -0.072 (hold +0.007); -0.263 / -0.042 |
| v45 | the queue head's load as a coded choice (v44); the CR truth table and mtcrf's mask from the word's default fields | 4,390 / 4,393 / 4,422 | 54 | **+0.317 / +0.330; +0.319 / +0.402**; -0.070 / -0.181 |
| v46 | the predicted way read into a register as the lookup loads (zero cycles measured on 52 runs) | 4,400 / 4,349 / 4,371 | 54 | -0.108 / -0.085; -0.430 / -0.345; -0.168 / -0.191 |
| v47 | rlwnm, sraw / srawi, cntlzw, extsb / extsh, Rc on the shifts, the shifts' CR0 in M1 | 4,432 / 4,460 / 4,424 | 54 | -0.143 / +0.074; -0.287 / -0.141; -0.156 / -0.171 |
| v48 | CR0's zero by cases from M1's registers (the late CR0's 7-level path) | 4,448 / 4,470 / 4,449 | 54 | **+0.096 / +0.126; +0.001 / +0.133; +0.018 / +0.279** |

v37 is the first version since v23 to clear the line on three seeds of three, hold positive at every corner. v38's third
seed misses by 0.004 / 0.048 ns on a path v38 did not touch (the head's rB number through the register file's read
into EX's operand register, 5 levels, 4.4 ns of it routing): the pipeline is at the line, not clear of it. v35's
third seed failed because Quartus built the segment registers' MLAB as a block RAM whose output register was my
first pipeline register; one flip-flop more after the read, where the address stands for cycles anyway, removed it
without a cycle.

What this does not show: the pipeline beside an FPU, and the rest of the integer and system set. Read off v38's
decode, still missing are (NOTES §75): addic., rlwnm, addme / addze / subfme / subfze, extsb / extsh, cntlzw, sraw /
srawi, Rc on slw / srw, multiply and divide, XER as a register with the OE forms and CR0's SO; bcctr, the CR
logicals, mcrf, mfcr, mtcrf; the byte-reversed, reserved and string accesses, the cache-block instructions, the
alignment exception; mfsr / mfsrin / mtsrin, BAT read-back, the time base, PVR / HID0 / HID1 / IABR / EAR, sync /
isync / eieio, the trap, MSR[PR] and its program exception, MSR[IP], machine check, reset, trace; and all of FP. My
earlier list of what remained was shorter than this. The room figure above therefore undercounts the finished
integer side, by an amount I have not measured.

**16. What today's core spends on each group still to build, measured** (NOTES §84; 2026-11-29). The rule ((2026-11-29) decided): no group of the rebuild may be bigger than today's equivalent, and the rebuild does what today's core
does, no more. Today's figure is measured, not proxied: today's ppc_cpu (61d5786) through Quartus 17 synthesis whole
and with one group stubbed (decode, predecode table and the core's own arms for it made constant), the map's ALM
estimate whole minus stubbed (whole 13,228 against the fitted 13,328; the multiply / divide stub 259 against its
fitted 249).

| group | today (ALM) | my form (estimate) |
|---|---|---|
| everything built so far (caches, front end, pipeline, MMU, SPRs, exceptions, cracked forms) | 5,831 | 4,124 (fitted) |
| A: multiply / divide, sraw, cntlzw, extends, rlwnm, XER's SO / OV, OE, mcrxr, mfxer / mtxer | 376 (multiply / divide 259) | 450: to be held to 376 |
| B: bcctr, CR logicals, mcrf, mfcr, mtcrf | 262 | 130 (built, v41) |
| C: byte-reversed, lwarx / stwcx., cache-block instructions, alignment exception | 203 | 290: to be held to 203 |
| D: mfsr / mfsrin / mtsrin, BAT read-back, time base, PVR, HID1 / IABR / EAR, sync / isync, trap, dcbi's privilege, MSR[IP] | 187 | 370: to be held to 187 |
| F: uncached single beats, HID0's enables / locks / flash invalidates, write-through, snoop, misaligned split | 358 | 500: to be held to 358 |
| FP issue, FPR file, FPSCR, FP load / store | 1,934 | 1,330 |
| FP units | 4,120 | 4,515 (the double unit 2,805 for 2,025) |
| all not yet built, at once | 7,397 (the lines sum to 7,440) | |

With every group held to today's figure or my estimate where lower, about 11,500 against 13,328.

Group B is the first group measured against the rule, and my first form broke it: three CR field ports with mtcrf
merged into each made B about +310 ALM in the chip (v41) against today's 262, and v41 lost the line on all three
seeds on short, routing-bound paths. Rebuilt in today's shape (BA as a field, BB as one bit, BT written under a mask,
one next-CR vector shared by both ports: v43) B is about 11-39 ALM by the same stub method, with no cycle added and
one wait removed. The lesson for the remaining groups: read today's form first; its shape was already small. In the chip, though, v43 is only 25 ALM below v41: B + XER cost about +290 against v40, most of it outside the logic a
stub of B removes (not yet attributed), and v43 is off the line on all three seeds on the queue head's load.  (Withdrawn: I first read fits of stubbed copies as "B about 21
ALM, XER about 26, 210 unattributed". The same stub applied to v41, whose only change over v40 is B, removed nothing
from its +338: the stub does not reach B's logic, so it measures nothing. B + XER as built cost +230 to +260 over v40;
B by itself is not measured.) Measured afterwards with a stub that forces B's fields at every source of the
queue head (its undo and keep loops included) and is checked against the synthesis report's removed-register list:
**B in its current form is 58-92 ALM in the chip (about 55 ALUTs), against today's 262.** v47 then added the rest of
group A but multiply and divide (rlwnm, sraw / srawi, cntlzw, extends, Rc on the shifts) for +62 ALM in synthesis;
srawi is a class later than in today's core, +0.065 / +0.071 % of the frame, which section 5's ledger already carries
(a smaller price, +0.023 / +0.026 for about 40-60 ALM: (2026-11-29) declined, then (2026-11-30) decided: srawi on the rotator, built in v58; where a form costs cycles
the zero-cycle form is taken if its group stays within today's total). XER, measured the same way, is about 29 ALM in the chip, so group A outside multiply
and divide is about 95 against today's 117. Multiply and divide (v49) reuse today's divider and the DSP multiply with
no hold: never slower to a dependent than today's, and -0.068 / -0.665 % of the frame on the traces (the plain ones
block less); but in the chip that form fails by 3.3-3.9 ns (the DSPs' input registers empty: the multiply sits
in EX's cycle) and is about 372 ALM against today's 259, so its form is to be rebuilt. The head's load made a coded choice and
the decode's two new immediate sources removed (v45) gave two seeds +0.32 / +0.33 and +0.32 / +0.40 with no cycle
added; the third misses by 0.07 / 0.18 ns on one D-side endpoint. v46 removed that path at zero cycles (52 runs: the same 61,596,959
cycles and 110,401 wrong-way replays as v45) and then missed on all three seeds by 0.1-0.4 ns on other short,
routing-bound paths: at this size the margin is a placement spread of about +/- 0.4 ns, and a one-path change does
not move it.

Not in today's core and so not in the rebuild, for later (found while stubbing; each read off the RTL, none tested):
the string instructions, eciwx / ecowx (EAR is stored with no behaviour), every privilege check but dcbi's, MSR[LE],
machine check and MSR[ME], system reset as an exception, SMI, trace (MSR[SE] / [BE]), the IABR breakpoint, DOZE / NAP /
SLEEP / MSR[POW], HID1's behaviour. HID0's cache bits *are* in today's core (ICE, DCE, ILOCK, DLOCK, ICFI, DCFI,
NOOPTI, in ppc_icache / ppc_dcache) and stay.

*Decisions this asks for:*
- Whether the direction table goes into main ahead of the rewrite (it pays there by itself, section 7).
- Whether the comparison that matters is main at 140 MHz (which does not close, -4.1 ns) or a clock main can close.
- (2026-11-28) Where the room comes from. The rebuilt pipeline does not close 140 in a chip with every LAB in use
  (section 12), and Quartus Lite gives no placement region. Either area is freed elsewhere first (D-87), or the
  probe is repeated in a chip with the old CPU taken out altogether to show what room buys.
- (2026-11-29, decided) The double FP unit is the one place the rebuild is bigger than today's and I have no smaller
  form that closes 140: 2,805 ALM against 2,025 (today's reaches 119 MHz alone). FP as a whole (issue + units) is
  still smaller, 5,845 against 6,054. Decided: FP counts as one group under the "no bigger" rule, its total held to
  today's 6,054; the multi-clock double unit (latency 12) is accepted inside that total.
- (2026-11-28) The double unit's first group (section 13): rework inside two clocks (the counts moved ahead), or a
  third clock for that group (latency 13: one stage of review140's +0.66% / +1.08%, against the three to four a
  pipelined unit needs). Held: I have not taken the cycle.

*Next, in order:* the counter table and the FP store slot measured on the replay bench in today's core (both are
independent of the rewrite); the prototype to 165 MHz alone (the queue in MLAB, run_q and the selects copied by
stage) and then inside the chip by review140's probe; the front end (I-cache with predecode bits, three stages); the
D-cache with a registered hold, the fill's word forwarded and a store buffer; only then the core.

*Wrong turns:*
- 2026-11-29: group B's first form (three CR field ports, v41) was built before today's figure was in hand and came
  out +338 ALM against today's 262. Then I read stubbed fits as "B 21 ALM, XER 26" and reported it; the same stub on
  v41 removed nothing, so those figures measured the stub, not B. A stub is trusted only after a check that the
  logic it is meant to remove is gone (register names or counts), not by the ALM alone.
- 2026-11-29: chasing one seed's worst path (v46) moved the probe from two seeds closing to none: at 75% the margin is
  a placement spread of about +/- 0.4 ns.
- Night of 2026-11-28: I priced the double unit before probing v18 in the chip, and v18 missed by 0.6-1.1 ns. The
  multi-clock constraints took four fit rounds (patterns that matched nothing; a select as the operand hold;
  register retiming inside the paths; a setting that is not an entity setting, in a file I had not elaborated).
  The first v18 probe was fitted without its database, so its numbers came from the full report's failing list.
  v19's first 52 bench runs did not inject wrong BTB targets (rerun with them: 12 of 12, and v20 24 of 24).
- Step 3-4, each found by the bench or the fit, none reached a report as a result: a fetch redirect's target fetched
  with no room in the queue (overflow during a hold); the D tags' write not gated by the bench's "instruction side"
  bit; the I tags given two write sources (Quartus built them from flip-flops: 8,043 ALM, 109 MHz); F2 holding the
  decode, the target's add, the BTB compare and the event in one stage (133-142 MHz until split); a write-back never
  started while the hold waited for a buffer (hung 10 of 38 runs); M1's lookup read again on the edge the evicted
  line's tag was cleared (stale data); a declaration read above its place, which analysis of the file alone does not
  catch (elaboration before every fit since); two fit queues overlapping twice; a wait loop that matched its own
  command line and ran 45 minutes.
- The port's queue priced at up to -1.3% on the desk; the switch built for it (FBW) measured -0.05 to -0.17%.
- The first two versions of the prototype fitted 120-135 MHz; the rule alone does not give the clock.
- v2's hold decided through two LUTs.
- Two of my fits ran at once for about two minutes; a queue of mine had to be stopped by PID.
- A file analysed before its last edit, so a declaration-order error reached a fit.
- The bench's first generator missed two planted faults; one (the CTR forward behind a decrementing branch) is
  still not reached. Its later one missed a third (a load three places behind a store) until store-then-load
  sequences went in.
- v4 and v5: the queue in MLAB, the hold's copies, the selects made ahead and the page chosen in M1 gave nothing
  (137-148 MHz); the page chosen in M1 made the hold's path a level longer. Two stages were the limit, not fan-out.
- I set 165 MHz alone (1.5 ns) as what a block needs before it joins the chip. 153-160 was enough on the seed fitted.
- The FP store slot: asked for in today's core, not built (section 7).
- The bench's DSI handler never skipped the faulting instruction from v30 to v35: its "addi r0, r0, 4" is li r0, 4,
  so every DSI returned to address 4 and ran the set-up again. Model and RTL agreed, so no run failed, and I reported
  DSI counts for six versions on a handler that did not do what I said it did. Fixed in tb36 (the add goes through
  r1). What it means for the earlier results: the DSI entry itself (vector, SRR0 / SRR1, DSISR, DAR) was checked;
  the return to the instruction after a DSI was not, until v36.
- The bench's far-jump targets ran off the page from tb33 to tb36 (a random word number larger than the page): the
  jump went to another page below the blocks and into handler code run as ordinary code; runs spent most of their
  length in such loops with almost no exceptions. Again agreed by model and RTL, so it showed only as coverage:
  store misses with no entry fell to 110 in 52 runs. Fixed in tb37 (69,569 in 52 runs).

*Not done:* the front end, the FPU, the MMU, the fill and the store buffer in the prototype; more than one seed of
the in-chip fit (a second is running); any RTL measurement of the counter table or the store slot; indexed
accesses under the page taken on trust; the board.

- (v55-v57, 2026-11-30) The bench did not test what the user state changes. Every page the DTLB handler made was PP =
  10 or 11, so the segment key decided nothing and the planted "key forced to 0" passed from v25 on; no load or store
  ran in user state; nothing read SRR1 after an ISI; and since v50's blocks the generator never made a far jump, so no
  fetch at all went through the page tables. With pages whose rights depend on the key, user-state accesses, SRR1
  read in the ISI handler and far jumps that are made, three gaps showed, all older than v55 and all today's core's
  behaviour: the key ignored MSR[PR] (Ks always, since v25 / v26), the ISI's SRR1[3] / SRR1[4] were never set and a
  fetch from guarded memory was no ISI (since v26), and the BATs took Vs alone. v56 and v57 build them (PEM 7.4, 7.5.4
  table 7-17, 6.4.4 table 6-10; 603e 4.5.4, table 4-17). One difference from today's core is kept on purpose: an ISI
  from a page both protected and guarded sets SRR1[4] alone, as the PEM's "only one of bits 1, 3, and 4 can be set"
  says; today's core sets both. The bench's programs had set the BATs valid for supervisor state only while running a
  user-state window from block 0; that worked only because Vp was ignored, and tb57 sets Vp as the program meant.

- (2026-11-30) decided: the cache-block instructions hold the pipeline (+8 to +58 cycles each, 0 % on the traces); for
  later: a zero-cycle form if area allows. (2026-11-30) decided: S_BRV's one cycle on WB's slow path for byte-reversed
  loads (+0.0016 %); BRV_WB10 not taken. (2026-11-30) decided: srawi on the rotator (section 97's form). And the gate:
  no new group goes on until a version closes setup and hold at every corner on all three seeds; groups F, D and FP
  wait.

- v58 in the chip (probeZ58 seeds 1-3) did not close 140 MHz: -0.75 ns worst (seed 1, slow -40 C), -19.3 ns summed over
  three seeds, the lowest of v54-v58 but the same spread. Four loops had no cheap zero-cycle form (EX's result into
  M1's register, M2's lookup into the hold, the micro-TLB's page into the tag compare, the SPR read in M1); today's core
  closes none of them at 140 either: it takes a cycle for each (its 140 MHz fit, dirn140_s3, is -4.03 ns). Built on
  copies of v58 and mapped in Quartus 17 (ROTF 0), each checked against v58 by assertion with cycle counts equal: M1's
  result in two registers by class (+17 ALM, +5 ALUTs, +32 registers); the compare finished in M1 with the page chosen a
  cycle early (-9 / -13 / -34); the same with sixteen compares and the entry chosen last (+48 / +72 / -52); the SPR read
  chosen as the reader leaves EX, with WB's leaving writer taken over and CR, XER, DEC and the hashes read in M1 from
  registers (+47 / +85 / +73). The bench had never put an mtspr three ahead of the mfspr of its SPR, so the SPR form's
  planted fault passed until tb59 added that pattern.
- (2026-11-30) decided: v59 = v58 with the result split by class, the compare finished in M1 with the page chosen a
  cycle early, the SPR read made in EX, and the five other rows' zero-cycle forms (the BTB's take joined last into
  pc_q in keep copies; d.we and d.imm as flat decodes; the WB state machine as one-hot registers; the store log's byte
  choices made in S_FM1; the store's write enable in a copy per way). Cycles are not an option for these loops.
- tb59's SPR blocks (an SPR written one to four instructions ahead of its read) found two faults v58 shares with
  earlier versions, both fixed in v59 at zero cycles: an mfspr RPA one or two behind its mtspr got RPA's dropped bits
  through the bypass; and in real mode, where a write of DMISS / DCMP / IMISS / ICMP / SDR1 refetches nothing, an mfspr
  HASH1 / HASH2 one or two behind it read the hash of the old value. tb58 had never put a reader within two of a writer
  of these SPRs.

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
- (2026-11-30) decided: no more path-by-path rounds; the CPU closes 140 MHz with zero added cycles and no clock split,
  by a structural change. Over probeZ57-59 (nine fits) 41 % of the failing slack was in the operand / forward network
  and 27 % in the hold network; most of those families had v48's levels with 0.3-1.2 ns more routing, the pipeline
  820 ALM larger. (2026-11-30) decided: v60, on v59, takes both networks in one version with no net area over v59
  (5,453 ALM in the ROTF 0 map): operand sources from registers only (the register file read a cycle early), the
  compare's LT / GT / EQ in parallel, the micro-TLB's entry number registered and its page chosen in M1, cntlzw a
  register of its own; the hold's causes and enables from registers (the interrupt pending a register, the hold's next
  value made in each copy, the issue in copies, the flush joined last). Area back from the HASH takeover, flat d.imm,
  the st_go and BTB copies.
- v60 in the chip (probeZ60 seeds 1-3) was worse than v59: -0.88 ns worst, -67.7 ns summed. The families it was for
  went (the hold network -8.9 -> -1.9 ns summed over three seeds, the micro-TLB above +1.5, hr_a -> op_xb above +1.5,
  the compare +0.04 at worst), but three new ones are worse than what they replaced. The register file read a cycle
  early depends on the same cycle's issue decision for its address (5-7 levels, -26 ns summed). d.imm back to the
  case's decode as an area cut lost the flat form's gain (-20 ns summed). The BTB's take with two copies failed
  where four passed. Recorded as a wrong turn: an area cut that removes a timing form is not free, and a read made a
  cycle early only helps if its address is known a cycle early.
- v61 (v60 with its two errors corrected: the file read back to v59's, flat d.imm and four BTB copies again; and the
  page-valid in the hit register, WB's four words with the choice last, the compare register's own-enable write)
  mapped 82 ALM under v59, kept v59's cycles, and was worse again in the chip: -1.79 ns worst, -69.4 ns summed. The
  hold network stayed closed (-1.2 ns summed), and the forward network was small on two seeds. Seed 3 put EX's
  two-level loop at -1.75 ns with 5.7 ns of routing, and the front end (the decode's d.imm, the BTB -> pc_q, the fetch's
  page register) failed on every seed. Over v58-v61 each version's target families go and others fail by about the
  same total: the spread between seeds is larger than any version's gain.
- (2026-11-30) decided: Real3D and the system side are fixed later; until then the CPU's gate is the relaxed-rest
  measurement. In the probe tree's SDC only, every path with both ends outside the CPU (u_cfp, u_cpu) gets
  multicycle 2 / hold 1, and every path touching the CPU keeps 140 MHz. Setup and hold must close at every corner on
  seeds 1-3. Found: in every plain probe fit the rest of the chip failed worse (system clock -1.8 to -2.5 ns, TNS
  -1,000 to -1,800, mostly u_geo, u_rast / u_tc, u_zband, u_scsi, u_bus) than the CPU. The fitter weights paths by
  their distance from the chip's worst, so the CPU's placement had been a by-product of Real3D's on each seed.
  probeZ61r seed 1 (v61, the same RTL as probeZ61): -0.293 ns against probeZ61 s1's -0.848, summed -3.6 against -28.3.
  probeZ61r (v61, relaxed rest): -0.29 / -0.17 / -0.23 ns, summed -3.6 / -1.3 / -1.4 over seeds 1-3. The seed spread
  of the plain fits (-0.85 to -1.76) collapsed. probeZ58r s1 (v58, relaxed): -0.70, -25.2 summed. So v59-v61 helped
  under a fair measurement (the plain fits showed the opposite). v61 is 0.17-0.48 ns from the gate on 11-27
  endpoints a seed.
- (2026-11-30) decided: the relaxed-rest gate is at 160 MHz for every path touching the CPU (6.250 ns), hold at the
  real clock; setup closed at 160 at every corner on seeds 1-3. Section 32's finding (the chip takes 12-15 MHz off
  the CPU alone, so the block's bar is about 160) had been lost when the probe fit at 140 became the measure. v61
  measured at 160 on probeZ61r's databases: 131-137 MHz at the slow corners (-1.07 to -1.38 ns), 780-1,573 failing
  endpoints, 434 families; forward / hold / rest -249 / -150 / -631 ns summed. v9 alone had been 153-160 MHz.
- (2026-11-30) decided: the CPU's pass bar is 157 MHz (6.369 ns) on every CPU-touching path, at every corner on seeds
  1-3, in the relaxed-rest fit, hold positive at the real clock; the fit constraint stays at 6.25 ns so the fitter
  works for the margin. Reason: v9 alone was 153-160 MHz (mean 157) and closed in the chip by +0.01 to +0.27 ns. v61
  against 157: -0.95 to -1.26 ns, 315-1,199 failing endpoints, 393 families; too long for one version. Planned as
  v62 (register enables and fan-out: hold banks, the MMU / SPR writes, the front end, the flush into the divider, M2's
  not-good), v63 (the operand network), v64 (the multiply's DSP inputs).
- v62 (v61 with section 130's five forms: hold copies for the large banks, the BAT writes by registered entry, the
  front end's BTB groups / early MRU / d.imm kinds, the divider's flush copy and the fill's delay-zero, M2's compare
  in halves) also brought the RPA readback to today's core and the manual: mfspr RPA returns the whole word mtspr wrote,
  with rpa_q's 27 bits kept for tlbld / tlbli. v59's masks had been a wrong turn. Cycles are equal to v61 with only that
  change, and the map is +17 ALM.
  - Alone at 6.25: 131.8 / 133.2 / 140.7 MHz worst corner (v61 129.2-131.4).
  - In the chip (relaxed rest, fitted at 6.25): 136.0 / 130.3 / 131.1 MHz, better on seed 1 and worse on seeds 2
    and 3, on new families.
  - The M1 compare into the halves measured 3-5 levels, not the two expected.
  - Alone at the same level count, the CPU at 5,600 ALM routes 0.7-1.1 ns longer than v9 at 2,273. EX's own paths
    (carry, rotator, compare) fail at 157 alone by 0.4-0.9 ns where v9's were at the edge.
  So I do not expect 157 alone with zero added cycles inside the ALM projection. The routes that would get there
  (an added cycle, a smaller MMU / SPR footprint, or a bar change for a CPU this size) are held for a decision.
- (2026-11-30) The cycle routes priced (no RTL), on the replay traces' rigid count against v62. Each form's clock is
  estimated from v62's own fits with the paths it takes out removed.
  - Rotator into M1: +0.72 % / +2.08 % of the D2 / SR2 busy frame.
  - Compare and carry into M1: +1.07 % / +1.68 %.
  - The whole ALU a cycle later: +6.10 % / +6.95 %.
  - M2's load word registered, or the address adder split: +1.44 % / +1.99 %.
  - The operand choice as a stage: about +8.5 % / +9.9 %.
  None of them moves the worst path by more than about 1.4 MHz in the chip (130.3 -> 131.7 at best), because the next
  families are within 0.1-0.3 ns. So each is a net loss of 0.6-9.9 % of the frame. A form that bought 20 MHz would
  have gained 5-13 %. v62 at its in-chip 130.3 MHz is +10 % / +12 % of the frame against today's core at its
  board clock of 140 (the classes only).
- v63m (measurement): the BATs' lower halves, the SPRGs and the micro-TLB's pages moved into MLABs with no added
  cycle. That is -63 ALM in the map, -45 to -63 fitted, -356 registers and 1-3 % fewer LABs.
  - Alone: 137.3 / 139.4 / 132.9 MHz against v62's 131.8 / 133.2 / 140.7, inside the seed spread.
  - Chip seed 1: 133.2 against 136.0.
  - Routing per level is unchanged.
  - The page MLAB's read costs M1's compare about 0.6 ns.
  - Two map lessons: a plain-register read address is taken into the memory with pass-through registers, and an
    assertion reading every word stops the inference.
  The footprint that MLABs can take with no cycle is too small to matter. Section 133's 0.7-1.1 ns would need about
  half the CPU's area.
- (2026-11-30) decided, after the design review: the CPU must close 140 MHz in the chip, because the games need 140.
  G3 is the pass: rest relaxed, CPU paths at 140, setup at least +0.25 ns at both slow corners and hold at least
  +0.05 ns, on seeds 1-3. G2 (alone) is a record, with v48 alone at 144.2 / 144.8 / 146.0 MHz as the reference; the
  157 bar would have failed v48, which closed in the real chip. Speed is compared 140 against 140. Section 134's
  "against today's core" set a closed clock against an unclosed one: a wrong turn.
  - The FP-side measurement (v62 beside the FP units behind registers) was dropped before any fit ran. Without the
    issue logic it measures only placement pressure. A finding from building it: the probe SDC's 7.143 ns max_delay
    on u_cfp would override the double unit's multi-clock paths, so the trees from probeZ62n on leave it out.
  - probeZ62n (v62 with the products zeroed), seed 1, at 140: -0.188 / -0.275 ns, 5 / 3 failing. v62 read at 140
    from its 6.25 fit was -0.212 / -0.171, so under the relaxed method the multiply's pull is about 0.1 ns or less.
    probeZ53n's large effect came from the plain method. Without the multiply, v62 still misses the +0.25 margin by
    0.44 / 0.53 ns, on the shadow flag, the operand choice and the hit into the hold.
- (2026-12-01) v64 on v62, with the target G3 at 140 and +0.25 ns. Of the three families short in probeZ62n, two were
  built with zero cycles:
  - M2's load word into y's choice: four levels to three.
  - The hit into the hold's copies: seven cells to three.
  The third, the TGPR shadow, was stopped. A bank swap at each TGPR change needs an interlock, because the first issue
  comes three cycles into a four-cycle swap: at most about 0.2 % of the frame (estimate). The zero-cycle alternative
  (the shadow read a cycle ahead) puts two levels on the issue -> head path, the one v60 broke, so it is held for a
  decision. Keeps with more than +0.5 ns at 140 on seven relaxed fits were taken back; the ALM change is not
  measurable.
  - G1 passes, with cycles equal to v62.
  - G3 at 140: -0.94 / -0.67 / -0.55 ns at slow 100 and -0.85 / -0.52 / -0.74 at slow -40, short of +0.25 on every
    seed.
  - v62 at 140 with the same SDC, seed 1: -0.57 / -0.23 on one family (wb_v -> the D-cache's data RAM input).
  The targeted families moved (M2 word -> y +0.58 -> +1.00; the hit into the hold off the list), and new ones appeared
  on every seed: the I-side MRU early read, the prefill, WB's four words, the decode. This is the tail that moves
  with placement, now measured like for like at 140.
- (2026-12-01) the fitter-only bar, the placement written into the project, six fitter / synthesis settings and the
  best fit's RAM sites do not move G3 out of the seeds' spread (-0.10 to -0.95 ns over 29 fits of v62 / v64; NOTES
  143-145). Alone at 6.25 ns on six seeds the integer half reads 137.6 MHz and the same pipeline with the multiply and
  the divider pruned 147.9; it is their presence, not a coupling (NOTES 146-148). Zero-cycle forms on the two units,
  all measured alone, none worth 5 MHz: operand registers of their own (v65, the base: passes G1), the operands'
  "others" a level shorter (v66), the multiply in two DSP blocks (v68, a named block), the blocks' input registers
  loaded at issue (v69: 5 MHz worse), no LUT in front of the blocks (v70) (NOTES 147-150).
  - With both units pruned the probe in the chip reads +0.18 / -0.35 / +0.07 ns against v65's -0.10 / -0.83 / -0.56:
    0.47 ns better, and still short of +0.25 on every seed, with hold at -0.075 on one. The two units are not the
    whole distance.
- (2026-12-01) decided: **a cycle may be added to the multiply and to the divider**, to be won back later elsewhere.
  Nothing else gets a cycle. Price on the replay traces, rigid, in % of the busy frame (Daytona 2 race / Sega Rally 2
  start; `model/price49.txt`): the multiply a class later (its result from WB, as a sign-extending load's) +0.037 /
  +0.097 against the form built, still -0.029 / -0.513 against today's core; the divider a cycle later +0.009 / +0.075
  (666 / 4,080 divides), two cycles +0.019 / +0.150; a divide then stands at +0.007 / +0.020 against today's core with
  one cycle more. Together, one cycle each: **+0.046 / +0.172**. NOTES 151.
- (2026-12-01) calibration: v48, the last version that closed in the real chip, under today's method (rest relaxed, the
  fitter's 6.667 ns bar, signed off at 140) reads +0.277 / +0.261, -0.220 / -0.133, +0.066 / +0.008 on seeds 1-3; v64
  without its multiply and divider reads the same seed for seed within 0.13 ns. The +0.25-on-three-seeds bar was never
  met by any version (NOTES 152).
- (2026-12-01) decided: **G3 is setup >= 0 at both slow corners and hold >= +0.05 ns on at least one of seeds 1-3**
  (rest relaxed, CPU paths at 140), all three seeds reported; the +0.25-on-all-three bar is retired. Under it v48
  passes and v65 is 0.10 ns short on its best seed.
- (2026-12-01) decided: **the operand registers' inputs are the next main thrust** (the register file's read from the
  head's numbers, the forward selects and M2's value into the seven operand register groups): they are the floor in
  v48, in v64 without the units and in v65 alike (NOTES 153). Zero cycles; on paper first, six alone seeds, the chip.
- (2026-12-01) the first 135 MHz reading, the whole chip with nothing relaxed (v65's probe tree, the VCO at 810 MHz):
  the prototype's own paths -0.13 / +0.05 / -0.14 at the worst slow corner, hold met; the chip's system clock -1.8 to
  -2.3 ns on 1,800-2,300 endpoints, two thirds of them the rasteriser and the geometry engine (NOTES 154).
- (2026-12-01) forms on the integer half measured and not carried: the cycle form on the multiply and the divider
  (v71m: the unit's own paths clear, the pipeline unchanged; the allowed cycle is not spent), the operands' "others" by
  rule (v72), the operand registers cut to five, pins of the multiply's blocks; the selects a cycle ahead do not fit
  the LUT that would take them (NOTES 158-163). v65 on six chip seeds at 140: -0.10 to -0.83, none closes (161).
  - The FP units as islands beside v65 (the double unit's 12-clock form, R202's eight-stage single unit): presence
    costs the integer half 0.4 ns alone and 0.27-0.46 in the chip; pinning their blocks beside the multiply does not
    help (162). The single unit's last stage, restructured by synthesis into ten LUTs, held in its drawn shape
    (ppc_fpu_sfn2, miter-proved, zero cycles, +76 ALM): closes alone on three seeds; the FP islands within 0.2 ns of
    140 in the chip (164).
  - A re-staged pipeline priced on the traces: every stage at two LUTs costs +9.6 % / +13.3 % of the busy frame over
    v65 and buys +0.5 to +0.7 ns; its ledger against today's core at 140 is 6.2-7.1 % / 13.5-14.4 % short with every
    priced gain, while the same gains leave v65's design ahead on Daytona 2 and level on Sega Rally 2 (165-166).
- (2026-12-01) decided: **the re-stage is dropped; the goal is a closed 135 MHz core** (one system clock, 7.407 ns) on
  the current design, base v65. G3: rest relaxed, CPU paths at 135, setup >= 0 at both slow corners and hold >= +0.05
  ns on at least one of seeds 1-3, all three reported; the full chip at 135 reported when cheap. The 140 bar is
  retired. Order: the single FP unit's +3.96 % / +3.73 % taken back at zero cycles against today's FP timing; v65
  with the FP islands at 135; then the FP issue (with the FP store slot), group D, group F, each closing at 135.
- (2026-12-01) three holes against today's core, found by the speed study (`sm3-builds/speed-study/STUDY.md`) and not
  charged in any ledger of mine: the prototype's I-cache is the 603e's 16 KiB where main builds 32 KiB (ISB = 1, R121):
  +11 to +16 % / +1.4 % of the busy frame; bclr / bcctr are never predicted: +3.0 % / +1.9 %; a load one to three places
  behind a store to its bytes takes the store log's two-cycle hold: +0.87 % / +0.95 %. v65 as it stands is therefore
  +17.5 to +22.5 % / +8.2 % over today's core in cycles, not +2.6 % / +3.9 %. To be closed in that order, each
  zero-cycle against today's core and measured at 135 under the gate (NOTES 168).
- **H1 closed in the prototype (v73, NOTES 171).** The I-cache at 256 sets as main's ISB = 1, icbi writing its two
  sets on consecutive cycles. Whole bench passes, four planted faults each caught 16 of 16, latency loops equal to
  v65's. +17 ALM, +16 M10K blocks. At 135 under the gate: +0.029 / +0.016 ns on seed 1, -0.263 / -0.289 and
  -0.118 / -0.071 on seeds 2 and 3, hold +0.082 or better. Believed first: that the bench's golden compare would catch
  a missed second-set invalidation. It does not (0 of 16 with the assertion loosened); the assertions carry that proof.
  The games' gain is the speed study's figure, not re-measured.
- **Decision (2026-12-01, late): the single FP unit.** The seven-stage form of the reshaped unit (`ppc_fpu_sfn2`, Q0 = 0),
  which closes at 135 alone on three seeds, with an early forward. What stays against today's FP timing, +0.84 % /
  +0.61 % of the busy frame, is accepted and listed as a win-back. Zero cycles was not reachable from what was measured
  (NOTES 169): today's six-stage unit fails at 135 on three of its stages.
- **H2 in the prototype (v78, NOTES 172).** A return stack of eight in an MLAB, pushed and popped from F3's registers,
  the address checked against LR in EX. Whole bench passes with call / return blocks added; a predicted return is
  three cycles shorter in the latency loops, every other loop equal. +60 ALM. At 135 under the gate it does not pass:
  -0.167 / -0.180, +0.084 / -0.059, -0.668 / -0.458 on seeds 1-3, the failing paths the operand side's, not the
  stack's. Wrong turns recorded: the stack worked from F2's word put the I-cache's tag compare in front of the pointer
  (-0.363); worked from F3 without the pending push it lost four cycles on a routine that starts with blr.
- **H3, the margin items and the gate (v80, v81, v82; NOTES 174-177).** The store log's merge in one cycle: bench whole,
  a store-then-load pair one cycle shorter; v80 (H1 + H2 + H3) failed G3 at 135 on six seeds, best -0.224. Believed:
  that one family of paths carried the miss. Known now, from fifteen fits by family: none does; the worst family gone
  buys 0.08 to 0.11 ns and the next one fails. Three small forms built together as v82 (a second copy of the head's
  hold, a fifth operand group for the compare and the page test, the MRU's early read by its own address select; +55
  ALM, the estimate was 30 to 60 for the second alone and it is a whole copy): **v82 passes G3 at 135 on seed 1,
  +0.114 / +0.206, hold +0.140**, with H1, H2 and H3 in it; seeds 2 and 3 -0.676 / -0.688 and -0.255 / -0.280.
  By the desk figures H2 returns 3.0 % / 1.9 % of the frame for about 1 to 1.8 % of clock; H3 0.44 % / 0.48 % for a
  cost that is inside the seed noise (0 to 0.27 ns): H3 is the first to go if margin is short (define FM2C).
- **The single FP unit with the early forward (NOTES 173, 178).** Built in four forms, each proved by a miter against
  the reshaped eight-stage unit (0 mismatches in 21 M results). Alone at 135 the third form closes on one seed of
  three. As an island in the chip it is 1.1 to 1.2 ns short: the forwarded fraction is S7's finished result in front of
  R1's registers, and the unit is a few tenths short on other stages before the forward. Believed when the decision
  was taken: that the seven-stage unit closing alone at 135 made the forward a matter of one stage. Known now: alone
  fits flatter this unit; the frame cost (+0.84 % / +0.61 %) is still the model figure, not a run.
- **Decision (2026-12-02): the single FP unit is the seven-stage reshaped form with no early forward.** +2.43 % / +2.14 %
  of the busy frame against today's FP timing, listed as a win-back. As an island beside v82 at 135 it reads -0.174 /
  -0.008 / +0.183 on its own worst path (one seed of three closes), level with or better than the eight-stage form
  (-0.380 / +0.245 / -0.241), so the stage taken back costs nothing measurable. The early forward was built and proved
  (miter, 0 mismatches) and is not carried: 1.1 to 1.2 ns short in the chip. What was believed on 2026-12-01 when
  the forward was decided, and what the fits showed, is in NOTES 173, 178, 179.
- **What the FP units' presence costs the integer pipeline (NOTES 181-183).** Believed: that the units crowd the pipeline.
  Known now, from 21 fits of v82 at 135 (six alone, fifteen with islands): the cost is about 0.4 ns on the pipeline's
  own worst path and it is not placement (untied, the units sit clear of the pipeline in five fits of six). With
  the units in the design the timing-driven synthesis forms the predecode 10 to 13 levels deep where it is 7 without
  them, and that path is the pipeline's worst in seven of the fifteen. Three things tried and not carried: the single
  unit's op decoded ahead (no gain; the unit's own island slack wanders over a nanosecond with the seed and closes on
  three fits of twelve); the synthesis-time constraint rewritten (my explanation, wrong: the predecode stayed deep);
  the units pinned (not built). One thing learned to build by: tied to the pipeline register to register, the units
  cost the pipeline no more than untied, but lose a nanosecond themselves; they want a second operand register on
  their own side. Recorded wrong turns: an interim reading of nine fits called the cost "not established"; a planted
  fault that read a tied-off input and so could not fail.
- **The predecode held in shape (v83) and the units' boundary (NOTES 184, 185).** The SPR number's two classes as kept
  terms, two levels from F2's word (+5 ALM, no cycle, proved over all 1,024 SPR numbers and by the bench). With the FP
  islands the predecode is 8 to 9 levels (11 to 13) and no longer the pipeline's worst path; one island seed of three
  now passes on the pipeline's side (+0.085). The mean with islands did not move (-0.48): the pressure shows next at
  the MRU's early read and the flush from M2. Why the synthesis deepens integer logic when the units are present was
  not found: it is the synthesis, it is not an area trade, and two different synthesis-time constraints gave the same
  netlist. A second register on each operand helps the double unit tied to the pipeline (-0.70 to -0.21 in the mean).
  Believed: that each unit could be given a region. Known now: Quartus 17 Lite removes LogicLock regions (licence).
  Seen again: H3's byte-source choice is the pipeline's worst path by a nanosecond on one seed (-1.746).
- **Two more kept-term forms and H3 measured both ways (v84, NOTES 186).** The MRU's early read made at its three
  possible addresses from registers, the go choosing last; M2's flush from two kept terms of registers. Bench whole, no
  cycle. Neither old path shows again, but no variant passes: v84 alone -0.143 at best, v84 with H3 out -0.097 at best,
  and with the FP islands the pipeline's own worst -0.211 / -0.122 at best, the single unit failing on all six island
  fits. H3 measured on / off: alone, off is 0.05 better on the best seed and 0.17 in the mean (inside the noise of
  three seeds); with the islands the two are level. H3 is worth 0.033 ns of period; no reading of its cost on file is
  smaller than that. Held for the author. Believed: that the MRU's copies would cost a few ALM. Known now: each 256 x 2
  copy is eight MLABs, 84-85 ALM in the chip, and the map's ALM estimate leaves MLABs out entirely (v84 map 5,626
  against v83's 5,630; in the chip +170 to +190). The ALM line has to be kept with the chip's figures where MLABs are
  added.
- **v85 passes G3 at 135 on seed 2; the FP units present do not yet (NOTES 187, 188).** v85 = v84 + the replay's start
  from S_RUN as kept terms: +0.040 / +0.278, hold +0.134, bench whole and cycle-equal. v86 (one MRU copy back, -50 to -88
  ALM in the chip) gives the seed back (-0.296). The single FP unit gained three forms, each proved by miter against the
  decided seven-stage unit (0 mismatches in 21 M results; planted faults caught 15-16 of 16): the amount by two adds with
  the op's choice after them (the unit's most frequent failing path, seven island fits of ten, is gone), kc a stage early,
  S4's first group on T1 and T2 apart. With them the unit closes on three island fits of twelve and its worst moves to S6
  and S7. With the FP islands the whole's best seed moves -0.501 (v83), -0.351, -0.341, -0.164 (v86 with H3 out), none
  passing. Learned: a seed's reading is a property of the netlist (two trees with the same netlist read the same to the
  digit), and any change anywhere moves each seed by 0.1 to 0.6 ns; H3's cost changes sign between v84 and v85 and is not
  measurable at three seeds. Wrong turns: an island diff applied with `patch` landed in a debug block and pruned the units
  (three fits, recorded as v85 alone); the probe SDC named the single unit's old entity (caught before fitting).
- **The offenders ranked, and the first fixed by its structure (NOTES 190-192).** Over the 24 island fits of v84-v87 the single
  FP unit is the worst path in 9 and fails in 19; in it S7, where the rounding increment (seven registers, two levels) sat in
  front of the fraction's add. Restructured (sfn5 SR): the mode's two cases registered in S6, the increment one LUT, both
  fractions made from registers and chosen after the add, the special case out of the increment; same values (miter, 21 M
  results, 0 mismatches; two planted faults 16 of 16). Beside v85 at 135, S7 fails in none of three fits and the unit
  reads -0.461, -0.064, +0.407; the pipeline is then the larger miss on every seed. Over all 45 fits the next offender is the
  operand registers' inputs (worst in 8, fails in 27): the head's shadow flag and file read fanning out through one shared
  select to five groups beside five consumers; the fix on paper is each group self-contained (about +130 ALM in the chip),
  not built. Believed until now: the operand side's limit was levels; the ranking says routing from shared selects.
- **The operand family read node by node, and a third zero-cycle form on it measured (NOTES 193, 194).** The ranking's
  reading of the operand family (one shared select fanning out to five groups) was wrong: in the fit's own path the time
  was in the shadow-select LUT (fs_p[4] && ht_p) that the synthesis shared between en_p and 32 bits of the "others", and in
  m2_val, which the synthesis rebuilt inside y's grouped term that v64 had written to avoid it. v88 made both inputs
  registers (the shadow select loaded with the forward selects from a per-uop TGPR bit; y's M2 term from its own copy of
  M2's register): zero cycles, +6 ALM, the whole bench equal to v85. Both families went; the operand registers still fail
  on every seed at three levels with 5.1-6.0 ns of routing, and the pipeline read worse than without it. With v66 and v72
  that is three forms that did what their paper said and did not close: the operand network at 135 is limited by its hops
  (1.5-2 ns each around the operand registers), and what is left for it costs a cycle. Also measured: the single FP unit's
  S6 masks (SK) and S5's range tests per group (GT), each proved by miter: the unit closes on all six fits since.
  Believed until now: per-group copies of the selects (+130 ALM) would localise the family; read on the netlist they would
  not have touched its paths. The finished CPU's ALM line recounted from chip figures: about 1,250-1,305 free.
- **The operand network's limit was its sources' first hop, and two of its sources could leave it (NOTES 195-198).** Read
  with locations, the operand LUTs and registers sit together (0-1 LAB between them); the time was in the first hop from
  the sources, WB's result 19-30 LABs away and M2's word 9-22, and four of the twelve worst families went through the TGPR
  shadow. The shadow was taken off the read: MLAB rows 0-3 hold the bank MSR[TGPR] names, and a flush that changes the bit
  swaps the rows with the four flip-flop words in its own cycle and the three after it (the change foretold by a register
  made with exc_q; the old row read from a fourth MLAB copy; issue held through drain0_q while rows remain, which never
  holds an issue because the fetch's first uop comes at c + 4). WB's value then reaches the operands in two LUTs. Zero
  cycles (every bench run equal to v85), about 30 ALM less. A swap tried in RTL before (NOTES 137) needed an interlock
  because it started a cycle late, after MSR had changed; this one starts in the flush's own cycle. A first hold form
  (the drain made three) did cost cycles under a hold and was replaced. With the islands the operand family's TNS fell
  from -3.12 to -0.88 ns over three seeds, and the pipeline's worst stayed where it was (-0.33 mean): the margin went to
  the next blocks. Believed until now: the operand network had no zero-cycle form left (NOTES 194). Wrong turn: a copy
  of M2's result register for the operands cost its own D path more than it gave.
- **Four more families taken out, the floor moved again (NOTES 199-201).** flq -> cr_q (EX's mtcrf fields and a copy of the
  flush as registers), the double unit's pre-count (frB's normalise bit made a cycle ahead beside the counts), M2's
  select into y (M2's value made once, each port's select in its last LUT) and the hash takeover (the SPR matches as
  registers). All zero cycles; tb_fpu and the whole pipeline bench equal. All four families are gone on all three
  seeds and the double unit closes; the failing endpoints moved to one-seed families (the walk's page, exc_tgt_q,
  il_pg, the front end, the single unit's S7 at -40). Bench gap found: a wrong-path mtcrf in EX at a redirect never
  occurs on the bench (v85's as well).
- **Decision (2026-12-02, night): the base is v89c.** Next a seed sweep (4-9), then the families failing on several of
  nine seeds, fixed by their structure.
- **Nine seeds of v89c, the families on several of them, and two single-unit forms (NOTES 203, 204).** No seed of nine
  passes (best -0.235 / -0.274). Over nine seeds the families failing most widely were the single FP unit's S3 (the DSP
  product into a 50-bit add, six seeds), op_y from M2's result (five), H3's byte choice (five), the single unit's S7 (four)
  and the CR's logical bits (four). S3 with the product straight into the add (the gate after it) and S7 with the
  increment's three outcomes finished apart were proved by miter (21 M results, 0 mismatches) and took their own families
  out, but cost the unit +105 ALM, put the CPU's projection about 25 under the 1,200 line, and the five measured seeds were
  worse on four. Not carried; the base stays v89c. Believed before: a family that fails on several seeds is a structural
  limit whose removal lifts the mean; measured, removing two such families moved the margin as removing one-seed families did.
