# Where the game speed can come back: every source priced on the two replay traces

Desk study, 2026-12-01. No RTL, no fit, nothing on the board, nothing committed. Everything here is a count on
review140's traces, a model run on them, or an estimate, and each figure says which.

The question: the rebuilt CPU (sm3-builds/cpu-rebuild, base v65) will close at 135 MHz, not 140, and its result
classes cost +2.6 % / +3.9 % more cycles than today's core (Daytona 2 race / Sega Rally 2 start). Against today's
core at 140 that is about level to 6 % slower. I want that speed found elsewhere, with a price on each source.

## 0. The answer in short

**Three things I found on the way are not gains but holes: the rebuild's prototype lacks them, today's core has
them, and the ledger (cpu-rebuild NOTES 5, 166) does not charge for them.** They come before any shortlist, because
the "level to 6 % slower" estimate assumes they are there.

| hole in v65 as it stands | D2 race | SR2 start | basis |
|---|---|---|---|
| The I-cache is the 603e's 16 KiB (`idm [0:1023]` a way, `itm [0:127]`); main builds 32 KiB (ISB = 1) | **+11 to +16 %** | **+1.4 %** | counted: a cache model on the retired pcs, 47,583 against 16,315 misses / 11,815 against 8,562; the low end is R121's shadow cache (-57.6 % of the misses) |
| bclr / bcctr are never predicted (`f2_pred` excludes `blr`): every taken return is a redirect from EX. Today's core has the LR look-ahead and BTB register entries | **+3.0 %** (+3.8 rigid) | **+1.9 %** (+2.2 rigid) | counted: 53,366 / 26,670 taken bclr in three frames, 14,242 / 3,464 of them hard today |
| A load one to three places behind a store to its bytes takes the store log's two-cycle hold; today's core pays nothing (the trace has the load leaving EX the clock after the store) | **+0.9 %** | **+0.95 %** | counted (a floor): 31,332 / 25,833 pairs |

**The shortlist that covers 4-6 % on both games, cheapest first** (section 5 has the reasoning and the doubts):

| # | item | D2 | SR2 | ALM / M10K (est.) | days (est.) |
|---|---|---|---|---|---|
| 1 | rlwinm with no rotate (SH = 0) decoded as a logical AND with a mask, in the fast class | -0.1 | -0.74 | +10-30 / 0 | 1-2 |
| 2 | the second SDRAM's pin stage out (SDR_OPIPE 0 with sites), a fit question | -0.74 | -0.63 | about 0 / 0 | 1, and three fits |
| 3 | the TLB miss as v34 has it (built; the count says what 12 clocks are worth) | -1.4 (to -2.5) | 0 | in v65 | 0 |
| 4 | the CPU side of a miss: the answer from the first beat, the request a clock sooner (the second cast-out buffer is in v65) | -1.7 to -2.1 | -1.1 to -1.6 | +30 / 0 | 2-3 |
| 5 | a BTB entry may turn a return whose target the return stack confirms (on top of the stack that closes the hole) | -0.4 to -0.8 | -0.5 to -0.8 | +30-50 / 0 | 2 |
| 6 | the fills beside the bus (item A: two clocks a fill), with the rebuild's caches | -1.3 to -1.5 | -0.6 to -1.3 | +50-100 / 0 | 3-5 |
| | **sum** (the TLB at -1.4) | **-5.6 to -6.6** | **-3.6 to -5.1** | | |
| 7 | for a last few tenths: the BTB at 1,024 entries, or the two-table direction predictor | -0.2 to -0.5 / -0.36 | -0.1 / -0.30 | +3 / +2 M10K | 1 / 3 |

Item 4 on Daytona 2 is already inside the "level to 6 %" estimate (section 166's -2.5, which took the second
buffer at its ceiling); the TLB was beside that ledger as an estimate, not in its priced gains. So what is new
speed is 1, 2, 5, 6, item 4 on Sega Rally 2, and item 3 if the estimate left it out: **-2.5 to -3.1 % on Daytona 2
without the TLB count, -3.9 to -4.5 % with it, and -3.6 to -5.1 % on Sega Rally 2.** Past that, Daytona 2 has
item E (a second read while one streams, -0.6 to -1.2 %) and the read-ahead at the second SDRAM's port (-1 % est.).
The one large unpriced share is the DMA wait (14.2 % of Sega Rally 2's busy frame, 4.1 % of Daytona 2's): it is the
Real3D's drain, not the CPU, and it needs its own measurement before it can be on a list.

## 1. Basis and method

- Traces: `sm3-builds/review140/trace/d2r_4302.bin` (Daytona 2 race, 7,167,394 busy cycles in warm frames 2-4,
  2,777,988 busy issues) and `sr2r_5620.bin` (Sega Rally 2 start line, 5,437,269 and 1,908,524). They are today's
  core at 1bf55dd on the plain replay bench: before the kit (R201), before the direction table (D-90) and before
  R212-R214. Where main has since taken part of an item I say so.
