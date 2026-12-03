// tb59.cpp: tb58.cpp with an SPR written and read back one to four instructions later for every SPR class v59 reads
// as the reader leaves EX (the SPRGs, SRR0 / SRR1, DSISR / DAR, DEC, XER, CR, the hashes' inputs, RPA), so that the writer
// stands in EX, M1, M2 or WB as the reader leaves EX; DEC's read value is taken from the pipeline (the model has no clock).
// tb.cpp: ipipe against a reference model of its subset. Random programs: straight-line blocks with forward and
// backward branches (CTR loops bounded), calls through LR, loads and stores inside four mapped pages, injected
// lookup misses and faults. Every retirement is checked: pc, the GPR written and its value; the committed CR, LR,
// CTR and CA at the end and after every fault. (v42) The committed XER at every retirement and at the end. (v43) The committed CR at every retirement too.
// (v47) rlwnm, sraw / srawi, cntlzw, extsb / extsh with their record forms, and Rc on slw / srw (the model dropped it
// up to v46, as the decode did).
// (v49) mulli, mullw(o), mulhw, mulhwu, divw(o), divwu(o) with their record forms; a divide by zero and 0x80000000 / -1
// give today's core's result (ppc_muldiv.sv); mulhw / mulhwu with the OE bit are plain mulhw / mulhwu, as today's
// decode has them. Divides in the external interrupt's and the decrementer's handlers (a divide killed in flight is
// followed by another, with other operands, while the divider may still run).
// (v50) group C as today's core has it: lwbrx lhbrx stwbrx sthbrx; lwarx / stwcx. (the reservation: set by lwarx, cleared
// by stwcx. whether it stores or not; CR0 = {0, 0, stored, SO}); dcbt / dcbtst (no-ops; a translation fault is a no-op
// too), dcbst / dcbf (translated as loads, no other effect on what a program reads), dcbz (as a store; the line's 32
// bytes zero; to a W or I page with MSR[DR] the alignment exception), dcbi (as a store, supervisor only: in user mode the
// program exception with SRR1's privileged bit; the line's modified bytes discarded: what the program reads after it is
// the line as memory has it, which the RTL hands the bench as the dcbi decides, from its backing memory and cast-out
// buffers), icbi (no effect here: the instruction and data memories are apart); the alignment exception (0x600) for
// lwarx / stwcx. and lmw / stmw not word-aligned, DSISR and DAR as today's core (lmw / stmw: DAR = EA + 4). Pages
// whose EA bits 16 and 17 are both set are I, 18 and 19 W (the DTLB miss's handler); DBAT0 is now and then I or W.
#include "Vipipe.h"
#include "Vipipe___024root.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <vector>
#include <random>
#include <deque>
static std::mt19937_64 rng;
static uint32_t g_off = 0;   // the pointers' common offset: most evictions go to the sets around it
static uint32_t R(uint32_t n) { return uint32_t(rng() % n); }
static bool g_real = false;      // MSR[DR] = 0 for the whole run
// the data MMU as the 603e has it (the RTL's comment has the rules); supervisor only
static bool g_ci_ok = false; static uint32_t g_ci_w[8];      // (v50) the line a dcbi decided on, as memory has it
struct Mmu {
  uint64_t tlb[2][32] = {}, itlb[2][32] = {}; uint32_t sr[16] = {}; struct { uint32_t bepi, bl, v, vp, brpn, pp, wimg; } bat[4] = {}, ibat[4] = {};      /* (v57) v is Vs, vp Vp */
  mutable uint32_t wimg = 0;      /* (v50) the last data translation's WIMG (real mode 0011) */ bool dr = false, ir = false, pr = false; uint32_t dlru = 0, ilru = 0;   // (the replacement order: a bit a set)
  static uint64_t ent(uint32_t vsid, uint32_t ea, uint32_t rpn, int c, int pp) { return 1ull << 62 | uint64_t(vsid & 0xFFFFFF) << 38 | uint64_t((ea >> 17) & 0x7FF) << 27 | uint64_t(rpn & 0xFFFFF) << 7 | uint64_t(c) << 6 | pp; }
  bool inbat(uint32_t ea) const { for (int b = 0; b < 4; b++) if ((pr ? bat[b].vp : bat[b].v) && (((ea >> 17) ^ bat[b].bepi) & ~bat[b].bl & 0x7FFF) == 0) return true; return false; }
  int way(uint32_t ea) const { uint32_t set = (ea >> 12) & 31, vs = sr[ea >> 28] & 0xFFFFFF; for (int w = 0; w < 2; w++) { uint64_t e = tlb[w][set]; if ((e >> 62 & 1) && ((e >> 38) & 0xFFFFFF) == vs && ((e >> 27) & 0x7FF) == ((ea >> 17) & 0x7FF)) return w; } return -1; }
  int iway(uint32_t ea) const { uint32_t set = (ea >> 12) & 31, vs = sr[ea >> 28] & 0xFFFFFF; for (int w = 0; w < 2; w++) { uint64_t e = itlb[w][set]; if ((e >> 62 & 1) && ((e >> 38) & 0xFFFFFF) == vs && ((e >> 27) & 0x7FF) == ((ea >> 17) & 0x7FF)) return w; } return -1; }
  // a fetch: 0 ok, 5 the ITLB miss, 6 the ISI
  int xi(uint32_t ea, uint32_t *pa) const {
    *pa = ea >> 12;
    if (!ir) return 0;
    for (int b = 0; b < 4; b++) if ((pr ? ibat[b].vp : ibat[b].v) && (((ea >> 17) ^ ibat[b].bepi) & ~ibat[b].bl & 0x7FFF) == 0) { *pa = ((ibat[b].brpn & ~ibat[b].bl) | ((ea >> 17) & ibat[b].bl)) << 5 | ((ea >> 12) & 31); return ibat[b].pp == 0 ? 6 : 0; }
    uint32_t s = sr[ea >> 28]; if ((s >> 31) || ((s >> 28) & 1)) return 6;
    int w = iway(ea); if (w < 0) return 5;
    uint64_t e = itlb[w][(ea >> 12) & 31]; *pa = (e >> 7) & 0xFFFFF; return (((s >> 30) & 1) && (e & 3) == 0) ? 6 : 0; }
  // 0 ok (pa page in *pa), 1 DSI, 2 load miss, 3 store miss, 4 store to C = 0
  int xl(uint32_t ea, bool st, uint32_t *pa) const {
    wimg = 3;
    if (!dr) { *pa = ea >> 12; return 0; }
    for (int b = 0; b < 4; b++) if ((pr ? bat[b].vp : bat[b].v) && (((ea >> 17) ^ bat[b].bepi) & ~bat[b].bl & 0x7FFF) == 0) {
      wimg = bat[b].wimg; bool rd = bat[b].pp != 0, wr = bat[b].pp == 2; if (st ? !wr : !rd) return 1;
      *pa = ((bat[b].brpn & ~bat[b].bl) | ((ea >> 17) & bat[b].bl)) << 5 | ((ea >> 12) & 31); return 0; }
    uint32_t s = sr[ea >> 28]; if (s >> 31) return 1;
    int w = way(ea); if (w < 0) return st ? 3 : 2;
    uint64_t e = tlb[w][(ea >> 12) & 31]; int pp = e & 3; bool key = (s >> 30) & 1, c = (e >> 6) & 1; wimg = (e >> 2) & 15;
    bool rd = !(key && pp == 0), wr = key ? pp == 2 : pp != 3;
    if (st ? !wr : !rd) return 1;
    if (st && !c) return 4;
    *pa = (e >> 7) & 0xFFFFF; return 0; }
};
static long g_cov[8];      // (v38) update loads, update stores, of them indexed, lmw words, stmw words, lmw / stmw completed, indexed byte / half
static long g_cov75[2];     // (v75) store-then-load blocks made; with a second store
static long g_cov74[6];     // (v74) the call / return patterns made, by kind
static long g_cov59[16];   // (tb59) the SPR blocks: made, d = 1..4, SPRG / SRR / DSISR / DAR, DEC, XER, CR, hashes; DEC reads taken from the pipeline
static long g_cov2[8];     // (v41) CR logicals, mcrf, mfcr, mtcrf, bcctr
static long g_cov3[12];    // (v42) XER: see the COV3 line
static long g_cov4[12];    // (v47) group A's rest: see the COV4 line
static long g_cov5[16];    // (v49) multiply and divide: see the COV5 line
static long g_cov6[24];    // (v50) group C: see the COV6 line
struct Iss {
  uint32_t r[32] = {}, cr = 0, lr = 0, ctr = 0, pc = 0x100; bool ca = false;
  bool so = false, ov = false; uint32_t cnt = 0;      // (v42) XER: SO, OV, the byte count (bits 25-31) beside CA
  uint32_t xer() const { return uint32_t(so) << 31 | uint32_t(ov) << 30 | uint32_t(ca) << 29 | cnt; }
  int xlast = 0;      // (v42) the instruction before: 1 mtxer, 2 mcrxr, 3 an OE form that set OV; (v47) 4 sraw / srawi
  bool lrec = false;  // (v47) the instruction before was a late record form (slw. srw. sraw. srawi.)
  bool mrec = false;  // (v49) ... a record form of multiply / divide
  int mdst = -1;      // (v49) the register a multiply / divide just wrote (the instruction before)
  bool resv = false;  // (v50) the reservation
  uint32_t rsv_ea = 0;      // (cpu-func) its address (the bus bench's snoops keep away from its set)
  int clast = 0;      // (v50) the instruction before: 1 lwarx, 2 stwcx., 3 a byte-reversed load, 4 a byte-reversed store
  bool xpriv = false; uint32_t a_dsisr = 0, a_dar = 0;      // (v50) the program exception is a privileged one; the alignment exception's DSISR / DAR
  uint32_t msr = 0, srr0 = 0, srr1 = 0, sprg[4] = {};
  // an exception's entry (603e, MSR[IP] = 0): 0 the bench's injected fault at 0x200
  uint32_t tg[4] = {}, dmiss = 0, dcmp = 0, imiss = 0, icmp = 0, rpa = 0, sdr1 = 0; bool last_i = false;
  // MSR[TGPR] set: GPR0-3 are the shadows (2.1.2.5): the two banks change places
  void setmsr(uint32_t n) { if ((msr ^ n) & 0x20000) for (int k = 0; k < 4; k++) std::swap(r[k], tg[k]); msr = n; }
  // an exception's entry as the 603e has it (tables 4-8, 4-17, 5-9, 5-11); fea is the miss's address
  int ms = 0; uint32_t m_ea = 0;      // (v38) the step of a cracked instruction (an update form's second uop; lmw / stmw's word)
  void exc(int c) {
    ms = 0;
    static const uint32_t v[12] = {0x200, 0x300, 0x1100, 0x1200, 0x1200, 0x1000, 0x400, 0xC00, 0x700, 0x500, 0x900, 0x600};   // 7 sc, 8 program, 9 external, 10 decrementer, 11 alignment
    if (c == 1) { dsisr = (ft ? 1u << 26 : 1u << 27) | uint32_t(fst) << 25; dar = fea; }      // DSI: direct-store or protection; store
    if (c == 11) { dsisr = a_dsisr; dar = a_dar; }
    bool tm = c >= 2 && c <= 5; uint32_t x = 0;
    if (tm) {
      uint32_t ea = fea, set = (ea >> 12) & 31, seg = mmu.sr[ea >> 28]; bool key = (seg >> 30) & 1, way;
      if (c == 5) { way = (mmu.ilru >> set) & 1; imiss = ea; icmp = 1u << 31 | (seg & 0xFFFFFF) << 7 | ((ea >> 22) & 63); last_i = true; }
      else { int w = mmu.way(ea); way = (w >= 0 && c != 2) ? w : (mmu.dlru >> set) & 1; dmiss = ea; dcmp = 1u << 31 | (seg & 0xFFFFFF) << 7 | ((ea >> 22) & 63); last_i = false; }
      x = (cr & 0xF0000000u) | uint32_t(key) << 19 | uint32_t(c == 5) << 18 | uint32_t(way) << 17 | uint32_t(c == 3 || c == 4) << 16;
    }
    srr0 = pc + (c == 7 ? 4 : 0); srr1 = (msr & 0xFF73u) | x | (c == 8 ? (xpriv ? 0x40000u : 0x80000u) : 0); xpriv = false; setmsr((msr & ~0x6EF33u) | (tm ? 0x20000u : 0)); pc = v[c]; }
  uint32_t hash(bool sec) const { uint32_t ea = last_i ? imiss : dmiss, cmp = last_i ? icmp : dcmp; uint32_t h = (((cmp >> 7) & 0x7FFFF) ^ ((ea >> 12) & 0xFFFF)) & 0x7FFFF; if (sec) h = ~h & 0x7FFFF;
    return (sdr1 & 0xFE000000u) | ((((sdr1 >> 16) & 0x1FF) | ((h >> 10) & (sdr1 & 0x1FF))) << 16) | (h & 0x3FF) << 6; }
  Mmu mmu; int fcause = 0; uint32_t fea = 0;
  // a data access: false on an exception (fcause, fea); else the byte's index in the four backing pages
  bool wild = false;   // a data access in real mode outside the four backing pages: only a wild MSR gets there (see main)
  uint32_t dsisr = 0, dar = 0; bool fst = false, ft = false;
  uint32_t last_ix = 0;      // (v50) the last access's index (for the watch below)
  bool acc(uint32_t ea, bool st, uint32_t *ix) { uint32_t pa; int c = mmu.xl(ea, st, &pa); fst = st; ft = mmu.dr && (mmu.sr[ea >> 28] >> 31) && c == 1 && !mmu.inbat(ea); if (!c && pa > 3) wild = true; if (c) { fcause = c; fea = ea; return false; } *ix = (pa & 3) << 12 | (ea & 0xFFF); last_ix = *ix; return true; }
  std::vector<uint8_t> mem = std::vector<uint8_t>(16384, 0);
  uint32_t rd32(uint32_t a) { return mem[a] << 24 | mem[a + 1] << 16 | mem[a + 2] << 8 | mem[a + 3]; }
  void setcr(int f, uint32_t v) { cr = (cr & ~(0xFu << (28 - 4 * f))) | (v << (28 - 4 * f)); }
  static uint32_t mask(int mb, int me) { uint32_t a = 0xFFFFFFFFu >> mb, b = 0xFFFFFFFFu << (31 - me); return mb <= me ? (a & b) : (a | b); }
  // one instruction; returns the GPR written (-1 none)
  // one instruction of the image (two pages: physical page 1 reads the second); the word comes back in *wo
  // (irq: 9 or 10 when the pipeline took an interrupt in place of this instruction: legal only with MSR[EE])
  int step(const std::vector<uint32_t> &img, bool fault, uint32_t *wo, int irq = 0) {
    mmu.dr = msr & 0x10; mmu.ir = msr & 0x20; mmu.pr = msr & 0x4000; fcause = 0; *wo = 0;
    int xp = xlast; xlast = 0; bool lr0 = lrec; lrec = false; bool mr0 = mrec; mrec = false; int md0 = mdst; mdst = -1; int cl0 = clast; clast = 0;
    if (irq) { if (!(msr & 0x8000)) { fcause = -1; return -1; } if (ms) { fcause = -2; return -1; } fcause = irq; exc(irq); return -1; }      // in place of the instruction, whatever its fetch would do
    uint32_t fpa; { int c = mmu.xi(pc, &fpa); if (c) { fcause = c; fea = pc; exc(c); return -1; } }
    uint32_t w = img[(fpa == 1 ? 1024 : 0) + ((pc >> 2) & 1023)]; *wo = w;
    uint32_t op = w >> 26, d = (w >> 21) & 31, a = (w >> 16) & 31, b = (w >> 11) & 31, xo = (w >> 1) & 0x3FF; bool rc = w & 1;
    int32_t simm = int16_t(w & 0xFFFF); uint32_t uimm = w & 0xFFFF; uint32_t npc = pc + 4; int wr = -1; uint32_t res = 0; bool rec = false;
    auto add = [&](uint32_t x, uint32_t y, uint32_t c, bool setca) { uint64_t s = uint64_t(x) + y + c; if (setca) ca = s >> 32; return uint32_t(s); };
    auto cmp = [&](int f, bool sg, uint32_t x, uint32_t y) { bool lt = sg ? int32_t(x) < int32_t(y) : x < y; bool eq = x == y; setcr(f, (lt ? 8 : eq ? 2 : 4) | so);
      if (so) g_cov3[3]++; if (xp) g_cov3[9]++; };      // (v42) the field's SO bit is XER[SO]
    if (fault) { exc(0); return -1; }
    if (md0 >= 0 && (int(a) == md0 || int(b) == md0 || int(d) == md0)) g_cov5[13]++;      // (v49) a register field names what the multiply / divide before wrote
    uint32_t ix = 0;
#define ACC(EA, ST) do { if (!acc((EA), (ST), &ix)) { exc(fcause); return -1; } } while (0)
    // (v50) the alignment exception: DSISR from the word (table 4-14, today's m_alg), DAR as given
    auto algn = [&](uint32_t wd, uint32_t dar0) {
      uint32_t o = wd >> 26;
      a_dsisr = (o == 31 ? ((wd >> 1) & 3) << 15 | ((wd >> 6) & 1) << 14 | ((wd >> 7) & 15) << 10 : ((wd >> 26) & 1) << 14 | ((wd >> 27) & 15) << 10) | ((wd >> 21) & 31) << 5 | ((wd >> 16) & 31);
      a_dar = dar0; fcause = 11; exc(11); };
    // (v50) group C
    if (op == 31 && (xo == 534 || xo == 790 || xo == 662 || xo == 918 || xo == 20 || xo == 150 || xo == 278 || xo == 246 || xo == 54 || xo == 86 || xo == 1014 || xo == 470 || xo == 982)) {
      uint32_t ea = (a ? r[a] : 0) + r[b];
      switch (xo) {
        case 534: ACC(ea & ~3u, false); res = mem[ix] | mem[ix + 1] << 8 | mem[ix + 2] << 16 | uint32_t(mem[ix + 3]) << 24; wr = d; g_cov6[0]++; clast = 3; break;   // lwbrx
        case 790: ACC(ea & ~1u, false); res = mem[ix] | mem[ix + 1] << 8; wr = d; g_cov6[1]++; clast = 3; break;                                               // lhbrx
        case 662: ACC(ea & ~3u, true); for (int k = 0; k < 4; k++) mem[ix + k] = r[d] >> (8 * k); g_cov6[2]++; clast = 4; break;                                 // stwbrx
        case 918: ACC(ea & ~1u, true); mem[ix] = r[d]; mem[ix + 1] = r[d] >> 8; g_cov6[3]++; clast = 4; break;                                                // sthbrx
        case 20:  if (ea & 3) { algn(w, ea); g_cov6[8]++; return -1; }                                                                                     // lwarx
                  ACC(ea, false); res = rd32(ix); wr = d; resv = true; rsv_ea = ea; g_cov6[4]++; clast = 1; break;
        case 150: if (ea & 3) { algn(w, ea); g_cov6[8]++; return -1; }                                                                                     // stwcx.
#ifdef TBBUS
                  // (cpu-func, TLBX) translated as a store whether or not the reservation is held: "the MPC603e takes the DSI
                  // exception without checking for the reservation" (603e 4.5.3), and so the store miss, as today's core
                  ACC(ea, true);
                  if (resv) { for (int k = 0; k < 4; k++) mem[ix + k] = r[d] >> (24 - 8 * k); g_cov6[5]++; if (cl0 == 1) g_cov6[7]++; } else g_cov6[6]++;
#else
                  if (resv) { ACC(ea, true); for (int k = 0; k < 4; k++) mem[ix + k] = r[d] >> (24 - 8 * k); g_cov6[5]++; if (cl0 == 1) g_cov6[7]++; } else g_cov6[6]++;
#endif
                  setcr(0, (resv ? 2 : 0) | so); resv = false; clast = 2; break;
        case 278: case 246: {                                                                                                                               // dcbt, dcbtst: nothing, a fault included
          uint32_t pa; int c = mmu.xl(ea, false, &pa); if (c) g_cov6[12]++; else if (pa > 3 && mmu.dr && !(mmu.wimg & 0xD)) wild = true; g_cov6[11]++; break; }
        case 54: case 86: ACC(ea, false); g_cov6[xo == 54 ? 13 : 14]++; break;                                                                         // (DAR: the EA itself)                                                                   // dcbst, dcbf
        case 1014: ACC(ea, true); ix &= ~31u;                                                                                                                  // dcbz
                   if (mmu.dr && (mmu.wimg & 0xC)) { algn(w, ea); g_cov6[16]++; return -1; }
                   for (int k = 0; k < 32; k++) mem[ix + k] = 0; g_cov6[15]++; break;
        case 470: if (msr & 0x4000) { xpriv = true; fcause = 8; exc(8); g_cov6[19]++; return -1; }                                                        // dcbi
                  ACC(ea, true); ix &= ~31u;
                  if (!g_ci_ok) { fcause = -3; return -1; }
                  for (int k = 0; k < 8; k++) for (int j = 0; j < 4; j++) { uint8_t v = g_ci_w[k] >> (24 - 8 * j); if (mem[ix + 4 * k + j] != v) g_cov6[18]++; mem[ix + 4 * k + j] = v; }
                  g_ci_ok = false; g_cov6[17]++; break;
        default: g_cov6[20]++; break;                                                                                                                       // icbi
      }
      if (wr >= 0) r[wr] = res;
      pc = npc; return wr; }
    { static const int ok31[] = {0, 32, 266, 778, 40, 10, 8, 138, 136, 104, 28, 60, 444, 412, 316, 124, 476, 284, 24, 536, 23, 151, 339, 467, 83, 146, 210, 978, 1010, 306, 19, 144, 202, 234, 200, 232, 55, 87, 119, 279, 311, 343, 375, 183, 215, 247, 407, 439,
                                   552, 522, 520, 650, 648, 616, 714, 746, 712, 744, 512,      // (v42) the OE forms; mcrxr
                                   792, 824, 26, 954, 922,                                      // (v47) sraw srawi cntlzw extsb extsh
                                   235, 747, 75, 587, 11, 523, 491, 1003, 459, 971,             // (v49) mullw(o) mulhw mulhwu divw(o) divwu(o)
                                   534, 790, 662, 918, 20, 150, 278, 246, 54, 86, 1014, 470, 982};   // (v50) group C
      static const int okp[] = {7, 14, 15, 12, 8, 10, 11, 24, 25, 26, 27, 28, 29, 21, 20, 23, 32, 34, 40, 42, 36, 38, 44, 17, 18, 16, 19, 31, 13, 33, 35, 41, 43, 37, 39, 45, 46, 47};
      bool ok = false; for (int q : okp) ok |= int(op) == q;
      if (op == 19) ok = xo == 16 || xo == 50 || xo == 528 || xo == 0 || xo == 257 || xo == 449 || xo == 193 || xo == 225 || xo == 33 || xo == 289 || xo == 129 || xo == 417;
      if (op == 31) { ok = false; for (int q : ok31) ok |= int(xo) == q; }
      if (ok && op == 31 && (xo == 339 || xo == 467)) { uint32_t n = b << 5 | a;      // the SPRs the prototype has (HASH1 / 2 read-only, the BATs write-only)
        bool rd = n == 1 || n == 8 || n == 9 || n == 26 || n == 27 || (n >= 272 && n <= 275) || (n >= 976 && n <= 982) || n == 25 || n == 18 || n == 19 || n == 22;
        bool wrk = (rd && n != 978 && n != 979) || (n >= 528 && n <= 543);
        ok = xo == 339 ? rd : wrk; }
      if (!ok) { fcause = 8; exc(8); return -1; }                       // the program exception: an illegal word
      if (op == 17) { fcause = 7; exc(7); return -1; } }                // sc
    // (v38) the update forms and the indexed byte / half forms; an update form is two retirements: the access (rD),
    // then rA = the EA of the first (its registers as they were then). lmw / stmw: a word a retirement; a fault at
    // word n leaves the words before it done, and the instruction starts again from its first.
    { bool x31 = op == 31; int sz = -1; bool st = false, upd = false, sx = false;
      if (!x31) switch (op) { case 33: sz = 2; upd = 1; break; case 35: sz = 0; upd = 1; break; case 41: sz = 1; upd = 1; break; case 43: sz = 1; upd = 1; sx = 1; break;
                              case 37: sz = 2; st = 1; upd = 1; break; case 39: sz = 0; st = 1; upd = 1; break; case 45: sz = 1; st = 1; upd = 1; break; }
      else switch (xo) { case 55: sz = 2; upd = 1; break; case 87: sz = 0; break; case 119: sz = 0; upd = 1; break; case 279: sz = 1; break; case 311: sz = 1; upd = 1; break;
                         case 343: sz = 1; sx = 1; break; case 375: sz = 1; sx = 1; upd = 1; break;
                         case 183: sz = 2; st = 1; upd = 1; break; case 215: sz = 0; st = 1; break; case 247: sz = 0; st = 1; upd = 1; break; case 407: sz = 1; st = 1; break; case 439: sz = 1; st = 1; upd = 1; break; }
      if (sz >= 0) {
        if (ms == 1) { r[a] = m_ea; ms = 0; pc = npc; g_cov[st ? 1 : 0]++; if (x31) g_cov[2]++; return a; }
        uint32_t ea0 = (a ? r[a] : 0) + (x31 ? r[b] : uint32_t(simm));
        ACC(ea0 & (sz == 2 ? ~3u : sz == 1 ? ~1u : ~0u), st); uint32_t e = ix;
        if (st) { if (sz == 2) for (int k = 0; k < 4; k++) mem[e + k] = r[d] >> (24 - 8 * k); else if (sz == 1) { mem[e] = r[d] >> 8; mem[e + 1] = r[d]; } else mem[e] = r[d]; }
        else { res = sz == 2 ? rd32(e) : sz == 1 ? uint32_t(mem[e] << 8 | mem[e + 1]) : mem[e]; if (sx) res = uint32_t(int32_t(int16_t(res))); r[d] = res; wr = d; }
        if (upd) { m_ea = ea0; ms = 1; return wr; }
        g_cov[6]++; pc = npc; return wr; }
      if (op == 46 || op == 47) {
        uint32_t ea0 = (a ? r[a] : 0) + simm + 4 * ms; int rr = d + ms;
        if (ms == 0 && (ea0 & 3)) { algn(w, ea0 + 4); g_cov6[op == 46 ? 9 : 10]++; return -1; }      // (v50) the alignment exception (DAR = EA + 4, today's core)
        ACC(ea0 & ~3u, op == 47); uint32_t e = ix;
        if (op == 46) { r[rr] = rd32(e); wr = rr; } else for (int k = 0; k < 4; k++) mem[e + k] = r[rr] >> (24 - 8 * k);
        g_cov[op == 46 ? 3 : 4]++; if (rr == 31) { ms = 0; pc = npc; g_cov[5]++; } else ms++;
        return wr; } }
    switch (op) {
      case 14: res = (a ? r[a] : 0) + simm; wr = d; break;
      case 15: res = (a ? r[a] : 0) + (uimm << 16); wr = d; break;
      case 12: res = add(r[a], simm, 0, true); wr = d; break;
      case 7:  res = uint32_t(int64_t(int32_t(r[a])) * simm); wr = d; g_cov5[3]++; mdst = d; break;      // (v49) mulli
      case 13: res = add(r[a], simm, 0, true); wr = d; rec = true; g_cov[7]++; break;
      case 8:  res = add(~r[a], simm, 1, true); wr = d; break;
      case 10: cmp(d >> 2, false, r[a], uimm); break;
      case 11: cmp(d >> 2, true, r[a], simm); break;
      case 24: res = r[d] | uimm; wr = a; break;
      case 25: res = r[d] | (uimm << 16); wr = a; break;
      case 26: res = r[d] ^ uimm; wr = a; break;
      case 27: res = r[d] ^ (uimm << 16); wr = a; break;
      case 28: res = r[d] & uimm; wr = a; rec = true; break;
      case 29: res = r[d] & (uimm << 16); wr = a; rec = true; break;
      case 21: { int sh = b; uint32_t x = r[d]; uint32_t rot = sh ? (x << sh | x >> (32 - sh)) : x; res = rot & mask((w >> 6) & 31, (w >> 1) & 31); wr = a; rec = rc; break; }
      case 20: { int sh = b; uint32_t x = r[d]; uint32_t rot = sh ? (x << sh | x >> (32 - sh)) : x; uint32_t m = mask((w >> 6) & 31, (w >> 1) & 31); res = (rot & m) | (r[a] & ~m); wr = a; rec = rc; break; }
      case 23: { int sh = r[b] & 31; uint32_t x = r[d]; uint32_t rot = sh ? (x << sh | x >> (32 - sh)) : x; res = rot & mask((w >> 6) & 31, (w >> 1) & 31); wr = a; rec = rc; g_cov4[5]++; break; }   // (v47) rlwnm
      case 32: ACC(((a ? r[a] : 0) + simm) & ~3u, false); res = rd32(ix); wr = d; break;
      case 34: ACC((a ? r[a] : 0) + simm, false); res = mem[ix]; wr = d; break;
      case 40: case 42: { ACC(((a ? r[a] : 0) + simm) & ~1u, false); uint32_t ea = ix; res = mem[ea] << 8 | mem[ea + 1]; if (op == 42) res = uint32_t(int32_t(int16_t(res))); wr = d; break; }
      case 36: { ACC(((a ? r[a] : 0) + simm) & ~3u, true); uint32_t ea = ix; for (int k = 0; k < 4; k++) mem[ea + k] = r[d] >> (24 - 8 * k); break; }
      case 38: ACC((a ? r[a] : 0) + simm, true); mem[ix] = r[d]; break;
      case 44: { ACC(((a ? r[a] : 0) + simm) & ~1u, true); uint32_t ea = ix; mem[ea] = r[d] >> 8; mem[ea + 1] = r[d]; break; }
      case 18: if (w & 1) lr = pc + 4; npc = pc + (int32_t(w << 6) >> 6 & ~3); break;
      case 16: case 19: {
        if (op == 19 && xo == 50) { setmsr((srr1 & 0xFF73u) | (msr & 0x10000u)); npc = srr0 & ~3u; break; }      // rfi
        if (mr0 && ((op == 16 && !(d & 16) && a < 4) || (op == 19 && xo == 0 && a < 4) || (op == 19 && xo != 16 && xo != 528 && xo != 50 && (a < 4 || b < 4)))) g_cov5[11]++;   // (v49)
        if (lr0 && ((op == 16 && !(d & 16) && a < 4) || (op == 19 && xo == 0 && a < 4) || (op == 19 && xo != 16 && xo != 528 && xo != 50 && (a < 4 || b < 4)))) g_cov4[9]++;   // (v47)
        if (op == 19 && xo == 0) { uint32_t v = (cr >> (28 - 4 * (a >> 2))) & 15; setcr(d >> 2, v); g_cov2[1]++; break; }      // (v41) mcrf
        if (op == 19 && xo != 16 && xo != 528) {                                                       // (v41) the CR logicals
          bool x = (cr >> (31 - a)) & 1, y = (cr >> (31 - b)) & 1, r;
          switch (xo) { case 257: r = x && y; break; case 449: r = x || y; break; case 193: r = x != y; break; case 225: r = !(x && y); break;
                        case 33: r = !(x || y); break; case 289: r = x == y; break; case 129: r = x && !y; break; default: r = x || !y; }
          cr = (cr & ~(1u << (31 - d))) | uint32_t(r) << (31 - d); g_cov2[0]++; break; }
        uint32_t bo = d, bi = a; uint32_t tgt = op == 16 ? pc + (simm & ~3) : (op == 19 && xo == 528) ? (ctr & ~3u) : (lr & ~3u); if (op == 19 && xo == 528) g_cov2[4]++;
        if (!(bo & 4)) ctr--;
        if (!(bo & 16) && (bi & 3) == 3) { g_cov3[7]++; if ((cr >> (31 - bi)) & 1) g_cov3[10]++; if (xp) g_cov3[9]++; }
        bool ctr_ok = (bo & 4) || ((ctr != 0) ^ bool(bo & 2));
        bool cond_ok = (bo & 16) || (bool((cr >> (31 - bi)) & 1) == bool(bo & 8));
        if (w & 1) lr = pc + 4;
        if (ctr_ok && cond_ok) npc = tgt; break; }
      case 31:
        // (v49) multiply and divide; mulhw / mulhwu ignore OE (today's decode); a divide by zero or 0x80000000 / -1 gives
        // today's result (ppc_muldiv.sv): divw 0 for a non-negative dividend and -1 for a negative one, -1, divwu 0; OV set
        { uint32_t x9 = xo & 0x1FF; bool oe = xo & 0x200;
          if (x9 == 235 || x9 == 75 || x9 == 11 || x9 == 491 || x9 == 459) {
            int64_t A = int32_t(r[a]), B = int32_t(r[b]); bool ovf = false;
            if (x9 == 235) { int64_t p = A * B; res = uint32_t(p); ovf = p != int64_t(int32_t(res)); g_cov5[0]++; }
            else if (x9 == 75) { res = uint32_t(uint64_t(A * B) >> 32); oe = false; g_cov5[1]++; }
            else if (x9 == 11) { res = uint32_t((uint64_t(r[a]) * r[b]) >> 32); oe = false; g_cov5[2]++; }
            else if (x9 == 491) {
              if (r[b] == 0) { ovf = true; res = int32_t(r[a]) < 0 ? 0xFFFFFFFFu : 0; g_cov5[6]++; }
              else if (r[a] == 0x80000000u && r[b] == 0xFFFFFFFFu) { ovf = true; res = 0xFFFFFFFFu; g_cov5[7]++; }
              else res = uint32_t(int32_t(A / B));
              g_cov5[4]++; }
            else { if (r[b] == 0) { ovf = true; res = 0; g_cov5[6]++; } else res = r[a] / r[b]; g_cov5[5]++; }
            if (oe) { ov = ovf; so = so || ov; g_cov5[8]++; if (ov) { g_cov5[9]++; xlast = 3; } }
            if (rc) { g_cov5[10]++; mrec = true; }
            wr = d; rec = rc; mdst = d; break; } }
        // (v42) the XO-form arithmetic: OE (bit 21, xo's 0x200) sets OV to the signed overflow, worked out here on the
        // exact signed value (not the adder's sign rule), and SO |= OV
        if ((xo & 0x1FF) == 266 || (xo & 0x1FF) == 40 || (xo & 0x1FF) == 10 || (xo & 0x1FF) == 8 || (xo & 0x1FF) == 138 || (xo & 0x1FF) == 136 ||
            (xo & 0x1FF) == 104 || (xo & 0x1FF) == 202 || (xo & 0x1FF) == 234 || (xo & 0x1FF) == 200 || (xo & 0x1FF) == 232) {
          int64_t A = int32_t(r[a]), B = int32_t(r[b]), c = ca, sv = 0; uint32_t x9 = xo & 0x1FF; bool oe = xo & 0x200;
          if ((x9 == 138 || x9 == 136 || x9 >= 200) && (xp == 1 || xp == 2)) g_cov3[8]++;
          if ((x9 == 138 || x9 == 136 || x9 >= 200) && xp == 4) g_cov4[8]++;      // (v47) right behind sraw / srawi
          switch (x9) {
            case 266: res = r[a] + r[b]; sv = A + B; break;
            case 40:  res = r[b] - r[a]; sv = B - A; break;
            case 10:  res = add(r[a], r[b], 0, true); sv = A + B; break;
            case 8:   res = add(~r[a], r[b], 1, true); sv = B - A; break;
            case 138: res = add(r[a], r[b], ca, true); sv = A + B + c; break;
            case 136: res = add(~r[a], r[b], ca, true); sv = B - A - 1 + c; break;
            case 104: res = 0 - r[a]; sv = -A; break;
            case 202: res = add(r[a], 0, ca, true); sv = A + c; g_cov[7]++; break;
            case 234: res = add(r[a], 0xFFFFFFFFu, ca, true); sv = A + c - 1; g_cov[7]++; break;
            case 200: res = add(~r[a], 0, ca, true); sv = -A - 1 + c; g_cov[7]++; break;
            default:  res = add(~r[a], 0xFFFFFFFFu, ca, true); sv = -A - 2 + c; g_cov[7]++; break;      // 232
          }
          if (oe) { ov = sv != int64_t(int32_t(res)); so = so || ov; g_cov3[0]++; if (ov) { g_cov3[1]++; xlast = 3; } }
          wr = d; rec = rc; break;
        }
        switch (xo) {
          case 512: setcr(d >> 2, uint32_t(so) << 3 | uint32_t(ov) << 2 | uint32_t(ca) << 1); so = ov = ca = false; g_cov3[4]++; xlast = 2; break;   // (v42) mcrxr
          case 0:   cmp(d >> 2, true, r[a], r[b]); break;
          case 32:  cmp(d >> 2, false, r[a], r[b]); break;
          case 28:  res = r[d] & r[b]; wr = a; rec = rc; break;
          case 60:  res = r[d] & ~r[b]; wr = a; rec = rc; break;
          case 444: res = r[d] | r[b]; wr = a; rec = rc; break;
          case 412: res = r[d] | ~r[b]; wr = a; rec = rc; break;
          case 316: res = r[d] ^ r[b]; wr = a; rec = rc; break;
          case 124: res = ~(r[d] | r[b]); wr = a; rec = rc; break;
          case 476: res = ~(r[d] & r[b]); wr = a; rec = rc; break;
          case 284: res = ~(r[d] ^ r[b]); wr = a; rec = rc; break;
          case 24:  res = (r[b] & 0x20) ? 0 : r[d] << (r[b] & 31); wr = a; rec = rc; if (rc) { g_cov4[6]++; lrec = true; } break;      // (v47) Rc
          case 536: res = (r[b] & 0x20) ? 0 : r[d] >> (r[b] & 31); wr = a; rec = rc; if (rc) { g_cov4[6]++; lrec = true; } break;
          case 792: case 824: {                                                                               // (v47) sraw, srawi
            uint32_t n = xo == 824 ? b : r[b] & 63, x = r[d]; bool ng = int32_t(x) < 0;
            if (n >= 32) { res = ng ? 0xFFFFFFFFu : 0; ca = ng; g_cov4[2]++; }
            else { res = uint32_t(int32_t(x) >> n); ca = ng && n && (x & ((1u << n) - 1)); }
            wr = a; rec = rc; g_cov4[xo == 824 ? 1 : 0]++; if (ca) g_cov4[3]++; if (rc) { g_cov4[6]++; lrec = true; } xlast = 4; break; }
          case 26:  { uint32_t x = r[d]; res = x ? uint32_t(__builtin_clz(x)) : 32; wr = a; rec = rc; g_cov4[4]++; break; }      // (v47) cntlzw
          case 954: res = uint32_t(int32_t(int8_t(r[d] & 0xFF))); wr = a; rec = rc; g_cov4[7]++; break;               // (v47) extsb
          case 922: res = uint32_t(int32_t(int16_t(r[d] & 0xFFFF))); wr = a; rec = rc; g_cov4[7]++; break;            // (v47) extsh
          case 23:  ACC(((a ? r[a] : 0) + r[b]) & ~3u, false); res = rd32(ix); wr = d; break;
          case 151: { ACC(((a ? r[a] : 0) + r[b]) & ~3u, true); uint32_t ea = ix; for (int k = 0; k < 4; k++) mem[ea + k] = r[d] >> (24 - 8 * k); break; }
          case 339: { uint32_t n = b << 5 | a;
            if (n == 1) { g_cov3[5]++; if (xp) g_cov3[9]++; }
            res = n == 1 ? xer() : n == 8 ? lr : n == 9 ? ctr : n == 26 ? srr0 : n == 27 ? srr1 : n >= 272 && n <= 275 ? sprg[n - 272] : n == 976 ? dmiss : n == 977 ? dcmp : n == 978 ? hash(false) : n == 979 ? hash(true) :
                  n == 980 ? imiss : n == 981 ? icmp : n == 982 ? rpa : n == 25 ? sdr1 : n == 18 ? dsisr : n == 19 ? dar : 0; wr = d; break; }
          case 83:  res = msr; wr = d; break;
          case 19:  res = cr; wr = d; g_cov2[2]++; if (lr0) g_cov4[10]++; break;                                // (v41) mfcr
          case 144: { uint32_t fxm = (w >> 12) & 255, mk = 0; for (int k = 0; k < 8; k++) if (fxm & (0x80 >> k)) mk |= 0xF0000000u >> (4 * k); cr = (cr & ~mk) | (r[d] & mk); g_cov2[3]++; break; }   // mtcrf
          case 146: setmsr(r[d]); break;
          case 467: { uint32_t n = b << 5 | a, v = r[d];
            if (n == 18) dsisr = v; else if (n == 19) dar = v;
            if (n == 1) { so = v >> 31 & 1; ov = v >> 30 & 1; ca = v >> 29 & 1; cnt = v & 0x7F; g_cov3[6]++; xlast = 1; }      // (v42) mtxer
            if (n == 8) lr = v; else if (n == 9) ctr = v; else if (n == 26) srr0 = v; else if (n == 27) srr1 = v; else if (n >= 272 && n <= 275) sprg[n - 272] = v;
            else if (n == 976) dmiss = v; else if (n == 977) dcmp = v; else if (n == 980) imiss = v; else if (n == 981) icmp = v; else if (n == 982) rpa = v;      /* (tb59, 2026-11-30) RPA reads back as written, as today's core (ppc_core.sv 5259 / 2136-2149) and the 603e's table 2-7 (R, bit 23); tlbld reads its fields */ else if (n == 25) sdr1 = v;
            else if (n >= 528 && n <= 543) { auto &bt = n < 536 ? mmu.ibat[(n - 528) >> 1] : mmu.bat[(n - 536) >> 1];
              if (!(n & 1)) { bt.bepi = v >> 17; bt.bl = (v >> 2) & 0x7FF; bt.v = (v >> 1) & 1; bt.vp = v & 1; } else { bt.brpn = v >> 17; bt.pp = v & 3; bt.wimg = (v >> 3) & 15; } }
            break; }
          case 210: mmu.sr[(w >> 16) & 15] = r[d]; break;                                                     // mtsr
          case 978: case 1010: {                                                                              // tlbld, tlbli: the way SRR1[WAY] names
            uint32_t ea = r[b], set = (ea >> 12) & 31, cmp = xo == 1010 ? icmp : dcmp; int way = (srr1 >> 17) & 1;
            uint64_t e = uint64_t(cmp >> 31) << 62 | uint64_t((cmp >> 7) & 0xFFFFFF) << 38 | uint64_t((ea >> 17) & 0x7FF) << 27 | uint64_t(rpa >> 12) << 7 | uint64_t((rpa >> 7) & 1) << 6 | uint64_t((rpa >> 3) & 15) << 2 | (rpa & 3);
            if (xo == 1010) { mmu.itlb[way][set] = e; mmu.ilru = (mmu.ilru & ~(1u << set)) | uint32_t(!way) << set; }
            else { mmu.tlb[way][set] = e; mmu.dlru = (mmu.dlru & ~(1u << set)) | uint32_t(!way) << set; }
            break; }
          case 306: { uint32_t set = (r[b] >> 12) & 31; mmu.tlb[0][set] = mmu.tlb[1][set] = mmu.itlb[0][set] = mmu.itlb[1][set] = 0; break; }   // tlbie
        }
        break;
    }
    if (wr >= 0) r[wr] = res;
    if (rec) { setcr(0, (int32_t(res) < 0 ? 8 : res == 0 ? 2 : 4) | so); if (so) g_cov3[2]++; if (xp) g_cov3[9]++; }      // (v42) CR0's SO: XER[SO] after the instruction
    pc = npc; return wr;
  }
};
// registers: r1 .. r7 data, r8 .. r11 pointers into the mapped pages (kept word-aligned there by masking)
static uint32_t I(uint32_t op, uint32_t d, uint32_t a, uint32_t lo) { return op << 26 | d << 21 | a << 16 | (lo & 0xFFFF); }
static uint32_t X(uint32_t d, uint32_t a, uint32_t b, uint32_t xo, uint32_t rc = 0) { return 31u << 26 | d << 21 | a << 16 | b << 11 | xo << 1 | rc; }
static uint32_t g_sr[16];
static uint32_t g_far[6];             // code pages elsewhere: the program is every page's contents
static uint32_t g_pool[8], g_bat[2];   // the pointers' pages: r8 .. r10 in the TLB's, r11 in a BAT's
static std::vector<uint32_t> prog(int n) {
  std::vector<uint32_t> p(2048, I(24, 0, 0, 0));
  const uint32_t RFI = 19u << 26 | 50u << 1;
  for (int q = 1024; q < 2048; q++) p[q] = RFI;      // the second image: the TLB misses' vectors (0x1000, 0x1100, 0x1200) and nothing else
  std::vector<char> prot(1024, 0);
  std::vector<int> far;
  auto dreg = [] { return 1 + R(7); }; auto preg = [] { return 8 + R(4); };
  // 0x100: to the set-up at 0x500 (every TLB set invalidated, the segment registers, IBAT0 and two DBATs, MSR's IR
  // and DR, the pointers, the data registers), then the blocks from 0x700 on. All of it by instructions: no port.
  // (v36: the two "skip" handlers add 4 through r1. Since v30 the DSI handler's "addi r0, r0, 4" was li r0, 4: every DSI
  //  returned to address 4 and ran the set-up again. Model and RTL agreed, so nothing failed; the skip was never run.)
  // 0x200: the injected fault: rfi (again). 0x300: DSI: skip the instruction; SRR0 / SRR1 kept in SPRG2 / 3 over a
  // real-mode load (so that the injected fault may hit it), r0 in SPRG0. 0x400: ISI: to a block of page 0.
  // The second image (physical page 1): the three TLB misses' handlers, on the shadow registers (TGPR). The page
  // table is a rule: a data page's frame is (its number + 1) mod 4, read-only if EA bits 15 and 14 are both set,
  // C = 0 from a load miss and 1 from a store miss; a code page's frame is the program's.
  auto MT = [](int rs, int n) { return X(rs, n & 31, n >> 5, 467); }; auto MF = [](int rd, int n) { return X(rd, n & 31, n >> 5, 339); };
  auto RL = [](int ra, int rs, int sh, int mb, int me) { return 21u << 26 | rs << 21 | ra << 16 | sh << 11 | mb << 6 | me << 1; };
  p[0x40] = 18u << 26 | ((0x1400 - 0x100) & 0x03FFFFFC);      // reset: to the set-up in the second image (real mode, physical page 1)
  int i = 1024 + 0x100;
  p[i++] = I(14, 1, 0, 0); p[i++] = I(14, 2, 0, 32); p[i++] = X(2, 9, 0, 467); p[i++] = X(0, 0, 1, 306); p[i++] = I(14, 1, 1, 0x1000); p[i++] = 16u << 26 | 16u << 21 | ((-2 * 4) & 0xFFFC);
  for (int k = 0; k < 16; k++) { p[i++] = I(15, 1, 0, g_sr[k] >> 16); p[i++] = I(24, 1, 1, g_sr[k] & 0xFFFF); p[i++] = 31u << 26 | 1u << 21 | k << 16 | 210u << 1; }
  { p[i++] = I(14, 1, 0, 3); p[i++] = MT(1, 528);      /* (v57) Vs and Vp: the user-state window fetches from block 0 too */ p[i++] = I(15, 1, 0, 0x1234); p[i++] = I(24, 1, 1, 2); p[i++] = MT(1, 529);          // IBAT0: block 0 -> 0x12340000, valid, read / write
    for (int b = 0; b < 2; b++) { uint32_t u = (g_bat[b] >> 5) << 17 | 3, l = b ? 1 : 2 | (R(3) == 0 ? (R(2) ? 0x20u : 0x40u) : 0);
#ifdef TBBUS
      l &= ~0x60u;
#endif
   /* (v50) DBAT0 now and then I or W */ p[i++] = I(15, 1, 0, u >> 16); p[i++] = I(24, 1, 1, u & 0xFFFF); p[i++] = MT(1, 536 + 2 * b); p[i++] = I(14, 1, 0, l); p[i++] = MT(1, 537 + 2 * b); } }
  { uint32_t sd = R(65536) << 16 | R(512); p[i++] = I(15, 1, 0, sd >> 16); p[i++] = I(24, 1, 1, sd & 0xFFFF); p[i++] = MT(1, 25); }      // SDR1
  { uint32_t off = R(256) * 4; g_off = off;      // one offset; r8 .. r10 on pages of the pool, r11 in a BAT's block (real mode: pages 0 .. 3)
    for (int k = 8; k < 12; k++) { uint32_t v = (g_real ? uint32_t(k - 8) : k == 11 ? g_bat[R(8) == 0] : g_pool[R(8)]) << 12 | off; p[i++] = I(15, k, 0, v >> 16); p[i++] = I(24, k, k, v & 0xFFFF); } }
  for (int k = 1; k < 8; k++) { p[i++] = I(15, k, 0, R(65536)); p[i++] = I(24, k, k, R(65536)); }
  p[i++] = I(14, 0, 0, 300); p[i++] = MT(0, 22);                                  // DEC
  p[i++] = I(14, 0, 0, 1000 * 4); p[i++] = X(0, 8, 0, 467);                         // LR: a valid place (the wrap). A blr before any bl went to 0, slid to the reset branch
                                                                                    // and ran the second image's offsets translated: an rfi there, taken by an interrupt, returns to itself for ever
  p[i++] = I(14, 0, 0, 0x248 * 4); p[i++] = MT(0, 26); p[i++] = I(15, 0, 0, 0); p[i++] = I(24, 0, 0, g_real ? 0x8000 : 0x8030); p[i++] = MT(0, 27); p[i++] = RFI;   // rfi into the program: EE on, translation on
  if (i > 2047) { std::printf("FAIL bench: the set-up code is %d words\n", i - 1024 - 0x100); std::exit(1); }
  i = 0;
  { int h = 1024;                // 0x1000: the ITLB miss
    p[h++] = MF(3, 27); p[h++] = MF(3, 981); p[h++] = MF(3, 978); p[h++] = MF(3, 979);
    p[h++] = MF(0, 980); p[h++] = I(15, 1, 0, 0x1234); p[h++] = I(24, 1, 1, 2); p[h++] = MT(1, 982); p[h++] = X(0, 0, 0, 1010); p[h++] = RFI;
    for (int st = 0; st < 2; st++) { h = 1024 + 0x40 + 0x40 * st;      // 0x1100: the DTLB miss on load; 0x1200: on store (and a store to C = 0)
      p[h++] = MF(3, 27); p[h++] = MF(3, 977); p[h++] = MF(3, 978); p[h++] = MF(3, 979);
      p[h++] = MF(0, 976); p[h++] = I(14, 1, 0, 0x1000); p[h++] = RL(1, 1, 0, 18, 19); p[h++] = RL(2, 0, 17, 31, 31); p[h++] = RL(3, 0, 18, 31, 31); p[h++] = X(2, 2, 3, 28);
      p[h++] = I(24, 1, 1, st ? 0x82 : 0x02); p[h++] = X(1, 1, 2, 444);
      // (v50) WIMG's I where EA bits 16 and 17 are both set, W where 18 and 19 are (each rotated to its place in RPA)
#ifdef TBBUS
      // (cpu-func) with the memory ports every page is cacheable and copy-back: the bench's four physical pages are reached
      // through many mappings, and a cache-inhibited mapping of a page another maps cacheable reads memory under a modified
      // line (boundedly undefined, 603e 3.6.4.1). I and W are benched elsewhere (the differential bench, the replay).
      for (int k = 0; k < 8; k++) p[h++] = 0x60000000;
#else
      p[h++] = RL(2, 0, 21, 26, 26); p[h++] = RL(3, 0, 20, 26, 26); p[h++] = X(2, 2, 3, 28); p[h++] = X(1, 1, 2, 444);
      p[h++] = RL(2, 0, 20, 25, 25); p[h++] = RL(3, 0, 19, 25, 25); p[h++] = X(2, 2, 3, 28); p[h++] = X(1, 1, 2, 444);
#endif
      p[h++] = MT(1, 982); p[h++] = X(0, 0, 0, 978); p[h++] = RFI; } }
  // (v34) the injected fault's handler: plain rfi, or first a tlbie of the page it returns to (r0 kept in SPRG1)
  if (R(2)) p[0x80] = RFI; else { int h = 0x80; p[h++] = X(0, 17, 8, 467); p[h++] = X(0, 26, 0, 339); p[h++] = X(0, 0, 0, 306); p[h++] = X(0, 17, 8, 339); p[h++] = RFI; }
  { int h = 0xC0; p[h++] = X(0, 16, 8, 467); p[h++] = MF(0, 18); p[h++] = MF(0, 19); p[h++] = X(1, 17, 8, 467); p[h++] = X(0, 26, 0, 339); p[h++] = I(14, 1, 0, 4); p[h++] = X(0, 0, 1, 266); p[h++] = X(1, 17, 8, 339); p[h++] = X(0, 18, 8, 467); p[h++] = X(0, 27, 0, 339); p[h++] = X(0, 19, 8, 467);
    p[h++] = I(32, 0, 0, (g_pool[0] & 3) << 12 | 0x10); p[h++] = X(0, 18, 8, 339); p[h++] = X(0, 26, 0, 467); p[h++] = X(0, 19, 8, 339); p[h++] = X(0, 27, 0, 467); p[h++] = X(0, 16, 8, 339); p[h++] = RFI; }
  // (v50) ... with a touch in real mode (WIMG 0011: nothing) of the line the DSI handler reads, and icbi of the line it returns to
  { int h = 0x140; p[h++] = X(0, 16, 8, 467); p[h++] = I(14, 0, 0, (g_pool[0] & 3) << 12 | 0x10); p[h++] = X(0, 0, 0, R(2) ? 278 : 246);
    p[h++] = MF(0, 26); p[h++] = X(0, 0, 0, 982); p[h++] = X(0, 0, 0, 491); p[h++] = X(0, 16, 8, 339); p[h++] = RFI; }   // 0x500: the external interrupt (v49: SRR0 / SRR0, divw)
  { int h = 0x1C0; p[h++] = X(0, 16, 8, 467); p[h++] = MF(0, 27); p[h++] = X(1, 17, 8, 467); p[h++] = MF(0, 26); p[h++] = I(14, 1, 0, 4); p[h++] = X(0, 0, 1, 266); p[h++] = X(1, 17, 8, 339); p[h++] = MT(0, 26); p[h++] = X(0, 16, 8, 339); p[h++] = RFI; }   // 0x700: the program exception: SRR1 read, the word skipped
  { int h = 0x200; p[h++] = X(0, 16, 8, 467); p[h++] = MF(0, 26); p[h++] = X(0, 0, 0, 459); p[h++] = I(14, 0, 0, 100 + R(900)); p[h++] = MT(0, 22); p[h++] = X(0, 16, 8, 339); p[h++] = RFI;
    p[0x240] = 18u << 26 | (((0x200 - 0x240) * 4) & 0x03FFFFFC); }                     // 0x900: the decrementer, set again (v49: with divwu SRR0 / SRR0; v50: its body at 0x800)
  // (v50) 0x600: the alignment exception: DSISR and DAR read (the retirements check them), the instruction skipped
  { int h = 0x180; p[h++] = X(0, 16, 8, 467); p[h++] = MF(0, 18); p[h++] = MF(0, 19); p[h++] = X(1, 17, 8, 467); p[h++] = MF(0, 26); p[h++] = I(14, 1, 0, 4);
    p[h++] = X(0, 0, 1, 266); p[h++] = X(1, 17, 8, 339); p[h++] = MT(0, 26); p[h++] = X(0, 16, 8, 339); p[h++] = RFI; }
  p[0x300] = RFI;                                                                        // 0xC00: sc
  // (v37) the blocks: words 0x248 .. 0x2FF and 0x344 .. 999 (316 words; 0x300 is sc's vector, 0x304 .. 0x343 the ISI's
  // landing slots). The end of the first part is filled with branches over the gap.
  for (i = 0x248; i < 1000; i++) {
    if (i >= 0x2E0 && i < 0x344) { for (; i < 0x300; i++) p[i] = 18u << 26 | (((0x344 - i) * 4) & 0x03FFFFFC); i = 0x344; }
    uint32_t k = R(100), w; int sp = R(50);
#ifdef TB74R
    if (R(5) == 0 && i < 970) {       // (v75) a store, then a load of its word zero to two instructions later: whole word, or part of it either way
      static const int so[] = {36, 36, 38, 44}, lo[] = {32, 32, 34, 40, 42}; int pr = preg(), s = so[R(4)], l = lo[R(5)]; uint32_t dd = R(64) * 4; g_cov75[0]++;
      p[i++] = I(s, dreg(), pr, dd + (s == 38 ? R(4) : s == 44 ? R(2) * 2 : 0));
      if (R(3) == 0) { bool sb = R(2); p[i++] = I(sb ? 38 : 36, dreg(), pr, dd + (sb ? R(4) : 0)); g_cov75[1]++; }      // a second store to the word (a word store stays aligned: the model masks an unaligned address, group F)
      for (int z = R(3) ? 0 : 1 + R(2); z > 0; z--) { int dr = dreg(); p[i++] = I(14, dr, dr, R(65536)); }      // two in three right behind the store
      w = I(l, dreg(), pr, dd + (l == 34 ? R(4) : l == 32 ? 0 : R(2) * 2));
    } else
#endif
#ifdef TB74R
    if (R(10) == 0 && i < 970) {       // (v74) calls and returns: the return stack's cases
      int q = R(6), rD = dreg(); g_cov74[q]++;
      auto B = [](int words, int lk) { return 18u << 26 | uint32_t(words * 4) | uint32_t(lk); };
      const uint32_t BLR = 19u << 26 | 20u << 21 | 16 << 1;
      if (q == 0) { p[i++] = B(2, 1); p[i++] = B(5, 0); p[i++] = X(rD, 8, 0, 339); p[i++] = I(14, rD, rD, 20); p[i++] = X(rD, 8, 0, 467); w = BLR; }      // LR moved before the return: the stack's address is wrong
      else if (q == 1) { p[i++] = B(2, 1); p[i++] = B(3, 0); p[i++] = BLR | 1; w = I(14, rD, rD, 0); }                                                   // blrl: pops and pushes in place
      else if (q == 2) { p[i++] = B(2, 1); p[i++] = B(3, 0); p[i++] = 19u << 26 | (R(2) ? 12u : 4u) << 21 | R(32) << 16 | 16 << 1; w = I(14, rD, rD, 0); } // a conditional bclr: not predicted
      else if (q == 3) { p[i++] = B(2, 1); p[i++] = B(6, 0); p[i++] = X(rD, 8, 0, 339); p[i++] = B(3, 1); p[i++] = X(rD, 8, 0, 467); p[i++] = BLR; w = BLR; } // nested, LR saved and put back
      else if (q == 4) { p[i++] = 16u << 26 | 20u << 21 | 31u << 16 | 4 | 1; p[i++] = B(2, 1); p[i++] = B(3, 0); p[i++] = X(rD, 8, 0, 339); w = BLR; }     // bcl 20,31,+4 (a push with no return), then a call
      else { p[i++] = B(3, 1); p[i++] = B(2, 1); p[i++] = B(2, 0); w = BLR; }                                                                             // one routine called twice in a row
    } else
#endif
    if ((sp == 0 || sp == 20 || sp == 21 || sp == 49 || R(6) == 0) && i < 980) {      // (tb59) an SPR written, d - 1 others, the SPR read (d = 1 .. 4; v33's SPRG block is its d = 1, 2)
      static const int g1[] = {272, 273, 274, 275, 26, 27, 18, 19}, hw[] = {976, 977, 980, 981, 25, 982};
      int c = R(12), d = 1 + R(4), rs = dreg(), rd = dreg(), wn, rn; g_cov59[0]++; g_cov59[d]++;
#ifdef TB59_NOMSR
      if (c >= 10) c = R(10);
#endif
      if (c >= 10) {      // (tb59, review of v61) mtmsr changing MSR[EE] (10) or MSR[TGPR] (11), d - 1 others, then back
        for (int z = 1; z <= 2 * d + 6; z++) prot[i + z] = 1;
        p[i++] = X(0, 0, 0, 83); p[i++] = c == 10 ? I(26, 0, 0, 0x8000) : I(25, 0, 0, 0x0002); p[i++] = X(0, 0, 0, 146);      // mfmsr; xori EE / oris TGPR; mtmsr
        for (int z = 1; z < d; z++) { int o = 1 + R(3); p[i++] = I(14, o, o, R(65536)); }                              // writes to r1 .. r3 (shadows under TGPR)
        p[i++] = X(0, 0, 0, 83); p[i++] = c == 10 ? I(26, 0, 0, 0x8000) : I(27, 0, 0, 0x0002); w = X(0, 0, 0, 146);      // mfmsr; xori EE / xoris TGPR; mtmsr
        g_cov59[c + 1]++; p[i] = w; continue; }
      if (c <= 3) { wn = g1[R(8)]; rn = R(4) ? wn : g1[R(8)]; g_cov59[5]++; }                         // the SPRGs, SRR0 / SRR1, DSISR / DAR (now and then another one read)
      else if (c == 4) { wn = rn = 22; p[i++] = I(14, rs, 0, 100 + R(900)); g_cov59[6]++; }           // DEC
      else if (c == 5) { wn = rn = 1; g_cov59[7]++; }                                                 // XER
      else if (c == 6) { wn = rn = -1; g_cov59[8]++; }                                                // CR: mtcrf, mfcr
      else if (c == 7) { wn = rn = 982; g_cov59[9]++; }                                               // RPA (its read drops bits 20-23 and 29)
#ifdef TB59H
      else if (c == 8) { wn = R(2) ? 976 : 977; rn = 978 + R(2); g_cov59[9]++; }                     // (TB59H) DMISS / DCMP, then a hash
#endif
      else { wn = hw[R(6)]; rn = R(2) ? 978 + R(2) : wn == 982 ? 982 : wn; g_cov59[9]++;              // the hashes' inputs, RPA; SDR1 written with its own value
             if (wn == 25) p[i++] = X(rs, 25 & 31, 25 >> 5, 339); }
      if (wn == -1) p[i++] = 31u << 26 | rs << 21 | (R(255) + 1) << 12 | 144u << 1; else p[i++] = X(rs, wn & 31, wn >> 5, 467);
      for (int z = 1; z < d; z++) { int o = dreg(); while (o == rs || o == rd) o = dreg(); p[i++] = I(14, o, o, R(65536)); }
      w = rn == -1 ? X(rd, 0, 0, 19) : X(rd, rn & 31, rn >> 5, 339); }
    else if (sp == 4 && !g_real && i < 990) { int pr = preg(); p[i++] = X(0, 0, pr, 306); w = I(R(2) ? 36 : 32, dreg(), pr, R(64) * 4); }      // (v37) tlbie of a pointer's page, then a store or a load through it
    else if (sp >= 5 && sp <= 8 && i < 985) {            // (v38) an update form on a pointer (r8 .. r10), a word-aligned move; indexed through r0
      int pr = 8 + R(3), q = R(7); int32_t dd = g_real ? R(16) * 4 : (R(32) - 16) * 4; int dr = dreg();
      static const int iop[] = {33, 35, 41, 43, 37, 39, 45}, xop[] = {55, 119, 311, 375, 183, 247, 439};
      if (R(3) == 0 && q < 4) { int o = dreg(); p[i++] = I(14, o, o, R(65536)); }                    // a producer just ahead
      if (R(2)) w = I(iop[q], dr, pr, dd); else { p[i++] = I(14, 0, 0, dd); prot[i] = 1; w = X(dr, pr, 0, xop[q]); }
      if (R(2)) { p[i++] = w; w = R(2) ? I(32, dreg(), pr, 0) : I(14, dreg(), q < 4 ? dr : pr, R(65536)); }      // the pointer or the value used at once
      if (g_real) { p[i++] = w; w = 21u << 26 | pr << 21 | pr << 16 | 0 << 11 | 19 << 6 | 29 << 1; } }
    else if ((sp == 9 || sp == 12) && i < 975) {                       // (v38) lmw / stmw; r12 .. r31 are lmw's
      int pr = preg(); uint32_t dd = R(32) * 4; int q = R(6);
      int hi = R(4) ? 31 - R(6) : 12 + R(20);
      if (q == 0) w = I(46, hi, pr, R(4) == 0 ? dd + 1 + R(3) : dd);      // (v50) now and then not word-aligned: the alignment exception
      else if (q == 1 || q == 5) {       // the line brought in by a store, producers of rS .. just ahead, stmw, and the words read back by lmw
        int n = 1 + R(3); if (hi + n > 32) hi = 32 - n; int rs = hi - (hi > 12 ? R(2) : 0);
        p[i++] = I(36, dreg(), pr, dd); if (R(2)) p[i++] = I(36, dreg(), pr, dd + 4 * (31 - rs));
        for (int j = 0; j < n; j++) p[i++] = I(14, hi + j, dreg(), R(65536));
        p[i++] = I(47, rs, pr, dd); w = I(46, rs, pr, dd); }
      else if (q == 4) {                 // a sign-extending load's value stored by one of stmw's later steps (the line warm), and read back
        int x = 2 + R(6), rs = x - 1 - R(x > 3 ? 3 : x - 1); int pq = preg();
        p[i++] = I(36, dreg(), pr, dd); p[i++] = I(36, dreg(), pr, dd + 4 * (x - rs));
        p[i++] = I(42, x, pq, R(128) * 2); p[i++] = I(47, rs, pr, dd); w = I(32, dreg(), pr, dd + 4 * (x - rs)); }
      else if (q == 2) { p[i++] = I(46, hi, pr, dd); if (R(2)) { int o = dreg(); p[i++] = I(14, o, o, R(65536)); } w = I(47, R(2) ? hi : 31 - R(4), preg(), R(32) * 4 + (R(4) == 0 ? 1 + R(3) : 0)); }
      else { int rs = R(4) ? 31 - R(8) : 1 + R(31); int o = dreg(); if (R(2)) p[i++] = I(14, o, o, R(65536)); w = I(47, rs, pr, R(4) == 0 ? dd + 1 + R(3) : dd); if (R(2)) { p[i++] = w; w = X(dreg(), 12 + R(20), dreg(), 266); } } }
    else if (sp == 10 && i < 990) {                      // (v38) the indexed byte and half forms, through r0
      static const int xop[] = {87, 279, 343, 215, 407}; int q = R(5); uint32_t dd = q == 0 || q == 3 ? R(256) : R(128) * 2;
      p[i++] = I(14, 0, 0, dd); prot[i] = 1; w = X(dreg(), preg(), 0, xop[q]); }
    else if ((sp == 13 || sp == 14 || sp == 15) && i < 985) {      // (v41) compares / record forms / mtcrf, a CR logical or mcrf at once or one later, a branch on its bit; mfcr
      static const int cx[] = {257, 449, 193, 225, 33, 289, 129, 417};
      int f1 = R(8), q = R(8); q = q < 3 ? 0 : q == 3 ? 1 : q; bool rcf = q == 0 && R(4); int bt = R(32), ba = R(3) ? f1 * 4 + R(4) : R(32), bb = R(3) == 0 ? f1 * 4 + R(4) : R(32);
      if (q == 0) { p[i++] = I(28, dreg(), dreg(), R(65536)); if (R(3) == 0) p[i++] = 31u << 26 | dreg() << 21 | (128 | R(128)) << 12 | 144u << 1; }   // andi.: field 0; (v43) now and then mtcrf on field 0 at once
      else if (q == 1) { p[i++] = 31u << 26 | dreg() << 21 | R(256) << 12 | 144u << 1; }                  // mtcrf of a data register under a random mask
      else { p[i++] = I(R(2) ? 11 : 10, f1 << 2, dreg(), R(65536)); if (q == 2) p[i++] = X(R(8) << 2, dreg(), dreg(), R(2) ? 0 : 32); }
      if (rcf) { if (R(2)) ba = R(4); else bb = R(4); }      // a record form, then at once a CR logical on a bit of field 0
      if (!rcf && R(4) == 0) { int o = dreg(); p[i++] = I(14, o, o, R(65536)); }
      int k2 = rcf ? 2 + R(5) : R(8);
      if (k2 == 0) p[i++] = 19u << 26 | (R(8) << 2) << 21 | (R(2) ? f1 << 2 : R(8) << 2) << 16;           // mcrf
      else if (k2 == 1) p[i++] = X(dreg(), 0, 0, 19);                                                     // mfcr
      else if (k2 < 7) { p[i++] = 19u << 26 | bt << 21 | ba << 16 | bb << 11 | cx[R(8)] << 1;
        if (R(3) == 0) { int b2 = R(32), sa = R(3) ? bt : (bt & 28) | R(4), sb = R(3) ? R(32) : (bt & 28) | R(4); if (R(2)) std::swap(sa, sb);   // (v43) BT's bit or another of its field
                         p[i++] = 19u << 26 | b2 << 21 | sa << 16 | sb << 11 | cx[R(8)] << 1; bt = b2; }
        if (R(4) == 0) { p[i++] = 19u << 26 | bt << 21 | bt << 16 | bt << 11 | 33u << 1;      // (v43) crnor bt, bt, bt: BT flipped, so the reader behind sees a new value
                         if (R(2)) { int b2 = R(32); p[i++] = 19u << 26 | b2 << 21 | (R(2) ? bt : R(32)) << 16 | (R(3) ? bt : R(32)) << 11 | cx[R(8)] << 1; bt = b2; } }
        int q3 = R(8);      // (v43) then now and then mcrf of BT's field, mtcrf, or a filler, before the reader
        if (q3 == 0) { int bf = R(8); p[i++] = 19u << 26 | (bf << 2) << 21 | (bt & 28) << 16; bt = bf * 4 + R(4); }
        else if (q3 == 1) p[i++] = 31u << 26 | dreg() << 21 | (R(4) ? (128 >> (bt >> 2)) | R(256) : R(256)) << 12 | 144u << 1;      // mostly on BT's field
        else if (q3 == 2) { int o = dreg(); p[i++] = I(14, o, o, R(65536)); } }
      if (R(3) == 0) w = X(dreg(), 0, 0, 19);
      else w = 16u << 26 | (R(2) ? 12u : 4u) << 21 | (R(4) ? bt : R(2) ? (bt & 28) | R(4) : R(32)) << 16 | (((1 + R(5)) * 4) & 0xFFFC); }
    else if ((sp == 11 || (sp >= 16 && sp <= 19)) && i < 975) {      // (tb59: 20, 21 go to the SPR blocks)      // (v42) XER: OE forms that overflow, SO read at once; mcrxr; mtxer
      static const int xa[] = {266, 40, 10, 8, 138, 136, 104, 202, 234, 200, 232};
      auto big = [&](int r) { static const uint32_t hv[] = {0x7FFF, 0x8000, 0xFFFF, 0x0000, 0x4000, 0xC000}; p[i++] = I(15, r, 0, hv[R(6)]); p[i++] = I(24, r, r, R(2) ? 0xFFFF - R(4) : R(4)); };
      auto sob = [&](int f) { return 16u << 26 | (R(2) ? 12u : 4u) << 21 | uint32_t(f * 4 + (R(4) ? 3 : R(4))) << 16 | (((1 + R(4)) * 4) & 0xFFFC); };   // a bc on the field's SO bit, mostly
      int q = R(7);
      if (q <= 1) {                                       // operands near 0x7FFFFFFF / 0x80000000 / 0 / -1, an OE form, then SO read
        int ra = dreg(), rb = dreg(); big(ra); if (R(2)) big(rb);
        int x = xa[R(11)]; bool rcb = R(2);
        p[i++] = X(dreg(), ra, (x >= 200 || x == 104) ? 0 : rb, x | 512, rcb);
        if (R(3) == 0) { int x2 = xa[R(11)]; p[i++] = X(dreg(), ra, (x2 >= 200 || x2 == 104) ? 0 : rb, x2 | 512, R(2)); }      // a second at once
        int f = R(8), z = R(4);
        if (z == 0) { p[i++] = R(2) ? I(11, f << 2, dreg(), R(65536)) : X(f << 2, dreg(), dreg(), R(2) ? 0 : 32); w = sob(f); }   // a compare, then a branch on its SO
        else if (z == 1) { int y = R(3); p[i++] = y == 0 ? I(28, dreg(), dreg(), R(65536)) : y == 1 ? X(dreg(), dreg(), dreg(), 444, 1) : I(13, dreg(), dreg(), R(65536)); w = sob(0); }   // a record form (andi., or., addic.), then a branch on CR0's SO
        else if (z == 2) w = rcb ? sob(0) : MF(dreg(), 1);
        else w = MF(dreg(), 1); }
      else if (q == 2) {                                  // mcrxr, then a branch on the field, a carry reader, mfxer or mcrxr again
        int f = R(8), z = R(5); p[i++] = X(f << 2, 0, 0, 512);
        w = z == 0 ? sob(f) : z == 1 ? X(dreg(), dreg(), dreg(), R(2) ? 138 : 136, R(2)) : z == 2 ? X(dreg(), dreg(), 0, R(2) ? 202 : 234, R(2)) : z == 3 ? MF(dreg(), 1) : X(R(8) << 2, 0, 0, 512); }
      else if (q >= 3 && q <= 5) {                        // mtxer of a random value, then at once (or one later) a carry reader, a record form, mfxer, a compare, mcrxr
        int rx = dreg(); p[i++] = I(15, rx, 0, R(65536)); p[i++] = I(24, rx, rx, R(65536)); p[i++] = MT(rx, 1);
        if (q == 4) { int o = dreg(); p[i++] = I(14, o, o, R(65536)); }
        int z = R(8);
        w = z <= 2 ? X(dreg(), dreg(), dreg(), (R(2) ? 138 : 136) | (R(3) == 0 ? 512 : 0), R(2)) : z == 3 ? X(dreg(), dreg(), 0, (R(2) ? 202 : 232) | (R(3) == 0 ? 512 : 0), R(2)) :
            z == 4 ? I(R(2) ? 28 : 13, dreg(), dreg(), R(65536)) : z == 5 ? MF(dreg(), 1) : z == 6 ? I(11, R(8) << 2, dreg(), R(65536)) : X(R(8) << 2, 0, 0, 512); }
      else { int rx = dreg(); p[i++] = MF(rx, 1); p[i++] = I(26 + R(2), rx, rx, R(65536)); w = MT(rx, 1); } }      // mfxer, xori / xoris, mtxer
    else if (sp >= 22 && sp <= 26 && i < 980) {          // (v47) group A's rest and its readers, at once or one later
      static const int cx[] = {257, 449, 193, 225, 33, 289, 129, 417}, cxa[] = {138, 136, 202, 234, 200, 232};
      auto cr0r = [&]() -> uint32_t { int z = R(7);       // a reader of CR0
        if (z <= 1) return 16u << 26 | (R(2) ? 12u : 4u) << 21 | uint32_t(R(4)) << 16 | (((1 + R(4)) * 4) & 0xFFFC);                 // bc on a bit of CR0
        if (z == 2) return 19u << 26 | uint32_t(R(32)) << 21 | uint32_t(R(4)) << 16 | uint32_t(R(32)) << 11 | cx[R(8)] << 1;          // a CR logical, BA in CR0
        if (z == 3) return 19u << 26 | uint32_t(R(32)) << 21 | uint32_t(R(32)) << 16 | uint32_t(R(4)) << 11 | cx[R(8)] << 1;          // ... BB in CR0
        if (z == 4) return 19u << 26 | uint32_t(R(8) << 2) << 21;                                                                     // mcrf of CR0
        if (z == 5) return X(dreg(), 0, 0, 19);                                                                                       // mfcr
        return 31u << 26 | dreg() << 21 | (128 | R(128)) << 12 | 144u << 1; };                                                       // mtcrf over CR0
      auto car = [&](int ra) -> uint32_t { int x = cxa[R(6)]; return X(dreg(), ra, x >= 200 ? 0 : dreg(), x | (R(4) == 0 ? 512 : 0), R(3) == 0); };   // a carry reader
      auto oth = [&](int r) { int o = dreg(); while (o == r) o = dreg(); return o; };
      auto cari = [&](int ra) -> uint32_t { int x = cxa[R(6)]; return X(dreg(), oth(ra), x >= 200 ? 0 : oth(ra), x | (R(4) == 0 ? 512 : 0), R(3) == 0); };   // ... not of ra: it issues right behind
      auto use = [&](int ra) -> uint32_t { int z = R(6);  // a reader of ra's value
        if (z == 0) return X(dreg(), ra, dreg(), 266); if (z == 1) return I(14, dreg(), ra, R(65536)); if (z == 2) return I(11, R(8) << 2, ra, R(65536));
        if (z == 3) return X(ra, dreg(), dreg(), R(2) ? 24 : 536); if (z == 4) return X(dreg(), dreg(), ra, R(2) ? 24 : 792); return X(ra, dreg(), 0, R(2) ? 954 : 26); };
      auto sgv = [&](int r) { static const uint32_t hv[] = {0x8000, 0xFFFF, 0x0000, 0x7FFF, 0x0080, 0xFF80}; p[i++] = I(15, r, 0, hv[R(6)]); p[i++] = I(24, r, r, R(2) ? 0xFF80 | R(128) : R(256)); };
      int q = R(8), rs = dreg(), ra = dreg(), rb = dreg(); bool rc = R(2);
      if (R(3) == 0 || q == 1) sgv(rs);                    // a value whose sign, and the byte's or the half's, are set or not (v58: always for srawi)
      if (q == 0) {                                        // sraw by a small or a large amount, then CA, CR0 or the value at once
        if (R(3)) p[i++] = I(14, rb, 0, R(3) ? R(32) : 32 + R(32));
        p[i++] = X(rs, ra, rb, 792, rc); int z = R(4);
        w = z == 0 ? cari(ra) : z == 1 ? car(ra) : z == 2 && rc ? cr0r() : R(2) ? cari(ra) : use(ra); }
      else if (q == 1) {                                   // srawi, then addze of it (the divide by a power of two), an independent carry reader, CR0
        p[i++] = X(rs, ra, R(32), 824, rc); int z = R(4);
        if (z == 0) { int o = dreg(); p[i++] = X(o, ra, 0, 202); w = use(o); } else w = z == 1 ? cari(ra) : z == 2 && rc ? cr0r() : R(2) ? cari(ra) : car(ra); }
      else if (q == 2) {                                   // cntlzw of a value, of zero now and then; its count used at once (the normalising shift)
        if (R(4) == 0) p[i++] = I(14, rs, 0, R(3) ? 0 : R(4)); else if (R(3) == 0) p[i++] = I(15, rs, 0, R(65536) >> R(16));
        p[i++] = X(rs, ra, 0, 26, rc); int z = R(4);
        w = z == 0 ? X(rs, dreg(), ra, 24, R(2)) : z == 1 && rc ? cr0r() : use(ra); }
      else if (q == 3) {                                   // extsb / extsh, then the value at once or one later
        if (R(2)) sgv(rs);                                 // mostly with the byte's / the half's sign set or the upper bits not its copies
        p[i++] = X(rs, ra, 0, R(2) ? 954 : 922, rc); if (R(5) == 0) { int o = dreg(); if (o != ra) p[i++] = I(14, o, o, R(65536)); }
        w = rc && R(3) == 0 ? cr0r() : R(4) == 0 ? I(36, ra, preg(), R(64) * 4) : use(ra); }
      else if (q == 4) {                                   // rlwnm with its amount just made, then the value
        if (R(2)) p[i++] = I(14, rb, 0, R(64)); else p[i++] = X(rb, dreg(), dreg(), 266);
        p[i++] = 23u << 26 | rs << 21 | ra << 16 | rb << 11 | R(32) << 6 | R(32) << 1 | rc;
        w = rc && R(2) ? cr0r() : use(ra); }
      else if (q <= 6) {                                   // a late record form, then a reader of CR0 at once or one later
        if (R(2)) p[i++] = I(14, rb, 0, R(4) ? R(32) : R(64));
        static const int lx[] = {24, 536, 792, 824}; int x = lx[R(4)];
        p[i++] = X(rs, ra, x == 824 ? R(32) : rb, x, 1);
        if (q == 6) { int o = dreg(); if (o != ra) p[i++] = I(14, o, o, R(65536)); }
        w = cr0r(); }
      else {                                               // a chain of the new ops on one register
        int n = 2 + R(3);
        for (int j = 0; j < n; j++) { int z = R(5);
          p[i++] = z == 0 ? X(ra, ra, R(32), 824, R(2)) : z == 1 ? X(ra, ra, 0, 26, R(2)) : z == 2 ? X(ra, ra, 0, R(2) ? 954 : 922, R(2)) :
                   z == 3 ? X(ra, ra, rb, 792, R(2)) : (23u << 26 | ra << 21 | ra << 16 | rb << 11 | R(32) << 6 | R(32) << 1 | R(2)); }
        w = R(2) ? cr0r() : R(2) ? cari(ra) : use(ra); } }
    else if (sp >= 27 && sp <= 38 && i < 972) {          // (v49) multiply and divide, their record and OE forms, their readers
      static const int cx[] = {257, 449, 193, 225, 33, 289, 129, 417}, cxa[] = {138, 136, 202, 234, 200, 232};
      auto big = [&](int r) { static const uint32_t hv[] = {0x7FFF, 0x8000, 0xFFFF, 0x0000, 0x4000, 0xC000, 0x0001, 0xFFFE};
                              p[i++] = I(15, r, 0, hv[R(8)]); p[i++] = I(24, r, r, R(2) ? 0xFFFF - R(8) : R(8)); };
      auto small = [&](int r) { static const int sv[] = {0, 1, -1, 2, -2, 3, 7, -7, 0x7FFF, -0x8000}; p[i++] = I(14, r, 0, uint32_t(sv[R(10)]) & 0xFFFF); };
      auto cr0r = [&]() -> uint32_t { int z = R(7);       // a reader of CR0
        if (z <= 1) return 16u << 26 | (R(2) ? 12u : 4u) << 21 | uint32_t(R(4)) << 16 | (((1 + R(4)) * 4) & 0xFFFC);
        if (z == 2) return 19u << 26 | uint32_t(R(32)) << 21 | uint32_t(R(4)) << 16 | uint32_t(R(32)) << 11 | cx[R(8)] << 1;
        if (z == 3) return 19u << 26 | uint32_t(R(32)) << 21 | uint32_t(R(32)) << 16 | uint32_t(R(4)) << 11 | cx[R(8)] << 1;
        if (z == 4) return 19u << 26 | uint32_t(R(8) << 2) << 21;
        if (z == 5) return X(dreg(), 0, 0, 19);
        return 31u << 26 | dreg() << 21 | (128 | R(128)) << 12 | 144u << 1; };
      auto sor = [&]() -> uint32_t { int z = R(8);        // a reader of SO / OV: a branch on CR0's SO after a record form, a compare, mfxer, mcrxr, an OE form, a carry reader
        if (z == 0) return 16u << 26 | (R(2) ? 12u : 4u) << 21 | 3u << 16 | (((1 + R(4)) * 4) & 0xFFFC);
        if (z == 1) return I(11, R(8) << 2, dreg(), R(65536));
        if (z == 2) return X(R(8) << 2, dreg(), dreg(), R(2) ? 0 : 32);
        if (z == 3) return X(dreg(), 1, 0, 339);
        if (z == 4) return X(R(8) << 2, 0, 0, 512);
        if (z == 5) return X(dreg(), dreg(), dreg(), 266 | 512, R(2));
        if (z == 6) return I(28, dreg(), dreg(), R(65536));
        int x = cxa[R(6)]; return X(dreg(), dreg(), x >= 200 ? 0 : dreg(), x, R(2)); };
      auto use = [&](int ra) -> uint32_t { int z = R(10);  // a reader of ra's value (a store of it too: its data is taken late)
        if (z >= 8) return I(z == 8 ? 36 : 44, ra, preg(), R(64) * 4);
        if (z == 0) return X(dreg(), ra, dreg(), 266); if (z == 1) return I(14, dreg(), ra, R(65536)); if (z == 2) return I(11, R(8) << 2, ra, R(65536));
        if (z == 3) return X(ra, dreg(), dreg(), R(2) ? 24 : 536); if (z == 4) return X(dreg(), ra, dreg(), R(2) ? 235 : 491);
        if (z == 5) return X(dreg(), dreg(), ra, R(2) ? 75 : 459); if (z == 6) return I(7, dreg(), ra, R(65536)); return X(ra, dreg(), 0, R(2) ? 954 : 26); };
      auto oth = [&](int r) { int o = dreg(); while (o == r) o = dreg(); return o; };
      int q = R(10), ra = dreg(), rb = dreg(), rd = dreg(); bool rc = R(4) == 0, oe = R(4) == 0;
      q = q <= 1 ? 0 : q <= 3 ? 2 : q == 4 ? 4 : q <= 6 ? 5 : q - 1;      // (two in ten each: a multiply, a divide, a record form with its reader; one each the rest)
      if (sp >= 37) q = 7;                                // (and two in fifty the kills, mostly the wrong path's record form below)
      if (R(2)) big(ra); else if (R(3) == 0) small(ra);
      if (R(2)) big(rb); else if (R(2)) small(rb);
      if (q <= 1) {                                       // a multiply, its product used at once, one later or two later, or stored
        int z = R(4); uint32_t mw = z == 0 ? I(7, rd, ra, R(65536)) : X(rd, ra, rb, z == 1 ? (235 | (oe ? 512 : 0)) : z == 2 ? (75 | (R(8) == 0 ? 512 : 0)) : (11 | (R(8) == 0 ? 512 : 0)), z ? rc : 0);
        p[i++] = mw; int k2 = R(5);
        for (int j = 0; j < k2 && j < 2; j++) { int o = oth(rd); p[i++] = I(14, o, o, R(65536)); }
        w = k2 == 4 ? I(36, rd, preg(), R(64) * 4) : (rc && R(2)) ? cr0r() : use(rd); }
      else if (q <= 3) {                                  // a divide: normal, by zero, 0x80000000 / -1; used at once, behind independent uops, or stored
        int z = R(6);
        if (z == 0) { p[i++] = I(14, rb, 0, 0); if (R(2)) p[i++] = I(14, ra, 0, uint32_t(-1 - int(R(100))) & 0xFFFF); }   // (a negative dividend now and then: -1)
        else if (z == 1) { p[i++] = I(15, ra, 0, 0x8000); p[i++] = I(14, rb, 0, 0xFFFF); }
        p[i++] = X(rd, ra, rb, (R(2) ? 491 : 459) | (oe ? 512 : 0), rc);
        int k2 = z <= 1 ? 0 : R(5);                        // (a special case's quotient, made in M2's cycle, used at once)
        for (int j = 0; j < k2 && j < 3; j++) { int o = oth(rd); p[i++] = R(4) ? I(14, o, o, R(65536)) : I(32, o, preg(), R(64) * 4); }
        w = k2 == 4 ? I(36, rd, preg(), R(64) * 4) : (rc && R(2)) ? cr0r() : (oe && R(2)) ? sor() : use(rd); }
      else if (q == 4) {                                  // two divides close together; the second's operands from the first, or not
        p[i++] = X(rd, ra, rb, R(2) ? 491 : 459);
        for (int j = R(3); j > 0; j--) { int o = oth(rd); p[i++] = I(14, o, o, R(65536)); }
        int r2 = dreg(); p[i++] = X(r2, R(2) ? rd : dreg(), R(3) ? dreg() : rd, (R(2) ? 491 : 459) | (R(4) == 0 ? 512 : 0), R(4) == 0);
        w = R(2) ? use(r2) : use(rd); }
      else if (q == 5) {                                  // a record form, then a reader of CR0 at once or one later
        int z = R(6); p[i++] = z == 5 ? X(rd, ra, rb, 747, 1) : X(rd, ra, rb, z == 0 ? 235 : z == 1 ? 75 : z == 2 ? 11 : z == 3 ? 491 : 459, 1);
        if (R(3) == 0) { int o = oth(rd); p[i++] = I(14, o, o, R(65536)); }
        w = cr0r(); }
      else if (q == 6) {                                  // an OE form that may overflow, then a reader of SO / OV (record form: CR0's SO)
        if (R(2)) { p[i++] = I(15, ra, 0, R(2) ? 0x8000 : 0x7FFF); if (R(2)) p[i++] = I(14, rb, 0, R(2) ? 0xFFFF : R(3)); }
        int z = R(3); p[i++] = X(rd, ra, rb, (z == 0 ? 235 : z == 1 ? 491 : 459) | 512, R(2));
        w = sor(); }
      else if (q == 7) {                                  // a load, a store or a branch just ahead: the multiply / divide killed by a fault or a mispredict
        int z = R(3); bool skip = sp >= 37 ? R(4) != 0 : z == 2 && R(2); if (skip) z = 2;         // (skip: a branch over one record form onto a reader of CR0; taken, the record form was on the wrong path)
        if (z == 0) p[i++] = I(32, oth(ra), preg(), R(64) * 4);
        else if (z == 1) p[i++] = I(36, dreg(), preg(), R(64) * 4);
        else if (!skip) p[i++] = 16u << 26 | (R(2) ? 12u : 4u) << 21 | uint32_t(R(32)) << 16 | (((2 + R(3)) * 4) & 0xFFFC);
        else {      // a register's low bit that turns each time round (addi of an odd number), andi. of it, beq over the record form:
                    // the branch goes one way and the other in turn, so it is mispredicted often
          int t = oth(rd); p[i++] = I(14, t, t, 1 + 2 * R(100)); p[i++] = I(28, oth(t), t, 1); p[i++] = 16u << 26 | 12u << 21 | 2u << 16 | (2 * 4); }
        if (skip) { p[i++] = R(2) ? X(rd, ra, rb, R(2) ? 235 : 75, 1) : X(rd, ra, rb, R(2) ? 491 : 459, 1); w = cr0r(); }
        else { p[i++] = R(2) ? X(rd, ra, rb, (R(2) ? 491 : 459) | (oe ? 512 : 0), rc) : X(rd, ra, rb, (R(2) ? 235 : 75), rc);
               w = R(2) ? use(rd) : I(14, oth(rd), 0, R(65536)); } }
      else {                                              // a chain: a product into a divide or a multiply, at once
        int r2 = dreg(); p[i++] = X(rd, ra, rb, R(2) ? 235 : 11); p[i++] = X(r2, R(2) ? rd : ra, R(2) ? rd : rb, R(2) ? 491 : 235, R(4) == 0);
        w = use(r2); } }
    else if (sp >= 39 && sp <= 48 && i < 968) {          // (v50) group C and its readers
      int q = R(20), pr = preg(); uint32_t dd = R(64) * 4; if (q >= 16) q = q & 1 ? 13 : 8; else if (R(4) == 0) q = 5 + R(2);      // (a quarter of them not word-aligned)
      auto ro = [&](uint32_t off) { p[i++] = I(14, 0, 0, off & 0xFFFF); prot[i] = 1; };            // r0 = an offset; the next word reads it
      auto cr0r = [&]() -> uint32_t { int z = R(5);       // a reader of CR0
        if (z <= 1) return 16u << 26 | (R(2) ? 12u : 4u) << 21 | uint32_t(R(2) ? 2 : R(4)) << 16 | (((1 + R(4)) * 4) & 0xFFFC);
        if (z == 2) return 19u << 26 | uint32_t(R(32)) << 21 | uint32_t(R(4)) << 16 | uint32_t(R(32)) << 11 | 449u << 1;
        if (z == 3) return 19u << 26 | uint32_t(R(8) << 2) << 21;
        return X(dreg(), 0, 0, 19); };
      auto use = [&](int ra) -> uint32_t { int z = R(6);
        if (z == 0) return X(dreg(), ra, dreg(), 266); if (z == 1) return I(14, dreg(), ra, R(65536)); if (z == 2) return I(36, ra, preg(), R(64) * 4);
        if (z == 3) return X(ra, dreg(), 0, 26, 1); if (z == 4) return I(28, dreg(), ra, R(65536)); return I(44, ra, preg(), R(128) * 2); };
      if (q <= 1) {                                       // lwbrx / lhbrx, now and then right behind a store to the word; used at once, or later
        bool h = R(2); uint32_t o = h ? dd + 2 * R(2) : dd;
        if (R(3) == 0) p[i++] = R(2) ? I(36, dreg(), pr, dd) : I(44, dreg(), pr, dd + 2 * R(2));
        int rd = dreg(); ro(o); p[i++] = X(rd, pr, 0, h ? 790 : 534);
        if (R(3) == 0) { int x = dreg(); if (x != rd) p[i++] = I(14, x, x, R(65536)); }
        w = use(rd); }
      else if (q >= 14) {                                 // a load, then at once stwbrx / sthbrx of its value (taken late; retaken from WB if the
        bool h = R(2); int rs = dreg(); uint32_t o = h ? dd + 2 * R(2) : dd;      //  load's lookup turns out not good), read back
        ro(o); p[i++] = I(R(4) ? 32 : 40, rs, preg(), R(64) * 4); prot[i] = 1; p[i++] = X(rs, pr, 0, h ? 918 : 662);
        w = R(2) ? I(32, dreg(), pr, dd) : X(dreg(), pr, 0, h ? 790 : 534); }
      else if (q == 2) {                                  // stwbrx / sthbrx of a value just made (loaded, rotated: its data taken late), read back
        bool h = R(2); int rs = dreg(); uint32_t o = h ? dd + 2 * R(2) : dd;
        int z = R(3); p[i++] = z == 0 ? I(32, rs, preg(), R(64) * 4) : z == 1 ? (21u << 26 | dreg() << 21 | rs << 16 | R(32) << 11 | R(32) << 6 | R(32) << 1) : I(14, rs, rs, R(65536));
        ro(o); p[i++] = X(rs, pr, 0, h ? 918 : 662);
        int k = R(4); w = k == 0 ? I(32, dreg(), pr, dd) : k == 1 ? I(h ? 40 : 34, dreg(), pr, o) : k == 2 ? X(dreg(), pr, 0, h ? 790 : 534) : I(34, dreg(), pr, o + R(2)); }
      else if (q <= 4) {                                  // lwarx / stwcx.: a pair (stwcx. right behind, or with an add between), a stwcx. alone, two
        int rd = dreg(); ro(dd); int z = R(4);
        if (q == 3 || z == 0) { p[i++] = X(rd, pr, 0, 20); prot[i] = 1; if (R(2)) { p[i++] = I(14, rd, rd, R(65536)); prot[i] = 1; } }
        p[i++] = X(R(2) ? rd : dreg(), R(4) ? pr : preg(), 0, 150, 1); prot[i] = 1;
        if (z == 1) { p[i++] = X(dreg(), pr, 0, 150, 1); prot[i] = 1; }
        w = R(3) ? cr0r() : I(32, dreg(), pr, dd); }
      else if (q == 5) {                                  // lwarx / stwcx. not word-aligned: the alignment exception
        ro(dd + 1 + R(3)); w = R(2) ? X(dreg(), pr, 0, 20) : X(dreg(), pr, 0, 150, 1); }
      else if (q == 6) {                                  // lmw / stmw not word-aligned
        int hi = 31 - R(6); w = I(R(2) ? 46 : 47, hi, pr, dd + 1 + R(3)); }
      else if (q == 7) {                                  // the reservation of an lwarx killed by its own exception does not stay: stwcx.; lwarx (not aligned); stwcx.
        ro(dd); p[i++] = X(dreg(), pr, 0, 150, 1); prot[i] = 1;
        p[i++] = I(14, 0, 0, dd + 1 + R(3)); prot[i] = 1; p[i++] = X(dreg(), pr, 0, 20); prot[i] = 1;
        p[i++] = I(14, 0, 0, dd); prot[i] = 1; p[i++] = X(dreg(), pr, 0, 150, 1); w = cr0r(); }
      else if (q == 8 && !g_real && R(2) == 0) {          // dcbz through a page that is I (EA bits 16, 17) or W (18, 19): the alignment exception
        uint32_t v = ((R(15) << 16 | R(65536)) | (R(2) ? 0x30u : 0xC0u)) << 12 | R(1024) * 4;
        p[i++] = I(15, 0, 0, v >> 16); prot[i] = 1; p[i++] = I(24, 0, 0, v & 0xFFFF); prot[i] = 1; w = X(0, 0, 0, 1014); }
      else if (q == 8) {                                  // dcbz, then the line read or written at once
        ro(dd + R(32)); p[i++] = X(0, pr, 0, 1014);
        int k = R(4); uint32_t lb = dd & ~31u;
        if (k == 0) w = I(32, dreg(), pr, lb + 4 * R(8));
        else if (k == 1) { p[i++] = I(36, dreg(), pr, lb + 4 * R(8)); w = I(32, dreg(), pr, lb + 4 * R(8)); }
        else if (k == 2) { p[i++] = I(32, dreg(), pr, (lb + 32) & 0xFFF); w = I(34, dreg(), pr, lb + R(32)); }
        else w = I(32, dreg(), pr, dd); }
      else if (q == 9 || q == 13) {                       // stores into a line (or dcbz), then dcbst / dcbf / dcbi of it, then the line read back
        uint32_t lb = dd & ~31u; int n = 1 + R(3);
        uint32_t zo = lb + R(32);
        if (q == 13) { ro(zo); p[i++] = X(0, pr, 0, 1014); if (R(2)) n = 0; }      // (n = 0: dcbX while dcbz's zeros still stream, at dcbz's word: the first written)
        for (int j = 0; j < n; j++) p[i++] = R(3) ? I(36, dreg(), pr, lb + 4 * R(8)) : I(38, dreg(), pr, lb + R(32));
        static const int cbx[] = {54, 86, 470, 470}; int x = cbx[R(4)];
        if (q == 13 && n == 0) { prot[i] = 1; p[i++] = X(0, pr, 0, x); } else { ro(lb + R(32)); p[i++] = X(0, pr, 0, x); }
        w = R(4) ? I(32, dreg(), pr, lb + 4 * R(8)) : I(34, dreg(), pr, lb + R(32)); }
      else if (q == 10) {                                 // dcbt / dcbtst of a line, then the line read; or of anywhere (a TLB miss: nothing); or after dcbf of it (a fill)
        if (!g_real && R(4) == 0) {                       // a touch of a page that is I or W, its translation brought in by a load first: nothing
          uint32_t v = ((R(15) << 16 | R(65536)) | (R(2) ? 0x30u : 0xC0u)) << 12 | R(1024) * 4;
          p[i++] = I(15, 0, 0, v >> 16); prot[i] = 1; p[i++] = I(24, 0, 0, v & 0xFFFF); prot[i] = 1; p[i++] = X(dreg(), 0, 0, 23); prot[i] = 1;      // (lwzx through r0)
          w = X(0, 0, 0, R(2) ? 278 : 246); }
        else if (R(3) == 1) { ro(dd); p[i++] = X(0, pr, 0, 86); prot[i] = 1; p[i++] = X(0, pr, 0, R(2) ? 278 : 246); w = R(2) ? I(32, dreg(), pr, dd) : I(14, dreg(), dreg(), R(65536)); }
        else if (R(2)) { uint32_t v = (R(15) << 16 | R(65536)) << 12; p[i++] = I(15, 0, 0, v >> 16); prot[i] = 1; w = X(0, 0, 0, R(2) ? 278 : 246); }
        else { ro(dd); p[i++] = X(0, pr, 0, R(2) ? 278 : 246); w = R(2) ? I(32, dreg(), pr, dd) : I(14, dreg(), dreg(), R(65536)); } }
      else if (q == 11) {                                 // icbi of a word of code (page 0, or a far page)
        uint32_t v = (R(2) ? 0u : g_far[R(6)]) << 12 | R(1024) * 4;
        p[i++] = I(15, 0, 0, v >> 16); prot[i] = 1; p[i++] = I(24, 0, 0, v & 0xFFFF); prot[i] = 1; w = X(0, 0, 0, 982); }
      else {                                              // dcbi in user mode (the privileged program exception), MSR[PR] set and cleared by mtmsr
        for (int z = 1; z <= 6; z++) prot[i + z] = 1;
        p[i++] = X(0, 0, 0, 83); p[i++] = I(24, 0, 0, 0x4000); p[i++] = X(0, 0, 0, 146); p[i++] = X(0, 0, pr, 470);
        p[i++] = X(0, 0, 0, 83); p[i++] = 21u << 26 | 0u << 21 | 0u << 16 | 0 << 11 | 18 << 6 | 16 << 1; w = X(0, 0, 0, 146); } }
    else if (sp == 2) w = 17u << 26 | 2;                  // (v36) sc
    else if (sp == 3 && R(2)) w = R(2) ? 1u << 26 | R(1 << 26) : X(dreg(), 8, 31, R(2) ? 339 : 467);      // (v36) an illegal word; an SPR that is not there

    else if (sp == 1 && i < 985) {                   // (v33) a sign-extending load and a use of its value one to three instructions later
      int dr = dreg(); p[i++] = I(42, dr, preg(), R(128) * 2); for (int z = R(3); z > 0; z--) { int o2 = dreg(); if (o2 != dr) p[i++] = I(14, o2, o2, R(65536)); }
      w = R(2) ? X(dreg(), dr, dreg(), 266) : I(14, dreg(), dr, R(65536)); }
    else if (k < 14) w = I(14, dreg(), R(3) ? dreg() : 0, R(65536));
    else if (k < 17) { int q = R(3); w = I(q == 0 ? 12 : q == 1 ? 8 : 13, dreg(), dreg(), R(65536)); }
    else if (k < 27) { static const int xs[] = {266, 40, 10, 8, 138, 136, 104, 202, 234, 200, 232}; int q = R(11); w = X(dreg(), dreg(), q >= 7 ? 0 : dreg(), xs[q] | (R(4) == 0 ? 512 : 0), R(4) == 0); }      // (v42) OE now and then
    else if (k < 35) { static const int xs[] = {28, 60, 444, 412, 316, 124, 476, 284}; w = X(dreg(), dreg(), dreg(), xs[R(8)], R(4) == 0); }
    else if (k < 41) w = I(24 + R(6), dreg(), dreg(), R(65536));
    else if (k < 51) w = (R(6) == 0 ? 23u : R(4) ? 21u : 20u) << 26 | dreg() << 21 | dreg() << 16 | R(32) << 11 | R(32) << 6 | R(32) << 1 | (R(4) == 0);   // (v47) rlwnm too
    else if (k < 58) w = R(2) ? I(10 + R(2), R(8) << 2, dreg(), R(65536)) : X(R(8) << 2, dreg(), dreg(), R(2) ? 0 : 32);
    else if (k < 60) { static const int sx[] = {24, 536, 792, 824, 26, 954, 922}; int x = sx[R(7)], ra = dreg(); w = X(dreg(), ra, x == 824 ? R(32) : x >= 900 || x == 26 ? 0 : dreg(), x, R(4) == 0);
      if ((x == 792 || x == 824) && R(2) && i < 990) {   // (v47) a carry reader right behind, not of sraw's register: it issues at once and takes sraw's CA
        static const int cxa[] = {138, 136, 202, 234, 200, 232}; int c = cxa[R(6)], o1 = dreg(), o2 = dreg(); while (o1 == ra) o1 = dreg(); while (o2 == ra) o2 = dreg();
        p[i++] = w; w = X(dreg(), o1, c >= 200 ? 0 : o2, c, R(3) == 0); } }   // (v47) the shifts with sraw / srawi, cntlzw, the extends, Rc now and then
    else if (k < 62 && i < 985 && R(3) == 0) {     // a value loaded (or rotated, or shifted) and stored one or two instructions later
      int dr = dreg(), q = R(4); uint32_t dd = R(64) * 4;
      bool sl = q >= 2 && R(2);                    // (v31) a sign-extending load: then a word store of it, read back at once
      p[i++] = q == 0 ? (21u << 26 | dreg() << 21 | dr << 16 | R(32) << 11 | R(32) << 6 | R(32) << 1) : q == 1 ? X(dreg(), dr, dreg(), 24) : sl ? I(42, dr, preg(), R(128) * 2) : I(R(3) ? 32 : 34, dr, preg(), R(3) ? R(64) * 4 : R(256));
      if (R(2)) { int o = dreg(); if (o != dr) p[i++] = I(14, o, o, R(65536)); }
      if (sl) { int pr = preg(); p[i++] = I(36, dr, pr, dd); w = I(32, dreg(), pr, dd); }
      else w = I(R(3) ? 36 : 44, dr, preg(), dd & ~1u); }
    else if (k < 62 && i < 985 && R(3) == 0) {     // a store to one page, a load of a second, a store to a third, the second again: one word offset
      uint32_t dd = R(64) * 4; int px = 8 + R(4), py = 8 + (px - 8 + 1 + R(3)) % 4, pz = 8 + R(4);
      p[i++] = I(36, dreg(), px, dd); p[i++] = I(32, dreg(), py, dd); p[i++] = I(36, dreg(), pz, dd); w = I(32, dreg(), py, dd); }
    else if (k < 62 && i < 985) { uint32_t dd = R(64) * 4; int nq = 3 + R(4); for (int q = 0; q < nq; q++) p[i++] = I(R(2) ? 32 : 36, dreg(), preg(), dd); w = I(32, dreg(), preg(), dd); }   // one set, several pages, back to back
    else if (k < 72) { static const int ops[] = {32, 32, 34, 40, 42}; int o = ops[R(5)]; int dr = dreg(); w = I(o, dr, preg(), o == 32 ? R(64) * 4 : o == 34 ? R(256) : R(128) * 2);
      if (o == 42 && R(2) && i < 990) {                 // (v31) a sign-extending load's value used one, two or three instructions later
        p[i++] = w; for (int z = R(3); z > 0; z--) { int o2 = dreg(); if (o2 != dr) p[i++] = I(14, o2, o2, R(65536)); }
        if (R(3) == 0) { int pr = preg(); uint32_t dd = R(64) * 4; p[i++] = I(36, dr, pr, dd); w = I(32, dreg(), pr, dd); }      // ... or stored as a word and read back
        else w = R(2) ? X(dreg(), dr, dreg(), 266) : I(14, dreg(), dr, R(65536)); } }
    else if (k < 82) { static const int ops[] = {36, 36, 38, 44}; int o = ops[R(4)]; int pr = preg(); uint32_t dd = o == 36 ? R(64) * 4 : o == 38 ? R(256) : R(128) * 2;
      w = I(o, dreg(), pr, dd);
      if (R(3) == 0 && i < 990) {                                     // the same place read back zero to three instructions later
        p[i++] = w; for (int q = R(4); q > 0; q--) { int dr = dreg(); p[i++] = I(14, dr, dr, R(65536)); }
        w = I(o == 36 ? 32 : o == 38 ? 34 : 40, dreg(), pr, dd); } }
    else if (k < 84 && g_real) { int pr = preg(); w = I(14, pr, pr, R(16) * 4); if (i < 998) { p[i++] = w; w = 21u << 26 | pr << 21 | pr << 16 | 0 << 11 | 19 << 6 | 29 << 1; } }   // move a pointer, keep it in its 4 KiB... 16 KiB
    else if (k < 84 && R(3) && i < 998) {            // a pointer to another page: of the pool, or anywhere (r11 stays in the BATs' pages)
      int pr = preg(); uint32_t v = (pr == 11 ? g_bat[R(8) == 0] : R(4) ? g_pool[R(8)] : (R(15) << 16 | R(65536))) << 12 | R(256) * 4;
      p[i++] = I(15, pr, 0, v >> 16); w = I(24, pr, pr, v & 0xFFFF); }
    else if (k < 84) { int pr = 8 + R(3); w = I(14, pr, pr, (R(32) - 16) * 4); if (i < 998) { p[i++] = w; w = 21u << 26 | pr << 21 | pr << 16 | 0 << 11 | 0 << 6 | 29 << 1; } }   // move a pointer (r8 .. r10), across a page's edge now and then
    else if ((k == 94 || k == 97 || (k >= 88 && k < 92)) && R(2) && i < 990) {        // a jump to another code page: lis / ori r0; mtlr r0; blr (the target is set below)
      far.push_back(i); p[i++] = I(15, 0, 0, 0); prot[i] = 1; p[i++] = I(24, 0, 0, 0); prot[i] = 1; bool cj = R(2); p[i++] = X(0, cj ? 9 : 8, 0, 467); prot[i] = 1; w = 19u << 26 | 20u << 21 | (cj ? 528 : 16) << 1; }      // (v41) or mtctr / bcctr
    else if (k < 93) {                                                                                                                 // bc forward on a CR bit, mostly of the field just written
      int fw = 1 + R(6); uint32_t pw = p[i - 1], pop = pw >> 26, pxo = (pw >> 1) & 0x3FF; int fld = -1;
      if (pop == 10 || pop == 11 || (pop == 31 && (pxo == 0 || pxo == 32))) fld = (pw >> 23) & 7;
      else if (pop == 28 || pop == 29 || ((pop == 31 || pop == 20 || pop == 21 || pop == 23) && (pw & 1))) fld = 0;
      uint32_t bi = fld >= 0 && R(8) ? fld * 4 + R(4) : R(32);      // (v42) the SO bit too
      w = 16u << 26 | (R(2) ? 12u : 4u) << 21 | bi << 16 | ((fw * 4) & 0xFFFC); }                // bc forward on a CR bit
    else if (k < 95) { w = 18u << 26 | ((1 + R(5)) * 4); }                                                                               // b forward
    else if (k < 97 && i < 990) {                                                                                           // a CTR loop: li r0,n; mtctr r0; body; bdnz
      p[i++] = I(14, 0, 0, 1 + R(5)); p[i++] = X(0, 9, 0, 467); int body = 1 + R(4);
      for (int q = 0; q <= body; q++) prot[i + q] = 1;
      prot[i - 1] = 1;
      for (int q = 0; q < body; q++) p[i++] = R(2) ? I(14, dreg(), dreg(), R(65536)) : I(32, dreg(), preg(), R(64) * 4);
      w = 16u << 26 | 16u << 21 | ((-body * 4) & 0xFFFC);
    }
    else if (k == 99 && !g_real && R(2) && i < 985) {  // MSR[DR] off and on again around two loads of one address: real, then translated
      uint32_t dd = (g_pool[0] & 3) << 12 | 0x10 | R(4) * 4;
      for (int z = 1; z <= 6; z++) prot[i + z] = 1;
      p[i++] = X(0, 0, 0, 83); p[i++] = I(28, 0, 0, 0xFFEF); p[i++] = X(0, 0, 0, 146); p[i++] = I(32, dreg(), 0, dd);
      p[i++] = I(24, 0, 0, 0x10); p[i++] = X(0, 0, 0, 146); w = I(32, dreg(), 0, dd); }
    else if (k == 98 && !g_real && R(3) == 0) w = X(0, 0, preg(), 306);      // (v33) tlbie of a pointer's page: both TLBs' set goes; the misses' handlers bring pages back
    else if (k < 98 && R(2) && i < 990) {              // an SPRG written and read back zero to two instructions later; mfmsr; mfmsr / mtmsr (the same MSR again)
      int q = R(4);
      if (q < 2) { int g = 17 + R(3); p[i++] = X(dreg(), g, 8, 467); for (int z = R(3); z > 0; z--) { int dr = dreg(); p[i++] = I(14, dr, dr, R(65536)); } w = X(dreg(), g, 8, 339); }
      else if (q == 2) w = X(dreg(), 0, 0, 83);
      else { prot[i + 1] = 1; p[i++] = X(0, 0, 0, 83); w = X(0, 0, 0, 146); } }
    else if (k < 98) w = X(dreg(), R(2) ? 8 : 9, 0, 339);
    else if (k < 99 && i < 990) { w = 18u << 26 | (2 * 4) | 1; p[i++] = w; p[i++] = 18u << 26 | (3 * 4); p[i++] = X(dreg(), 8, 0, 339); w = 19u << 26 | 20u << 21 | 16 << 1; }   // bl +2; b +3; (mflr; blr)
    else if (i < 990 && R(2)) {                                                                                                       // CTR written, then tested twice in a row
      p[i++] = I(14, 0, 0, 1 + R(3)); p[i++] = X(0, 9, 0, 467);
      p[i++] = 16u << 26 | (R(2) ? 18u : 16u) << 21 | (2 * 4); w = 16u << 26 | (R(2) ? 18u : 16u) << 21 | (2 * 4); }
    // (v36) CTR only: LR from a random register made blr land anywhere, and with interrupts a landing on a handler's rfi
    // taken there by an interrupt returns to that rfi for ever (SRR0 is itself): legal, agreed by the model, and the end
    // of the run's coverage (seen: 92% of a run's retirements at one rfi)
    else if (i < 990) { p[i++] = X(dreg(), 9, 0, 467); w = X(dreg(), 9, 0, 339); }                          // mtctr / mtlr, then the read
    else w = I(14, dreg(), 0, R(65536));
    p[i] = w;
  }
  // nothing jumps into a CTR loop from outside it (a stale CTR would spin it 2^32 times)
  for (i = 0x248; i < 1000; i++) {
    uint32_t w = p[i], op = w >> 26; int t = -1;
    if (op == 18) t = i + (int32_t(w << 6) >> 8); else if (op == 16 && !(w & 0x8000)) t = i + int(int16_t(w & 0xFFFC)) / 4;
    if (t >= 0 && t < 1024 && prot[t] && !prot[i]) p[i] = I(24, 0, 0, 0);
    if (t >= 0 && t < 1024 && prot[t] && prot[i] && op == 18) p[i] = I(24, 0, 0, 0);
  }
  // (v37) the targets stay inside the page: 0x380 + R(500) ran past word 1023, so v << 2 carried into the page number
  // (a far jump to another page, at an offset below the blocks) and prot[] was read past its end. tb36 and earlier had it too.
  for (int f : far) if ((p[f] >> 26) == 15 && (p[f + 1] >> 26) == 24) { int v = R(2) ? 0x248 + R(150) : 0x344 + R(160); while (prot[v]) v++; uint32_t a = g_far[R(6)] << 12 | uint32_t(v) << 2; p[f] = I(15, 0, 0, a >> 16); p[f + 1] = I(24, 0, 0, a & 0xFFFF); }
  // (v37) the ISI's handler resumes at one of sixteen landing slots in turn (a count kept in SPRG3, r1 kept in SPRG1); each
  // slot branches to a block of its own. With one fixed resume point a run fell into "that block -> the same far
  // jump -> ISI" for most of its length.
  for (int q = 0; q < 16; q++) { int v = R(2) ? 0x248 + R(150) : 0x344 + R(160); while (prot[v]) v++; p[0x304 + 4 * q] = 18u << 26 | (((v - (0x304 + 4 * q)) * 4) & 0x03FFFFFC); }
  { int h = 0x100; uint32_t base = 0x304 * 4;
    p[h++] = X(1, 17, 8, 467); p[h++] = X(1, 19, 8, 339); p[h++] = I(14, 1, 1, 1); p[h++] = X(1, 19, 8, 467); p[h++] = 21u << 26 | 1u << 21 | 1u << 16 | 4u << 11 | 24u << 6 | 27u << 1;
    p[h++] = I(14, 0, 0, base); p[h++] = X(0, 0, 1, 266); p[h++] = X(1, 17, 8, 339); p[h++] = X(0, 26, 0, 467); p[h++] = RFI; }
  for (i = 1000; i < 1024; i++) p[i] = 18u << 26 | (((0x248 - i) * 4) & 0x03FFFFFC);     // wrap to the start of the blocks
  return p;
}
#ifdef TBBUS
// (cpu-func) the memory ports of a BUS = 1 build, served here as the backing memories were inside the RTL: the
// instruction image (physical page 1 the second image, every other page the first) and four data pages (by the
// physical page's low two bits). Each side is its own channel with a random wait before the acknowledge and random
// gaps between beats (the first beat no earlier than the cycle after it); one beat a cycle on the shared m_rdata.
static uint32_t g_imem[2048], g_dmem[4096];
static int g_blat = 12, g_bgap = 3;      // the longest wait before an acknowledge, the longest gap between beats
struct Chan { int ph = 0, wait = 0, cmd = 0, beat = 0, gap = 0; uint32_t addr = 0; };
static Chan g_ci, g_cd;
static long g_nfill[2], g_nco, g_nbeat, g_nsr[2], g_nsw, g_nsnp[2], g_nsnd;
static int g_snp = 300;      // a snoop in 1 of g_snp cycles while none is out (TBBUS_SNP; 0 none)
static bool g_sn_on = false, g_sn_inv = false; static uint32_t g_sn_pa = 0; static long g_sn_t0, g_sn_lat, g_sn_max;
#endif
int main(int argc, char **argv) {
  Verilated::commandArgs(argc, argv);
  uint64_t seed = argc > 1 ? strtoull(argv[1], 0, 0) : 1; long nret = argc > 2 ? atol(argv[2]) : 200000;
  int pm = argc > 3 ? atoi(argv[3]) : 20, pe = argc > 4 ? atoi(argv[4]) : 400;
  int pwn = argc > 5 ? atoi(argv[5]) : 0;
  int ipn = argc > 6 ? atoi(argv[6]) : 0, imn = argc > 7 ? atoi(argv[7]) : 0;
  int evn = argc > 8 ? atoi(argv[8]) : 0;
  int edn = argc > 9 ? atoi(argv[9]) : 0;   // 1 in edn cycles a line of the D-cache is thrown out   // 1 in evn cycles a line of the I-cache is thrown out   // fetch: 1 in ipn with the way turned, 1 in imn a miss   // 1 in pwn lookups has its predicted way turned   // 1 in pm lookups miss, 1 in pe fault
  g_real = argc > 10 && atoi(argv[10]);
  rng.seed(seed);
  // segments 0 .. 14 for the pages (one in eight with Ks = 1; 13 is no-execute), segment 15 for two BAT blocks (one
  // read-only); a pool of eight data pages and six code pages. The program's own set-up code writes all of it.
  Iss m;
  for (int k = 0; k < 16; k++) g_sr[k] = (R(8) == 0 ? 1u << 30 : 0) | (k == 13 ? 1u << 28 : 0) | R(1 << 24);
  for (int b = 0; b < 2; b++) { uint32_t bepi = 0x7800 | R(0x400) << 1 | b; g_bat[b] = bepi << 5 | R(4); }
  for (int q = 0; q < 8; q++) g_pool[q] = q == 0 ? R(4) : (R(15) << 16 | R(65536));
  for (int q = 0; q < 6; q++) g_far[q] = q == 0 ? (g_real ? 2u : 1u) : (q == 5 ? 13u : 1 + R(12)) << 16 | R(65536);
  auto p = prog(1000);      // (after the pools: the handlers and the far jumps are built from them)

  Vipipe *t = new Vipipe;
  auto tick = [&] { t->clk = 0; t->eval(); t->clk = 1; t->eval(); };
  t->rst = 1; t->ext_int = 0; t->tb_tick = 0; t->im_we = 0; t->tg_we = 0; t->inj_miss = 0; t->inj_exc = 0; t->inj_n = 0; t->inj_pw = 0; t->inj_ipw = 0; t->inj_imiss = 0; t->ev_req = 0; t->tg_i = 0; t->im_way = 0;
  // each line of the program in a way of its own choosing; every other way's tag is another page
  int lway[128]; for (int s = 0; s < 128; s++) lway[s] = R(4);
  for (int i = 0; i < 2048; i++) { t->im_we = 1; t->im_wa = i; t->im_way = lway[(i & 1023) >> 3]; t->im_wd = p[i]; tick(); }
  t->im_we = 0;
#ifdef TBBUS
  for (int i = 0; i < 2048; i++) g_imem[i] = p[i];
  { const char *e = getenv("TBBUS_LAT"); if (e) g_blat = atoi(e); e = getenv("TBBUS_GAP"); if (e) g_bgap = atoi(e); e = getenv("TBBUS_SNP"); if (e) g_snp = atoi(e); }
  t->sn_req = 0; t->sn_inv = 0; t->sn_addr = 0;
  t->im_ack = 0; t->im_rvalid = 0; t->dm_ack = 0; t->dm_wnext = 0; t->dm_rvalid = 0; t->m_rdata = 0;
#endif
  for (int w = 0; w < 4; w++) for (int s = 0; s < 256; s++) { t->tg_we = 1; t->tg_i = 1; t->tg_way = w; t->tg_set = s; t->tg_d = 0x54321 + w; tick(); }   // every line starts absent: the fills bring the program in
  t->tg_we = 0; t->tg_i = 0;
  for (int w = 0; w < 4; w++) for (int s = 0; s < 128; s++) { t->tg_we = 1; t->tg_way = w; t->tg_set = s; t->tg_d = 0xFFFFF; tick(); }   // the D-cache starts empty
  t->tg_we = 0; tick(); t->rst = 0;
  long ret = 0, cyc = 0, faults = 0, lastret = 0, nc[12] = {}, nfar = 0; bool xint = false;
  long mx_c = 0, mx_pc = -1, mx_det = 0, mx_n = 0, mx_h = 0, mx_d = 0, mx_k = 0, mx_hk[7] = {}, mx_nk[7] = {};   // a TLB miss: from the retirement before it to its exception; from there to the retried instruction's retirement
  while (ret < nret) {
    t->tg_we = 0; t->tg_i = 0;
    if (evn && R(evn) == 0) { t->tg_we = 1; t->tg_i = 1; t->tg_way = R(4); t->tg_set = R(256); t->tg_d = 0x54321; }
    t->ev_req = edn && R(edn) == 0; t->ev_way = R(4); t->ev_set = R(4) ? ((g_off >> 5) + R(9)) & 127 : R(128);
    t->inj_pw = pwn && R(pwn) == 0; t->inj_ipw = ipn && R(ipn) == 0; t->inj_imiss = imn && R(imn) == 0;
    if (!xint && R(3000) == 0) xint = true;          // the external interrupt: raised now and then, held until it is taken
    t->ext_int = xint; t->tb_tick = (cyc & 3) == 0;
    t->inj_miss = pm && R(pm) == 0; t->inj_exc = pe && R(pe) == 0; t->inj_n = R(4) ? R(3) : R(16);
#ifdef TBBUS
    {
      t->im_ack = 0; t->im_rvalid = 0; t->dm_ack = 0; t->dm_wnext = 0; t->dm_rvalid = 0;
      bool beat_used = false;
      auto serve = [&](Chan &c, bool req, int cmd, uint32_t addr, bool isd, uint8_t &ack, uint8_t &rv, uint8_t *wn) {
        if (c.ph == 0 && req) { c.ph = 1; c.wait = R(g_blat + 1); c.cmd = cmd; c.addr = addr; }
        if (c.ph == 1) {
          if (c.wait > 0) { c.wait--; return; }
          ack = 1; c.beat = 0; c.gap = 0;
          if (c.cmd == 3) {      // a single write: done at the acknowledge
            uint32_t pa = c.addr, ix = ((pa >> 12) & 3) << 10 | ((pa >> 2) & 1023), be = t->dm_be, v = t->dm_wdata;
            if (!isd) { std::printf("FAIL: a single write on the I port\n"); std::exit(1); }
            for (int k = 0; k < 4; k++) if (be >> (3 - k) & 1) g_dmem[ix] = (g_dmem[ix] & ~(0xFF000000u >> 8 * k)) | (v & (0xFF000000u >> 8 * k));
            g_nsw++; c.ph = 0; return;
          }
          if (c.cmd == 2) g_nsr[isd]++;
          g_nfill[isd] += c.cmd == 0; g_nco += c.cmd == 1;
          c.ph = 2; return;      // beats from the next cycle on
        }
        if (c.ph == 2) {
          if (c.gap > 0) { c.gap--; return; }
          uint32_t line = c.addr & ~31u, w = c.cmd == 0 ? (((c.addr >> 2) + c.beat) & 7) : c.cmd == 2 ? ((c.addr >> 2) & 7) : c.beat;
          uint32_t pa = line | w << 2;
          uint32_t ix = isd ? (((pa >> 12) & 3) << 10 | ((pa >> 2) & 1023)) : ((pa >> 12) == 1 ? 1024u : 0u) | ((pa >> 2) & 1023);
          if (c.cmd == 0 || c.cmd == 2) { if (beat_used) return; beat_used = true; rv = 1; t->m_rdata = isd ? g_dmem[ix] : g_imem[ix]; }
          else { *wn = 1; g_dmem[ix] = t->dm_wdata; }
          g_nbeat++; c.beat++; c.gap = R(g_bgap + 1);
          if (c.beat == 8 || c.cmd == 2) c.ph = 0;
        }
      };
      // the snoop: another master's read or write of a line of the four pages, held until its acknowledge; a write keeps
      // away from the reservation's set (the RTL knows the reservation's line by its set only: section 3 of NOTES)
      if (!g_sn_on && g_snp && R(g_snp) == 0) {
        g_sn_pa = R(4) << 12 | R(128) << 5; g_sn_inv = R(2);
        if (g_sn_inv && ((g_sn_pa >> 5) & 127) == ((m.rsv_ea >> 5) & 127)) g_sn_inv = false;
        g_sn_on = true; g_sn_t0 = cyc;
      }
      t->sn_req = g_sn_on; t->sn_inv = g_sn_inv; t->sn_addr = g_sn_pa >> 5;
      serve(g_ci, t->im_req, t->im_cmd, t->im_addr, false, t->im_ack, t->im_rvalid, nullptr);
      serve(g_cd, t->dm_req, t->dm_cmd, t->dm_addr, true, t->dm_ack, t->dm_rvalid, &t->dm_wnext);
    }
#endif
    tick(); cyc++;
    if (t->rootp->ipipe__DOT__dbg_ci) { g_ci_ok = true; for (int k = 0; k < 8; k++) g_ci_w[k] = t->rootp->ipipe__DOT__dbg_ci_w[k];      // (v50)
#ifdef TBBUS
      if (!t->rootp->ipipe__DOT__dbg_ci_cb) { uint32_t pa = t->rootp->ipipe__DOT__dbg_ci_pa; for (int k = 0; k < 8; k++) g_ci_w[k] = g_dmem[((pa >> 12) & 3) << 10 | ((pa >> 2) & 1023) | k]; }
#endif
    }
    if (t->rt_v) {
      uint32_t pc = t->rt_pc << 2, w = 0;
      static uint32_t lpc[4], lin[4];
      if (pc != m.pc) { std::printf("FAIL seed %llu ret %ld cyc %ld: pc %08X, model %08X; before: %08X:%08X %08X:%08X %08X:%08X ctr %08X lr %08X cr %08X\n", (unsigned long long)seed, ret, cyc, pc, m.pc, lpc[2], lin[2], lpc[1], lin[1], lpc[0], lin[0], m.ctr, m.lr, m.cr); return 1; }
      bool inj = t->rt_exc && t->rt_cause == 0; int irq = t->rt_exc && (t->rt_cause == 9 || t->rt_cause == 10) ? int(t->rt_cause) : 0;
      if (t->c_cr != m.cr) { std::printf("FAIL seed %llu ret %ld cyc %ld pc %08X: committed CR %08X, model %08X\n", (unsigned long long)seed, ret, cyc, pc, t->c_cr, m.cr); return 1; }      // (v43) at every retirement
      if (t->c_xer != m.xer()) { std::printf("FAIL seed %llu ret %ld cyc %ld pc %08X: committed XER %08X, model %08X\n", (unsigned long long)seed, ret, cyc, pc, t->c_xer, m.xer()); return 1; }
      static int g_watch = argc > 11 ? int(strtol(argv[11], 0, 0)) : -1; static uint32_t wv = 0;
      int wr = m.step(p, inj, &w, irq); if (t->rt_exc) faults++;
      if (g_watch >= 0) { uint32_t v = m.rd32(g_watch & ~3); if (v != wv) std::printf("WATCH ret %ld cyc %ld pc %08X insn %08X: %08X -> %08X\n", ret, cyc, pc, w, wv, v); wv = v; }
      if (irq == 9) xint = false;
      if (m.fcause == -3) { std::printf("FAIL seed %llu ret %ld cyc %ld pc %08X: a dcbi retired without its line's image\n", (unsigned long long)seed, ret, cyc, pc); return 1; }      // (v50)
      if (m.fcause < 0) { std::printf("FAIL seed %llu ret %ld cyc %ld pc %08X: an interrupt (cause %d) taken %s\n", (unsigned long long)seed, ret, cyc, pc, irq, m.fcause == -2 ? "between an instruction's uops" : "with MSR[EE] off"); return 1; }
      // A blr through a random LR can land on an mtmsr with anything in r0. The pipeline and the model agree on that
      // too, but data in real mode at a page beyond the four the backing memory has is one storage behind two cache
      // tags, which no program on the real memory map can make: the run ends there, counted apart.
      if (m.wild) { std::printf("PASS seed %llu (ended early at ret %ld: a wild MSR, real-mode data beyond the backing pages)\n", (unsigned long long)seed, ret); return 0; }
      lpc[2] = lpc[1]; lin[2] = lin[1]; lpc[1] = lpc[0]; lin[1] = lin[0]; lpc[0] = pc; lin[0] = w;
      if (!inj && (bool(t->rt_exc) != (m.fcause != 0) || (t->rt_exc && int(t->rt_cause) != m.fcause))) {
        std::printf("FAIL seed %llu ret %ld cyc %ld pc %08X insn %08X: exception %d cause %d, model cause %d at %08X\n", (unsigned long long)seed, ret, cyc, pc, w, t->rt_exc, t->rt_cause, m.fcause, m.fea); return 1; }
      if (t->rt_exc) nc[inj ? 0 : m.fcause]++;
      if (mx_pc >= 0) { if (t->rt_exc) mx_pc = -1; else if (long(pc) == mx_pc) { mx_n++; mx_h += cyc - mx_c; mx_d += mx_det; mx_hk[mx_k] += cyc - mx_c; mx_nk[mx_k]++; mx_pc = -1; } }
      if (t->rt_exc && !inj && m.fcause >= 2 && m.fcause <= 5) { mx_pc = pc; mx_c = cyc; mx_det = cyc - lastret; mx_k = m.fcause; }
      { static int hn = 0; static uint32_t hp[400], hw[400]; static int he[400];      // (v50) the last retirements, printed on a value's failure
        hp[hn % 400] = pc; hw[hn % 400] = w; he[hn % 400] = t->rt_exc ? int(t->rt_cause) : -1; hn++;
        if ((wr >= 0) != bool(t->rt_we) || (wr >= 0 && (int(t->rt_rd) != wr || t->rt_val != m.r[wr])))
          for (int k = hn - 400 < 0 ? 0 : hn - 400; k < hn; k++) std::printf("  ret %08X %08X exc %d\n", hp[k % 400], hw[k % 400], he[k % 400]); }
      if ((w >> 26) == 31 && ((w >> 1) & 0x3FF) == 339 && (((w >> 11) & 31) << 5 | ((w >> 16) & 31)) == 22 && wr >= 0 && t->rt_we && int(t->rt_rd) == wr) { m.r[wr] = t->rt_val; g_cov59[10]++; }      // (tb59) mfspr DEC
      if ((wr >= 0) != bool(t->rt_we) || (wr >= 0 && (int(t->rt_rd) != wr || t->rt_val != m.r[wr]))) {
        std::printf("FAIL seed %llu ret %ld cyc %ld pc %08X insn %08X: we %d r%d = %08X, model r%d = %08X (index %04X)\n", (unsigned long long)seed, ret, cyc, pc, w, t->rt_we, t->rt_rd, t->rt_val, wr, wr >= 0 ? m.r[wr] : 0, m.last_ix); return 1; }
      if (pc >> 12) nfar++;
      ret++; lastret = cyc;
    }
#ifdef TBBUS
    // the snoop answered: a read finds memory as the program has written it (the line pushed if it was modified); a write
    // then puts new words in memory, as the other master would, and the program must see them from here on
    if (t->sn_ack) {
      if (!g_sn_on) { std::printf("FAIL seed %llu cyc %ld: sn_ack with no snoop\n", (unsigned long long)seed, cyc); return 1; }
      uint32_t ix = ((g_sn_pa >> 12) & 3) << 10 | ((g_sn_pa >> 2) & 1023), mx = ((g_sn_pa >> 12) & 3) << 12 | (g_sn_pa & 0xFE0);
      for (int k = 0; k < 8; k++) {
        uint32_t mv = m.rd32(mx + 4 * k);
        if (!g_sn_inv && g_dmem[ix + k] != mv) { std::printf("FAIL seed %llu cyc %ld: snooped read of %08X word %d: memory %08X, program %08X\n", (unsigned long long)seed, cyc, g_sn_pa, k, g_dmem[ix + k], mv); return 1; }
        if (!g_sn_inv && g_dmem[ix + k] != 0) g_nsnd++;
        if (g_sn_inv) { uint32_t v = uint32_t(rng()); g_dmem[ix + k] = v; for (int j = 0; j < 4; j++) m.mem[mx + 4 * k + j] = v >> (24 - 8 * j); }
      }
      g_nsnp[g_sn_inv]++; g_sn_on = false; g_sn_lat += cyc - g_sn_t0; if (cyc - g_sn_t0 > g_sn_max) g_sn_max = cyc - g_sn_t0;
    }
#endif
    if (cyc - lastret > 2000) { std::printf("FAIL seed %llu: no retirement for 2000 cycles at ret %ld cyc %ld (model pc %08X)\n", (unsigned long long)seed, ret, cyc, m.pc); return 1; }
  }
  // drain: the committed special registers against the model need the pipeline's commits in step; compare after the
  // last checked retirement's cycle (the commit is on the same edge)
  tick();
  if (t->c_cr != m.cr || t->c_lr != m.lr || t->c_ctr != m.ctr || bool(t->c_ca) != m.ca || t->c_xer != m.xer()) {
    std::printf("FAIL seed %llu end: cr %08X/%08X lr %08X/%08X ctr %08X/%08X ca %d/%d xer %08X/%08X\n", (unsigned long long)seed, t->c_cr, m.cr, t->c_lr, m.lr, t->c_ctr, m.ctr, t->c_ca, m.ca, t->c_xer, m.xer()); return 1; }
  t->final();
  std::printf("PASS seed %llu: %ld retired in %ld cycles (%.3f a uop), %ld faults (injected %ld, DSI %ld, load miss %ld, store miss %ld, C %ld, ITLB miss %ld, ISI %ld, sc %ld, program %ld, external %ld, decrementer %ld, alignment %ld; %ld in far pages; misses timed %ld: %.1f clocks to the exception, %.1f from it to the retry [load %.1f, store %.1f, C %.1f, ITLB %.1f])\n", (unsigned long long)seed, ret, cyc, double(cyc) / ret, faults, nc[0], nc[1], nc[2], nc[3], nc[4], nc[5], nc[6], nc[7], nc[8], nc[9], nc[10], nc[11], nfar, mx_n, mx_n ? double(mx_d) / mx_n : 0.0, mx_n ? double(mx_h) / mx_n : 0.0, mx_nk[2] ? double(mx_hk[2]) / mx_nk[2] : 0.0, mx_nk[3] ? double(mx_hk[3]) / mx_nk[3] : 0.0, mx_nk[4] ? double(mx_hk[4]) / mx_nk[4] : 0.0, mx_nk[5] ? double(mx_hk[5]) / mx_nk[5] : 0.0);
#ifdef TBBUS
  std::printf("COVBUS seed %llu: I fills %ld, D fills %ld, cast-outs %ld, beats %ld, single reads I %ld D %ld, single writes %ld, snoops read %ld write %ld (words not zero read %ld; to the acknowledge mean %.1f, longest %ld clocks)\n", (unsigned long long)seed, g_nfill[0], g_nfill[1], g_nco, g_nbeat, g_nsr[0], g_nsr[1], g_nsw, g_nsnp[0], g_nsnp[1], g_nsnd, (g_nsnp[0] + g_nsnp[1]) ? double(g_sn_lat) / (g_nsnp[0] + g_nsnp[1]) : 0.0, g_sn_max);
#endif
  std::printf("COV seed %llu: update loads %ld, update stores %ld (indexed %ld), lmw words %ld, stmw words %ld, lmw / stmw completed %ld, indexed byte / half %ld, addic. / addze / addme / subfze / subfme %ld\n", (unsigned long long)seed, g_cov[0], g_cov[1], g_cov[2], g_cov[3], g_cov[4], g_cov[5], g_cov[6], g_cov[7]);
  std::printf("COV59 seed %llu: SPR blocks %ld (d 1: %ld, 2: %ld, 3: %ld, 4: %ld; SPRG / SRR / DSISR / DAR %ld, DEC %ld, XER %ld, CR %ld, hashes %ld), DEC reads retired %ld, mtmsr EE %ld, TGPR %ld\n", (unsigned long long)seed, g_cov59[0], g_cov59[1], g_cov59[2], g_cov59[3], g_cov59[4], g_cov59[5], g_cov59[6], g_cov59[7], g_cov59[8], g_cov59[9], g_cov59[10], g_cov59[11], g_cov59[12]);
  std::printf("COV75G seed %llu: store-then-load blocks %ld (two stores %ld)\n", (unsigned long long)seed, g_cov75[0], g_cov75[1]);
  std::printf("COV74G seed %llu: patterns made: LR moved %ld, blrl %ld, conditional %ld, nested %ld, bcl %ld, twice %ld\n", (unsigned long long)seed, g_cov74[0], g_cov74[1], g_cov74[2], g_cov74[3], g_cov74[4], g_cov74[5]);
  std::printf("COV2 seed %llu: CR logicals %ld, mcrf %ld, mfcr %ld, mtcrf %ld, bcctr %ld\n", (unsigned long long)seed, g_cov2[0], g_cov2[1], g_cov2[2], g_cov2[3], g_cov2[4]);
  std::printf("COV4 seed %llu: sraw %ld, srawi %ld (by 32 or more %ld, CA set %ld), cntlzw %ld, rlwnm %ld, late record forms %ld, extsb / extsh %ld, carry readers right behind sraw / srawi %ld, CR0 readers right behind a late record form %ld, mfcr right behind one %ld\n",
              (unsigned long long)seed, g_cov4[0], g_cov4[1], g_cov4[2], g_cov4[3], g_cov4[4], g_cov4[5], g_cov4[6], g_cov4[7], g_cov4[8], g_cov4[9], g_cov4[10]);
  std::printf("COV5 seed %llu: mullw %ld, mulhw %ld, mulhwu %ld, mulli %ld, divw %ld, divwu %ld, by zero %ld, 0x80000000 / -1 %ld, OE forms %ld (OV set %ld), record forms %ld, CR0 readers right behind one %ld, readers of its register right behind %ld\n",
              (unsigned long long)seed, g_cov5[0], g_cov5[1], g_cov5[2], g_cov5[3], g_cov5[4], g_cov5[5], g_cov5[6], g_cov5[7], g_cov5[8], g_cov5[9], g_cov5[10], g_cov5[11], g_cov5[13]);
  std::printf("COV6 seed %llu: lwbrx %ld, lhbrx %ld, stwbrx %ld, sthbrx %ld, lwarx %ld, stwcx. stored %ld (right behind lwarx %ld), failed %ld, alignment: lwarx / stwcx. %ld, lmw %ld, stmw %ld, touches %ld (faulting %ld), dcbst %ld, dcbf %ld, dcbz %ld (alignment %ld), dcbi %ld (bytes changed %ld; user mode %ld), icbi %ld\n",
              (unsigned long long)seed, g_cov6[0], g_cov6[1], g_cov6[2], g_cov6[3], g_cov6[4], g_cov6[5], g_cov6[7], g_cov6[6], g_cov6[8], g_cov6[9], g_cov6[10], g_cov6[11], g_cov6[12], g_cov6[13], g_cov6[14], g_cov6[15], g_cov6[16], g_cov6[17], g_cov6[18], g_cov6[19], g_cov6[20]);
  std::printf("COV3 seed %llu: OE forms %ld (overflowing %ld), record forms with SO %ld, compares with SO %ld, mcrxr %ld, mfxer %ld, mtxer %ld, bc on an SO bit %ld (on a set bit %ld), carry readers right behind mtxer / mcrxr %ld, SO readers right behind an XER writer %ld\n",
              (unsigned long long)seed, g_cov3[0], g_cov3[1], g_cov3[2], g_cov3[3], g_cov3[4], g_cov3[5], g_cov3[6], g_cov3[7], g_cov3[10], g_cov3[8], g_cov3[9]);
  return 0;
}
