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
static std::mt19937_64 rng;
static uint32_t g_off = 0;   // the pointers' common offset: most evictions go to the sets around it
static uint32_t R(uint32_t n) { return uint32_t(rng() % n); }
struct Iss {
  uint32_t r[32] = {}, cr = 0, lr = 0, ctr = 0, pc = 0; bool ca = false;
  std::vector<uint8_t> mem = std::vector<uint8_t>(16384, 0);
  uint32_t rd32(uint32_t a) { return mem[a] << 24 | mem[a + 1] << 16 | mem[a + 2] << 8 | mem[a + 3]; }
  void setcr(int f, uint32_t v) { cr = (cr & ~(0xFu << (28 - 4 * f))) | (v << (28 - 4 * f)); }
  static uint32_t mask(int mb, int me) { uint32_t a = 0xFFFFFFFFu >> mb, b = 0xFFFFFFFFu << (31 - me); return mb <= me ? (a & b) : (a | b); }
  // one instruction; returns the GPR written (-1 none)
  int step(uint32_t w, bool fault) {
    uint32_t op = w >> 26, d = (w >> 21) & 31, a = (w >> 16) & 31, b = (w >> 11) & 31, xo = (w >> 1) & 0x3FF; bool rc = w & 1;
    int32_t simm = int16_t(w & 0xFFFF); uint32_t uimm = w & 0xFFFF; uint32_t npc = pc + 4; int wr = -1; uint32_t res = 0; bool rec = false;
    auto add = [&](uint32_t x, uint32_t y, uint32_t c, bool setca) { uint64_t s = uint64_t(x) + y + c; if (setca) ca = s >> 32; return uint32_t(s); };
    auto cmp = [&](int f, bool sg, uint32_t x, uint32_t y) { bool lt = sg ? int32_t(x) < int32_t(y) : x < y; bool eq = x == y; setcr(f, lt ? 8 : eq ? 2 : 4); };
    if (fault) { pc = 0x100; return -1; }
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
      case 32: res = rd32(((a ? r[a] : 0) + simm) & 0x3FFC); wr = d; break;
      case 34: res = mem[((a ? r[a] : 0) + simm) & 0x3FFF]; wr = d; break;
      case 40: case 42: { uint32_t ea = ((a ? r[a] : 0) + simm) & 0x3FFE; res = mem[ea] << 8 | mem[ea + 1]; if (op == 42) res = uint32_t(int32_t(int16_t(res))); wr = d; break; }
      case 36: { uint32_t ea = ((a ? r[a] : 0) + simm) & 0x3FFC; for (int k = 0; k < 4; k++) mem[ea + k] = r[d] >> (24 - 8 * k); break; }
      case 38: mem[((a ? r[a] : 0) + simm) & 0x3FFF] = r[d]; break;
      case 44: { uint32_t ea = ((a ? r[a] : 0) + simm) & 0x3FFE; mem[ea] = r[d] >> 8; mem[ea + 1] = r[d]; break; }
      case 18: if (w & 1) lr = pc + 4; npc = pc + (int32_t(w << 6) >> 6 & ~3); break;
      case 16: case 19: {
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
          case 23:  res = rd32(((a ? r[a] : 0) + r[b]) & 0x3FFC); wr = d; break;
          case 151: { uint32_t ea = ((a ? r[a] : 0) + r[b]) & 0x3FFC; for (int k = 0; k < 4; k++) mem[ea + k] = r[d] >> (24 - 8 * k); break; }
          case 339: res = a == 8 ? lr : ctr; wr = d; break;
          case 467: if (a == 8) lr = r[d]; else ctr = r[d]; break;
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
static std::vector<uint32_t> prog(int n) {
  std::vector<uint32_t> p(1024, I(24, 0, 0, 0));
  std::vector<char> prot(1024, 0);
  auto dreg = [] { return 1 + R(7); }; auto preg = [] { return 8 + R(4); };
  // 0x000 .. 0x03F: reset code; 0x040: fault vector -> continue at a random block
  int i = 0;
  { uint32_t off = R(256) * 4; g_off = off; for (int k = 8; k < 12; k++) p[i++] = I(14, k, 0, (k - 8) * 0x1000 + off); }   // one offset, four pages
  for (int k = 1; k < 8; k++) { p[i++] = I(15, k, 0, R(65536)); p[i++] = I(24, k, k, R(65536)); }
  p[0x40] = 18u << 26 | (((0x80 + R(64)) - 0x40) * 4 & 0x03FFFFFC);
  while (i < 0x40) p[i++] = I(24, 0, 0, 0);
  for (i = 0x41; i < 1000; i++) {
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
      p[i++] = q == 0 ? (21u << 26 | dreg() << 21 | dr << 16 | R(32) << 11 | R(32) << 6 | R(32) << 1) : q == 1 ? X(dreg(), dr, dreg(), 24) : I(R(3) ? 32 : 34, dr, preg(), R(3) ? R(64) * 4 : R(256));
      if (R(2)) { int o = dreg(); if (o != dr) p[i++] = I(14, o, o, R(65536)); }
      w = I(R(3) ? 36 : 44, dr, preg(), dd & ~1u); }
    else if (k < 62 && i < 985 && R(3) == 0) {     // a store to one page, a load of a second, a store to a third, the second again: one word offset
      uint32_t dd = R(64) * 4; int px = 8 + R(4), py = 8 + (px - 8 + 1 + R(3)) % 4, pz = 8 + R(4);
      p[i++] = I(36, dreg(), px, dd); p[i++] = I(32, dreg(), py, dd); p[i++] = I(36, dreg(), pz, dd); w = I(32, dreg(), py, dd); }
    else if (k < 62 && i < 985) { uint32_t dd = R(64) * 4; int nq = 3 + R(4); for (int q = 0; q < nq; q++) p[i++] = I(R(2) ? 32 : 36, dreg(), preg(), dd); w = I(32, dreg(), preg(), dd); }   // one set, several pages, back to back
    else if (k < 72) { static const int ops[] = {32, 32, 34, 40, 42}; int o = ops[R(5)]; w = I(o, dreg(), preg(), o == 32 ? R(64) * 4 : o == 34 ? R(256) : R(128) * 2); }
    else if (k < 82) { static const int ops[] = {36, 36, 38, 44}; int o = ops[R(4)]; int pr = preg(); uint32_t dd = o == 36 ? R(64) * 4 : o == 38 ? R(256) : R(128) * 2;
      w = I(o, dreg(), pr, dd);
      if (R(3) == 0 && i < 990) {                                     // the same place read back zero to three instructions later
        p[i++] = w; for (int q = R(4); q > 0; q--) { int dr = dreg(); p[i++] = I(14, dr, dr, R(65536)); }
        w = I(o == 36 ? 32 : o == 38 ? 34 : 40, dreg(), pr, dd); } }
    else if (k < 84) { int pr = preg(); w = I(14, pr, pr, R(16) * 4); if (i < 998) { p[i++] = w; w = 21u << 26 | pr << 21 | pr << 16 | 0 << 11 | 19 << 6 | 29 << 1; } }   // move a pointer, keep it in its 4 KiB... 16 KiB
    else if (k < 93) {                                                                                                                 // bc forward on a CR bit, mostly of the field just written
      int fw = 1 + R(6); uint32_t pw = p[i - 1], pop = pw >> 26, pxo = (pw >> 1) & 0x3FF; int fld = -1;
      if (pop == 10 || pop == 11 || (pop == 31 && (pxo == 0 || pxo == 32))) fld = (pw >> 23) & 7;
      else if (pop == 28 || pop == 29 || ((pop == 31 || pop == 20 || pop == 21) && (pw & 1))) fld = 0;
      uint32_t bi = fld >= 0 && R(8) ? fld * 4 + R(3) : R(32);
      w = 16u << 26 | (R(2) ? 12u : 4u) << 21 | bi << 16 | ((fw * 4) & 0xFFFC); }                // bc forward on a CR bit
    else if (k < 95) { w = 18u << 26 | ((1 + R(5)) * 4); }                                                                               // b forward
    else if (k < 97 && i > 0x50 && i < 990) {                                                                                           // a CTR loop: li r0,n; mtctr r0; body; bdnz
      p[i++] = I(14, 0, 0, 1 + R(5)); p[i++] = X(0, 9, 0, 467); int body = 1 + R(4);
      for (int q = 0; q <= body; q++) prot[i + q] = 1;
      prot[i - 1] = 1;
      for (int q = 0; q < body; q++) p[i++] = R(2) ? I(14, dreg(), dreg(), R(65536)) : I(32, dreg(), preg(), R(64) * 4);
      w = 16u << 26 | 16u << 21 | ((-body * 4) & 0xFFFC);
    }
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
  for (i = 0x41; i < 1000; i++) {
    uint32_t w = p[i], op = w >> 26; int t = -1;
    if (op == 18) t = i + (int32_t(w << 6) >> 8); else if (op == 16 && !(w & 0x8000)) t = i + int(int16_t(w & 0xFFFC)) / 4;
    if (t >= 0 && t < 1024 && prot[t] && !prot[i]) p[i] = I(24, 0, 0, 0);
    if (t >= 0 && t < 1024 && prot[t] && prot[i] && op == 18) p[i] = I(24, 0, 0, 0);
  }
  { int v = 0x80 + R(64); while (prot[v]) v++; p[0x40] = 18u << 26 | (((v - 0x40) * 4) & 0x03FFFFFC); }
  for (i = 1000; i < 1024; i++) p[i] = 18u << 26 | (((0x41 - i) * 4) & 0x03FFFFFC);     // wrap to the start of the blocks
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
  rng.seed(seed);
  auto p = prog(1000);
  Vipipe *t = new Vipipe; Iss m;
  auto tick = [&] { t->clk = 0; t->eval(); t->clk = 1; t->eval(); };
  t->rst = 1; t->im_we = 0; t->du_we = 0; t->tg_we = 0; t->inj_miss = 0; t->inj_exc = 0; t->inj_n = 0; t->inj_pw = 0; t->inj_ipw = 0; t->inj_imiss = 0; t->ev_req = 0; t->tg_i = 0; t->ipg_we = 0; t->im_way = 0;
  // each line of the program in a way of its own choosing; every other way's tag is another page
  int lway[128]; for (int s = 0; s < 128; s++) lway[s] = R(4);
  for (int i = 0; i < 1024; i++) { t->im_we = 1; t->im_wa = i; t->im_way = lway[i >> 3]; t->im_wd = p[i]; tick(); }
  t->im_we = 0;
  for (int w = 0; w < 4; w++) for (int s = 0; s < 128; s++) { t->tg_we = 1; t->tg_i = 1; t->tg_way = w; t->tg_set = s; t->tg_d = 0x54321 + w; tick(); }   // every line starts absent: the fills bring the program in
  t->tg_we = 0; t->tg_i = 0; t->ipg_we = 1; t->tg_d = 0x12345; tick(); t->ipg_we = 0;
  for (int e = 0; e < 4; e++) { t->du_we = 1; t->du_ix = e; t->du_pgi = e; t->du_pai = e; tick(); }
  t->du_we = 0;
  for (int w = 0; w < 4; w++) for (int s = 0; s < 128; s++) { t->tg_we = 1; t->tg_way = w; t->tg_set = s; t->tg_d = 0xFFFFF; tick(); }   // the D-cache starts empty
  t->tg_we = 0; tick(); t->rst = 0;
  long ret = 0, cyc = 0, faults = 0, lastret = 0;
  while (ret < nret) {
    t->tg_we = 0; t->tg_i = 0;
    if (evn && R(evn) == 0) { t->tg_we = 1; t->tg_i = 1; t->tg_way = R(4); t->tg_set = R(128); t->tg_d = 0x54321; }
    t->ev_req = edn && R(edn) == 0; t->ev_way = R(4); t->ev_set = R(4) ? ((g_off >> 5) + R(9)) & 127 : R(128);
    t->inj_pw = pwn && R(pwn) == 0; t->inj_ipw = ipn && R(ipn) == 0; t->inj_imiss = imn && R(imn) == 0;
    t->inj_miss = pm && R(pm) == 0; t->inj_exc = pe && R(pe) == 0; t->inj_n = R(4) ? R(3) : R(16);
    tick(); cyc++;
    if (t->rt_v) {
      uint32_t pc = t->rt_pc << 2, w = p[(pc >> 2) & 1023];
      static uint32_t lpc[4], lin[4];
      if (pc != m.pc) { std::printf("FAIL seed %llu ret %ld cyc %ld: pc %08X, model %08X; before: %08X:%08X %08X:%08X %08X:%08X ctr %08X lr %08X cr %08X\n", (unsigned long long)seed, ret, cyc, pc, m.pc, lpc[2], lin[2], lpc[1], lin[1], lpc[0], lin[0], m.ctr, m.lr, m.cr); return 1; }
      lpc[2] = lpc[1]; lin[2] = lin[1]; lpc[1] = lpc[0]; lin[1] = lin[0]; lpc[0] = pc; lin[0] = w;
      int wr = m.step(w, t->rt_exc); if (t->rt_exc) faults++;
      if (t->rt_exc) m.pc = 0x100;
      if ((wr >= 0) != bool(t->rt_we) || (wr >= 0 && (int(t->rt_rd) != wr || t->rt_val != m.r[wr]))) {
        std::printf("FAIL seed %llu ret %ld cyc %ld pc %08X insn %08X: we %d r%d = %08X, model r%d = %08X\n", (unsigned long long)seed, ret, cyc, pc, w, t->rt_we, t->rt_rd, t->rt_val, wr, wr >= 0 ? m.r[wr] : 0); return 1; }
      ret++; lastret = cyc;
    }
    if (cyc - lastret > 2000) { std::printf("FAIL seed %llu: no retirement for 2000 cycles at ret %ld cyc %ld (model pc %08X)\n", (unsigned long long)seed, ret, cyc, m.pc); return 1; }
  }
  // drain: the committed special registers against the model need the pipeline's commits in step; compare after the
  // last checked retirement's cycle (the commit is on the same edge)
  tick();
  if (t->c_cr != m.cr || t->c_lr != m.lr || t->c_ctr != m.ctr || bool(t->c_ca) != m.ca) {
    std::printf("FAIL seed %llu end: cr %08X/%08X lr %08X/%08X ctr %08X/%08X ca %d/%d\n", (unsigned long long)seed, t->c_cr, m.cr, t->c_lr, m.lr, t->c_ctr, m.ctr, t->c_ca, m.ca); return 1; }
  std::printf("PASS seed %llu: %ld retired in %ld cycles (%.3f a uop), %ld faults\n", (unsigned long long)seed, ret, cyc, double(cyc) / ret, faults);
  return 0;
}
