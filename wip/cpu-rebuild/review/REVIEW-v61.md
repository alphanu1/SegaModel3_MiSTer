# Review of the CPU rebuild at v61 (changes v58 -> v59 -> v60 -> v61)

Scope: every form changed between `proto/ipipe58/ipipe.sv` and `proto/ipipe61/ipipe.sv`, read against v58, today's core
(`rtl/cpu/ppc_core.sv`) and the 603e manual. I wrote no RTL and changed nothing under `cpu-rebuild/`. My own tests are in
`sm3-builds/cpu-review/` (`dec/` the decode check, `ev/` the extra bench runs).

Line numbers are `proto/ipipe61/ipipe.sv` unless named otherwise.

## Findings, most serious first

### 1. mfspr RPA does not give back what mtspr RPA wrote (v59 made the bypass agree with the register, not with today's core)
- Where: the register read, line 2488 (`5'd14: spr_c = {rpa_q[26:7], 4'd0, rpa_q[6:2], 1'b0, rpa_q[1:0]}`) and form C's
  EX read, line 2534; the v59 bypass masks, lines 2464 and 2500 (`rpa_m`) and 2588-2593 (`rpk_m`); the commit, line 3629
  (`rpa_q <= {wb_y[31:12], wb_y[7:3], wb_y[1:0]}`). The bench's model does the same: `proto/ipipe59/tb59.cpp:327`
  (`rpa = v & 0xFFFFF0FBu`).
- What is wrong: the rebuild reads RPA as {RPN, 0000, C, WIMG, 0, PP}. Bits 20-23 and 29 always read 0, at any distance
  from the mtspr. Today's core writes the whole word into its SPR array (`ppc_core.sv:5259`, `spr_mem[spr_wa] <= m.sprv`
  for index 19, RPA) and reads it back from there (`ppc_core.sv:2136-2149`, `k_arr`). It keeps a 27-bit `rpa_q` only for
  tlbld (`ppc_core.sv:5237`). So today's core gives back every bit written. The 603e manual (2.1.2.5, figure 2-7, table
  2-7) defines RPA bit 23 as R, the referenced bit, in a register that is "read and write to the software". The rule
  that R is ignored covers the write into the TLB entry, not the register. So R at least must read back.
- Input that shows it: `mtspr RPA, rX` with rX = 0xFFFFFFFF, then `mfspr rY, RPA` at any distance. v61 gives
  0xFFFFF0FB. Today's core gives 0xFFFFFFFF. The manual needs at least bit 23 (0x00000100) set.
- How v59 got here: tb59 found that v58's M2/WB bypass passed the mtspr value unmasked, while the register read dropped
  the bits. v59 masked the bypass to match the register. The planted fault RPB (v58's bypass) shows it: in
  `logs/sim_v61_RPB_BREAK.txt`, R0 set0 seed 8, `mfspr r1, RPA` (7C36F2A6) gives r1 = FFFFFFFF against the model's
  FFFFF0FB. FFFFFFFF is what today's core returns. Of the two paths, the bypass was right and the register is wrong.
- How sure: found by reading. Both cores' read and write code is quoted above, and the RPB log line shows the two values.
  The bench cannot catch it because its model has the same mask.
- Today's core / manual: both disagree with v61 on bit 23. Today's core also disagrees on the reserved bits 20-22 and
  29, which it returns as written. The manual doesn't say what the reserved bits read as.
- Weight: low for the games, since RPA is a TLB-miss handler's scratch register and is rarely read back. It matters
  because the choice is now fixed in both the RTL and the reference model, and would carry into the full core
  unnoticed. Simplest match for today's core: keep the whole 32-bit word for the read (a row of an SPR MLAB, as today's
  core does) and the 27 bits for tlbld. The bypass then needs no mask at all.

### 2. Out-of-date comment on the M1 tag compare (B2 form), lines 2267-2270
- The comment still describes v59's form B2: "the compare finished in M1 from registers on both sides: the page ...
  (lk_paq ...)". Since v60 (B3), the page side is `lk_pau = du_pa[lk_ue]` (line 2260), a 4:1 choice from registers in
  M1's own cycle, and `lk_paq` no longer exists. "An entry is written only in the walk or at an rfi's flush" is also
  loose: `du_v` is cleared at every flush with `exc_q` (any exception, mtmsr, a synchronising MMU write), and entry 0 is
  written only at an rfi's prefill.
