# cpu-func: the rebuilt 603e running real code (function track)

Base: `sm3-builds/cpu-rebuild/proto/ipipe89c` (v89c, the closure track's base on 2026-12-02), copied to `rtl/ipipe_v89c.sv`
(untouched, for the diff) and `rtl/ipipe.sv` (mine). The FP units are copied from `cpu-rebuild/proto/fpas` (the
seven-stage single unit ppc_fpu_sfn5) and `cpu-rebuild/proto/dfpre` (the double unit as multi-clock paths with the
pre-count, ppc_fpu_fma MC + PRE, inside dfpre's ppc_fpu_fast). Nothing in `cpu-rebuild/` is edited. Nothing on the board,
nothing committed.

## Handover (kept current)

**2026-12-02, start.** Read the plan below first. Nothing built yet.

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
