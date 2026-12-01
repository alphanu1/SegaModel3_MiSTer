// drives the miter with single-format operands of every kind (normal, tiny, huge, zero, infinity, NaN, near-cancelling)
#include "Vmiter_ef.h"
#include <cstdio>
#include <cstdint>
#include <cstdlib>
static uint64_t s = 88172645463325252ull;
static uint64_t rnd() { s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s; }
static uint64_t operand(uint64_t prev) {
  uint64_t k = rnd() % 16, sign = rnd() & 1, frac = (rnd() & 0x7FFFFFull) << 29; int e;
  switch (k) {
    case 0: return (sign << 63);                                   // zero
    case 1: return (sign << 63) | (0x7FFull << 52);                // infinity
    case 2: return (sign << 63) | (0x7FFull << 52) | frac | (1ull << 29);   // NaN
    case 3: e = 1023 - 126 - (int)(rnd() % 24); break;             // single denormal range
    case 4: e = 1023 + 127 - (int)(rnd() % 3); break;              // near overflow
    case 5: e = 1023 - 126 + (int)(rnd() % 3); break;              // near the tiny boundary
    case 6: return prev ^ (1ull << 63) ^ ((rnd() % 4 == 0) ? (1ull << 29) : 0);   // near-cancelling against the last operand
    case 7: frac = (rnd() % 2) ? 0 : 0x7FFFFFull << 29; e = 1023 + (int)(rnd() % 60) - 30; break;   // all zeros / all ones fraction
    default: e = 1023 + (int)(rnd() % 120) - 60; break;
  }
  return (sign << 63) | ((uint64_t)e << 52) | frac;
}
int main(int argc, char **argv) {
  long n = argc > 1 ? atol(argv[1]) : 1000000; if (argc > 2) s ^= (uint64_t)atol(argv[2]) * 0x9E3779B97F4A7C15ull;
  Vmiter_ef *t = new Vmiter_ef; long nef = 0, nef2 = 0, nefb = 0; bool el = false; long bad = 0, valid = 0; uint64_t pa = 0;
  t->rst = 1; t->clk = 0; for (int i = 0; i < 6; i++) { t->clk = !t->clk; t->eval(); } t->rst = 0;
  for (long i = 0; i < n; i++) {
    t->v = (rnd() % 8) != 0; t->op = rnd() % 16; t->ctl = (rnd() % 4 == 0) ? (rnd() & 0xFF) : (rnd() & 0x03); t->tag = rnd() & 31;
    uint64_t a = operand(pa), b = operand(a), c = operand(b); pa = c; t->a = a; t->b = b; t->c = c;
    // the early forward: when the op in S7 may be forwarded, half the ops take it for one operand, some for two or three
    { int sel = 0; if (el && t->v && rnd() % 2) { int q = rnd() % 8; sel = q < 2 ? 1 : q < 5 ? 2 : q < 6 ? 4 : q == 6 ? (1 << (rnd() % 3)) | (1 << (rnd() % 3)) : 7; nef++; if (sel & 2) nefb++; if (sel & (sel - 1)) nef2++; }
      t->sel = sel; }
    t->clk = 1; t->eval(); if (t->bad) { if (bad < 5) printf("MISMATCH at %ld\n", i); bad++; } if (t->ov) valid++; t->clk = 0; t->eval(); el = t->elig;
  }
  printf("early-forwarded ops %ld (with frB %ld, two or three operands %ld)\n", nef, nefb, nef2);
  printf("%s: %ld cycles, %ld results compared, %ld mismatches\n", bad ? "FAIL" : "PASS", n, valid, bad); delete t; return bad != 0;
}
