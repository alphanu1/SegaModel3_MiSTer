# Review of the CPU rebuild's direction at v62 / v63m

Scope: whether v62 still follows the design I scoped for a closed 140 MHz, where it departed, and what I would do
next. I read PLAN.md, NOTES sections 1-5 and 99-135, R-entry, REVIEW-v61, and `proto/ipipe48` against `ipipe62` and
`ipipe63m`. I changed nothing under `cpu-rebuild/`. One batch of three fits was run for this review
(`cpu-review/tools/alone.sh`, `cpu-review/fits/ip48_0_160_s1..3`): v48 alone at 6.25 ns, the figure the gate table
lacks. Everything marked "estimate" is desk work.

## The short answer

- v62 is still the pipeline I scoped. The stages, the single registered hold, the distance tags, route B's load and
  the result classes are unchanged from v48. What changed is everything around it: 1,150 ALM of function and 12
  versions of per-path forms.
- The 157 MHz "alone" bar is wrong for this CPU. **v48, the last version that closed in the real chip on three
  seeds, reads 144.2 / 144.8 / 146.0 MHz alone** (new fits). It would have failed G2 by 11-13 MHz.
- The frame comparison in section 134 sets a closed clock against an unclosed one. Like for like the rebuild is
  well ahead of today's core, not 10-12 % behind.
- The largest risk is not in v62 at all: half of the finished CPU (the FP side, groups D and F, about 6,100 ALM) is
  not in any fit, and the integer half has no margin to give it.
- I recommend (a), with the gate and the order changed. Details in section 5.

## 1. Does v62 follow the scoped design, and what did the departures cost?

What is unchanged (read off the two files): F0-F3, queue, RR, EX, M1, M2, WB; classes 0-3; `fs_*` made a cycle ahead
by `fsel`; the coded four-way operand choice; route B (the predicted way's word in M1, verified late, undo); the
hold as one register in copies. No stage was added and no comment in v62 says a cycle was added to the main
pipeline. Bench cycles are equal from v51 to v62.

The figures that frame every departure:

| | v48 | v62 | change |
|---|---|---|---|
| ALM in the chip (probe) | 4,448-4,470 | about 5,170-5,200 (v61r) | +16 % |
| ALM alone | 4,996-5,006 | 5,577-5,606 | +12 % |
| alone at 6.25 ns, worst corner, seeds 1/2/3 | **144.2 / 144.8 / 146.0** | 131.8 / 133.2 / 140.7 | -5 to -13 MHz |
| in chip, rest relaxed, fitted at 6.25, seed 1 | 141.8 | 136.0 (130.3 / 131.1 on seeds 2/3) | -6 to -11 MHz |
| real chip, plain probe at 140 | closed on three seeds | not closed | |
| hold copies / `keep` / `dont_merge` | 5 / 19 / 4 | 9 / 61 / 12 | |

So between v48 and v62 the CPU lost about 6-11 MHz in the chip. Seed spread alone went from 1.8 MHz to 9 MHz, which
is what a design with many near-critical families looks like. By departure:

- **Multiply and divide (v49-v54).** This is the departure I think cost most, and the only one that differs from
  what I noted. My note was a multiply with no hold whose result is ready from WB, like lha. What was built is a
  class-2 result (sum in M1, word chosen into M2), to match today's "+2 for a dependent" exactly.
  - It needs the DSPs to take EX's operand registers unregistered, through a keep LUT (3.3-3.7 ns into the DSP in
    section 106), and it ties the operand registers to a fixed DSP column.
  - Section 108 measured that tie directly: with the products forced to zero, v53's summed negative slack went
    from -21.49 to -1.36 ns and its failing endpoints from 126 to 17. That was a plain-probe fit, so it overstates,
    but it is the largest single effect any measurement in sections 99-135 shows.
  - v54 made the multiply's own paths close (+0.57 to +1.05 at 140). That is not the same as removing its pull on
    EX's placement, and no fit since has measured the pull again.
  - The fallback was priced in section 101 at +0.037 % / +0.097 % of the busy frame and never built.
  - The divide through the fix path is as I noted, and is fine.
- **Group C (v50).** Built as today's core has it, 137 ALM in the chip. The cache-block instructions hold the
  pipeline and byte-reversed loads take one more cycle on WB's slow path; both priced at about zero and decided. I
  see no timing cost specific to it beyond its area.
- **The forward and hold redesigns (sections 122-126).** Under the plain probe they looked like a loss (summed
  slack -39 to -69 ns). Section 127's relaxed-rest measurement shows the opposite on the same seed: -0.70 to -0.29
  ns, -25.2 to -3.6 ns summed. I accept that reading. The redesigns helped; the measurement was wrong.
