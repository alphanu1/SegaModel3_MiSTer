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
// The rebuilt CPU's FP issue (cpu-func), beside the integer pipeline (ipipe), on today's core's method (b1; NOTES 21).
// An FP instruction is a uop of the integer pipeline (uop_t's fp, fk, fsg, fdw, p4): it is issued, faults, is flushed
// and retires there, in order. What lives here: the FPR file, the FPSCR, the operands, the units (cf_fpu_units; the
// small unit ppc_fpu_misc; ppc_fpu_fpscr; ppc_fpu_ldst).
//
// Writes, as today's core has them: a result is written to the FPR file when it comes, with a busy bit an FPR.
//  - A unit's result is written from the units' output register (o_res) in the cycle it comes out, with its flags
//    into the FPSCR. The units give results in issue order.
//  - The WB side (the small unit, the FPSCR instructions, the compares, the loads) writes from one register, W, the
//    cycle after its uop retires. The small unit's value waits from EX to WB in an MLAB (qm_c, by a number taken at
//    issue).
//  - pend[r]: a write of FPR r is outstanding, set at issue, cleared by the write. A reader waits (RAW) and a writer
//    waits (WAW) unless the write lands this cycle; the reader then takes o_res or W (both registers).
// What the rebuilt pipeline needs beyond today's, because a uop here is issued before the uops in front of it are
// known not to fault, and a stall in front can keep it from retiring until after its result is out:
//  - the unit ops in flight are numbered in issue order (QN of them; u_v taken, u_c retired, u_k flushed). A flushed
//    op's result is dropped as it comes out;
//  - a result that comes out before its op has retired, or in W's write cycle, or behind one that waits, goes into E
//    (an MLAB, by the op's number) and is written from there once its op has retired and the port is free. Nothing is
//    forwarded from E's read: a reader takes such a result from o_res in the cycle it comes out, or from the file after
//    E's write;
//  - pend_c: pend for the writers that have retired. A flush loads pend from it.
// So nothing a flush drops is ever written, to an FPR or to the FPSCR.
//
// The FPSCR in program order: unit results apply their flags as they are written, in issue order. The FPSCR's readers
// and writers (mffs, mtfsf, mtfsfi, mtfsb0, mtfsb1, mcrfs, the moves and fsel with Rc = 1) wait until nothing FP is
// outstanding, and no FP uop issues while an FPSCR writer is in flight. A compare's flags are applied from W as it
// retires; a unit result older than it that is written later leaves FPCC alone (sup_on: the results up to sup_p are
// older than the last compare applied). An arithmetic op with Rc = 1 serializes (nothing at all issues while it is in
// flight): it waits in WB for its result, which then stands at E's head (fpw_rdy), and its CR1 is the FPSCR with that
// result's flags.
//
// The units: the single unit, the estimate pipe and the double unit are sent from RR in the issue cycle with RR's
// operand choice (the file, o_res, W), so their first registers load where EX's operand registers do: the double
// unit's result comes 12 cycles after the op's EX cycle, today's timing. An op waits in RR until its unit can take
// it. The conversion port and the divider are sent from EX's operand registers as the uop leaves EX; they issue only
// when their unit will take them then. There is no hold register and no second sender.
//
// Not built: FE0 / FE1 other than 00 (today's core makes them precise; all three games run with 00: R30); the FP store
// slot (a store takes its data from the FPR file or a forward as it issues).

module cf_fpx
  import ipk::*, ppc_fpu_pkg::*;
