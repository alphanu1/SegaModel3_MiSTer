import sys, os
# usage: mkstubA.py DIR TAG[,TAG...]: group A (the ALU's rest, multiply / divide, XER beyond CA) stubbed in DIR/*.sv
d = sys.argv[1]; tags = set(sys.argv[2].split(','))
E = []
def e(tag, f, old, new, n=1): E.append((tag, f, old, new, n))
DEC, PD, PW, C, AL = 'ppc_decode.sv', 'ppc_pdec.sv', 'ppc_pdw.sv', 'ppc_core.sv', 'ppc_alu.sv'

# ---------------- multiply / divide (mulli mullw mulhw mulhwu divw divwu)
e('md', DEC, """      6'd7: begin                                     // mulli
        u.op = OP_MUL; u.a_used = 1'b1; u.bsel = BSEL_IMM; u.imm = simm; u.rd_we = 1'b1;
""", """      6'd7: begin                                     // mulli
        u.op = OP_ILLEGAL;
""")
e('md', DEC, """            9'd235: u.op = OP_MUL;
            9'd75:  begin u.op = OP_MULH;  u.oe = 1'b0; end
            9'd11:  begin u.op = OP_MULHU; u.oe = 1'b0; end
            9'd491: u.op = OP_DIV;
            9'd459: u.op = OP_DIVU;
""", "")
for r in ["        6'd7: vo = 29'h02680001;\n", "        10'd11, 10'd523: v31 = 29'h12A80023;\n", "        10'd75, 10'd587: v31 = 29'h12880023;\n",
          "        10'd235: v31 = 29'h12680023;\n", "        10'd459: v31 = 29'h12E80023;\n", "        10'd491: v31 = 29'h12C80023;\n",
          "        10'd747: v31 = 29'h126800A3;\n", "        10'd971: v31 = 29'h12E800A3;\n", "        10'd1003: v31 = 29'h12C800A3;\n"]:
    e('md', PD, r, "")
e('md', C, "      5'd8:    id_rsel[7] = 1'b1;\n", "")
e('md', C, "  wire ex_is_md = ex_valid && ex_md;", "  wire ex_is_md = 1'b0;")
e('md', C, """  ppc_muldiv u_md (
    .clk (clk), .rst (rst),        // a redirect never meets a divide in EX
    .start (md_start), .en (ex_md),
    .op (ex_u.op), .x (x_val), .y (y_val),
    .done (md_done), .result (md_res), .ov (md_ov)
  );
""", "  assign md_done = 1'b0; assign md_res = 32'd0; assign md_ov = 1'b0;\n")
e('md', C, "(* keep = 1 *) wire [31:0] r_mdv   = {32{ex_rsel[7]}} & md_val;", "wire [31:0] r_mdv   = 32'd0;")
e('md', C, "(ex_u.op == OP_MUL || ex_u.op == OP_DIV || ex_u.op == OP_DIVU) ? md_ovv : alu_ov;", "alu_ov;")