- Behaviour is not affected. Timing: the B2 claim "registers on both sides" no longer holds. The extra LUT runs beside
  the M10K's output and should not be on the critical path, but the fit report is what decides that. Found by reading.

### 3. Planted faults: what some of them prove
- Most of the v59-v61 faults are caught by the assertion that compares the new form with the old form kept beside it.
  Those are BTK, DWE, DIM, CGT, CRW, DQJ, PVF, UE, IPQ, QNF, SPB, SHQ, FBS and TGW (see `logs/sim_v61_*_BREAK.txt`). For
  equivalence forms that is enough: it proves the bench reaches the form, and the assertion checks it every cycle. It
  does not show the reference model would see the fault. Only MRS, RPB and, from v60, CZ are caught by the model.
- HIN_BREAK (v60) breaks the reference and the new form together: lines 2469-2471 replace v59's `dmiss_e` with the
  registers, and lines 2554-2557 drop M2's and WB's takeover in the new form. It still trips the SPR-read assertion,
  but it doesn't test the new form against a correct reference. It is not in `full61.sh`; it ran on v60 in real mode
  only.
- TGW_BREAK ("the shadows never written") tests nothing about v60's claim that MSR[TGPR] can be a cycle late. A sharper
  plant would make `tgw_q` two cycles late. The claim holds by reading (see below). The bench, though, changes TGPR only
  at a TLB miss's entry and at rfi, almost never by mtmsr.
- CZ_BREAK (v60's `m1_cz`) is not in `full61.sh`. It ran apart on ROTF 0 only (`logs/sim_v61_CZ_R0.txt`, 3 of 3
  failing). That is right, since ROTF 1 cannot see it.
- Record keeping: `proto/ipipe61/ipipe.sv` was saved at 14:20:57, after the bt, real, ev and iev runs and 16 of the 18
  planted-fault runs. That is why their logs' line numbers past line ~1940 are 5 lower than the file's. The edit is the
  5-line `CRW_BREAK` ifdef (lines 1937-1941) and leaves the default build the same. The fitted copies
  (`wt/pZ61*/rtl/cpu/cf_ipipe.sv`) match the final file. Nothing needs re-running for this.

### 4. Bench coverage gaps (no failure found, but the risky case is rare or absent)
- mtmsr that changes MSR[EE] or MSR[TGPR]: tb59 writes the same MSR back, flips PR for its dcbi block, and otherwise
  reaches mtmsr with a random r0 only now and then. v60's `ip_q` (its mtmsr branch, line 3437) and `tgw_q` (no GPR write
  in the cycle after an MSR change) are sound by reading. The bench barely runs either. A directed block would close
  this: mtmsr turning EE on with `ext_int` high or DEC pending, and mtmsr setting TGPR followed at once by writes to
  r0-r3.
- Eviction stress against a reference: `full61.sh`'s ev / iev runs had no same-bench reference, because v58 ran them on
  tb58. I ran v58r with tb59 under the same arguments. Cycle counts equal v61's on all 16 + 16 seeds (`cpu-review/ev/`).
- tb59k in real mode is not part of `full61.sh`. I ran it on v61 and v58r, 8 seeds × ROTF 0 and 1. All pass, with
  cycle counts equal.
- Already known and planned (not findings against v59-v61, listed so the coverage is clear): no misaligned accesses
  (the bench never makes one, and a word access with EA[30:31] != 0 is aligned as if 0: `alsel6`, line 2291; group F).
  mfspr of a BAT is a program exception (`sprx` / `sprd`, lines 128 and 892-894; tb59.cpp:178 "the BATs write-only"),
  where today's core returns the value (group D). Privilege checks other than dcbi's are absent in both cores
  (`ppc_core.sv:75`). mtspr DMISS / IMISS is accepted by both cores, though the manual calls them read-only.

## Checked and found correct

Each change v58 -> v61, judged equal to the form it replaced in every case, not only the cases the bench reaches:

- **BTB take joined last, four copies (v59 / v61), lines 448-463.** `fr_go` implies `fr_q`, so `bt_g` is 0 whenever
  `fr_go` or `flush` decides, and every quarter of `pc_n` equals v58's choice.
- **Flat d.we / d.imm (v59, v61), lines 706-760.** Shown by a test: `cpu-review/dec/` extracts both decode blocks and
  checks every op (64) × every XO pattern (1,024) × f2_xf × MSR[PR], with the other bits random, 64 draws each. That is
  16,777,216 words per ROTF value, with no difference at ROTF 0 or 1, for d.we, d.imm and the value that reaches `d2`.
