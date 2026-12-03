// SPDX-License-Identifier: GPL-3.0-or-later
//
// Sega Model 3 core for MiSTer FPGA
// Copyright (C) 2026 alphanu1
//
// This program is free software: you can redistribute it and/or modify it
// under the terms of the GNU General Public License as published by the Free
// Software Foundation, either version 3 of the License, or (at your option)
// any later version. See LICENSE for the full text.
//
// ---------------------------------------------------------------------------
//
// The rebuilt CPU's FP issue (cpu-func), beside the integer pipeline (ipipe). An FP instruction is a uop of the integer
// pipeline (uop_t's fp, fk, fsg, fdw, p4): it is issued, faults, is flushed and retires there, in order. What lives here:
// the FPR file, the FPSCR, the operands, the units (cf_fpu_units: the double unit, the single unit, frsqrte's estimate,
// the conversion port, the divider; ppc_fpu_misc for the moves, fsel, the compares and mffs; ppc_fpu_fpscr for the
// FPSCR instructions; ppc_fpu_ldst for lfs / stfs), and a queue of the FP results in program order.
//
// The result queue. Every FP uop that writes an FPR or the FPSCR (arithmetic, the moves, fsel, the compares, mffs, the
// FPSCR instructions, the loads) takes an entry as it is issued (RR into EX), in program order. An entry is done when its
// value is there (a unit's result, tagged with the entry's number; the small unit's in EX; a load's word as it retires),
// committed when its uop leaves WB without a fault, and dropped (killed) by a flush before that. The head writes the FPR
// file and applies its flags to the FPSCR once done and committed (or frees it, killed): one a cycle, in program order,
// so the FPSCR changes in program order and nothing a flush drops is ever written. A unit op is sent to its unit from
// EX's registers as it leaves EX (or, if its unit cannot take it then, from a hold register beside EX, in order), so an
// op may be in a unit before it is committed; a killed op's result still comes back and is dropped at the head, so an
// entry is not used again before its result is in.
//
// RR's hazard (fz, from the scoreboard and the queue): an FPR read or written by a pending write (pend: an entry not yet
// written, not killed) waits, unless the head writes it this cycle (the write is forwarded into the operand registers); a
// writer waits for a free entry; the FPSCR's readers and writers (mffs, mtfsf, mtfsfi, mtfsb0, mtfsb1, mcrfs, the moves
// and fsel with Rc = 1) wait until the queue is empty, and no FP uop issues while an FPSCR writer is in the queue; a unit
// op waits while the hold register is taken or EX's unit op is not being sent; an arithmetic op with Rc = 1 serializes
// (nothing at all issues while it is in flight: its CR1 is written as it retires, after its result: fpw_rdy).
//
// Not built: FE0 / FE1 other than 00 (today's core makes them precise; all three games run with 00: R30); the FP store
// slot (a store takes its data from the FPR file or the head's write as it issues).

module cf_fpx
  import ipk::*, ppc_fpu_pkg::*;