- **The measurement, v51-v61.** This is the real departure, and it is one of method. Eleven versions were steered
  by plain probe fits in which Real3D failed by 2.0-2.5 ns and set the placement. Section 116 saw it ("same-seed
  swings larger than any round's effect") four versions before section 127 fixed it. Most of the `keep` and copy
  count comes from that period, and some of those forms answer paths that were artefacts of a seed.
- **The micro-TLB B2 / B3 and the tag compare in halves.** Zero-cycle and small (-9 and about -10 ALM). But
  section 132 records that the halves' paths are 3-5 levels into them and 5-6 out to the hold, not the two
  expected, and `m2_hwb -> run_ah` is the worst path left once the operand paths are removed (-1.34 ns at 6.25).
  The hit into the hold is still the design's deepest loop. B3 did not fix it; it moved it.
- **The operand copies.** Seven registers in both versions, but since v58 each copy group has its own kept choice.
  That bought the hr_* -> op_* family and cost LUTs. At 157 alone the operand network is still 60-67 % of the summed
  slack; at 140 in the chip it is a handful of endpoints within 0.3 ns. It is not what stands between v62 and 140.
- **The area growth.** About 720 ALM in the chip since v48: multiply and divide about 390, group C about 140, the
  rest fixes (MSR[PR]'s key, the ISI bits, RPA) and timing forms. The slope over that stretch is about 0.07-0.10 ns
  of worst slack per 100 ALM added. Section 133's comparison with v9 says the same thing: 0.7-1.1 ns more routing at
  the same levels for 2.4 times the ALM. v63m's -63 ALM could not show against that; it would need hundreds.

My reading: nothing in v62 betrays the design. The design's margin was spent on function, the multiply was hooked
up in the form that binds EX to the DSP column, and the method hid both for eleven versions.

## 2. Was the class cost in the plan?

Yes. Section 2 priced the re-staged pipeline's rules at +2.63 % / +3.81 % and section 5's ledger carried them. They
are what a registered hold and forwards decided ahead cost; D-89 says as much ("every added cycle priced"). PLAN.md's
"zero added cycles against today's core" is stricter than what I scoped. Read literally it cannot be met by this
pipeline, and I would reword it to "no added cycle beyond the classes of section 2".

What was meant to win it back, and where each stands:

| item | section 5's figure | now |
|---|---|---|
| the direction table | -1.0 to -3.2 %; measured -3.36 % / -3.21 % in today's core | **already in main** (`M3_DIRN=1024` in Model3.qsf). Both cores have it, so it no longer offsets anything |
| FP store data taken late | -2.0 to -2.9 % (model) | comes only with the FP issue; not built |
| an integer store's data taken late | -0.28 % / -0.02 % | in the prototype |
| the multiply without a hold | not in the ledger | built: independents no longer wait. Today's muldiv is 0.5 % / 3.4 % of the busy frame; an estimate of the gain is half of that |
| the TLB miss at about 46 clocks against 58 | not in the ledger | built. Daytona 2: about 3,800 misses a frame, so about -0.6 % (estimate) |

So against today's core as it now stands, the integer half is about +2 % / +2 to +3 % in cycles (estimate: the
classes less the multiply and the miss path), and the FP store slot is the one large win-back left. The trade is
still right, but only for the reason it was made: the clock.

That is where section 134's table misleads. It sets v62 at 130.3 MHz, a worst-corner closed figure, against today's
core "at 140", which fails setup by 4 ns in the chip and by 2.85 / 3.29 ns alone (section 1: 100.05 / 95.82 MHz
alone; D-89: "100 MHz, where today's core closes"). On equal terms:

| basis | today's core | v62 | v62's frame against today's |
|---|---|---|---|
| timing closed at the worst corner | about 96-100 MHz | about 130 MHz in the chip | about 22-25 % shorter, after the class cost |
| what runs on my board | 140 MHz, 4 ns short on paper | not on the board yet; on paper it has about 4.5 ns more than today's core at any clock | unknown until it runs |

The "10-12 % slower" row compares the first column of one line with the second of the other.

## 3. The bars

157 alone is not the right gate. It came from v9, a 2,273 ALM integer core, where the chip cost 11-15 MHz. It was my
own rule of thumb (a block needs about 1.5 ns before it joins the chip) and the measurements have overtaken it:

| version | alone at 6.25, worst corner | in chip, rest relaxed, at 6.25 | real chip at 140 |
|---|---|---|---|
| v9 | 155.6 / 152.9 / 157.7 (at 6.061) | 145.1 | closed |
| v48 | **144.2 / 144.8 / 146.0** | 141.8 | closed on three seeds |
| v62 | 131.8 / 133.2 / 140.7 | 136.0 / 130.3 / 131.1 | -0.21 / -0.53 / -0.48 at 140 |

- The chip costs v9 about 11 MHz, v48 about 3, v62 about 0-3. The bigger the CPU, the less "alone" says.
- A version at 144-146 alone closed in the real chip. G2 at 157 would have stopped the work at v48.

What I would set:
- **The gate is G3**: in the chip, rest relaxed, CPU paths at 140, three seeds, every corner.
- **Margin: +0.25 ns setup at both slow corners on every seed, hold +0.05 ns.** Why 0.25: the same RTL moves by
  0.1-0.3 ns across seeds under the relaxed measurement (v61r: -0.17 to -0.29 at slow 100), and the versions that
  later held in the real chip had +0.0 to +0.46. Anything under +0.25 is inside the seed spread.
- **Keep an "alone" figure as a record, not a gate**, with the bar read off v48: 144 MHz worst corner.
- **A second bar the plan does not have: the integer half must read 150 MHz in the chip (rest relaxed, fitted at
  6.25) before the FP side is called fitted.** At 0.07-0.10 ns per 100 ALM, the 6,100 ALM still to come cannot be
  absorbed by a half that sits at -0.2 to -0.5. That slope will not hold linearly for the FP units, which are
  pipelined inside and touch the integer side only at operand and result registers, but nobody has measured how
  it does hold. See 4.1.

## 4. Where it can improve

Effects are estimates unless a section is cited.

1. **Measure the other half now, before polishing this one further.** One relaxed-rest fit of v62 beside today's FP
   units behind registers on every operand and result (no issue logic, measurement only). It answers whether the
   finished CPU can hold 140 at all, which is the question the last twelve versions do not touch. Cost: a wrapper
   and three fits. Nothing else on this list is worth more.
2. **Measure the multiply's pull under the fair method.** v62 with the products forced to zero (the `ipipe53n`
   stub), rest relaxed, three seeds. If it reads 0.3 ns or more better, move the multiply to the form I noted: the
   DSPs' own input registers loaded from EX's operand registers with nothing in between, the sum a cycle later, the
   result from WB. Price already on file: +0.037 % / +0.097 % of the busy frame (section 101), a held decision.
   Estimated gain 0.2-0.5 ns on the EX families, from section 108's direction; not known under the relaxed method.
