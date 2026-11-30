import sys, os
# usage: mkstub.py DIR TAG[,TAG...]   (edits DIR/*.sv in place; each edit must match as stated)
d = sys.argv[1]; tags = set(sys.argv[2].split(','))
E = []
def e(tag, f, old, new, n=1): E.append((tag, f, old, new, n))
DEC, PD, PW, C = 'ppc_decode.sv', 'ppc_pdec.sv', 'ppc_pdw.sv', 'ppc_core.sv'

# ---------------- trap (tw, twi)
e('trap', DEC, """      6'd3: begin                                     // twi
        u.op = OP_TRAP; u.a_used = 1'b1; u.bsel = BSEL_IMM; u.imm = simm;
      end
""", "      6'd3: u.op = OP_ILLEGAL;\n")
e('trap', DEC, "10'd4: begin u.op = OP_TRAP; u.a_used = 1'b1; u.b_used = 1'b1; end // tw", "10'd4: u.op = OP_ILLEGAL;")
e('trap', PD, "        6'd3: vo = 29'h04C00001;\n", "")
e('trap', PD, "        10'd4: v31 = 29'h04C00023;\n", "")
e('trap', C, "wire       h_kmsr2 = h_op == 6'd17 || h_op == 6'd3 || (h_op == 6'd31 && h_x == 10'd4) || h_ill;",
             "wire       h_kmsr2 = h_op == 6'd17 || h_ill;")
e('trap', C, "op == OP_TRAP || op == OP_MTMSR", "1'b0 || op == OP_MTMSR")
e('trap', C, "               (ex_u.op == OP_TRAP) ? 32'h0002_0000 : 32'd0);", "               32'd0);")
e('trap', C, "    mx.is_trap = (ex_u.op == OP_TRAP);", "    mx.is_trap = 1'b0;")
e('trap', C, "  wire m_trap = m.is_trap && (", "  wire m_trap = 1'b0 && m.is_trap && (")
e('trap', C, "  logic        wb_trap;\n", "  wire         wb_trap = 1'b0;\n")
e('trap', C, "    if (rst) wb_trap <= 1'b0;\n    else     wb_trap <= mem_adv && m_trap;\n", "")
e('trap', C, "(ex_u.op == OP_TRAP && !ex_xcm) ? msr_q : mx.msr;", "mx.msr;")
e('trap', C, "wire [31:0] fm_r   = (ex_u.op == OP_TRAP) ? msr_q : fm_mn;", "wire [31:0] fm_r   = fm_mn;")

# ---------------- time base (TBL/TBU, mftb, mtspr 284/285; DEC kept)
e('tb', DEC, "            10'd339, 10'd371: begin u.op = OP_MFSPR; u.rd_we = 1'b1; end      // mfspr mftb",
             "            10'd339: begin u.op = OP_MFSPR; u.rd_we = 1'b1; end               // mfspr\n            10'd371: u.op = OP_ILLEGAL;")
e('tb', PD, "        10'd339, 10'd371: v31", "        10'd339: v31")
e('tb', PW, "10'd268: pd_mf_sel = 3'd5;  10'd269: pd_mf_sel = 3'd6;", "")
e('tb', PW, "(pd_x == 10'd339 || pd_x == 10'd371)", "(pd_x == 10'd339)")
e('tb', C, "wire  [2:0]  id_mf_t = {id_k_spr && id_mf_sel == 3'd6, id_k_spr && id_mf_sel == 3'd5, id_k_spr && id_mf_sel == 3'd4};",
           "wire  [2:0]  id_mf_t = {1'b0, 1'b0, id_k_spr && id_mf_sel == 3'd4};")
e('tb', C, "({32{mf_t[0]}} & dec_q) | ({32{mf_t[1]}} & tb_q[31:0]) | ({32{mf_t[2]}} & tb_q[63:32]);", "({32{mf_t[0]}} & dec_q);")
e('tb', C, "        10'd284: begin mx.tb_we  = 1'b1;         mx.sprv = s_val; mx.tbu = 1'b0; end\n"
           "        10'd285: begin mx.tb_we  = 1'b1;         mx.sprv = s_val; mx.tbu = 1'b1; end\n", "")
e('tb', C, "      tb_q  <= 64'd0;\n", "")
e('tb', C, "      if (tb_tick) tb_q <= tb_q + 64'd1;\n", "")
e('tb', C, """          if (m.tb_we) begin
            if (m.tbu) tb_q[63:32] <= m.sprv;
            else       tb_q[31:0]  <= m.sprv;
          end
""", "")

# ---------------- isync
e('isync', DEC, "10'd150: u.op = OP_ISYNC;                   // isync", "10'd150: u.op = OP_ILLEGAL;")
e('isync', PD, "        10'd150: v19 = 29'h05600020;\n", "")
e('isync', C, "wire       h_isync = h_op == 6'd19 && h_x == 10'd150;", "wire       h_isync = 1'b0;")
e('isync', C, "op == OP_MTMSR || op == OP_ISYNC,", "op == OP_MTMSR || 1'b0,")

# ---------------- sync, eieio, tlbsync
e('sync', DEC, """            10'd598: begin u.op = OP_NOP; u.sync = 1'b1; end                 // sync
            10'd854, 10'd566:                                                // eieio tlbsync
              u.op = OP_NOP;
""", "")
e('sync', PD, "        10'd566, 10'd598, 10'd854: v31 = 29'h05A00020;\n", "")
e('sync', C, "(* keep = 1 *) wire ex_vsy  = ex_valid && ex_u.sync;", "wire ex_vsy  = 1'b0;")
e('sync', C, "ex_valid && ex_u.sync &&", "1'b0 && ex_valid &&", 2)