#(
  parameter int QN = 8      // the result queue's entries (a power of two)
) (
  input  logic        clk, rst,
  // RR: the queue head and its issue (into EX at this edge, not taken back)
  input  uop_t        h,
  output logic        fz,             // the head may not issue for an FP reason
  input  logic        iss,
  // EX: its uop; it leaves EX at this edge
  input  uop_t        ex,
  input  logic        ex_v, ex_go,
  output logic [31:0] ex_sd,          // an FP store's word
  output logic [3:0]  ex_crv,         // a compare's, mcrfs's, or an Rc = 1 move's / FPSCR instruction's CR field
  // flushes: EX's uop dropped (a redirect); every uop not yet retired dropped (an exception's flush)
  input  logic        kill_ex, kill_all,
  // WB: a uop leaves WB, retiring, with its word (an FP load's)
  input  logic        wb_go,
  input  uop_t        wb,
  input  logic [31:0] wb_w,
  output logic        fpw_rdy,        // WB's arithmetic op with Rc = 1 has its result in and is the queue's head
  output logic [3:0]  fpw_cr1,
  // the trace
  output logic        fw_en,
  output logic [4:0]  fw_idx,
  output logic [63:0] fw_val,
  output logic [31:0] fpscr_o,
  output logic        fp_idle
);
  localparam int QB = $clog2(QN);

  // ------------------------------------------------------------ a uop's FP kinds (fk: [5:4] the class, [3:0] its op)
  //   0 the multiply-add unit (fma_op_t), 1 the divider (div_op_t), 2 the small unit (misc_op_t), 3 an FPSCR instruction
  //   (fs_op_t); loads and stores are ld / st with fp
  function automatic logic k_unit(input uop_t u); k_unit = u.fp && !u.ld && !u.st && !u.fk[5]; endfunction
  function automatic logic k_fpr(input uop_t u);     // writes an FPR
    k_fpr = u.fp && !u.st && (u.ld || u.fk[5:4] != 2'd3) && !(u.fk[5:4] == 2'd2 && (u.fk[2:0] == 3'(MSC_FCMPU) || u.fk[2:0] == 3'(MSC_FCMPO)));
  endfunction
  // the FPSCR's readers and writers that wait for an empty queue
  function automatic logic k_fsy(input uop_t u);
    k_fsy = u.fp && !u.ld && !u.st && (u.fk[5:4] == 2'd3 || (u.fk[5:4] == 2'd2 && (u.fk[2:0] == 3'(MSC_MFFS) || u.frc)));
  endfunction
  function automatic logic k_fsw(input uop_t u); k_fsw = u.fp && !u.ld && !u.st && u.fk[5:4] == 2'd3; endfunction   // writes the FPSCR itself
  function automatic logic k_rca(input uop_t u); k_rca = u.fp && !u.ld && !u.st && u.frc && !u.fk[5]; endfunction  // arithmetic, Rc = 1
  // the FPRs an op reads: A, B, C (a store: frS in A)
  function automatic logic [2:0] k_rd(input uop_t u);
    logic [3:0] o; o = u.fk[3:0];
    if (!u.fp || u.ld) k_rd = 3'b000;
    else if (u.st) k_rd = 3'b100;
    else case (u.fk[5:4])
      2'd0: case (fma_op_t'(o))
              FMA_ADD, FMA_SUB: k_rd = 3'b110;
              FMA_MUL:          k_rd = 3'b101;
              FMA_MADD, FMA_MSUB, FMA_NMADD, FMA_NMSUB: k_rd = 3'b111;
              default:          k_rd = 3'b010;      // frsp, fctiw, fctiwz, frsqrte
            endcase
      2'd1: k_rd = o[1:0] == 2'(DIV_DIV) ? 3'b110 : 3'b010;
      2'd2: case (misc_op_t'(o[2:0]))
              MSC_FCMPU, MSC_FCMPO: k_rd = 3'b110;
              MSC_FSEL:             k_rd = 3'b111;
              MSC_MFFS:             k_rd = 3'b000;
              default:              k_rd = 3'b010;
            endcase
      default: k_rd = fs_op_t'(o[2:0]) == FS_MTFSF ? 3'b010 : 3'b000;
    endcase
  endfunction
  function automatic logic [4:0] f_c(input uop_t u); f_c = u.imm[10:6]; endfunction   // frC
  function automatic logic [4:0] f_a(input uop_t u); f_a = u.st ? u.rd : u.ra; endfunction

  // ------------------------------------------------------------ the FPSCR, the FPR file
  logic [31:0] fpscr_q;
  logic [31:0] pend;                     // an entry not yet written writes this FPR
  logic        fq_w;                     // the head writes this cycle
  logic [4:0]  fq_wa;
  logic [63:0] fq_wd;
  logic        fq_wf;                    // ... an FPR
  logic [63:0] rf_qa, rf_qb, rf_qc;
  logic        rf_na, rf_nb, rf_nc;
  // the result queue's state (declared here: RR's read and the pending test below use it)
  logic [QN-1:0]       q_v, q_k, q_c, q_d, q_wf, q_fs;      // taken, killed, committed, done, writes an FPR, applies to the FPSCR
  logic [QN-1:0]       q_dir;                               // the FPSCR value is the entry's own (an FPSCR instruction)
  logic [QN-1:0][4:0]  q_rd;
  // (A1, area) The entries' values and flags are in MLABs, not registers: one memory a writer, because the three
  // writers can each write in one cycle (a unit's result by its tag, EX's small-unit value, a load's word as it
  // retires, its two halves at two steps). Which memory holds an entry's value is known as the entry is taken (a load,
  // q_ld; the small unit or an FPSCR instruction, q_sm; else a unit), so the head reads all three and chooses. An entry
  // is read only once it is done, at least a cycle after its write.
  localparam int FLW = $bits(fpu_flags_t);
  logic [QN-1:0]       q_sm;
  (* ramstyle = "MLAB, no_rw_check" *) logic [FLW+63:0] qm_u [QN];      // a unit's result and flags
  (* ramstyle = "MLAB, no_rw_check" *) logic [FLW+63:0] qm_e [QN];      // the small unit's, an FPSCR instruction's
  (* ramstyle = "MLAB, no_rw_check" *) logic [31:0]     qm_lh [QN];     // a load's high word
  (* ramstyle = "MLAB, no_rw_check" *) logic [31:0]     qm_ll [QN];     // a load's low word
  logic [QB:0]         q_a, q_cm, q_h;                      // the next to take, the next to commit, the head (a wrap bit each)
  wire  [QB-1:0]       qa_i = q_a[QB-1:0], qc_i = q_cm[QB-1:0], qh_i = q_h[QB-1:0];
  ppc_fpregfile u_frf (.clk, .ra(f_a(h)), .rb(h.rb), .rc(f_c(h)), .qa(rf_qa), .qb(rf_qb), .qc(rf_qc), .na(rf_na), .nb(rf_nb), .nc(rf_nc),
                       .we(fq_w && fq_wf), .wa(fq_wa), .wd(fq_wd), .wn(!fq_sv));
  // the head's write this cycle forwarded into RR's read
`ifdef FBY_BREAK
  wire         byp_a = 1'b0,      // (planted: the head's write not forwarded into port A)
`else
  wire         byp_a = fq_w && fq_wf && fq_wa == f_a(h),