- % is of the trace's busy frame, both games, Daytona 2 first.
- Method as `cpu-rebuild/tools/price58.py`, `price63.py`, `price65.py`: a rigid count (every added bubble a lost
  cycle, nothing absorbed). Good for operand waits (load-use 3: count +1.15 / +1.34, RTL +1.07 / +1.44).
- Redirects are over-counted. Two calibrations, both RTL runs on the replay bench:
  - **a cycle more or less on a redirect that still happens** (xrh): RTL 0.81 / 0.68 for a count of 1.85 / 1.12,
    factor **0.44 / 0.61**;
  - **a redirect removed whole** (the direction table, R209): RTL -3.36 / -3.21 for a count of -4.26 / -3.74,
    factor **0.79 / 0.86**.
  "Calibrated" below is the rigid count times the factor that fits the item; where an item is bubbles, I give
  the range from the first factor to the rigid count.
- Memory items use the board-like bench's measured slopes: a clock on every read of the second SDRAM is 0.74 %
  of Daytona 2's frame and 0.63 % of Sega Rally 2's (sys-timing NOTES L3); a clock on every line fill alone is
  0.63 % and 0.31 % (14,500 and about 5,300 line fills a frame; the second from the bench's I-miss and D-fill
  cycles against Daytona 2's).
- The FP figures are review140's schedule model (`fpmodel.py`, unchanged, good to a tenth of what it predicts
  for latencies) run with main's kit as the base, so each is the item's price on today's rules.
- Where main stands against the trace's shares (board-like bench, afb2e8f with the table, frame 2; before
  R212 / R213):

| cause | trace D2 / SR2 | main D2 / SR2 |
|---|---|---|
| issue | 38.8 / 35.1 | 40.6 / 37.3 |
| FP dependency + FPU busy | 17.2 + 2.9 / 21.4 + 2.5 | 15.7 + 1.7 / 18.3 + 1.7 |
| data wait | 12.7 / 8.6 | 14.8 / 10.2 |
| fetch bubbles + redirect | 10.0 + 1.85 / 4.9 + 1.12 | 7.2 + 0.9 / 2.3 + 0.2 |
| I-miss | 8.2 / 3.8 | 9.5 / 4.5 |
| load-use | 4.7 / 2.2 | 5.4 / 2.3 |
| EX held other | 3.0 / 17.0 | 3.5 / 19.4 |

Tools (all under `sm3-builds/speed-study/tools`, outputs in `out/`): `tr.py` (the trace through a memory map,
kept as an .npz in `cache/`), `btb.py`, `stld.py`, `icache.py`, `tlb.py`, `rot.py`, `hold.py`, `dma.py`,
`fpvar.py` + `var_main.py`, `look.py`. Each ran under `systemd-run --user --scope -p MemoryMax=2G` (the FP model
under 3G), one at a time.

## 2. The full table

"Who": R = the rebuild only, T = today's core only, B = both (so it is game speed but not a win-back against
today's core). "Path": does it put logic on the CPU's operand or hold paths at 135. ALM, M10K and days are
estimates throughout.

