# cpu-func: the rebuilt 603e running real code (function track)

Base: `sm3-builds/cpu-rebuild/proto/ipipe89c` (v89c, the closure track's base on 2026-12-02), copied to `rtl/ipipe_v89c.sv`
(untouched, for the diff) and `rtl/ipipe.sv` (mine). The FP units are copied from `cpu-rebuild/proto/fpas` (the
seven-stage single unit ppc_fpu_sfn5) and `cpu-rebuild/proto/dfpre` (the double unit as multi-clock paths with the
pre-count, ppc_fpu_fma MC + PRE, inside dfpre's ppc_fpu_fast). Nothing in `cpu-rebuild/` is edited. Nothing on the board,
nothing committed.

## Handover (kept current)

**2026-12-03, 01:30.** Built and benched: the memory ports (section 1), group D (2), group F without the misaligned split (3),
the FP issue `rtl/cf_fpx.sv` with the units `rtl/cf_fpu_units.sv` (5; the double unit sent from RR so it keeps today's 12
cycles, 4), the wrapper `rtl/cf_cpu.sv`. The differential bench `diff/` (6) runs today's ppc_cpu and cf_cpu on the same
random program: identical on every program run so far after the fixes in section 6. The replay bench `rep/` (7) runs the
new CPU on the game snapshots: the stub and the game's TLB-miss handlers run; frames are being compared. Builds:
`diff/build.sh ref|new TAG`, `diff/run.sh SEED N MIX`, `diff/batch.sh`; `tools/rbuild.sh ref|new TAG HZ`,
`tools/run1.sh TAG SNAP FRAMES OUT`. Integer bench: `tools/sim.sh`, `tools/full.sh TAG RTL` (BUS = 0 must equal v89c's cycles).
Not yet: the misaligned split (group F), planted faults for the FP issue, a system-instruction mix in the differential
bench (traps, sc, FP unavailable, alignment, mfsr / mtsrin, BAT read-back), the board build.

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