`endif byp_b = fq_w && fq_wf && fq_wa == h.rb, byp_c = fq_w && fq_wf && fq_wa == f_c(h);
  // (UFWD) a unit's result forwarded into RR's read the cycle it comes out, when its entry is the only live writer of the
  // register (any other pending writer keeps the reader waiting): the reader goes a cycle before the head writes the
  // FPR. Its entry stays and the head writes it in order as before (section 10)
  localparam bit UFWD = 1'b1;
  logic          o_v;
  logic [4:0]    o_tag;
  logic [63:0]   o_res;
  fpu_flags_t    o_fl;
  wire  [QB-1:0] o_e  = o_tag[QB-1:0];
  wire           o_fw = UFWD && o_v && q_v[o_e] && !q_k[o_e] && q_wf[o_e] && o_fl.wr;
  wire           fw_a = o_fw && q_rd[o_e] == f_a(h), fw_b = o_fw && q_rd[o_e] == h.rb, fw_c = o_fw && q_rd[o_e] == f_c(h);
  // (A3, area) "the value is a single" (fpu_sgl_val) is made once a value where it enters (the head's write, which the
  // FPR file keeps beside the word as it always has; a unit's result), chosen with the operand and kept beside it in
  // EX's registers and the hold register: the route test reads the three bits, not three 64-bit operands again
  function automatic logic fast_n(input fma_op_t op, input logic single, input logic ra, rb, rc);      // fpu_fast_route from the bits
    case (op)
      FMA_RSQRTE:                               fast_n = 1'b1;
      FMA_ADD, FMA_SUB:                         fast_n = single & ra & rb;
      FMA_MUL:                                  fast_n = single & ra & rc;
      FMA_MADD, FMA_MSUB, FMA_NMADD, FMA_NMSUB: fast_n = single & ra & rb & rc;
      default:                                  fast_n = 1'b0;
    endcase
  endfunction
  wire         fq_sv = fpu_sgl_val(fq_wd), o_sv = fpu_sgl_val(o_res);
`ifdef ASV_BREAK
  wire         rr_sa = byp_a ? fq_sv : !rf_na,      // (planted: a forwarded unit result's bit not taken for frA)
`elsif ASV3_BREAK
  wire         rr_sa = 1'b1,                        // (planted: frA always taken for a single)
`elsif ASV2_BREAK
  wire         rr_sa = !rf_na,                      // (planted: frA's bit always the FPR file's, neither forward taken)
`else
  wire         rr_sa = fw_a ? o_sv : byp_a ? fq_sv : !rf_na,
`endif rr_sb = fw_b ? o_sv : byp_b ? fq_sv : !rf_nb, rr_sc = fw_c ? o_sv : byp_c ? fq_sv : !rf_nc;
  logic        fa_s, fb_s, fc_s, hq_sa, hq_sb, hq_sc;
  wire  [63:0] rr_a = fw_a ? o_res : byp_a ? fq_wd : rf_qa, rr_b = fw_b ? o_res : byp_b ? fq_wd : rf_qb, rr_c = fw_c ? o_res : byp_c ? fq_wd : rf_qc;
  // (WAW off) An FPR is pending while a live entry (taken, not killed, not written by the head this cycle) writes it: read
  // from the queue itself, so a second write of an FPR does not wait for the first (the head writes in program order, so
  // the younger lands last). v1 kept one bit an FPR, cleared by the head's write, and made a writer wait behind a pending
  // write of its FPR (WAW): 252,000 held clocks in 4.2 million on Daytona 2 (R-entry).
  logic [QN-1:0] q_ld;
  function automatic logic pq(input logic [4:0] r);
    pq = 1'b0;
    for (int k = 0; k < QN; k++)
      if (q_v[k] && !q_k[k] && q_wf[k] && q_rd[k] == r && !(fq_w && QB'(k) == qh_i) && !(o_fw && QB'(k) == o_e)
`ifdef FPD_BREAK
          && !q_ld[k]      // (planted: a load's FPR not pending)
`endif
         ) pq = 1'b1;
  endfunction
  // (A2, area) made for the three FPRs RR's head reads (eight 5-bit compares each), not for all 32 and then chosen
`ifdef APD_BREAK
  wire         pd_a = pq(f_a(h)), pd_b = pq(h.rb), pd_c = pq(h.rb);      // (planted: frC's pending test made for frB)
`else
  wire         pd_a = pq(f_a(h)), pd_b = pq(h.rb), pd_c = pq(f_c(h));