3. **The hit into the hold.** `m2_hw* -> run_*` is the deepest loop left and is route B's own. Section 14's
   fallback (the predicted way in the RAM's address, option 1, held) removes the compare from the hold's path
   altogether. Priced at +0.35 to +0.69 % / +0.28 to +0.57 %. I would not take it before 1 and 2 are known.
4. **Stop adding per-path forms on the integer half.** Section 134 found no single cycle worth more than 1.4 MHz,
   and section 135 found 63 ALM invisible. Both say the tail is wide and flat. A flat tail is moved by placement
   and area, not by forms. Two versions without movement is already PLAN.md's own stop rule.
5. **Area as timing.** Take back what the plain-probe period added where the relaxed fits show no need: review the
   42 `keep` and 8 `dont_merge` added since v48 against probeZ62r's lists and drop each one whose path has more
   than 0.5 ns without it. Estimate 60-120 ALM, worth 0.05-0.1 ns by the slope. Small, but it is the only
   zero-cycle direction that is not more copies.
6. **Going back to v48 as the base: no.** v48 lacks multiply, divide, group C and three behaviour fixes. It is the
   right reference, though: any group added should be fitted as "v48 + that group alone" once, so its cost is
   known apart from the others. That was never done for the multiply.
7. **Cycle gains.** The predictor is spent (it is in main). What is left is the FP store slot (-2.0 to -2.9 %,
   model), which belongs to the FP issue, and store-to-load forwarding in place of the replay, unpriced.

## 5. Recommendation

(a), keep the rebuild, with three changes. Not (b): there is no speed work left on today's core that reaches a
closed 140; it closes near 100 and its failures are the hold nets (44 % of them, section 1), which is the reason
for the rebuild. Not (c): on equal terms v62 is already about a fifth faster per frame than today's core closed.

1. Change the gate: G3 with +0.25 ns is the pass; "alone" is a record with v48's 144 MHz as its reference; the
   frame comparison is made closed against closed, or board against board, never mixed.
2. Change the order: the two measurement fits of 4.1 and 4.2 first, no new forms meanwhile. Then decide the
   multiply's class and whether option 1 is needed, with numbers.
3. State the target honestly in the plan: the classes of section 2 are part of the design (about +2 to +3 % of
   cycles against today's core as it stands, estimate), to be offset by the FP store slot when the FP issue goes in.

What would change my mind: if the fit of 4.1 shows the CPU with its FP side cannot be brought within 0.5 ns of 140
in the chip, then a closed 140 for the whole CPU is not reachable on this pipeline without option 1 and a cycle in
EX, and the decision becomes a closed 125-130 for the rebuild against a closed 100 for today's core. That would
still be a gain; it would no longer be the goal as written.

## What I did not do

- I did not re-derive section 134's cycle counts or section 127's SDC check; I took them as written.
- The v48 fits are the only new measurement. I did not fit v62 without its multiply, which is the fit I most want.
- I did not read sections 101-126 line by line; I worked from a digest of them and from the two RTL files' diff,
  and checked the figures I quote against the sections named.
- Nothing here has been near the board.
