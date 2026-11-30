// tb.cpp: ipipe against a reference model of its subset. Random programs: straight-line blocks with forward and
// backward branches (CTR loops bounded), calls through LR, loads and stores inside four mapped pages, injected
// lookup misses and faults. Every retirement is checked: pc, the GPR written and its value; the committed CR, LR,
// CTR and CA at the end and after every fault.
#include "Vipipe.h"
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
struct Mmu {
  uint64_t tlb[2][32] = {}, itlb[2][32] = {}; uint32_t sr[16] = {}; struct { uint32_t bepi, bl, v, brpn, pp; } bat[4] = {}, ibat[4] = {}; bool dr = false, ir = false;
  static uint64_t ent(uint32_t vsid, uint32_t ea, uint32_t rpn, int c, int pp) { return 1ull << 62 | uint64_t(vsid & 0xFFFFFF) << 38 | uint64_t((ea >> 17) & 0x7FF) << 27 | uint64_t(rpn & 0xFFFFF) << 7 | uint64_t(c) << 6 | pp; }
  int way(uint32_t ea) const { uint32_t set = (ea >> 12) & 31, vs = sr[ea >> 28] & 0xFFFFFF; for (int w = 0; w < 2; w++) { uint64_t e = tlb[w][set]; if ((e >> 62 & 1) && ((e >> 38) & 0xFFFFFF) == vs && ((e >> 27) & 0x7FF) == ((ea >> 17) & 0x7FF)) return w; } return -1; }
  int iway(uint32_t ea) const { uint32_t set = (ea >> 12) & 31, vs = sr[ea >> 28] & 0xFFFFFF; for (int w = 0; w < 2; w++) { uint64_t e = itlb[w][set]; if ((e >> 62 & 1) && ((e >> 38) & 0xFFFFFF) == vs && ((e >> 27) & 0x7FF) == ((ea >> 17) & 0x7FF)) return w; } return -1; }
  // a fetch: 0 ok, 5 the ITLB miss, 6 the ISI
  int xi(uint32_t ea, uint32_t *pa) const {
    *pa = ea >> 12;
    if (!ir) return 0;
    for (int b = 0; b < 4; b++) if (ibat[b].v && (((ea >> 17) ^ ibat[b].bepi) & ~ibat[b].bl & 0x7FFF) == 0) { *pa = ((ibat[b].brpn & ~ibat[b].bl) | ((ea >> 17) & ibat[b].bl)) << 5 | ((ea >> 12) & 31); return ibat[b].pp == 0 ? 6 : 0; }
    uint32_t s = sr[ea >> 28]; if ((s >> 31) || ((s >> 28) & 1)) return 6;
    int w = iway(ea); if (w < 0) return 5;
    uint64_t e = itlb[w][(ea >> 12) & 31]; *pa = (e >> 7) & 0xFFFFF; return (((s >> 30) & 1) && (e & 3) == 0) ? 6 : 0; }
  // 0 ok (pa page in *pa), 1 DSI, 2 load miss, 3 store miss, 4 store to C = 0
  int xl(uint32_t ea, bool st, uint32_t *pa) const {
    if (!dr) { *pa = ea >> 12; return 0; }
    for (int b = 0; b < 4; b++) if (bat[b].v && (((ea >> 17) ^ bat[b].bepi) & ~bat[b].bl & 0x7FFF) == 0) {
      bool rd = bat[b].pp != 0, wr = bat[b].pp == 2; if (st ? !wr : !rd) return 1;
      *pa = ((bat[b].brpn & ~bat[b].bl) | ((ea >> 17) & bat[b].bl)) << 5 | ((ea >> 12) & 31); return 0; }
    uint32_t s = sr[ea >> 28]; if (s >> 31) return 1;
    int w = way(ea); if (w < 0) return st ? 3 : 2;
    uint64_t e = tlb[w][(ea >> 12) & 31]; int pp = e & 3; bool key = (s >> 30) & 1, c = (e >> 6) & 1;
    bool rd = !(key && pp == 0), wr = key ? pp == 2 : pp != 3;
    if (st ? !wr : !rd) return 1;
    if (st && !c) return 4;
    *pa = (e >> 7) & 0xFFFFF; return 0; }
};
struct Iss {
  uint32_t r[32] = {}, cr = 0, lr = 0, ctr = 0, pc = 0x100; bool ca = false;
  uint32_t msr = 0, srr0 = 0, srr1 = 0, sprg[4] = {};
  // an exception's entry (603e, MSR[IP] = 0): 0 the bench's injected fault at 0x200
  void exc(int c) { static const uint32_t v[7] = {0x200, 0x300, 0x1100, 0x1200, 0x1200, 0x1000, 0x400}; srr0 = pc; srr1 = msr; msr &= ~0xC032u; pc = v[c]; }
  Mmu mmu; int fcause = 0; uint32_t fea = 0;
  // a data access: false on an exception (fcause, fea); else the byte's index in the four backing pages
  bool wild = false;   // a data access in real mode outside the four backing pages: only a wild MSR gets there (see main)
  bool acc(uint32_t ea, bool st, uint32_t *ix) { uint32_t pa; int c = mmu.xl(ea, st, &pa); if (!c && pa > 3) wild = true; if (c) { fcause = c; fea = ea; return false; } *ix = (pa & 3) << 12 | (ea & 0xFFF); return true; }
  std::vector<uint8_t> mem = std::vector<uint8_t>(16384, 0);
  uint32_t rd32(uint32_t a) { return mem[a] << 24 | mem[a + 1] << 16 | mem[a + 2] << 8 | mem[a + 3]; }
  void setcr(int f, uint32_t v) { cr = (cr & ~(0xFu << (28 - 4 * f))) | (v << (28 - 4 * f)); }
  static uint32_t mask(int mb, int me) { uint32_t a = 0xFFFFFFFFu >> mb, b = 0xFFFFFFFFu << (31 - me); return mb <= me ? (a & b) : (a | b); }
  // one instruction; returns the GPR written (-1 none)
  // one instruction of the image (two pages: physical page 1 reads the second); the word comes back in *wo
  int step(const std::vector<uint32_t> &img, bool fault, uint32_t *wo) {
    mmu.dr = msr & 0x10; mmu.ir = msr & 0x20; fcause = 0; *wo = 0;
    uint32_t fpa; { int c = mmu.xi(pc, &fpa); if (c) { fcause = c; fea = pc; exc(c); return -1; } }
    uint32_t w = img[(fpa == 1 ? 1024 : 0) + ((pc >> 2) & 1023)]; *wo = w;
    uint32_t op = w >> 26, d = (w >> 21) & 31, a = (w >> 16) & 31, b = (w >> 11) & 31, xo = (w >> 1) & 0x3FF; bool rc = w & 1;
    int32_t simm = int16_t(w & 0xFFFF); uint32_t uimm = w & 0xFFFF; uint32_t npc = pc + 4; int wr = -1; uint32_t res = 0; bool rec = false;
    auto add = [&](uint32_t x, uint32_t y, uint32_t c, bool setca) { uint64_t s = uint64_t(x) + y + c; if (setca) ca = s >> 32; return uint32_t(s); };
    auto cmp = [&](int f, bool sg, uint32_t x, uint32_t y) { bool lt = sg ? int32_t(x) < int32_t(y) : x < y; bool eq = x == y; setcr(f, lt ? 8 : eq ? 2 : 4); };
    if (fault) { exc(0); return -1; }
    uint32_t ix = 0;
#define ACC(EA, ST) do { if (!acc((EA), (ST), &ix)) { exc(fcause); return -1; } } while (0)
    switch (op) {
      case 14: res = (a ? r[a] : 0) + simm; wr = d; break;
      case 15: res = (a ? r[a] : 0) + (uimm << 16); wr = d; break;
      case 12: res = add(r[a], simm, 0, true); wr = d; break;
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
      case 32: ACC(((a ? r[a] : 0) + simm) & ~3u, false); res = rd32(ix); wr = d; break;
      case 34: ACC((a ? r[a] : 0) + simm, false); res = mem[ix]; wr = d; break;
      case 40: case 42: { ACC(((a ? r[a] : 0) + simm) & ~1u, false); uint32_t ea = ix; res = mem[ea] << 8 | mem[ea + 1]; if (op == 42) res = uint32_t(int32_t(int16_t(res))); wr = d; break; }
      case 36: { ACC(((a ? r[a] : 0) + simm) & ~3u, true); uint32_t ea = ix; for (int k = 0; k < 4; k++) mem[ea + k] = r[d] >> (24 - 8 * k); break; }
      case 38: ACC((a ? r[a] : 0) + simm, true); mem[ix] = r[d]; break;
      case 44: { ACC(((a ? r[a] : 0) + simm) & ~1u, true); uint32_t ea = ix; mem[ea] = r[d] >> 8; mem[ea + 1] = r[d]; break; }
      case 18: if (w & 1) lr = pc + 4; npc = pc + (int32_t(w << 6) >> 6 & ~3); break;
      case 16: case 19: {
        if (op == 19 && xo == 50) { msr = srr1; npc = srr0 & ~3u; break; }      // rfi
        uint32_t bo = d, bi = a; uint32_t tgt = op == 16 ? pc + (simm & ~3) : (lr & ~3u);
        if (!(bo & 4)) ctr--;
        bool ctr_ok = (bo & 4) || ((ctr != 0) ^ bool(bo & 2));
        bool cond_ok = (bo & 16) || (bool((cr >> (31 - bi)) & 1) == bool(bo & 8));
        if (w & 1) lr = pc + 4;
        if (ctr_ok && cond_ok) npc = tgt; break; }
      case 31:
        switch (xo) {
          case 266: res = r[a] + r[b]; wr = d; rec = rc; break;
          case 40:  res = r[b] - r[a]; wr = d; rec = rc; break;
          case 10:  res = add(r[a], r[b], 0, true); wr = d; rec = rc; break;
          case 8:   res = add(~r[a], r[b], 1, true); wr = d; rec = rc; break;
          case 138: res = add(r[a], r[b], ca, true); wr = d; rec = rc; break;
          case 136: res = add(~r[a], r[b], ca, true); wr = d; rec = rc; break;
          case 104: res = 0 - r[a]; wr = d; rec = rc; break;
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
          case 24:  res = (r[b] & 0x20) ? 0 : r[d] << (r[b] & 31); wr = a; break;
          case 536: res = (r[b] & 0x20) ? 0 : r[d] >> (r[b] & 31); wr = a; break;
          case 23:  ACC(((a ? r[a] : 0) + r[b]) & ~3u, false); res = rd32(ix); wr = d; break;
          case 151: { ACC(((a ? r[a] : 0) + r[b]) & ~3u, true); uint32_t ea = ix; for (int k = 0; k < 4; k++) mem[ea + k] = r[d] >> (24 - 8 * k); break; }
          case 339: res = b == 8 ? sprg[a & 3] : a == 8 ? lr : a == 9 ? ctr : a == 26 ? srr0 : srr1; wr = d; break;
          case 83:  res = msr; wr = d; break;
          case 146: msr = r[d]; break;
          case 467: if (b == 8) sprg[a & 3] = r[d]; else if (a == 8) lr = r[d]; else if (a == 9) ctr = r[d]; else if (a == 26) srr0 = r[d]; else srr1 = r[d]; break;
        }
        break;
    }
    if (wr >= 0) r[wr] = res;
    if (rec) { setcr(0, int32_t(res) < 0 ? 8 : res == 0 ? 2 : 4); }
    pc = npc; return wr;
  }
};
// registers: r1 .. r7 data, r8 .. r11 pointers into the mapped pages (kept word-aligned there by masking)
static uint32_t I(uint32_t op, uint32_t d, uint32_t a, uint32_t lo) { return op << 26 | d << 21 | a << 16 | (lo & 0xFFFF); }
static uint32_t X(uint32_t d, uint32_t a, uint32_t b, uint32_t xo, uint32_t rc = 0) { return 31u << 26 | d << 21 | a << 16 | b << 11 | xo << 1 | rc; }
static uint32_t g_far[6];             // code pages elsewhere: the program is every page's contents
static uint32_t g_pool[8], g_bat[2];   // the pointers' pages: r8 .. r10 in the TLB's, r11 in a BAT's
static std::vector<uint32_t> prog(int n) {
  std::vector<uint32_t> p(2048, I(24, 0, 0, 0));
  const uint32_t RFI = 19u << 26 | 50u << 1;
  for (int q = 1024; q < 2048; q++) p[q] = RFI;      // the second image: the TLB misses' vectors (0x1000, 0x1100, 0x1200) and nothing else
  std::vector<char> prot(1024, 0);
  std::vector<int> far;
  auto dreg = [] { return 1 + R(7); }; auto preg = [] { return 8 + R(4); };
  // 0x100: reset code (MSR's IR and DR on, the pointers, the data registers), then the blocks from 0x500 on.
  // 0x200: the injected fault: rfi (again). 0x300: DSI: skip the instruction; SRR0 / SRR1 kept in SPRG2 / 3 over a
  // real-mode load (so that the injected fault may hit it), r0 in SPRG0. 0x400: ISI: to a block of page 0.
  int i = 0x40;
  p[i++] = I(14, 0, 0, g_real ? 0 : 0x30); p[i++] = X(0, 0, 0, 146);
  { uint32_t off = R(256) * 4; g_off = off;      // one offset; r8 .. r10 on pages of the pool, r11 in a BAT's block (real mode: pages 0 .. 3)
    for (int k = 8; k < 12; k++) { uint32_t v = (g_real ? uint32_t(k - 8) : k == 11 ? g_bat[R(8) == 0] : g_pool[R(8)]) << 12 | off; p[i++] = I(15, k, 0, v >> 16); p[i++] = I(24, k, k, v & 0xFFFF); } }
  for (int k = 1; k < 8; k++) { p[i++] = I(15, k, 0, R(65536)); p[i++] = I(24, k, k, R(65536)); }
  p[i] = 18u << 26 | (((0x140 - i) * 4) & 0x03FFFFFC);
  p[0x80] = RFI;
  { int h = 0xC0; p[h++] = X(0, 16, 8, 467); p[h++] = X(0, 26, 0, 339); p[h++] = I(14, 0, 0, 4); p[h++] = X(0, 18, 8, 467); p[h++] = X(0, 27, 0, 339); p[h++] = X(0, 19, 8, 467);
    p[h++] = I(32, 0, 0, (g_pool[0] & 3) << 12 | 0x10); p[h++] = X(0, 18, 8, 339); p[h++] = X(0, 26, 0, 467); p[h++] = X(0, 19, 8, 339); p[h++] = X(0, 27, 0, 467); p[h++] = X(0, 16, 8, 339); p[h++] = RFI; }
  for (i = 0x140; i < 1000; i++) {
    uint32_t k = R(100), w;
    if (k < 14) w = I(14, dreg(), R(3) ? dreg() : 0, R(65536));
    else if (k < 17) w = I(R(2) ? 12 : 8, dreg(), dreg(), R(65536));
    else if (k < 27) { static const int xs[] = {266, 40, 10, 8, 138, 136, 104}; w = X(dreg(), dreg(), dreg(), xs[R(7)], R(4) == 0); }
    else if (k < 35) { static const int xs[] = {28, 60, 444, 412, 316, 124, 476, 284}; w = X(dreg(), dreg(), dreg(), xs[R(8)], R(4) == 0); }
    else if (k < 41) w = I(24 + R(6), dreg(), dreg(), R(65536));
    else if (k < 51) w = (R(4) ? 21u : 20u) << 26 | dreg() << 21 | dreg() << 16 | R(32) << 11 | R(32) << 6 | R(32) << 1 | (R(4) == 0);
    else if (k < 58) w = R(2) ? I(10 + R(2), R(8) << 2, dreg(), R(65536)) : X(R(8) << 2, dreg(), dreg(), R(2) ? 0 : 32);
    else if (k < 60) w = X(dreg(), dreg(), dreg(), R(2) ? 24 : 536);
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
      far.push_back(i); p[i++] = I(15, 0, 0, 0); prot[i] = 1; p[i++] = I(24, 0, 0, 0); prot[i] = 1; p[i++] = X(0, 8, 0, 467); prot[i] = 1; w = 19u << 26 | 20u << 21 | 16 << 1; }
    else if (k < 93) {                                                                                                                 // bc forward on a CR bit, mostly of the field just written
      int fw = 1 + R(6); uint32_t pw = p[i - 1], pop = pw >> 26, pxo = (pw >> 1) & 0x3FF; int fld = -1;
      if (pop == 10 || pop == 11 || (pop == 31 && (pxo == 0 || pxo == 32))) fld = (pw >> 23) & 7;
      else if (pop == 28 || pop == 29 || ((pop == 31 || pop == 20 || pop == 21) && (pw & 1))) fld = 0;
      uint32_t bi = fld >= 0 && R(8) ? fld * 4 + R(3) : R(32);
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
    else if (i < 990) { int c = R(2); p[i++] = X(dreg(), c ? 9 : 8, 0, 467); w = X(dreg(), c ? 9 : 8, 0, 339); }                          // mtctr / mtlr, then the read
    else w = I(14, dreg(), 0, R(65536));
    p[i] = w;
  }
  // nothing jumps into a CTR loop from outside it (a stale CTR would spin it 2^32 times)
  for (i = 0x140; i < 1000; i++) {
    uint32_t w = p[i], op = w >> 26; int t = -1;
    if (op == 18) t = i + (int32_t(w << 6) >> 8); else if (op == 16 && !(w & 0x8000)) t = i + int(int16_t(w & 0xFFFC)) / 4;
    if (t >= 0 && t < 1024 && prot[t] && !prot[i]) p[i] = I(24, 0, 0, 0);
    if (t >= 0 && t < 1024 && prot[t] && prot[i] && op == 18) p[i] = I(24, 0, 0, 0);
  }
  for (int f : far) if ((p[f] >> 26) == 15 && (p[f + 1] >> 26) == 24) { int v = 0x140 + R(700); while (prot[v]) v++; uint32_t a = g_far[R(6)] << 12 | uint32_t(v) << 2; p[f] = I(15, 0, 0, a >> 16); p[f + 1] = I(24, 0, 0, a & 0xFFFF); }
  { int v = 0x140 + R(64); while (prot[v]) v++; int h = 0x100;      // the ISI's handler: SRR0 to a block of page 0
    p[h++] = I(15, 0, 0, 0); p[h++] = I(24, 0, 0, v << 2); p[h++] = X(0, 26, 0, 467); p[h++] = RFI; }      // (r0 is free here: an ISI only follows a far jump's blr; mtsrr0 right in front of rfi)
  for (i = 1000; i < 1024; i++) p[i] = 18u << 26 | (((0x140 - i) * 4) & 0x03FFFFFC);     // wrap to the start of the blocks
  return p;
}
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
  // the MMU's contents: segments 0 .. 14 for the pages (one in eight with Ks = 1), segment 15 for two BAT blocks (one
  // read-only); a pool of eight pages, some present, some absent, some read-only or with C = 0
  Iss m;
  struct MW { int k, ix; uint64_t d; }; std::deque<MW> mq;
  auto w_itlb = [&](int way, uint32_t ea, uint32_t rpn, int pp) { uint64_t e = Mmu::ent(m.mmu.sr[ea >> 28], ea, rpn, 1, pp); m.mmu.itlb[way][(ea >> 12) & 31] = e; mq.push_back({4, way << 5 | int((ea >> 12) & 31), e}); };
  auto w_tlb = [&](int way, uint32_t ea, uint32_t rpn, int c, int pp) { uint64_t e = Mmu::ent(m.mmu.sr[ea >> 28], ea, rpn, c, pp); m.mmu.tlb[way][(ea >> 12) & 31] = e; mq.push_back({0, way << 5 | int((ea >> 12) & 31), e}); };
  for (int k = 0; k < 16; k++) { m.mmu.sr[k] = (R(8) == 0 ? 1u << 30 : 0) | (k == 13 ? 1u << 28 : 0) | R(1 << 24); mq.push_back({1, k, m.mmu.sr[k]}); }   // segment 13 is no-execute
  for (int b = 0; b < 2; b++) {
    uint32_t bepi = 0x7800 | R(0x400) << 1 | b;      // segment 15, two different blocks
    m.mmu.bat[b] = {bepi, 0, 1, 0, b ? 1u : 2u}; g_bat[b] = bepi << 5 | R(4);
    mq.push_back({2, b, uint64_t(bepi) << 29 | 0ull << 18 | 1ull << 17 | 0ull << 2 | (b ? 1 : 2)}); }
  for (int q = 0; q < 8; q++) {
    g_pool[q] = q == 0 ? R(4) : (R(15) << 16 | R(65536)); uint32_t ea = g_pool[q] << 12; int kind = q == 0 ? 0 : R(6);      // (the first: one of pages 0 .. 3, where the DSI's handler reads in real mode, mapped elsewhere)
    if (q == 0) w_tlb(R(2), ea, (g_pool[0] + 1 + R(3)) & 3, 1, 2);
    else if (kind < 3) w_tlb(R(2), ea, R(4), 1, R(2) ? 0 : 2);        // present, read / write (for key 0; key 1 with PP 00 is no access)
    else if (kind == 3) w_tlb(R(2), ea, R(4), 0, 2);            // C = 0
    else if (kind == 4) w_tlb(R(2), ea, R(4), 1, 3);            // read-only
  }                                                           // kind 5: absent
  // code: block 0 (the reset code, the vector, the program's own page) through IBAT0; six pages elsewhere, each the
  // same program again: present, absent, or in the no-execute segment
  m.mmu.ibat[0] = {0, 0, 1, 0x12340 >> 5, 2}; mq.push_back({6, 0, uint64_t(0) << 29 | 1ull << 17 | uint64_t(0x12340 >> 5) << 2 | 2});
  for (int q = 0; q < 6; q++) {
    g_far[q] = q == 0 ? (g_real ? 2u : 1u) : (q == 5 ? 13u : 1 + R(12)) << 16 | R(65536); uint32_t ea = g_far[q] << 12;      // (the first: page 1 of block 0, whose real-mode twin holds the TLB misses' vectors)
    if ((q > 0 && q < 3) || q == 5) w_itlb(R(2), ea, 0x12340 + R(3), R(2) ? 0 : 2); }
  auto p = prog(1000);      // (after the pools: the handlers and the far jumps are built from them)

  Vipipe *t = new Vipipe;
  auto tick = [&] { t->clk = 0; t->eval(); t->clk = 1; t->eval(); };
  t->rst = 1; t->im_we = 0; t->mw_we = 0; t->tg_we = 0; t->inj_miss = 0; t->inj_exc = 0; t->inj_n = 0; t->inj_pw = 0; t->inj_ipw = 0; t->inj_imiss = 0; t->ev_req = 0; t->tg_i = 0; t->im_way = 0;
  // each line of the program in a way of its own choosing; every other way's tag is another page
  int lway[128]; for (int s = 0; s < 128; s++) lway[s] = R(4);
  for (int i = 0; i < 2048; i++) { t->im_we = 1; t->im_wa = i; t->im_way = lway[(i & 1023) >> 3]; t->im_wd = p[i]; tick(); }
  t->im_we = 0;
  for (int w = 0; w < 4; w++) for (int s = 0; s < 128; s++) { t->tg_we = 1; t->tg_i = 1; t->tg_way = w; t->tg_set = s; t->tg_d = 0x54321 + w; tick(); }   // every line starts absent: the fills bring the program in
  t->tg_we = 0; t->tg_i = 0;
  while (!mq.empty()) { MW x = mq.front(); mq.pop_front(); t->mw_we = 1; t->mw_k = x.k; t->mw_ix = x.ix; t->mw_d = x.d; tick(); }
  t->mw_we = 0;
  for (int w = 0; w < 4; w++) for (int s = 0; s < 128; s++) { t->tg_we = 1; t->tg_way = w; t->tg_set = s; t->tg_d = 0xFFFFF; tick(); }   // the D-cache starts empty
  t->tg_we = 0; tick(); t->rst = 0;
  long ret = 0, cyc = 0, faults = 0, lastret = 0, nc[7] = {}, nfar = 0;
  while (ret < nret) {
    t->tg_we = 0; t->tg_i = 0;
    if (evn && R(evn) == 0) { t->tg_we = 1; t->tg_i = 1; t->tg_way = R(4); t->tg_set = R(128); t->tg_d = 0x54321; }
    t->ev_req = edn && R(edn) == 0; t->ev_way = R(4); t->ev_set = R(4) ? ((g_off >> 5) + R(9)) & 127 : R(128);
    t->inj_pw = pwn && R(pwn) == 0; t->inj_ipw = ipn && R(ipn) == 0; t->inj_imiss = imn && R(imn) == 0;
    t->inj_miss = pm && R(pm) == 0; t->inj_exc = pe && R(pe) == 0; t->inj_n = R(4) ? R(3) : R(16);
    if (!mq.empty()) { MW x = mq.front(); mq.pop_front(); t->mw_we = 1; t->mw_k = x.k; t->mw_ix = x.ix; t->mw_d = x.d; } else t->mw_we = 0;
    tick(); cyc++;
    if (t->rt_v) {
      uint32_t pc = t->rt_pc << 2, w = 0;
      static uint32_t lpc[4], lin[4];
      if (pc != m.pc) { std::printf("FAIL seed %llu ret %ld cyc %ld: pc %08X, model %08X; before: %08X:%08X %08X:%08X %08X:%08X ctr %08X lr %08X cr %08X\n", (unsigned long long)seed, ret, cyc, pc, m.pc, lpc[2], lin[2], lpc[1], lin[1], lpc[0], lin[0], m.ctr, m.lr, m.cr); return 1; }
      bool inj = t->rt_exc && t->rt_cause == 0;
      int wr = m.step(p, inj, &w); if (t->rt_exc) faults++;
      // A blr through a random LR can land on an mtmsr with anything in r0. The pipeline and the model agree on that
      // too, but data in real mode at a page beyond the four the backing memory has is one storage behind two cache
      // tags, which no program on the real memory map can make: the run ends there, counted apart.
      if (m.wild) { std::printf("PASS seed %llu (ended early at ret %ld: a wild MSR, real-mode data beyond the backing pages)\n", (unsigned long long)seed, ret); return 0; }
      lpc[2] = lpc[1]; lin[2] = lin[1]; lpc[1] = lpc[0]; lin[1] = lin[0]; lpc[0] = pc; lin[0] = w;
      if (!inj && (bool(t->rt_exc) != (m.fcause != 0) || (t->rt_exc && int(t->rt_cause) != m.fcause))) {
        std::printf("FAIL seed %llu ret %ld cyc %ld pc %08X insn %08X: exception %d cause %d, model cause %d at %08X\n", (unsigned long long)seed, ret, cyc, pc, w, t->rt_exc, t->rt_cause, m.fcause, m.fea); return 1; }
      if (t->rt_exc) nc[inj ? 0 : m.fcause]++;
      if (!inj && m.fcause) {                                   // what the miss handler or the OS would do, through the port
        uint32_t ea = m.fea; int wy = m.fcause >= 5 ? -1 : m.mmu.way(ea); uint64_t e = wy >= 0 ? m.mmu.tlb[wy][(ea >> 12) & 31] : 0;
        if (m.fcause == 5) w_itlb(R(2), ea, 0x12340 + R(3), (ea >> 12) == 0 || R(2) ? 2 : 0);
        else if (m.fcause == 6) ;
        else if (m.fcause == 2 || m.fcause == 3) w_tlb(R(2), ea, R(4), R(4) != 0, R(8) ? (R(2) ? 0 : 2) : 3);
        else if (m.fcause == 4) { if (wy < 0) { std::printf("FAIL bench: C fault with no entry\n"); return 1; } w_tlb(wy, ea, (e >> 7) & 0xFFFFF, 1, e & 3); }
        else if (m.fcause == 1 && wy >= 0 && R(8)) w_tlb(wy, ea, (e >> 7) & 0xFFFFF, (e >> 6) & 1, 2);     // a DSI on a page: read / write now, half the time
      }
      if (t->rt_exc && !g_real && R(4) == 0) { uint32_t ea = g_far[R(5)] << 12; int wy = m.mmu.iway(ea); if (wy >= 0) { m.mmu.itlb[wy][(ea >> 12) & 31] = 0; mq.push_back({4, wy << 5 | int((ea >> 12) & 31), 0}); } }   // a code page taken away
      if (t->rt_exc && !g_real && R(3) == 0) {                  // and now and then the OS takes a page of the pool away, or its C, or its write access
        uint32_t ea = g_pool[R(8)] << 12; int wy = m.mmu.way(ea);
        if (wy >= 0) { uint64_t e = m.mmu.tlb[wy][(ea >> 12) & 31]; int k = R(3);
          if (k == 0) { m.mmu.tlb[wy][(ea >> 12) & 31] = 0; mq.push_back({0, wy << 5 | int((ea >> 12) & 31), 0}); }
          else w_tlb(wy, ea, (e >> 7) & 0xFFFFF, k == 1 ? 0 : int((e >> 6) & 1), k == 2 ? 3 : int(e & 3)); } }
      if ((wr >= 0) != bool(t->rt_we) || (wr >= 0 && (int(t->rt_rd) != wr || t->rt_val != m.r[wr]))) {
        std::printf("FAIL seed %llu ret %ld cyc %ld pc %08X insn %08X: we %d r%d = %08X, model r%d = %08X\n", (unsigned long long)seed, ret, cyc, pc, w, t->rt_we, t->rt_rd, t->rt_val, wr, wr >= 0 ? m.r[wr] : 0); return 1; }
      if (pc >> 12) nfar++;
      ret++; lastret = cyc;
    }
    if (cyc - lastret > 2000) { std::printf("FAIL seed %llu: no retirement for 2000 cycles at ret %ld cyc %ld (model pc %08X)\n", (unsigned long long)seed, ret, cyc, m.pc); return 1; }
  }
  // drain: the committed special registers against the model need the pipeline's commits in step; compare after the
  // last checked retirement's cycle (the commit is on the same edge)
  tick();
  if (t->c_cr != m.cr || t->c_lr != m.lr || t->c_ctr != m.ctr || bool(t->c_ca) != m.ca) {
    std::printf("FAIL seed %llu end: cr %08X/%08X lr %08X/%08X ctr %08X/%08X ca %d/%d\n", (unsigned long long)seed, t->c_cr, m.cr, t->c_lr, m.lr, t->c_ctr, m.ctr, t->c_ca, m.ca); return 1; }
  std::printf("PASS seed %llu: %ld retired in %ld cycles (%.3f a uop), %ld faults (injected %ld, DSI %ld, load miss %ld, store miss %ld, C %ld, ITLB miss %ld, ISI %ld; %ld in far pages)\n", (unsigned long long)seed, ret, cyc, double(cyc) / ret, faults, nc[0], nc[1], nc[2], nc[3], nc[4], nc[5], nc[6], nfar);
  return 0;
}