`endif

  // ------------------------------------------------------------ the result queue
  wire [QB-1:0]        qc_t = (q_v[qc_i] && q_k[qc_i]) ? qc_i + 1'b1 : qc_i;      // the entry the next commit is for
  wire                 q_full = (q_a[QB-1:0] == q_h[QB-1:0]) && (q_a[QB] != q_h[QB]);
  wire                 q_empty = q_a == q_h;
  logic [QN-1:0]       q_unit;                              // a unit's result is owed to the entry (it was sent)
  logic                fsw_on;                              // an FPSCR writer has an entry not yet written
  logic                rca_on;                              // an arithmetic op with Rc = 1 is in flight (from its issue to its retirement)

  // the head's write: the FPR and the FPSCR's flags
  fpu_flags_t  fq_fl;
  logic [31:0] fs_flg;
  logic [3:0]  fs_flg_cr1;
  wire [FLW+63:0] qh_u = qm_u[qh_i], qh_e = qm_e[qh_i];
  wire [31:0]     qh_lh = qm_lh[qh_i], qh_ll = qm_ll[qh_i];
  assign fq_fl = fpu_flags_t'(q_sm[qh_i] ? qh_e[FLW+63:64] : qh_u[FLW+63:64]);
  ppc_fpu_fpscr u_fsf (.op(FS_FLAGS), .fpscr_in(fpscr_q), .flags(fq_fl), .fm(8'd0), .frb_lo(32'd0), .fld(3'd0), .imm(4'd0), .bitn(5'd0),
                       .fpscr_out(fs_flg), .cr1(fs_flg_cr1), .crf());
  assign fq_w  = q_v[qh_i] && q_d[qh_i] && q_c[qh_i] && !q_k[qh_i];
  assign fq_wf = q_wf[qh_i] && (q_fs[qh_i] ? fq_fl.wr : 1'b1);
  assign fq_wa = q_rd[qh_i];
  assign fq_wd = q_ld[qh_i] ? {qh_lh, qh_ll} : q_sm[qh_i] ? qh_e[63:0] : qh_u[63:0];

  // ------------------------------------------------------------ EX's operands and the units
  logic [63:0] fa_q, fb_q, fc_q;
  logic [QB-1:0] ex_tag;                 // EX's uop's entry
  logic          ex_sent;                // EX's uop went to the double unit from RR (below)
  // the hold register: a unit op that left EX before its unit could take it
  logic          hq_v, hq_dv, hq_sg;
  logic [3:0]    hq_op;
  logic [63:0]   hq_a, hq_b, hq_c;
  logic [QB-1:0] hq_tag;
  logic          ok_fast, ok_cvt, ok_dbl, d_busy, d_inj;
  logic          divblk, inj_d, f_last;  // f_* ops blocked by a divide; d_inj_req a cycle ago; an f_* op went in last cycle
  // the op to send: the hold register's, else EX's as it leaves
  wire           ex_unit = ex_v && k_unit(ex);
  wire           ex_upend = ex_unit && !ex_sent;      // EX holds a unit op not yet sent
  wire           s_v  = hq_v || (ex_upend && ex_go);
  wire           s_dv = hq_v ? hq_dv : ex.fk[4];
  wire           s_sg = hq_v ? hq_sg : ex.fsg;
  wire  [3:0]    s_op = hq_v ? hq_op : ex.fk[3:0];
  wire  [63:0]   s_a  = hq_v ? hq_a : fa_q, s_b = hq_v ? hq_b : fb_q, s_c = hq_v ? hq_c : fc_q;
  wire [QB-1:0]  s_tag = hq_v ? hq_tag : ex_tag;
  wire           s_cvt = !s_dv && (fma_op_t'(s_op) == FMA_CTIW || fma_op_t'(s_op) == FMA_CTIWZ || (fma_op_t'(s_op) == FMA_RSP && !fpscr_q[5]));
  wire           s_fast = !s_dv && !s_cvt && fast_n(fma_op_t'(s_op), s_sg, hq_v ? hq_sa : fa_s, hq_v ? hq_sb : fb_s, hq_v ? hq_sc : fc_s);
  wire           s_ok = s_dv ? (!d_busy && !divblk && !f_last) : (!divblk && (s_fast ? ok_fast : s_cvt ? ok_cvt : ok_dbl));
  wire           s_go = s_v && s_ok;
  wire           f_go = s_go && !s_dv, dv_go = s_go && s_dv;
  // A double-unit op goes from RR, in its issue cycle, when nothing older waits to go (no held op, no unsent op in EX): the
  // unit's operand register loads at the edge EX's registers do, so its result comes 12 cycles after the op's EX cycle, as
  // today's core has it (cf_fpu_units' 13 counts from its own register). Its operands are RR's choice (rr_*). Otherwise it
  // goes from EX or the hold register a cycle or more later.
  wire           rr_cvt = fma_op_t'(h.fk[3:0]) == FMA_CTIW || fma_op_t'(h.fk[3:0]) == FMA_CTIWZ || (fma_op_t'(h.fk[3:0]) == FMA_RSP && !fpscr_q[5]);
  wire           rr_dbl = h.fp && !h.ld && !h.st && !h.cont && h.fk[5:4] == 2'd0 && !rr_cvt && !fast_n(fma_op_t'(h.fk[3:0]), h.fsg, rr_sa, rr_sb, rr_sc);
`ifdef FRO_BREAK
  wire           rr_go  = iss && rr_dbl && !hq_v && ok_dbl && !divblk;      // (planted: sent from RR ahead of an older op not yet sent)