| # | item | D2 | SR2 | counted / estimate | ALM | M10K | who | timing risk at 135 | days |
|---|---|---|---|---|---|---|---|---|---|
| H1 | 32 KiB I-cache carried into the rebuild | -11 to -16 (a hole) | -1.4 | counted (model on the pcs) | +10-20 | +16 (as today's) | R | low: one more index bit, off the operand side; icbi writes two sets | 1-2 |
| H2 | return stack, 8 entries, target checked in EX | -3.0 (rigid -3.8) | -1.9 (rigid -2.2) | counted, calibrated 0.79 / 0.86 | +80-120 | 0 (MLAB) | R | medium: one more source into F2's redirect register; the LR compare in EX feeds the redirect, not the operands (it can go to M1 for 3,428 / 534 wrong returns) | 3-4 |
| H3 | store-to-load forwarding: the merge in one cycle / in none | -0.44 / -0.87 | -0.48 / -0.95 | counted (floor) | +30-60 / +100-150 | 0 | R | one cycle: low. None: **high, it is M2's load word into the operands** | 2-3 / 4-5 |
| 1 | rlwinm SH = 0 as a logical AND, fast class | -0.11 | -0.74 | counted | +10-30 | 0 | R | medium: the mask must come from decode (d.imm is 6-7 LUTs deep already), not from EX | 1-2 |
| 2 | slwi by 1-3 in the fast class | -0.11 | -0.70 | counted | +40-70 | 0 | R | **high: EX's own loop, the pipeline's floor** | 2-3 |
| 3 | the rotate whole back in EX's cycle (ROTF 1) | -0.50 | -1.88 | counted (price58) | 0 | 0 | R | **high: the reason it was moved** | - |
| 4 | BTB turns a return the stack confirms | -0.4 to -0.8 | -0.5 to -0.8 | counted, 0.44 / 0.61 to rigid | +30-50 | 0 | R | medium: pc_q's select (the BTB's take was -0.86 at 157 before v62's groups) | 2 |
| 5 | BTB 1,024 entries | -0.23 to -0.53 | -0.05 to -0.09 | counted | +10 | +3 | R | low | 1 |
| 6 | BTB read by the branch's own pc too (the first word after a redirect) | -0.1 to -0.26 (-0.3 with 1,024) | -0.03 | counted | +40-80 | 0 | R; T est. -0.9 (R193) | medium: a second read and pc_q's select | 3 |
| 7 | direction: 4,096 two-bit counters | -0.14 | -0.01 | counted, calibrated | 0 | 0 (same block) | B | none | 0.5 |
| 8 | direction: two-bit + gshare + chooser, 1,024 each | -0.36 | -0.30 | counted, calibrated | +40-60 | +2 | B | medium: F2's prediction level | 3 |
| 9 | FP store slot (one slot, address compare) | -2.1 to -2.4 | -1.8 to -2.3 | model on main's rules; no RTL point yet | +250-400 (in the FP issue's budget) | 0 | B (not built in either) | medium: the D-cache's write and the store log, off the operands | 5-7 |
| 10 | TLB miss 46 against 58 clocks | -1.40 (-2.5 if 46 against the trace's 67) | 0 | counted: 8,354 misses; 0 on SR2 | in v65 | 0 | R | built | 0 |
| 11 | CPU side of a miss: second cast-out buffer | -0.8 to -1.2 | -0.7 to -1.1 | est. on a counted ceiling (1.5 / 1.3) | in v65 | 0 | R | built | 0 |
| 12 | ... the answer from the first beat | -0.6 | -0.3 | counted slope | +20 | 0 | R | low in the rebuild (the word goes into WB's register); **high in today's core** (d_valid feeds the holds) | 1-2 |
| 13 | ... the request a clock sooner | -0.3 | -0.15 | counted slope | +10 | 0 | R | medium: the miss decision into m_req | 1 |
| 14 | SDRAM: the pin stage out (OPIPE 0) | -0.74 | -0.63 | measured what-if (L3) | 0 | 0 | B | none in the CPU; the SDRAM's command pins, a fit question | 1 + fits |
| 15 | bus: fills beside m3_bus (A) | -1.3 to -1.5 | -0.6 to -1.3 | counted slope x 2 clocks | +50-100 | 0 | B, built with the rebuild's caches | medium: m_addr and m_rvalid; in today's core they are the worst families | 3-5 |
| 16 | bus: a second read while one streams (E) | -0.6 to -1.2 | -0.3 to -0.5 | est. on counted waits (53,024 / 24,815 cycles) | +100-200 | 0 | B | low in the CPU, the port's split | 5-8 |
| 17 | SDRAM: stream read-ahead at the second port (RA_CONF) | -1.0 | -0.5 | est. (measured -1.2 on a Daytona 2 attract window, single SDRAM, R107) | +160 | 0 | B | none in the CPU | 4-5 |
| 18 | I-side: next-line prefetch | +0.75 on one port (measured, R193); -1.8 to -2.8 with a port of its own | -0.8 to -1.4 | counted coverage, est. timeliness | +150-250 | 0 | B | low; needs item 16 first | 4-5 after 16 |
| 19 | I-side: 64 KiB | -1.3 | -0.75 | counted | +10 | +32 | B | low | 1 |
| 20 | FP: load-use 3 for FP loads | -0.2 (model -0.44) | -0.1 (model -0.46) | RTL (R201) | +235 ALUT | 0 | B | **high: the FPU's operand select** | built once, dropped for room |
| 21 | FP: the divider 8 cycles shorter (radix 16) | -0.74 | -0.39 | model | +200-300 | 0 | B | medium, inside the divider | 4-5 |
| 22 | FP: the single unit at LS 5, the double at L 11 | -1.41, -0.40 | -1.05, -0.66 | model | - | - | - | not at this clock | - |
| 23 | FP: a double early forward; the conversions at 3 | -0.19; -0.14 | -0.37; -0.35 | model | +100 each | 0 | B | high: the double unit's operand registers | - |
| 24 | the Real3D DMA's wait | ceiling 4.1 | ceiling 14.2 | counted share; gain not priced | ? | ? | B | none in the CPU | 1 to measure |

## 3. Each item, with its count

### 3.1 The I-cache's size (H1) and what is left of I-miss
`icache.py`: four ways, 32-byte lines, LRU, the retired pcs of frames 2-4 (wrong-path fetches are not in the
trace; the trace's core made about 22,800 fills where the model has 16,315 misses, so the model is 0.72 of the RTL).

| | D2 misses | fall-through from the line before | SR2 misses | fall-through |
|---|---|---|---|---|
| 16 KiB (the prototype's) | 47,583 | 68 % | 11,815 | 75 % |
| 32 KiB (main) | 16,315 | 68 % | 8,562 | 74 % |
| 64 KiB | 13,679 | 70 % | 6,825 | 74 % |

- 16 KiB against 32 is 2.9 times the misses on Daytona 2 (R121's shadow cache on the RTL's own requests said
  2.4 times). The trace's I-miss is 8.23 % with 32 KiB: with 16 it is 19 to 24 %. **The rebuild must carry ISB.**
  It costs the 16 M10K today's core already spends on it. If the plan already has it, this line is a check.
- A next-line prefetch into the 32 KiB cache would have had the line in already for 43 % / 45 % of the misses when
  armed on a miss (8,409 / 4,474 fills, 12 % of them thrown out unused) and 81 % / 85 % armed on every line entry
  (16,911 / 8,536 fills, 15 % / 12 % unused). That is the coverage. The RTL said otherwise: NLP in today's core
  was +0.75 % slower on Daytona 2 (R193), because the CPU port takes one transaction at a time, a prefetch mostly
  waits for the demand fill before it, and D fills wait behind the prefetch bursts; the contributor's was slower
  on both boards (D-85). So prefetch pays only after item 16 gives the I side a read of its own. Then: 8.2 % x 43 %
  x a timeliness of a half to four fifths = -1.8 to -2.8 %, and 3.8 % x 45 % the same way = -0.8 to -1.4 %
  (estimate).
- 64 KiB: -16 % / -20 % of the misses, -1.3 / -0.75 % of the frame, for 32 M10K the chip does not have.

### 3.2 Branches: what today's core pays, what the rebuild's front end does (H2, items 4-8)
`btb.py`. Today's core on the trace (no direction table yet), busy frames:

| branch | D2 events | hard (cycles each) | soft (bubbles each) | free | SR2 events | hard | soft | free |
|---|---|---|---|---|---|---|---|---|
| bc taken | 133,268 | 76,318 (5.1) | 11,997 (2.0) | 44,953 | 138,293 | 53,367 (4.4) | 3,647 (1.5) | 81,279 |
| bc not taken | 126,428 | 10,729 (4.8) | 2,295 | 113,404 | 27,526 | 2,288 | 3,171 | 22,067 |
| b | 75,646 | 234 | 41,105 (3.2) | 34,307 | 35,000 | 0 | 10,085 (2.1) | 24,915 |
| bclr taken | 53,366 | 14,242 (7.3) | 13,688 (2.5) | 25,436 | 26,670 | 3,464 (5.5) | 6,694 (2.3) | 16,512 |
| bcctr taken | 783 | 771 (12.1) | 9 | 3 | 834 | 477 | 21 | 336 |
| all | | 102,294, 7.82 % | 69,136, 2.71 % | | | 59,596, 4.94 % | 23,618, 0.92 % | |

(Section 2 of the cpu-rebuild notes has 4.0 % / 1.5 % for soft redirects: that figure includes the bubbles behind
instructions that are not branches. After branches alone it is 2.71 % / 0.92 %.)

The rebuild's front end modelled from `proto/ipipe65` on the same stream: 1,024 counters turning the static
rule, a 256-entry BTB keyed by the word before the branch and read only in sequence, returns unpredicted. Rigid:
a misprediction is the trace's mean (5.48 / 4.50) plus the two fetch stages, an unturned taken branch 2 bubbles.

| front end | D2 hard | unturned | % rigid | SR2 hard | unturned | % rigid |
|---|---|---|---|---|---|---|
| as built | 80,370 (bclr 53,366, bc 26,167) | 62,130 | 10.14 | 37,272 (bclr 26,670, bc 9,768) | 9,003 | 4.80 |
| + return stack of 1 | 45,379 | 97,121 | 7.47 | 19,270 | 27,005 | 3.31 |
| + return stack of 4 | 31,445 | 111,055 | 6.40 | 11,292 | 34,983 | 2.65 |
| + return stack of 8 | 30,432 | 112,068 | 6.32 (-3.82) | 11,136 | 35,139 | 2.63 (-2.17) |
| ... and the BTB may turn a return | 30,432 | 83,016 | 5.51 (-0.81 more) | 11,136 | 14,299 | 1.87 (-0.76 more) |
| ... or BTB 1,024 | 30,432 | 92,840 | 5.79 (-0.53) | 11,136 | 32,765 | 2.55 (-0.09) |
| ... or the BTB by the branch's own pc too (1 bubble) | 30,432 | 93,100 + 18,981 | 6.06 (-0.26) | 11,136 | 32,950 + 2,189 | 2.59 (-0.04) |
| ... 1,024 and by its own pc | 30,432 | 70,145 + 22,708 | 5.48 (-0.85) | 11,136 | 30,303 + 2,462 | 2.50 (-0.13) |

- **Returns.** As built the rebuild turns 53,366 / 26,670 taken returns into EX redirects where today's core has
  14,242 / 3,464. A stack of four gets all but 4,441 / 690; eight all but 3,428 / 534. With the stack the
  rebuild's returns cost 1.75 % / 1.03 % of the frame rigid against today's 1.94 % / 0.64 %: level. Calibrated
  (a redirect removed whole): **-3.0 % / -1.9 %**. A stack should beat today's look-ahead on the non-leaf return
  (lwz, mtlr, blr), where the LR is still in flight at the fetch; I have not checked that today's 14,242 hard
  returns are those.
- **How much of today's soft redirects the rebuild's front end already recovers.** After b and bc, today pays
  160,000 / 34,500 bubbles (2.2 % / 0.63 %); the rebuild as built leaves 62,130 / 9,003 unturned at two bubbles,
  1.75 % / 0.34 % with its wrong turns: **it recovers about 0.5 % / 0.3 % rigid, 0.2-0.5 % / 0.2-0.3 % calibrated.**
  On Daytona 2 its 256 entries leave as many b unturned (41,616) as today's 64 do (41,105): 35,590 because the
  entry is not there, 25,631 because the branch is the first word after a redirect.
- **What is left for a BTB:** 1,024 entries halve "no entry" on Daytona 2 (35,590 to 16,336): -0.53 % rigid;
  reading it by the branch's own pc as well takes 19,000 of the first-word cases at one bubble: -0.26 %. Sega
  Rally 2 has few distinct branches: under 0.15 % for both.
- **Direction.** Mispredictions of the 259,696 / 165,819 conditional bc, with the table as built: 26,167 (10.1 %)
  / 9,768 (5.9 %). 4,096 counters: 24,478 / 9,717. One counter a branch, the bound for this kind: 22,734 / 9,314.
  gshare 4,096 alone: 36,577 / 9,154, worse on Daytona 2. Two-bit and gshare tables of 1,024 with a 1,024
  chooser: 21,814 / 6,830, **-0.36 % / -0.30 % calibrated**. So "about -0.2 %" stands for anything of the present
  kind, and the two-table form is the only one that moves Sega Rally 2. Not modelled: today's CR look-ahead,
  which the rebuild does not have and which resolves some bc at fetch.

### 3.3 Store-to-load (H3)
`stld.py`. The trace has no effective addresses, so the address is followed symbolically (root and offset through
addi, addis, mr, the update forms, constants). It finds pairs through one base register or a copy; it misses a
pair whose two addresses come from separate loads of one pointer: a floor.

| nearest store to the load's bytes | D2 | SR2 |
|---|---|---|
| one instruction before | 28,614 | 24,261 (8,062 only partly covered: stw then lfd) |
| two | 912 | 2,198 |
| three | 2,128 | 970 |
| four | 620 | 981 |
| within three clocks of EX-leave in the trace | 31,332 | 25,833 |
| ... FP store then integer load (fctiwz, stfd, lwz) | 17,368 | 15,504 |
| ... integer store then FP load (the int-to-float idiom) | 11,954 | 8,696 |
| ... integer to integer | 2,010 | 448 |
| ... FP store then FP load | 0 | 1,185 |

6.6 % / 6.8 % of all loads. At the store log's two-cycle hold: **0.87 % / 0.95 %**. Today's core pays nothing here
(27,439 of Daytona 2's pairs leave EX one clock apart). Nine in ten are the two conversion idioms, so the pairs
are also where the FP store slot parks a store: the load must find the parked store's data, which is the same
compare. Halving the hold (the merge in one cycle) is cheap and off the operand side; removing it puts the merge
on M2's load word, the path D-93 was taken to protect.

### 3.4 The rotate class (items 1-3)
`rot.py`: the consumers one EX-leave clock behind a rotate, each a cycle in the rebuild (35,767 / 102,141, 0.50 %
/ 1.88 %, price58's figure), by the rotate's form:

| form | D2 | SR2 | consumer |
|---|---|---|---|
| rlwinm with SH = 0 (an AND with a mask; clrlwi included) | 0.11 % | 0.74 % | SR2: cmp 32,832 |
| slwi 2 | 0.05 % | 0.69 % | SR2: an indexed load's address 34,950 |
| slwi 1, 3 | 0.06 % | 0.01 % | |
| slwi 4 and more | 0.06 % | 0.20 % | |
| field extract to the low end, srwi, others | 0.22 % | 0.23 % | add |

Two forms carry three quarters of Sega Rally 2's rotate cost. The first needs no rotator at all: the mask is a
constant of the instruction, so it can be the logic unit's AND with an immediate, if the mask is made in decode.
The second is three wires, but they would sit in EX's own loop.

### 3.5 TLB misses (item 10)
`tlb.py`, from the retirements at 0x1000 / 0x1100 / 0x1200:

| Daytona 2, three frames | misses | clocks each | entry + handler + rfi to the retry | % of frame |
|---|---|---|---|---|
| DTLB load | 7,641 | 65.1 | 10.2 + 49.6 (29.1 instructions) + 5.3 | 6.94 |
| DTLB store | 426 | 74.4 | 11.8 + 57.7 + 5.0 | 0.44 |
| ITLB | 287 | 117.4 | 6.7 + 73.4 + 37.2 | 0.47 |
| all | 8,354 (2,785 a frame) | 67.3 | | 7.85 |

Sega Rally 2: no TLB miss at all in the busy frames (BAT-mapped). So the item is Daytona 2's alone.
- 12 clocks a miss is **-1.40 %** (each clock a miss is 0.117 %). That is the count asked for.
- The clocks themselves are not like for like yet. The trace's mean is 67, not 58 (the mode is 50-54; the tail is
  the handler's own page-table load missing the D-cache: 13.3 clocks a miss of data wait, and 12.0 of fetch
  bubbles). The rebuild's 46 was measured with a 15-instruction handler with no loads; the games' is 29
  instructions. If the rebuild holds 46 with the games' handler the item is -2.5 %; I would count -1.4 until the
  core runs it.

### 3.6 The miss path: the CPU's side on Sega Rally 2 (items 11-13), and what R212-R214 left (items 14-17)
- Line fills a frame: Daytona 2 about 14,500, Sega Rally 2 about 5,300 (2,650 I and 2,530 D, from the board-like
  bench's cycles by port). One clock on every line fill: 0.63 % / 0.31 %; on every D fill 0.30 % / 0.15 %.
- A ready D miss waiting behind a write-back: 103,577 cycles in three frames of Daytona 2 (1.5 %), 68,767 of Sega
  Rally 2 (1.3 %). FBW reached a tenth of it; the second cast-out buffer reaches the case FBW could not (a dirty
  victim behind a pending write-back). I take a half to four fifths: -0.8 to -1.2 % / -0.7 to -1.1 % (estimate).
- Together: **-1.7 to -2.1 % / -1.1 to -1.6 %** (-2.4 % / -1.8 % with the buffer at its ceiling). Section 166 had
  -2.5 for Daytona 2, the ceiling, and no figure for Sega Rally 2.
  These were measured before R212 / R213 shortened every fill by about 2.5 clocks; the waits behind a fill shrink
  a little with it.
- The SDRAM side. Of the proposal (A to E, -3.5 to -5.5 % of Daytona 2; D up to -2.7 % more):

| item | state | D2 | SR2 |
|---|---|---|---|
| D: the second SDRAM's extra capture register (CAPX 0) | in main (R212) | -0.74 | -0.63 |
| tRCD / tRP 2 | in main (R212) | -0.68 | -0.22 |
| B: READ from dispatch on an open row (HITRD) | in main (R212) | -0.36 | -0.48 |
| B: PRECHARGE / ACTIVATE from dispatch (DSPC) | in main (R213) | -0.57 | -0.25 |
| C: a row policy | measured, no gain (IPRE 8 / 20 / 40: -0.04 to -0.10 / +0.26 to +0.41) | 0 | 0 |
| **taken** | | **-2.3** | **-1.5** |
| D: the pin stage (OPIPE) | open: a fit question, sites for about 40 command and address registers | -0.74 | -0.63 |
| D: the capture pipe (CAPPIPE) | not replaceable by placement (R198: -1.1 to -2.2 ns) | (-0.77) | (-0.62) |
| A: the fills beside the bus, 2 clocks | open, with the CPU's caches | -1.3 to -1.5 | -0.6 to -1.3 |
| E: a second read while one streams | open | -0.6 to -1.2 | -0.3 to -0.5 |
| **left, without CAPPIPE** | | **-2.6 to -3.4** | **-1.5 to -2.4** |
| not on the list: stream read-ahead at the second SDRAM's port (m3_sdr_port has RA / RA_CONF, off; m3_sdr2 has none) | est. | -1.0 | -0.5 |

  All of it helps both cores, so none of it is a win-back against today's core at 140; all of it is frame time.

### 3.7 Data wait (12.7 % / 8.6 %; 14.8 % / 10.2 % on main)
I cannot model the D-cache: the trace has no effective addresses. The board-like bench splits it by the port's
transaction (afb2e8f with the table, frame 2):

| data wait while | D2 cycles, % of frame | SR2 |
|---|---|---|
| a D fill is on the port | 206,396, 8.8 | 75,670, 4.4 |
| nothing is on the port (the D-cache's own: the miss path's front, a set blocked by a fill, a hit in another way) | 97,712, 4.2 | 42,838, 2.5 |
| a single read of RAM or CROM | 19,186, 0.8 | 37,156, 2.2 |
| a cast-out | 12,617, 0.5 | 6,288, 0.4 |
| an I fill | 10,014, 0.4 | 4,936, 0.3 |
| I/O | 1,978 | 9,245, 0.5 |

- The fill itself is the SDRAM's first word (section 3.6) times 6,900 / 2,530 D fills a frame.
- The 4.2 % / 2.5 % with nothing on the port is the D-cache's own structure, and the rebuild's is a different
  design: its figure is not in any ledger. Its known cost there is the wrong-way load (4.9 % / 3.6 % of loads,
  7,700 / 4,730 a frame at two to three cycles: 0.7-1.0 % / 0.6-0.9 %, cpu-rebuild NOTES 58). Today's 4.2 / 2.5 is the
  bar it has to stay under; it needs the core on the replay bench to know.
- Sega Rally 2's single reads (2.2 % of its frame) are not explained here: I did not find what it reads uncached.
- Fewer D misses (a stream prefetch in the cache, a bigger cache) cannot be counted without addresses. The
  port-side read-ahead with RA_CONF measured -1.2 % on a Daytona 2 attract window in the single-SDRAM build (R107);
  armed on every fill it lost.

### 3.8 FP dependency waits (17.2 % / 21.4 %; 15.7 % / 18.3 % on main)
`fpvar.py`, the model with main's kit as the base (conversion port at 4, FP load-use 4, fcmpu released, double
bypass: -3.74 % / -5.13 % of the trace's frame by the model, -3.1 % / -4.7 % measured by RTL for main). Each line
is on top of that, in % of main's frame:

| item | D2 | SR2 |
|---|---|---|
| **the FP store slot**, a cycle lost per parked store / none | **-2.20 / -2.45** | **-1.85 / -2.29** |
| FP load-use 3 / 2 | -0.44 / -0.84 | -0.46 / -0.69 |
| the divider 8 cycles shorter | -0.74 | -0.39 |
| the single unit LS 5 | -1.41 | -1.05 |
| the double unit L 11 | -0.40 | -0.66 |
| fmuls a cycle shorter / fadds, fsubs a cycle shorter | -0.48 / -0.32 | -0.38 / -0.30 |
| the single early forward a stage sooner | -0.34 | -0.17 |
| a double early forward | -0.19 | -0.37 |
| the conversions at 3 | -0.14 | -0.35 |
| a late addend | -0.03 | -0.11 |
| the single unit at LS 8 with no early forward (R204's unit) | +3.98 | +4.04 |

- **The store slot is confirmed at -2.1 to -2.4 % / -1.8 to -2.3 %** (the kit's own model on its own traces said
  -2.18 to -2.43 / -1.87 to -2.32). The upper end of "-2.0 to -2.9" is not supported on either game: I would write
  -2.0 to -2.4.
- The last line reproduces R204's RTL (+3.96 / +3.73), which is the amount step 1 of the plan has to take back.
- Nothing else here is both free of cycles elsewhere and cheap. FP load-use 3 was built (R201): the RTL gave -0.21
  / -0.08, half the model, for 235 ALUTs on the FPU's operand select. The divider is the one unit whose latency is
  not on the operand side: -0.74 / -0.39 for a radix-16 form.
- Also on file: mcrfs's extra EX cycle, 0.28 % of Daytona 2's frame (kit NOTES).

### 3.9 The DMA wait, and Sega Rally 2's "EX held other" (item 24)
`hold.py`, `dma.py`. Sega Rally 2's 17.0 % "EX held other" is not CPU work: 11.7 % of the frame is the bc behind
`andi. r9,r0,0x80` at 6F4D4 / 6F530, the DMA device's busy poll (an uncached read of C200000C, 8 to 95 clocks
each, 15,897 times in three frames).

| inside the DMA poll windows | D2 | SR2 |
|---|---|---|
| cycles, % of the busy frame | 296,956, **4.14** | 772,864, **14.21** |
| visits a frame | 57 | 405 |
| the short calls (ten words: 300-400 clocks each) | none | 1,025 visits, 6.2 % |
| the long moves (3,000 clocks and more) | 15, 4.0 % | 39, 7.5 % |

- This time is the move engine and the Real3D's host port, not the CPU: a faster CPU does not shorten it, and
  the replay bench's host port is a FIFO drained a word every 12 clocks, which sets the long moves' 13 clocks a
  word here. On the board the drain is r3d_mem's (R189; the study's frame-busy measurements after it have the
  polygon RAM list's one-word DDR3 writes at about 25 clocks a word).
- A ten-word call costs 330 clocks, about 33 a word: fixed cost. R144 put 26 of a line read's 41 clocks to
  acknowledge on the D-cache snoop; that was an older bus.
- I have no price. It is the largest share on Sega Rally 2 that no list covers, and it needs a count of its own:
  one run of the system bench (not the replay bench, whose sink is ideal) with the move engine's port and
  r3d_mem's drain stamped clock by clock, as cpu-rebuild NOTES 23 did for a fill. One day to measure.
- Sega Rally 2's start line is also inside its own deadline on the bench (0.76-0.78 vblank against 0.969, R192),
  so a percent of its busy frame there is margin, not frame rate; its slow seconds on the board are elsewhere
  (through water, HANDOFF).

### 3.10 Smaller shares
- Load-use (4.7 % / 2.2 %) and the result classes (+2.61 / +3.93 in the rebuild) are priced in price63 / price65;
  the only new cut I found is section 3.4's.
- Fetch bubbles that are not behind a branch (the rest of 10.0 % / 4.9 %): on Daytona 2 0.88 % sits in front of
  mfsr-class instructions and 0.73 % in front of mtspr: by their counts mostly the TLB and interrupt handlers'
  refetches, which section 3.5's item covers in part. Not broken down further.
- muldiv is 3.4 % of Sega Rally 2's frame; v49 / v65 already take -0.67 % of it (price49).

## 4. What each item is against the two cores

- **Rebuild only** (win-backs against today's core): H1, H2, H3 (holes: they bring the rebuild up to where the
  estimate thinks it is), 1-6, 10-13.
- **Both** (frame time, not a win-back): 7-9, 14-21, 24. The FP store slot is in neither core; in today's it was
  priced at +250-400 ALM with high risk and stopped (R201), in the rebuild it comes with the FP issue.
- **Today's core only:** nothing worth building. The BTB by the branch's own pc was -0.9 % est. there (R193); a
  first-beat answer is on its worst family.

## 5. The shortlist, with the reasoning

First, the holes, in this order, because without them the comparison is not "level to 6 %":
1. **ISB** (1-2 days, 16 M10K the chip already spends on today's core): Daytona 2 is 11-16 % slower without it.
2. **The return stack** (3-4 days, +80-120 ALM): -3.0 % / -1.9 %. Eight entries; four would do (-2.9 / -1.9).
3. **The store log's merge in one cycle** (2-3 days, +30-60 ALM): -0.44 % / -0.48 % of the +0.87 / +0.95 it costs.

Then the list of section 0, cheapest first. Why this order:
- 1 (rlwinm SH = 0) is a decode change worth -0.74 % where the rebuild is weakest (Sega Rally 2), with no datapath.
- 2 (OPIPE) costs no ALM and no CPU risk; it is three fits and a board test of the SDRAM's command timing.
- 3 and 4 are built or nearly; they are in the estimate for Daytona 2 already. Item 4's Sega Rally 2 figure is new.
- 5 uses the stack of hole 2 and the BTB that is there.
- 6 (A) is the largest single clock count left on the SDRAM side and belongs with the rebuild's fill path anyway.

What it covers beyond the estimate: Daytona 2 -2.5 to -3.1 % (-3.9 to -4.5 % if the TLB's count was not in it),
Sega Rally 2 -3.6 to -5.1 %. To take Daytona 2 further: item E (-0.6 to -1.2, 5-8 days) or the read-ahead (-1.0
est., 4-5 days, +160 ALM). To make 6 % on either: the DMA, once measured.

Left off on purpose: the slwi and whole-rotate forms (EX's loop), zero-cycle store forwarding (M2's word), FP
load-use 3 (the FPU's operand select), the 64 KiB I-cache (32 M10K), prefetch before E, gshare alone (worse on
Daytona 2).

## 6. Still uncertain

- **Whether the "level to 6 %" estimate assumed the three holes filled.** If it did not, the gap is larger by
  about 15-20 % / 4 % until they are, most of it ISB.
- The return and BTB figures are a model of the front end on the retired stream: no wrong-path fetches, no queue
  absorbing a bubble, the direction table without today's CR look-ahead. The calibration factors come from two RTL
  runs on today's core, not on the rebuild.
- Store-to-load is a floor (symbolic addresses), and assumes every pair inside three clocks takes the hold.
- The I-cache model is 0.72 of the RTL's fills; ratios between sizes are what I trust (R121 agrees within a fifth).
- The TLB item's clocks: 46 is the bench's handler, the games' is twice as long with a load.
- The miss-path and SDRAM slopes are from before R212 / R213; each clock is worth slightly less on a shorter fill.
  A, E and the read-ahead have no RTL point.
- The traces are 1bf55dd. main has the kit, the table and the SDRAM work since: its FP wait is lower (15.7 % / 18.3 %)
  and its memory shares higher (data wait 14.8 % / 10.2 %, I-miss 9.5 % / 4.5 %), so memory items weigh a little
  more on main than the trace's % says, FP items a little less.
- The rebuild's own data-wait structure (section 3.7) and its fetch bubbles behind non-branches are not measured
  anywhere: they need the core on the replay bench.
- The DMA has no price at all.

## 7. Wrong turns

- `stld.py` first kept the last four stores rather than the stores among the last four instructions, and counted
  60,609 / 40,473 pairs; with the distance test it is 32,274 / 28,410 (all four distances).
- I first read Sega Rally 2's 17 % "EX held other" as a pipeline hold the rebuild might remove. It is the DMA's
  busy poll.
- I took the trace's shares for today's core's until I set them beside the board-like bench's rows for main: the
  trace predates the kit, the direction table and R212-R214.
- I expected a larger BTB to be the front end's main item. On these traces it is returns, by a factor of five.