# ---------------- the ALU's rest: sraw srawi cntlzw extsb extsh rlwnm, Rc on the shifts
e('alu', DEC, """            10'd24, 10'd536, 10'd792: begin                                    // slw srw sraw
              u.op = (xo10 == 10'd24) ? OP_SLW : (xo10 == 10'd536) ? OP_SRW : OP_SRAW;
              u.x_from_s = 1'b1; u.s_used = 1'b1; u.b_used = 1'b1; u.rd = f_a; u.rd_we = 1'b1; u.rc = rcb;
              u.set_ca = (xo10 == 10'd792);
            end
            10'd824: begin                                                    // srawi
              u.op = OP_SRAW; u.x_from_s = 1'b1; u.s_used = 1'b1; u.bsel = BSEL_IMM;
              u.imm = {27'd0, f_b}; u.rd = f_a; u.rd_we = 1'b1; u.rc = rcb; u.set_ca = 1'b1;
            end
            10'd26, 10'd922, 10'd954: begin                                   // cntlzw extsh extsb
              u.op = (xo10 == 10'd26) ? OP_CNTLZW : (xo10 == 10'd922) ? OP_EXTSH : OP_EXTSB;
              u.x_from_s = 1'b1; u.s_used = 1'b1; u.rd = f_a; u.rd_we = 1'b1; u.rc = rcb;
            end
""", """            10'd24, 10'd536: begin                                            // slw srw
              u.op = (xo10 == 10'd24) ? OP_SLW : OP_SRW;
              u.x_from_s = 1'b1; u.s_used = 1'b1; u.b_used = 1'b1; u.rd = f_a; u.rd_we = 1'b1;
            end
""")
e('alu', DEC, "      6'd20, 6'd21, 6'd23: begin                      // rlwimi rlwinm rlwnm", "      6'd20, 6'd21: begin                             // rlwimi rlwinm")
for r in ["        6'd23: vo = 29'h11A4002E;\n", "        10'd26: v31 = 29'h11C5002C;\n", "        10'd792: v31 = 29'h118300AE;\n",
          "        10'd824: v31 = 29'h1183608C;\n", "        10'd922: v31 = 29'h1207002C;\n", "        10'd954: v31 = 29'h11E6002C;\n"]:
    e('alu', PD, r, "")
e('alu', C, "      5'd3:    id_rsel[3] = 1'b1;\n", "")
e('alu', C, "      5'd5:    id_rsel[5] = 1'b1;\n      5'd6, 5'd7: id_rsel[6] = 1'b1;\n", "")
e('alu', C, "  wire        id_ext_h = q_pd.rk == 5'd7;", "  wire        id_ext_h = 1'b0;")
e('alu', AL, "    ca_out  = (op == OP_SRAW) ? sra_ca : sum[32];", "    ca_out  = sum[32];")

# ---------------- XER beyond CA: OV, SO, the OE forms, mcrxr, mfxer / mtxer
e('xer', DEC, "u.rd_we = 1'b1; u.rc = rcb; u.oe = oe; u.a_used = 1'b1; u.b_used = 1'b1;", "u.rd_we = 1'b1; u.rc = rcb; u.oe = 1'b0; u.a_used = 1'b1; u.b_used = 1'b1;")
e('xer', DEC, "            10'd512: u.op = OP_MCRXR;", "            10'd512: u.op = OP_ILLEGAL;")
e('xer', PD, "        10'd512: v31 = 29'h04000020;\n", "")
e('xer', C, "localparam logic [31:0] XER_MASK   = 32'hE000_007F;", "localparam logic [31:0] XER_MASK   = 32'h2000_0000;")
e('xer', C, ".ca_in (xer_in[29]), .so_in (xer_in[31]),", ".ca_in (xer_in[29]), .so_in (1'b0),")
e('xer', C, "      OP_MCRXR: cr_f4 = xer_in[31:28];\n", "")
e('xer', C, """      OP_MCRXR: begin
        cr_n[5'd31 - {ex_u.crf, 2'b00} -: 4]   = xer_in[31:28];
        mx.crm[5'd31 - {ex_u.crf, 2'b00} -: 4] = 4'hF;
        xer_n[31:28] = 4'd0;
        mx.cr_we = 1'b1;
        mx.xer_we = 1'b1;
      end
""", "")
e('xer', PW, "      10'd1:   pd_mf_sel = 3'd1;  10'd8:", "      10'd8:")
e('xer', C, "({32{mk0 && id_mf_sel == 3'd1}} & xer_nx) |", "")
e('xer', C, "      3'd1:    id_mfv_c = xer_nx;\n", "")
e('xer', C, "id_k_spr && id_mf_sel == 3'd1 && ex_valid && ex_w_xer};", "1'b0};")
e('xer', C, "        10'd1:   begin mx.xer = s_val & XER_MASK; mx.xer_we = 1'b1; end\n", "")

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