# ---------------- mfsr, mfsrin, mtsrin (mtsr kept)
e('sr', DEC, """            10'd210, 10'd242: begin                                           // mtsr mtsrin
              u.op = OP_MTSR; u.s_used = 1'b1;
              if (xo10 == 10'd242) u.b_used = 1'b1;
              else begin u.bsel = BSEL_IMM; u.imm = {insn[19:16], 28'd0}; end
            end
            10'd595, 10'd659: begin                                           // mfsr mfsrin
              u.op = OP_MFSR; u.rd_we = 1'b1;
              if (xo10 == 10'd659) u.b_used = 1'b1;
              else begin u.bsel = BSEL_IMM; u.imm = {insn[19:16], 28'd0}; end
            end
""", """            10'd210: begin                                                    // mtsr
              u.op = OP_MTSR; u.s_used = 1'b1;
              u.bsel = BSEL_IMM; u.imm = {insn[19:16], 28'd0};
            end
""")
e('sr', PD, "        10'd242: v31 = 29'h04EA0026;\n", "")
e('sr', PD, "        10'd595: v31 = 29'h050AE000;\n", "")
e('sr', PD, "        10'd659: v31 = 29'h050A0022;\n", "")
e('sr', PW, "pd_x == 10'd210 || pd_x == 10'd595", "pd_x == 10'd210")
e('sr', C, "wire       h_mfsr  = h_op == 6'd31 && (h_x == 10'd595 || h_x == 10'd659);", "wire       h_mfsr  = 1'b0;")
e('sr', C, "h_x == 10'd210 || h_x == 10'd242 || h_x == 10'd306", "h_x == 10'd210 || h_x == 10'd306")
e('sr', C, "      fsr_mem[m.ya[19:16]] <= m.sprv;\n", "")
e('sr', C, "wire  [31:0] fsr     = fsr_mem[op_y[31:28]];", "wire  [31:0] fsr     = 32'd0;")
e('sr', C, "mx.result = res | ({32{ex_mfsr}} & fsr);", "mx.result = res;")

# ---------------- MSR[PR] privilege (dcbi), SRR1[13]
e('priv', DEC, "if (xo10 == 10'd470 && pr) begin", "if (1'b0 && xo10 == 10'd470 && pr) begin")
e('priv', C, "h_op == 6'd31 && h_x == 10'd470 && msr_q[MSR_PR]", "1'b0 && h_op == 6'd31 && h_x == 10'd470", 3)
e('priv', C, "(ex_u.priv ? 32'h0004_0000 : 32'h0008_0000)", "32'h0008_0000")

# ---------------- MSR[IP]: vector prefix constant
e('ip', C, "exc_vec = msr_q[MSR_IP] ? 32'hFFF0_0000 : 32'd0;", "exc_vec = 32'd0;")

# ---------------- PVR read
e('pvr', PW, "10'd287: pd_mf_sel = 3'd7;  ", "")
e('pvr', C, "({32{mk0 && id_mf_sel == 3'd3}} & ctr_nx) | ({32{mk0 && id_mf_sel == 3'd7}} & pvr_v) |",
            "({32{mk0 && id_mf_sel == 3'd3}} & ctr_nx) |")

# ---------------- HID1, IABR, EAR: no longer SPRs
e('hid1', PW, "      10'd1009: pd_spr_idx = 6'd10;\n      10'd1010: pd_spr_idx = 6'd11;\n      10'd282: pd_spr_idx = 6'd12;\n", "")

# ---------------- BAT read-back (BAT writes to bat_* kept): the SPR array no longer holds them
e('batr', C, "(* ramstyle = \"MLAB, no_rw_check\" *) logic [31:0] spr_mem [0:63];",
             "(* ramstyle = \"MLAB, no_rw_check\" *) logic [31:0] spr_mem [0:31];")
e('batr', C, "(* keep = 1 *) wire [5:0] spr_ra = id_spr_idx;", "(* keep = 1 *) wire [4:0] spr_ra = id_spr_idx[4:0];")
e('batr', C, "wire        ksp   = mk0 && id_mf_sel == 3'd0 && id_spr_hit;", "wire        ksp   = mk0 && id_mf_sel == 3'd0 && id_spr_hit && id_spr_idx < 6'd20;")
e('batr', C, "(* keep = 1 *) wire [5:0] spr_wa = m.spr;", "(* keep = 1 *) wire [4:0] spr_wa = m.spr[4:0];")
e('batr', C, "if (m_ok && m.spr_we && m.spr >= 6'd2) spr_mem[spr_wa]", "if (m_ok && m.spr_we && m.spr >= 6'd2 && m.spr < 6'd20) spr_mem[spr_wa]")

txt = {}
for tag, f, old, new, n in E:
    if tag not in tags: continue
    p = os.path.join(d, f)
    if p not in txt: txt[p] = open(p).read()
    c = txt[p].count(old)
    if c != n: sys.exit(f"{tag} {f}: {c} matches, want {n}: {old[:70]!r}")
    txt[p] = txt[p].replace(old, new)
for p, t in txt.items(): open(p, 'w').write(t)
print("ok", sorted(tags), len(txt), "files")