`else
  // (URS) a single-unit op goes from RR the same way (its result a cycle sooner, as the double's): section 10
  localparam bit URS = 1'b1;
  wire           rr_sgl = URS && h.fp && !h.ld && !h.st && !h.cont && h.fk[5:4] == 2'd0 && !rr_cvt && fast_n(fma_op_t'(h.fk[3:0]), h.fsg, rr_sa, rr_sb, rr_sc);
  wire           rr_go  = iss && ((rr_dbl && ok_dbl) || (rr_sgl && ok_fast)) && !hq_v && !ex_upend && !divblk;
`endif
  wire           u_v    = f_go || rr_go;
  logic          o_div;
  cf_fpu_units #(.TAGW(5)) u_units (
    .clk, .rst,
    .f_valid(u_v), .f_op(fma_op_t'(rr_go ? h.fk[3:0] : s_op)), .f_single(rr_go ? h.fsg : s_sg), .f_fast(rr_go ? rr_sgl : s_fast), .f_ctl(fpscr_q[7:0]),
    .f_a(rr_go ? rr_a : s_a), .f_b(rr_go ? rr_b : s_b), .f_c(rr_go ? rr_c : s_c), .f_ad(rr_go ? rr_a : s_a), .f_bd(rr_go ? rr_b : s_b), .f_cd(rr_go ? rr_c : s_c), .f_tag(5'(rr_go ? qa_i : s_tag)),
    .f_fast_ok(ok_fast), .f_cvt(!rr_go && s_cvt), .f_cvt_ok(ok_cvt), .f_dbl_ok(ok_dbl),
    .d_start(dv_go), .d_op(div_op_t'(s_op[1:0])), .d_single(s_sg), .d_ctl(fpscr_q[7:0]), .d_a(s_a), .d_b(s_b), .d_tag(5'(s_tag)),
    .d_busy, .d_inj_req(d_inj),
    .out_valid(o_v), .out_tag(o_tag), .out_div(o_div), .out_res(o_res), .out_flags(o_fl));

  // the small unit and the FPSCR instructions, in EX from its operand registers
  logic [63:0] ms_res;
  logic [3:0]  ms_cr, ms_crc;
  fpu_flags_t  ms_fl, ms_flc;
  ppc_fpu_misc #(.PIPE(1'b0)) u_misc (.clk, .op(misc_op_t'(ex.fk[2:0])), .ctl(fpscr_q[7:0]), .a(fa_q), .b(fb_q), .c(fc_q), .fpscr(fpscr_q),
                                      .res(ms_res), .cr(ms_cr), .flags(ms_fl), .cr_c(ms_crc), .flags_c(ms_flc));
  logic [31:0] fs_new;
  logic [3:0]  fs_cr1, fs_crf;
  // the word's fields as the decode carries them: mtfsf's FM (bits 24:17) in bo[3:0] and bi[4:1]; mtfsfi's crfD and mcrfs's
  // in crf (bits 25:23), mcrfs's crfS in bi[4:2] (bits 20:18); mtfsfi's IMM in imm[15:12]; mtfsb0 / mtfsb1's crbD in rd
  ppc_fpu_fpscr u_fs (.op(fs_op_t'(ex.fk[2:0])), .fpscr_in(fpscr_q), .flags('0), .fm({ex.bo[3:0], ex.bi[4:1]}), .frb_lo(fb_q[31:0]),
                      .fld(ex.fk[2:0] == 3'(FS_MCRFS) ? ex.bi[4:2] : ex.bo[4:2]), .imm(ex.imm[15:12]), .bitn(ex.rd), .fpscr_out(fs_new), .cr1(fs_cr1), .crf(fs_crf));
  // what EX's uop writes into the CR field it names: a compare's LT GT EQ UN; mcrfs's field; an Rc = 1 move's or FPSCR
  // instruction's CR1 (FPSCR[0:3] after it: a move does not change the FPSCR, and the queue is empty)
  wire ex_cmp = ex.fk[5:4] == 2'd2 && (ex.fk[2:0] == 3'(MSC_FCMPU) || ex.fk[2:0] == 3'(MSC_FCMPO));
`ifdef FCR_BREAK
  wire [3:0] ms_crx = {ms_crc[2], ms_crc[3], ms_crc[1:0]};      // (planted: a compare's LT and GT swapped)
`else
  wire [3:0] ms_crx = ms_crc;
`endif
  assign ex_crv = ex_cmp ? ms_crx : ex.fk[5:4] == 2'd3 ? (ex.fk[2:0] == 3'(FS_MCRFS) ? fs_crf : fs_cr1) : fpscr_q[31:28];
  // stores: frS's word for this step (stfd: the high word, then the low; stfs: converted; stfiwx: the low word)
  logic [31:0] stfs_w;
  ppc_fpu_ldst #(.PIPE(1'b0)) u_stfs (.clk, .lfs_word(32'd0), .lfs_dbl(), .stfs_dbl(fa_q), .stfs_en(1'b1), .stfs_word(stfs_w));
`ifdef FST_BREAK
  assign ex_sd = ex.fsg ? stfs_w : (ex.fdw && ex.p4) ? fa_q[63:32] : fa_q[31:0];      // (planted: stfd's words swapped)
`else
  assign ex_sd = ex.fsg ? stfs_w : (ex.fdw && !ex.p4) ? fa_q[63:32] : fa_q[31:0];
`endif
  // loads: lfs's word made a double as it retires
  logic [63:0] lfs_d;
  ppc_fpu_ldst #(.PIPE(1'b0)) u_lfs (.clk, .lfs_word(wb_w), .lfs_dbl(lfs_d), .stfs_dbl(64'd0), .stfs_en(1'b1), .stfs_word());

  // ------------------------------------------------------------ RR's hazard
  wire [2:0] rdm = k_rd(h);
  wire h_wr  = h.fp && !h.st && !h.cont;
  wire h_unit = k_unit(h);
  always_comb begin
    fz = 1'b0;
    if (rca_on) fz = 1'b1;                                           // an Rc = 1 arithmetic op serializes everything
    else if (h.fp && !h.cont) begin
      if ((rdm[2] && pd_a) || (rdm[1] && pd_b) || (rdm[0] && pd_c)) fz = 1'b1;
      if (h_wr && q_full) fz = 1'b1;
`ifndef FSW_BREAK
      if (fsw_on) fz = 1'b1;      // (FSW_BREAK planted: FP ops issued behind an FPSCR writer)
`endif
      if (k_fsy(h) && !q_empty) fz = 1'b1;
      if (h_unit && (hq_v || (ex_upend && !(ex_go && !hq_v && s_ok)))) fz = 1'b1;
    end
    else if (h.fp && h.st) begin                                     // a store's later step reads frS again
      if (pd_a) fz = 1'b1;
    end
  end

`ifdef PROF
  // (profile) fz's reason, one a cycle (the first that holds): 1 the Rc = 1 serializer, 2 a read of a pending FPR whose
  // value is done (the commit waited for), 3-6 a read of a pending FPR not done, by its producer (3 an FP load, 4 the
  // double unit, 5 the single unit / conversion port / divider, 6 the small unit or an FPSCR op), 7 the same but the reader
  // is a store (frS), 8 a full queue, 9 an FPSCR writer in flight, 10 an FPSCR reader / writer waiting for the empty
  // queue, 11 the unit's slot busy, 12 a store's later step, 0 none
  logic [3:0] fzr;
  logic [QN-1:0] q_db;
  always_ff @(posedge clk) if (iss && h_wr) q_db[qa_i] <= rr_dbl;
  function automatic logic [3:0] pk(input logic [4:0] r);      // the youngest live writer of r not done: its kind
    pk = 4'd0;
    for (int k = 0; k < QN; k++)
      if (q_v[k] && !q_k[k] && q_wf[k] && q_rd[k] == r && !(fq_w && QB'(k) == qh_i) && !(o_fw && QB'(k) == o_e))
        pk = q_d[k] ? 4'd2 : q_ld[k] ? 4'd3 : q_db[k] ? 4'd4 : q_unit[k] ? 4'd5 : 4'd6;
  endfunction
  always_comb begin
    logic [3:0] ka, kb, kc, kw;
    ka = (rdm[2] && pd_a) ? pk(f_a(h)) : 4'd0; kb = (rdm[1] && pd_b) ? pk(h.rb) : 4'd0;
    kc = (rdm[0] && pd_c) ? pk(f_c(h)) : 4'd0;
    kw = (ka > 4'd2) ? ka : (kb > 4'd2) ? kb : (kc > 4'd2) ? kc : (ka | kb | kc) != 4'd0 ? 4'd2 : 4'd0;
    fzr = 4'd0;
    if (rca_on) fzr = 4'd1;
    else if (h.fp && !h.cont) begin
      if (kw != 4'd0) fzr = (h.st && kw > 4'd2) ? 4'd7 : kw;
      else if (h_wr && q_full) fzr = 4'd8;
      else if (fsw_on) fzr = 4'd9;
      else if (k_fsy(h) && !q_empty) fzr = 4'd10;
      else if (h_unit && (hq_v || (ex_upend && !(ex_go && !hq_v && s_ok)))) fzr = 4'd11;
    end
    else if (h.fp && h.st && pd_a) fzr = 4'd12;
  end
`endif
  // ------------------------------------------------------------ the queue, the hold register, the FPSCR
  wire [QB-1:0] qa_p = qa_i - QB'(1);
  wire          h_rca = k_rca(h);
  always_ff @(posedge clk) begin
    if (rst) begin
      q_a <= '0; q_cm <= '0; q_h <= '0; q_v <= '0; q_unit <= '0; pend <= '0; hq_v <= 1'b0; fpscr_q <= 32'd0; fsw_on <= 1'b0; rca_on <= 1'b0;
      divblk <= 1'b0; inj_d <= 1'b0; f_last <= 1'b0; ex_sent <= 1'b0;
    end else begin
      // the divider's block: from a divide's start to the cycle after its hand-over (d_inj_req falling)
      inj_d <= d_inj; f_last <= u_v;
      if (dv_go) divblk <= 1'b1; else if (divblk && !d_busy && !d_inj && !inj_d) divblk <= 1'b0;
      // issue: the head takes an entry (the first step of its instruction); its operands into EX's registers
      if (iss) begin
        fa_q <= rr_a; fb_q <= rr_b; fc_q <= rr_c; fa_s <= rr_sa; fb_s <= rr_sb; fc_s <= rr_sc;
        if (h_wr) begin
          q_v[qa_i] <= 1'b1; q_k[qa_i] <= 1'b0; q_c[qa_i] <= 1'b0; q_d[qa_i] <= 1'b0; q_rd[qa_i] <= h.rd;
          q_wf[qa_i] <= k_fpr(h); q_fs[qa_i] <= !h.ld; q_dir[qa_i] <= k_fsw(h); q_ld[qa_i] <= h.ld;
`ifdef AQS_BREAK
          q_sm[qa_i] <= 1'b0;      // (planted: the small unit's value read from the units' memory)
`else
          q_sm[qa_i] <= h.fk[5];
`endif
          ex_tag <= qa_i; q_a <= q_a + 1'b1;
          if (rr_go) q_unit[qa_i] <= 1'b1;
`ifdef FPD_BREAK
          if (k_fpr(h) && !h.ld) pend[h.rd] <= 1'b1;      // (planted: a load's FPR not pending)
`else
          if (k_fpr(h)) pend[h.rd] <= 1'b1;
`endif
          if (k_fsw(h)) fsw_on <= 1'b1;
          if (h_rca) rca_on <= 1'b1;
        end
      end
      // EX: the small unit's and the FPSCR instructions' values into their entries as the uop leaves EX
      if (ex_go && ex_v && ex.fp && !ex.ld && !ex.st && ex.fk[5]) begin
        q_d[ex_tag] <= 1'b1;
      end
      // the hold register: EX's unit op not sent as it leaves; sent from here in order
      if (hq_v && s_go) hq_v <= 1'b0;
      if (iss) ex_sent <= rr_go;
      if (ex_upend && ex_go && (hq_v || !s_ok)) begin
        hq_v <= 1'b1; hq_dv <= ex.fk[4]; hq_sg <= ex.fsg; hq_op <= ex.fk[3:0]; hq_a <= fa_q; hq_b <= fb_q; hq_c <= fc_q; hq_sa <= fa_s; hq_sb <= fb_s; hq_sc <= fc_s; hq_tag <= ex_tag;
      end
      // the units' results, by their entry's number
      if (o_v) q_d[o_tag[QB-1:0]] <= 1'b1;
      // retirement: the entry at the commit point (a load's high word first, its entry committed with the low word)
      if (q_cm != q_a && q_k[qc_i] && !(wb_go && wb.fp && !wb.st)) q_cm <= q_cm + 1'b1;      // the commit point passes a killed entry
      if (wb_go && wb.fp && !wb.st) begin
        if (!(wb.ld && wb.fdw && !wb.p4)) begin
          q_c[qc_t] <= 1'b1; q_cm <= q_cm + (qc_t == qc_i ? 1'b1 : 2'd2);
          if (wb.ld) q_d[qc_t] <= 1'b1;
          if (k_rca(wb)) rca_on <= 1'b0;
        end
      end
      // a unit's result is owed from the op's sending to its result
      if (s_go) q_unit[s_tag] <= 1'b1;
      if (o_v) q_unit[o_tag[QB-1:0]] <= 1'b0;
      // the head: written (done and committed) or freed (killed, and no unit result owed: an entry is not taken again
      // while a result may still come for it)
      if (q_v[qh_i] && ((q_d[qh_i] && q_c[qh_i] && !q_k[qh_i]) || (q_k[qh_i] && !q_unit[qh_i]))) begin
        q_v[qh_i] <= 1'b0; q_h <= q_h + 1'b1;
        if (!q_k[qh_i]) begin
          if (q_dir[qh_i]) fpscr_q <= qh_e[31:0];
          else if (q_fs[qh_i]) fpscr_q <= fs_flg;
        end
        if (q_wf[qh_i]) pend[q_rd[qh_i]] <= 1'b0;
        if (q_dir[qh_i]) fsw_on <= 1'b0;
      end
      // flushes: every entry not yet committed is killed (a held op not yet committed is dropped: nothing owed for it);
      // a redirect kills EX's uop's entry (the last one taken: nothing issues in a flush's cycle, so EX's uop was)
      // A killed entry stays until the head frees it (a unit's result may still come for it); the commit point moves past
      // every killed entry at once. A redirect's entry (EX's uop: never sent to a unit, its small-unit value not written) is
      // taken back instead.
      if (kill_all) begin
`ifndef FKA_BREAK
        for (int k = 0; k < QN; k++) if (q_v[k] && !q_c[k]) q_k[k] <= 1'b1;      // (FKA_BREAK planted: a flush kills nothing)
`endif
`ifndef FKL_BREAK
        q_cm <= q_a;      // (FKL_BREAK planted: the commit point not moved past the killed entries)
`endif
        if (hq_v && !q_c[hq_tag] && !s_go) hq_v <= 1'b0;
        rca_on <= 1'b0;
      end else if (kill_ex && ex_v && ex.fp && !ex.st && !ex.cont && ex_sent) begin      // (sent from RR: its result still comes)
        q_k[qa_p] <= 1'b1;
        if (k_rca(ex)) rca_on <= 1'b0;
      end
      else if (kill_ex && ex_v && ex.fp && !ex.st && !ex.cont) begin
        q_v[qa_p] <= 1'b0; q_a <= q_a - 1'b1;
        if (q_wf[qa_p]) pend[q_rd[qa_p]] <= 1'b0;
        if (q_dir[qa_p]) fsw_on <= 1'b0;
        if (k_rca(ex)) rca_on <= 1'b0;
      end
    end
  end
  // (A1) the entries' values: a unit's result by its tag; the small unit's value or an FPSCR instruction's new FPSCR
  // (its flags are not read) as the uop leaves EX; a load's words as they retire (lfd: the high word with its first step,
  // the low with its second; lfs: both halves of the converted double at once)
  wire l_w  = wb_go && wb.fp && !wb.st && wb.ld;
  wire l_h1 = wb.fdw && !wb.p4;                       // lfd's first step
  always_ff @(posedge clk) begin
    if (o_v) qm_u[o_tag[QB-1:0]] <= {o_fl, o_res};
    if (ex_go && ex_v && ex.fp && !ex.ld && !ex.st && ex.fk[5]) qm_e[ex_tag] <= ex.fk[4] ? {FLW'(0), 32'd0, fs_new} : {ms_fl, ms_res};
`ifdef AQL_BREAK
    if (l_w && l_h1)             qm_lh[qc_t] <= wb_w;      // (planted: lfs's high half not written)
`else
    if (l_w && (l_h1 || wb.fsg)) qm_lh[qc_t] <= wb.fsg ? lfs_d[63:32] : wb_w;
`endif
    if (l_w && !l_h1)            qm_ll[qc_t] <= wb.fsg ? lfs_d[31:0] : wb_w;
  end
  // synthesis translate_off
`ifndef ASV_BREAK
`ifndef ASV2_BREAK
`ifndef ASV3_BREAK
  // (simulation) A3's bits against the operands themselves, wherever a route is used
  always_ff @(posedge clk) begin
    if (!rst && iss && h.fp && !h.ld && !h.st && !h.cont && h.fk[5:4] == 2'd0 &&
        fast_n(fma_op_t'(h.fk[3:0]), h.fsg, rr_sa, rr_sb, rr_sc) != fpu_fast_route(fma_op_t'(h.fk[3:0]), h.fsg, rr_a, rr_b, rr_c))
      $fatal(1, "cf_fpx A3: RR's route from the bits differs from the operands'");
    if (!rst && s_v && !s_dv &&
        fast_n(fma_op_t'(s_op), s_sg, hq_v ? hq_sa : fa_s, hq_v ? hq_sb : fb_s, hq_v ? hq_sc : fc_s) != fpu_fast_route(fma_op_t'(s_op), s_sg, s_a, s_b, s_c))
      $fatal(1, "cf_fpx A3: the sender's route from the bits differs from the operands'");
  end
`endif
`endif
`endif
  // synthesis translate_on
  // WB's Rc = 1 arithmetic op: its entry is the head and done; CR1 is FPSCR[0:3] after it
  assign fpw_rdy = q_v[qc_t] && qc_t == qh_i && q_d[qc_t];
  assign fpw_cr1 = fs_flg_cr1;
  assign fw_en = fq_w && fq_wf; assign fw_idx = fq_wa; assign fw_val = fq_wd; assign fpscr_o = fpscr_q;
  assign fp_idle = q_empty && !hq_v;
`ifdef FPDBG2
  always_ff @(posedge clk) begin
    if (ex_v && ex_go && {ex.pc, 2'b00} == `FPDBG2) $display("FX EX pc %08X a %016X b %016X c %016X fk %h", {ex.pc,2'b00}, fa_q, fb_q, fc_q, ex.fk);
    if (u_v) $display("FX go rr %b op %0d tag %0d a %016X b %016X c %016X", rr_go, rr_go ? h.fk[3:0] : s_op, rr_go ? qa_i : s_tag, rr_go ? rr_a : s_a, rr_go ? rr_b : s_b, rr_go ? rr_c : s_c);
    if (o_v) $display("FX res tag %0d %016X", o_tag, o_res);
    if (fq_w) $display("FX write f%0d %016X wf %b", fq_wa, fq_wd, fq_wf);
    if (iss && h.fp) $display("FX iss pc %08X entry %0d", {h.pc,2'b00}, qa_i);
  end
`endif
`ifdef FPDBG
  int dbc = 0;
  always_ff @(posedge clk) begin dbc <= dbc + 1;
    if (iss || wb_go && wb.fp || (dbc % 200 == 0 && dbc < 3000)) $display("X %0d iss %b h %08X fp %b fk %h | a %0d h %0d cm %0d v %b d %b c %b k %b u %b pend %08X fsw %b rca %b hq %b fz %b wb_go %b wbfp %b", dbc, iss, {h.pc,2'b00}, h.fp, h.fk,
      q_a, q_h, q_cm, q_v, q_d, q_c, q_k, q_unit, pend, fsw_on, rca_on, hq_v, fz, wb_go, wb.fp);
  end
`endif
endmodule