- **M1's value in three registers (v59 / v60).** `m1_rf | m1_rr | {26'd0, m1_cz}` equals v58's `ex_res` term by term
  at both ROTF values, and these registers have no other writers.
- **One-hot state `sh_q` (v59), lines 3086-3138.** I checked every state's next-state term against the case, including
  S_RDC's priority (ist, !pvok, alignment, eviction with and without the fill, fix, fill), S_FB / S_CO / S_EC's wait
  terms and both entries into S_EI. All 25 match. `st_q` has no reader outside VERILATOR.
- **Store-log merge chosen in S_FM1 (v59).** It takes the latest store first per byte, as v58's loop does. No store
  leaves WB between S_FM1 and S_FM2, because the hold is down.
- **SPR read made in EX (form C, v59).** `wcm_x`'s set (SPRs 0-5, 8, 9, 12-15, 32, 33) is exactly the commit case's
  set. Priority is M1's writer, then M2's, then WB's leaving, then the register. Every SPR in `m1_spc`'s set changes
  only by a WB commit (taken over) or at an `exc_q` flush, which drops the reader. The check's `!flush` exclusion hides
  no live case: in a `redir_q` cycle, M1 holds the branch that raised it. `m1_kg` reads CR, XER, DEC and the hashes in
  M1, as v58 does.
- **HASH1 / HASH2 takeover (v59 fix, v60 form).** It is right both when the stages move (M1 -> M2 -> WB -> register,
  youngest first) and when they are held (no commit without `run_e`). `last_i_q` changes only at a flush. The v59
  behaviour change brings the rebuild into line with today's core, which waits in ID for the hash's inputs.
- **Micro-TLB entry by number (v60).** Equal to v58 given one entry per page (asserted with `$onehot0` every cycle). By
  reading, a duplicate cannot be made. The walk runs only after the replay's full-EA lookup misses, or for a store to an
  entry with `du_w = 0`. That store faults (protection, or C = 0 as the DTLB miss on store) unless the TLB changed
  without a flush, and every MMU write in translated code flushes. `lk_wok` is now read in M1 instead of at the lookup.
  The entries change only in S_TC, and M1's lookup is made again at S_RDB, or at a flush.
- **Page-valid inside `m2_hw` / `m2_okq` / `rl_hw` (v61).** Same values as v60. `rl_pv` and `rl_hw` load on the same
  edge.
- **Queue count without the flush (v60).** `issue = issue_d && !flush`, so `qn_d == qn_n` whenever there is no flush,
  and the flush clears the count at the register.
- **MSR[TGPR] copy for the write (v60).** MSR changes only at an `exc_q` edge. The uop in WB then writes no GPR, and no
  younger uop can reach WB in the next cycle.
- **GT from its own chain (v60).** Same sign handling as LT, with the operands swapped.
- **Interrupt register `ip_q` (v60).** It mirrors every writer of MSR[EE] (reset, exception entry, rfi, mtmsr), of
  `int_q` and of `dec_pend` (set, then clear on taking, in the same order as the real code). `irq_take` implies
  `m2_fault`.
- **Hold copies (v60), compare register's enable (v61), WB's four words with the state's choice last (v61).** Equal by
  construction. `ex_live = ex_v && !flush`, `crl_q` has no other writer, and S_RDB and S_FW cannot both be set.
- **Cycles.** v61 matches v58r (v58 with v59's SPR fixes only): tb59 52/52 and tb59k 52/52 have identical cycle counts
  (logs), as do bt and real (logs), ev and iev (my runs) and tb59k in real mode (my runs).
- **Timing claims.** `crl_we` is from registers only. The M2 hit is a register, and `m2_bad` is a function of
  registers. `ip_q` is a register. The flush on the count is a synchronous clear. The one claim that no longer holds is
  B2's "registers on both sides" (finding 2).
- **Against today's core and the manual, spot-checked (unchanged since v58):** srawi's CA (asserted every cycle against
  the arithmetic shift, line 1790), mullwo's OV (all-ones / all-zeros of product bits 63-31, asserted, line 2652), the
  segment key Kp / Ks by MSR[PR], BAT Vs / Vp, the format of SRR1 for a TLB miss (CR0, KEY, I, WAY, S/L) and of DSISR
  for a DSI. All agree with today's core.