#(
  parameter int QN = 8      // unit ops in flight (a power of two)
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
  output logic        fpw_rdy,        // WB's arithmetic op with Rc = 1 has its result in
  output logic [3:0]  fpw_cr1,
  // the trace
  output logic        fw_en,
  output logic [4:0]  fw_idx,
  output logic [63:0] fw_val,
  output logic [31:0] fpscr_o,
  output logic        fp_idle
);
  localparam int QB  = $clog2(QN);
  localparam int FLW = $bits(fpu_flags_t);

  // ------------------------------------------------------------ a uop's FP kinds (fk: [5:4] the class, [3:0] its op)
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

  function automatic logic k_cvt(input uop_t u, input logic ue);      // goes to the conversion port
    k_cvt = k_unit(u) && !u.fk[4] && (fma_op_t'(u.fk[3:0]) == FMA_CTIW || fma_op_t'(u.fk[3:0]) == FMA_CTIWZ || (fma_op_t'(u.fk[3:0]) == FMA_RSP && !ue));
  endfunction
  function automatic logic k_wbc(input uop_t u);      // the step of an FP writer that retires it (not lfd's first word)
    k_wbc = u.fp && !u.st && !(u.ld && u.fdw && !u.p4);
  endfunction

  // ------------------------------------------------------------ the FPSCR, the FPR file, the write port
  logic [31:0] fpscr_q;
  logic [31:0] pend, pend_c;
  // W: the WB side's write, the cycle after its uop retires
  logic              w_v, w_wf, w_fs, w_dir, w_sv;
  logic [4:0]        w_rd;
  logic [63:0]       w_val;
  fpu_flags_t        w_fl;
  // the units' result
  logic              o_v, o_div;
  logic [4:0]        o_tag;
  logic [63:0]       o_res;
  fpu_flags_t        o_fl;
  // the unit ops in flight, in issue order: a_p the next number, c_p the next to retire, o_p the next result, e_p the
  // next to be written (E holds e_p .. o_p - 1)
  logic [QN-1:0]     u_v, u_c, u_k;
  logic [QB:0]       a_p, e_p, c_p;
  logic [QB-1:0]     o_p;
  wire  [QB-1:0]     a_i = a_p[QB-1:0], e_i = e_p[QB-1:0], c_i = c_p[QB-1:0];
  (* ramstyle = "MLAB, no_rw_check" *) logic [FLW+68:0] qm_x [QN];      // E: {flags, FPR, value}
  wire  [FLW+68:0]   eh = qm_x[e_i];
  fpu_flags_t        eh_fl;
  assign eh_fl = fpu_flags_t'(eh[FLW+68:69]);
  wire               e_ne   = e_i != o_p;
  wire               u_full = a_p[QB-1:0] == e_p[QB-1:0] && a_p[QB] != e_p[QB];
  wire               u_none = a_p == e_p;
  wire  [QB-1:0]     c_t    = (u_v[c_i] && u_k[c_i]) ? c_i + 1'b1 : c_i;      // the op the next retirement is for
`ifdef BEO_BREAK
  wire               o_dir  = o_v && !e_ne && (u_k[o_p] || !w_v);                    // (planted: a result written before its op retires)
`elsif BWP_BREAK
  wire               o_dir  = o_v && !e_ne && (u_k[o_p] || u_c[o_p]);                // (planted: a result written in W's cycle, W's write lost)
`else
  wire               o_dir  = o_v && !e_ne && (u_k[o_p] || (u_c[o_p] && !w_v));      // written (or dropped) as it comes out
`endif
  wire               e_adv  = e_ne && (u_k[e_i] || (u_c[e_i] && !w_v));             // E's oldest written (or dropped)
  wire               p_unit = e_ne ? (e_adv && !u_k[e_i]) : (o_dir && !u_k[o_p]);    // a unit's result is written this cycle
  wire               o_live = o_v && !u_k[o_p];
  wire               o_wr   = o_dir && !u_k[o_p];                                    // ... and written from o_res this cycle
  // the port: W first, then E's oldest, then o_res
`ifdef BWP_BREAK
  wire               p_w = w_v && !p_unit;
`else
  wire               p_w = w_v;
`endif
  wire  [63:0]       p_val = p_w ? w_val : e_ne ? eh[63:0]  : o_res;
  wire  [4:0]        p_rd  = p_w ? w_rd  : e_ne ? eh[68:64] : o_tag;
  fpu_flags_t        p_fl;
  assign p_fl = p_w ? w_fl : e_ne ? eh_fl : o_fl;
  wire               o_sv  = fpu_sgl_val(o_res);
  wire               p_sv  = p_w ? w_sv : e_ne ? fpu_sgl_val(eh[63:0]) : o_sv;
  wire               w_we  = w_v && w_wf && (w_fs ? w_fl.wr : 1'b1);
  wire               p_we  = p_w ? w_we : (p_unit && p_fl.wr);
  wire               p_clr = p_w ? w_wf : p_unit;                                   // the FPR's write is no longer outstanding
  logic [63:0] rf_qa, rf_qb, rf_qc;
  logic        rf_na, rf_nb, rf_nc;
  ppc_fpregfile u_frf (.clk, .ra(f_a(h)), .rb(h.rb), .rc(f_c(h)), .qa(rf_qa), .qb(rf_qb), .qc(rf_qc), .na(rf_na), .nb(rf_nb), .nc(rf_nc),
                       .we(p_we), .wa(p_rd), .wd(p_val), .wn(!p_sv));
  fpu_flags_t  fs_fl;
  logic [31:0] fs_flg;
  logic [3:0]  fs_flg_cr1;
  logic        sup_on;
  logic [QB-1:0] sup_p;
  assign fs_fl = p_fl;
  ppc_fpu_fpscr u_fsf (.op(FS_FLAGS), .fpscr_in(fpscr_q), .flags(fs_fl), .fm(8'd0), .frb_lo(32'd0), .fld(3'd0), .imm(4'd0), .bitn(5'd0),
                       .fpscr_out(fs_flg), .cr1(fs_flg_cr1), .crf());
  // a unit result older than the last compare applied: everything but FPCC (C is the result's: a compare leaves it)
`ifdef BSU_BREAK
  wire [31:0]  fs_un = fs_flg;      // (planted: an older result's FPCC written over a compare's)
`else
  wire [31:0]  fs_un = sup_on ? {fs_flg[31:16], fpscr_q[15:12], fs_flg[11:0]} : fs_flg;
`endif

  // ------------------------------------------------------------ RR's read: the file, o_res as it comes out, W as it writes
  wire         o_fw  = o_live && o_fl.wr;
  wire         fw_a  = o_fw && o_tag == f_a(h), fw_b = o_fw && o_tag == h.rb, fw_c = o_fw && o_tag == f_c(h);
`ifdef FBY_BREAK
  wire         byp_a = 1'b0,      // (planted: W's write not forwarded into port A)
`else
  wire         byp_a = w_we && w_rd == f_a(h),
`endif byp_b = w_we && w_rd == h.rb, byp_c = w_we && w_rd == f_c(h);
  // "the value is a single" (fpu_sgl_val), made once a value where it enters and chosen with the operand
  function automatic logic fast_n(input fma_op_t op, input logic single, input logic ra, rb, rc);      // fpu_fast_route from the bits
    case (op)
      FMA_RSQRTE:                               fast_n = 1'b1;
      FMA_ADD, FMA_SUB:                         fast_n = single & ra & rb;
      FMA_MUL:                                  fast_n = single & ra & rc;
      FMA_MADD, FMA_MSUB, FMA_NMADD, FMA_NMSUB: fast_n = single & ra & rb & rc;
      default:                                  fast_n = 1'b0;
    endcase
  endfunction
`ifdef ASV_BREAK
  wire         rr_sa = byp_a ? w_sv : !rf_na,      // (planted: a forwarded unit result's bit not taken for frA)
`elsif ASV3_BREAK
  wire         rr_sa = 1'b1,                       // (planted: frA always taken for a single)
`elsif ASV2_BREAK
  wire         rr_sa = !rf_na,                     // (planted: frA's bit always the FPR file's, neither forward taken)
`else
  wire         rr_sa = fw_a ? o_sv : byp_a ? w_sv : !rf_na,
`endif rr_sb = fw_b ? o_sv : byp_b ? w_sv : !rf_nb, rr_sc = fw_c ? o_sv : byp_c ? w_sv : !rf_nc;
  wire  [63:0] rr_a = fw_a ? o_res : byp_a ? w_val : rf_qa, rr_b = fw_b ? o_res : byp_b ? w_val : rf_qb, rr_c = fw_c ? o_res : byp_c ? w_val : rf_qc;
  // an FPR is pending for a reader unless its result is on o_res or its write is W's, this cycle
  function automatic logic pr(input logic [4:0] r);
    pr = pend[r] && !(o_live && o_tag == r) && !(w_v && w_wf && w_rd == r);
  endfunction
`ifdef APD_BREAK
  wire         pd_a = pr(f_a(h)), pd_b = pr(h.rb), pd_c = pr(h.rb);      // (planted: frC's pending test made for frB)
`else
  wire         pd_a = pr(f_a(h)), pd_b = pr(h.rb), pd_c = pr(f_c(h));
`endif
  // ... and for a writer unless its write lands this cycle (WAW)
`ifdef BWW_BREAK
  wire         pd_w = 1'b0;      // (planted: a writer does not wait for a pending write of its FPR)
`else
  wire         pd_w = pend[h.rd] && !(o_wr && o_tag == h.rd) && !(w_v && w_wf && w_rd == h.rd);
`endif

  // ------------------------------------------------------------ EX's operands and the units
  logic [63:0] fa_q, fb_q, fc_q;
  logic        ex_sent;                  // EX's uop went to its unit from RR
  logic        ok_fast, ok_cvt, ok_cvt1, ok_dbl, d_busy, d_inj;
  logic        divblk, inj_d, f_last;    // f_* ops blocked by a divide; d_inj_req a cycle ago; an f_* op went in last cycle
  logic        fsw_on;                   // an FPSCR writer is in flight
  logic        rca_on;                   // an arithmetic op with Rc = 1 is in flight (from its issue to its retirement)
  // the WB side's uops in flight, numbered as they issue: n_p the next number, r_p the next to retire
  logic [2:0]  n_p, r_p, ex_nt;
  (* ramstyle = "MLAB, no_rw_check" *) logic [FLW+63:0] qm_c [8];      // the small unit's value and flags, an FPSCR instruction's new FPSCR
  wire  [FLW+63:0] cr_w = qm_c[r_p];
  wire           h_unit = k_unit(h);
  wire           h_cvt  = k_cvt(h, fpscr_q[5]);
  wire           h_div  = h_unit && h.fk[4];
  wire           h_rrk  = h_unit && !h.fk[4] && !h_cvt && !h.cont;      // sent from RR: the single unit, the estimate pipe, the double unit
  wire           rr_sgl = fast_n(fma_op_t'(h.fk[3:0]), h.fsg, rr_sa, rr_sb, rr_sc);
  wire           ex_unit  = ex_v && k_unit(ex);
  wire           ex_upend = ex_unit && !ex_sent;      // EX holds a conversion or a divide, sent as it leaves
  wire           ex_cvt   = k_cvt(ex, fpscr_q[5]);
  wire           s_go  = ex_upend && ex_go && !kill_all && !kill_ex;
  wire           cv_go = s_go && !ex.fk[4], dv_go = s_go && ex.fk[4];
  wire           rr_go = iss && h_rrk;
  wire           u_v_i = rr_go || cv_go;
  // the head's unit can take it: now (RR's kinds), or as it leaves EX (the conversion port: free next cycle; behind a
  // conversion that leaves EX now it may follow at once. The divider: free, and nothing went to the units this cycle)
`ifdef FRO_BREAK
  wire           h_can = 1'b1;      // (planted: a unit op issued whether or not its unit can take it)
`else
  wire           h_can = !u_full && !divblk &&
                         (h_rrk ? (!ex_upend && (rr_sgl ? ok_fast : ok_dbl)) :
                          h_div ? (!ex_upend && !d_busy) :
                                  (ok_cvt1 && (!ex_upend || (ex_go && ex_cvt))));
`endif
  cf_fpu_units #(.TAGW(5), .CVP(1'b1)) u_units (
    .clk, .rst,
    .f_valid(u_v_i), .f_op(fma_op_t'(rr_go ? h.fk[3:0] : ex.fk[3:0])), .f_single(rr_go ? h.fsg : ex.fsg), .f_fast(rr_go && rr_sgl), .f_ctl(fpscr_q[7:0]),
    .f_a(rr_a), .f_b(rr_b), .f_c(rr_c), .f_ad(rr_a), .f_bd(rr_b), .f_cd(rr_c), .f_bc(fb_q), .f_tag(rr_go ? h.rd : ex.rd),
    .f_fast_ok(ok_fast), .f_cvt(cv_go), .f_cvt_ok(ok_cvt), .f_cvt_ok1(ok_cvt1), .f_dbl_ok(ok_dbl),
    .d_start(dv_go), .d_op(div_op_t'(ex.fk[1:0])), .d_single(ex.fsg), .d_ctl(fpscr_q[7:0]), .d_a(fa_q), .d_b(fb_q), .d_tag(ex.rd),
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
  // instruction's CR1 (FPSCR[0:3] after it: a move does not change the FPSCR, and nothing is outstanding)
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
  // loads: lfs's word made a double as it retires; lfd's high word kept from its first step
  logic [63:0] lfs_d;
  logic [31:0] lh_q;
  ppc_fpu_ldst #(.PIPE(1'b0)) u_lfs (.clk, .lfs_word(wb_w), .lfs_dbl(lfs_d), .stfs_dbl(64'd0), .stfs_en(1'b1), .stfs_word());

  // ------------------------------------------------------------ RR's hazard
  wire [2:0] rdm = k_rd(h);
  wire h_wr  = h.fp && !h.st && !h.cont;
  // (CMPO) 0: a compare waits in RR until no unit op is outstanding, as today's core has it (fs_idle), so the FPSCR's
  // values change in program order. 1: it does not wait; its flags are applied as it retires and an older unit result
  // written later leaves FPCC alone (sup_on): the FPSCR is the same wherever an instruction can read it, but its
  // values in between come in another order than today's, which the differential bench's FPSCR list does not accept
  localparam bit CMPO = 1'b0;
  wire h_cmp = h.fp && !h.ld && !h.st && h.fk[5:4] == 2'd2 && (h.fk[2:0] == 3'(MSC_FCMPU) || h.fk[2:0] == 3'(MSC_FCMPO));
  wire f_none = u_none && n_p == r_p && !w_v && !ex_upend;      // nothing FP is outstanding
  always_comb begin
    fz = 1'b0;
    if (rca_on) fz = 1'b1;                                           // an Rc = 1 arithmetic op serializes everything
    else if (h.fp && !h.cont) begin
      if ((rdm[2] && pd_a) || (rdm[1] && pd_b) || (rdm[0] && pd_c)) fz = 1'b1;
      if (k_fpr(h) && pd_w) fz = 1'b1;
`ifndef FSW_BREAK
      if (fsw_on) fz = 1'b1;      // (FSW_BREAK planted: FP ops issued behind an FPSCR writer)
`endif
      if (k_fsy(h) && !f_none) fz = 1'b1;
      if (!CMPO && h_cmp && !(u_none && !ex_upend)) fz = 1'b1;
      if (h_unit && !h_can) fz = 1'b1;
    end
    else if (h.fp && h.st) begin                                     // a store's later step reads frS again
      if (pd_a) fz = 1'b1;
    end
  end

`ifdef PROF
  // (profile) fz's reason, one a cycle (the first that holds): 1 the Rc = 1 serializer, 4 a read of a pending FPR, 7 the
  // same but the reader is a store (frS), 9 a writer behind a pending write of its FPR (WAW), 10 an FPSCR writer in
  // flight or an FPSCR reader / writer waiting for nothing outstanding, 8 no number free for a unit op, 11 the unit
  // cannot take the op, 12 a store's later step,
  // 6 a compare waiting for the units to drain, 0 none
  logic [3:0] fzr;
  always_comb begin
    fzr = 4'd0;
    if (rca_on) fzr = 4'd1;
    else if (h.fp && !h.cont) begin
      if ((rdm[2] && pd_a) || (rdm[1] && pd_b) || (rdm[0] && pd_c)) fzr = h.st ? 4'd7 : 4'd4;
      else if (k_fpr(h) && pd_w) fzr = 4'd9;
      else if (fsw_on || (k_fsy(h) && !f_none)) fzr = 4'd10;
      else if (!CMPO && h_cmp && !(u_none && !ex_upend)) fzr = 4'd6;
      else if (h_unit && u_full) fzr = 4'd8;
      else if (h_unit && !h_can) fzr = 4'd11;
    end
    else if (h.fp && h.st && pd_a) fzr = 4'd12;
  end
`endif
  // ------------------------------------------------------------ the state
  wire         wb_c  = wb_go && k_wbc(wb);                 // an FP writer retires
  wire         wb_cu = wb_c && k_unit(wb);                 // ... a unit op
  wire         wb_cw = wb_c && !k_unit(wb);                // ... the WB side's: into W
  wire         l_h1  = wb_go && wb.fp && !wb.st && wb.ld && wb.fdw && !wb.p4;      // lfd's first step
  wire [63:0]  w_in  = wb.ld ? (wb.fsg ? lfs_d : {lh_q, wb_w}) : cr_w[63:0];
  wire         ex_kw = kill_ex && ex_v && ex.fp && !ex.st && !ex.cont;            // a redirect drops EX's FP writer
  always_ff @(posedge clk) begin
    if (l_h1) lh_q <= wb_w;
    if (wb_cw) begin
      w_rd <= wb.rd; w_wf <= k_fpr(wb); w_fs <= !wb.ld; w_dir <= k_fsw(wb); w_val <= w_in; w_fl <= fpu_flags_t'(cr_w[FLW+63:64]);
`ifdef AQL_BREAK
      if (wb.ld && wb.fsg) w_val[63:32] <= lh_q;      // (planted: lfs's high half not written)
`endif
      w_sv <= (wb.ld && wb.fsg) || fpu_sgl_val(w_in);
    end
    // the small unit's value or an FPSCR instruction's new FPSCR (its flags are not read) as the uop leaves EX
`ifdef AQS_BREAK
    if (ex_go && ex_v && ex.fp && !ex.ld && !ex.st && ex.fk[5]) qm_c[ex_nt + 3'd1] <= ex.fk[4] ? {FLW'(0), 32'd0, fs_new} : {ms_fl, ms_res};      // (planted: the small unit's value under another number)
`else
    if (ex_go && ex_v && ex.fp && !ex.ld && !ex.st && ex.fk[5]) qm_c[ex_nt] <= ex.fk[4] ? {FLW'(0), 32'd0, fs_new} : {ms_fl, ms_res};
`endif
    // E: a result that is not written as it comes out
    if (o_v && !o_dir) qm_x[o_p] <= {o_fl, o_tag, o_res};
  end
  always_ff @(posedge clk) begin
    logic [31:0] pn, pc;
    logic [2:0]  rn;
    logic [QB-1:0] en;
    if (rst) begin
      a_p <= '0; e_p <= '0; c_p <= '0; o_p <= '0; u_v <= '0; u_c <= '0; u_k <= '0; pend <= '0; pend_c <= '0; fpscr_q <= 32'd0; fsw_on <= 1'b0; rca_on <= 1'b0;
      divblk <= 1'b0; inj_d <= 1'b0; f_last <= 1'b0; ex_sent <= 1'b0; w_v <= 1'b0; n_p <= '0; r_p <= '0; sup_on <= 1'b0;
    end else begin
      pn = pend; pc = pend_c; rn = r_p;
      // the divider's block: from a divide's start to the cycle after its hand-over (d_inj_req falling)
      inj_d <= d_inj; f_last <= u_v_i;
      if (dv_go) divblk <= 1'b1; else if (divblk && !d_busy && !d_inj && !inj_d) divblk <= 1'b0;
      // the port's write: the FPSCR, the pending bits
      en = (o_dir || e_adv) ? e_i + 1'b1 : e_i;
      if (sup_on && en == sup_p) sup_on <= 1'b0;
      if (p_w) begin
        if (w_dir) begin fpscr_q <= w_val[31:0]; fsw_on <= 1'b0; end
        else if (w_fs) begin
          fpscr_q <= fs_flg;
          if (w_fl.fpcc_we) begin sup_on <= en != c_i; sup_p <= c_i; end      // unit results up to c_p are older than this compare
        end
      end else if (p_unit) fpscr_q <= fs_un;
      if (p_clr) begin pn[p_rd] = 1'b0; pc[p_rd] = 1'b0; end
      // the unit ops' numbers: a result out, E's oldest gone
      if (o_v) o_p <= o_p + 1'b1;
      if (o_dir || e_adv) begin
        u_v[e_i] <= 1'b0; e_p <= e_p + 1'b1;
      end
      // issue: EX's operand registers; a number for the WB side's writer; the pending bit
      if (iss) begin
        fa_q <= rr_a; fb_q <= rr_b; fc_q <= rr_c;
        ex_sent <= rr_go;
        if (h_wr) begin
          if (!h_unit) begin ex_nt <= n_p; n_p <= n_p + 1'b1; end
`ifdef FPD_BREAK
          if (k_fpr(h) && !h.ld) pn[h.rd] = 1'b1;      // (planted: a load's FPR not pending)
`else
          if (k_fpr(h)) pn[h.rd] = 1'b1;
`endif
          if (k_fsw(h)) fsw_on <= 1'b1;
          if (k_rca(h)) rca_on <= 1'b1;
        end
      end
      // a unit op sent: its number
      if (u_v_i || dv_go) begin u_v[a_i] <= 1'b1; u_k[a_i] <= 1'b0; u_c[a_i] <= 1'b0; a_p <= a_p + 1'b1; end
      // retirement
      if (a_p != c_p && u_k[c_i] && !wb_cu) c_p <= c_p + 1'b1;      // the retire point passes a flushed op
      if (wb_cu) begin u_c[c_t] <= 1'b1; c_p <= c_p + (c_t == c_i ? 2'd1 : 2'd2); end
      w_v <= wb_cw;
      if (wb_cw) rn = r_p + 3'd1;
      r_p <= rn;
      if (wb_c && k_fpr(wb)) pc[wb.rd] = 1'b1;
      if (wb_c && k_rca(wb)) rca_on <= 1'b0;
      // flushes. An exception's: every unit op in flight that has not retired is marked (its result is dropped as it
      // comes out or as it reaches E's head), the WB side's numbers are given back, and the pending bits are those of
      // the retired writers. A redirect's: EX's uop alone (the last issued: nothing issues in a flush's cycle).
      if (kill_all) begin
`ifndef FKA_BREAK
        for (int k = 0; k < QN; k++) if (u_v[k] && !u_c[k]) u_k[k] <= 1'b1;      // (FKA_BREAK planted: a flush kills nothing)
`endif
`ifndef FKL_BREAK
        c_p <= a_p;      // (FKL_BREAK planted: the retire point not moved past the flushed ops)
`endif
        n_p <= rn;
`ifndef BKP_BREAK
        pn = pc;         // (BKP_BREAK planted: the flushed writers' FPRs stay pending)
`endif
        fsw_on <= 1'b0; rca_on <= 1'b0;
      end else if (ex_kw) begin
        if (ex_sent) u_k[a_i - 1'b1] <= 1'b1;      // sent from RR: its result still comes
        else if (!k_unit(ex)) n_p <= n_p - 1'b1;
        if (k_fpr(ex)) pn[ex.rd] = 1'b0;
        if (k_fsw(ex)) fsw_on <= 1'b0;
        if (k_rca(ex)) rca_on <= 1'b0;
      end
      pend <= pn; pend_c <= pc;
    end
  end
  // synthesis translate_off
  // (simulation) the route from the bits against the operands themselves; the results in issue order; a conversion or
  // a divide taken as it leaves EX; one write a cycle
  logic [4:0] sq_rd [QN];
  always_ff @(posedge clk) begin
    if (u_v_i || dv_go) sq_rd[a_i] <= rr_go ? h.rd : ex.rd;
    if (!rst) begin
`ifndef ASV_BREAK
`ifndef ASV2_BREAK
`ifndef ASV3_BREAK
      if (rr_go && rr_sgl != fpu_fast_route(fma_op_t'(h.fk[3:0]), h.fsg, rr_a, rr_b, rr_c))
        $fatal(1, "cf_fpx: RR's route from the bits differs from the operands'");
`endif
`endif
`endif
`ifndef FRO_BREAK
      if (o_v && (!u_v[o_p] || o_tag != sq_rd[o_p])) $fatal(1, "cf_fpx: a unit's result out of issue order (FPR %0d)", o_tag);
      if (cv_go && (!ok_cvt || divblk)) $fatal(1, "cf_fpx: a conversion left EX with its port not free");
      if (dv_go && (d_busy || divblk || f_last)) $fatal(1, "cf_fpx: a divide left EX with the divider not free");
      if ((u_v_i || dv_go) && u_full) $fatal(1, "cf_fpx: a unit op sent with no number free");
`endif
      if (rr_go && cv_go) $fatal(1, "cf_fpx: two ops to the units in one cycle");
      if (wb_cu && !u_v[c_t]) $fatal(1, "cf_fpx: a unit op retires without its number");
      if (kill_all && (wb_c || iss)) $fatal(1, "cf_fpx: a retirement or an issue in a flush's cycle");
    end
  end
  // synthesis translate_on
  // WB's Rc = 1 arithmetic op: its result stands at E's head; CR1 is FPSCR[0:3] with its flags
  assign fpw_rdy = e_ne && e_i == c_t && !u_k[e_i] && !w_v;
  assign fpw_cr1 = fs_flg_cr1;
  assign fw_en = p_we; assign fw_idx = p_rd; assign fw_val = p_val; assign fpscr_o = fpscr_q;
  assign fp_idle = f_none;
endmodule
