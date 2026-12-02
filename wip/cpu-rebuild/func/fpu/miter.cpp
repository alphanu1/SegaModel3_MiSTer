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
// cpu-func: cf_fpu_units against today's ppc_fpu_fast (miter_top.sv). One random op stream goes into both: an op
// issues only when both units' ok signals allow it, under the core's rules (cf_fpu_units' header): a fast op on
// f_fast_ok, a conversion on f_cvt_ok, a double op on f_dbl_ok; no f_* op from the cycle a divide leaves EX until the
// cycle after its hand-over (both units'); a divide starts only when neither divider is busy and no double op went
// in the FDP = 6 cycles before its start. Each unit's results are checked against the issue order, and the two
// streams against each other in order: tag, out_div, all 64 result bits, the flags.
//
// Operands: zeros, infinities, QNaNs, SNaNs, double denormals, single values (single denormals among them), values
// at single's and double's limits, near-cancelling pairs, random doubles. f_ctl: every setting (VE OE UE ZE XE NI
// and the rounding mode), half the time all eight bits random.
//
//   miter [results] [seed] [issue_pct] [fdp]   (fdp: the divide's rule, 6 by default; less only to find its margin:
//   below 5, today's unit is known to reorder, so only the new unit's own order is checked)

#include "Vmiter_top.h"
#include "verilated.h"

#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <deque>
#include <random>

namespace {

std::mt19937_64 rng;
uint64_t R() { return rng(); }
int Ri(int n) { return int(rng() % uint64_t(n)); }
bool P(int pct) { return Ri(100) < pct; }

uint64_t mk(uint64_t s, uint64_t e, uint64_t f) { return (s << 63) | ((e & 0x7FF) << 52) | (f & 0xFFFFFFFFFFFFFull); }
const uint64_t SGLM = 0x1FFFFFFFull;   // the fraction bits a single does not have

uint64_t frac() {
  switch (Ri(8)) {
  case 0: return 0;
  case 1: return 0xFFFFFFFFFFFFFull;
  case 2: return 1ull << Ri(52);
  case 3: return R() & ~SGLM;
  case 4: return 0xFFFFFFFFFFFFFull >> Ri(52);
  case 5: return R() & (0xFFFFFFFFFFFFFull << Ri(52));
  default: return R();
  }
}

// a value held exactly in single (fpu_sgl_val): zero, infinity, a NaN with a single payload, or 2^-149 ... 2^128
uint64_t sgl_val() {
  uint64_t s = R() & 1;
  int k = Ri(100);
  if (k < 5) return mk(s, 0, 0);
  if (k < 8) return mk(s, 0x7FF, 0);
  if (k < 11) return mk(s, 0x7FF, (P(50) ? (1ull << 51) : 0) | (R() & 0x7FFFFE0000000ull) | (1ull << (29 + Ri(22))));
  uint64_t e;
  if (k < 22) e = 874 + Ri(23);                                // single denormals, as doubles
  else if (k < 34) e = P(50) ? 897 + Ri(4) : 1150 - Ri(4);     // single's limits
  else if (k < 60) e = 1023 - 20 + Ri(40);
  else e = 874 + Ri(277);
  return mk(s, e, frac() & ~SGLM);
}

uint64_t any_val() {
  uint64_t s = R() & 1;
  int k = Ri(100);
  if (k < 5) return mk(s, 0, 0);                                 // zero
  if (k < 9) return mk(s, 0x7FF, 0);                             // infinity
  if (k < 13) return mk(s, 0x7FF, (1ull << 51) | (R() & ((1ull << 51) - 1)));          // QNaN
  if (k < 17) return mk(s, 0x7FF, (R() & ((1ull << 51) - 1)) | (1ull << Ri(51)));       // SNaN
  if (k < 25) return mk(s, 0, frac() | (P(50) ? 1 : 0) | 1ull << Ri(52));               // double denormal
  if (k < 45) return sgl_val();                                                         // single values
  if (k < 55) {                                                                         // limits
    static const int lims[] = {1, 2, 3, 2046, 2045, 1150, 1151, 1149, 897, 896, 874, 873, 872, 1023, 1054, 1055, 1086};
    return mk(s, uint64_t(lims[Ri(17)]), frac());
  }
  if (k < 70) return mk(s, 1023 - 40 + Ri(80), frac());
  return mk(s, 1 + Ri(2046), R());
}

// a near-cancelling partner for x: the same exponent (or one off), the sign flipped, a few low bits changed
uint64_t near_of(uint64_t x) {
  uint64_t y = x ^ (1ull << 63);
  if (P(50)) y ^= (R() & ((1ull << Ri(53)) - 1));
  if (P(25)) y += (P(50) ? 1ull : 0ull - 1ull) << 52;
  return y;
}

// fma_op_t: ADD SUB MUL MADD MSUB NMADD NMSUB RSP CTIW CTIWZ RSQRTE
enum { O_ADD, O_SUB, O_MUL, O_MADD, O_MSUB, O_NMADD, O_NMSUB, O_RSP, O_CTIW, O_CTIWZ, O_RSQRTE };

struct Op {
  bool routed = false, fast = false, cvt = false;   // the route, chosen once at the op's first try
  bool div = false;
  int op = 0;          // fma_op_t, or div_op_t (0 fdiv, 1 fres) for a divide
  bool single = false;
  uint8_t ctl = 0;
  uint64_t a = 0, b = 0, c = 0;
};

uint8_t gen_ctl() {
  if (P(50)) return uint8_t(R());
  uint8_t c = uint8_t(Ri(4));                        // RN
  if (P(25)) c |= 0x80;                              // VE
  if (P(25)) c |= 0x40;                              // OE
  if (P(25)) c |= 0x20;                              // UE
  if (P(25)) c |= 0x10;                              // ZE
  if (P(25)) c |= 0x08;                              // XE
  if (P(25)) c |= 0x04;                              // NI
  return c;
}

Op gen_op(bool div) {
  Op o;
  o.ctl = gen_ctl();
  if (div) {
    o.div = true;
    o.op = P(70) ? 0 : 1;
    o.single = o.op == 1 || P(50);
    o.a = P(50) ? sgl_val() : any_val();
    o.b = P(50) ? sgl_val() : any_val();
    if (P(5)) o.b = mk(R() & 1, 0, 0);               // divide by zero
    return o;
  }
  int k = Ri(100);
  if (k < 12) o.op = O_RSQRTE;
  else if (k < 26) o.op = O_RSP + Ri(3);
  else o.op = Ri(7);
  o.single = o.op <= O_NMSUB && P(65);
  bool sg = o.single && P(75);                       // mostly single operands for single ops (the fast port)
  o.a = sg ? sgl_val() : any_val();
  o.b = sg ? sgl_val() : any_val();
  o.c = sg ? sgl_val() : any_val();
  if (o.op <= O_NMSUB && P(15)) {                    // cancellation: frB against frA (x frC)
    o.b = near_of(o.a);
    if (o.op >= O_MADD && P(70)) o.c = mk(0, 1023, 0);   // frA x 1.0 against frB
  }
  if (o.op == O_RSQRTE && P(60)) o.b &= ~(1ull << 63);
  if ((o.op == O_CTIW || o.op == O_CTIWZ) && P(40))  // around the integer range
    o.b = mk(R() & 1, 1053 + Ri(4), frac());
  return o;
}

Vmiter_top *top;
uint64_t cycle = 0;

void tick() {
  top->clk = 0; top->eval();
  top->clk = 1; top->eval();
  cycle++;
}

struct Res { int tag; bool div; uint64_t res; uint32_t fl; };
std::deque<Res> rq, nq;              // results waiting for their partner
std::deque<int> order_r, order_n;    // the issue order, one copy per unit
long n_cmp = 0, n_mis = 0, n_ord = 0, n_resx = 0;
long n_fast = 0, n_cvt = 0, n_dbl = 0, n_div = 0, n_rsq = 0, n_wait = 0, n_nowr = 0;

void mis(const char *what, const Res &r, const Res &n) {
  if (++n_mis > 20) return;
  printf("MISMATCH %s at cycle %llu: ref tag %d div %d res %016llx fl %08x | new tag %d div %d res %016llx fl %08x\n", what,
         (unsigned long long)cycle, r.tag, r.div, (unsigned long long)r.res, r.fl, n.tag, n.div, (unsigned long long)n.res, n.fl);
}

bool solo = false;                   // only the new unit's order (fdp below today's 5)

void collect() {
  if (solo) order_r.clear();
  if (top->r_valid && !solo) {
    Res r{top->r_tag, bool(top->r_div), top->r_res, top->r_flags};
    if (order_r.empty() || order_r.front() != r.tag) {
      if (++n_ord <= 20) printf("ORDER ref: tag %d at cycle %llu, expected %d\n", r.tag, (unsigned long long)cycle, order_r.empty() ? -1 : order_r.front());
    } else order_r.pop_front();
    rq.push_back(r);
  }
  if (top->n_valid) {
    Res n{top->n_tag, bool(top->n_div), top->n_res, top->n_flags};
    if (order_n.empty() || order_n.front() != n.tag) {
      if (++n_ord <= 20) printf("ORDER new: tag %d at cycle %llu, expected %d\n", n.tag, (unsigned long long)cycle, order_n.empty() ? -1 : order_n.front());
    } else order_n.pop_front();
    nq.push_back(n);
  }
  if (solo) { n_cmp += long(nq.size()); nq.clear(); }
  while (!rq.empty() && !nq.empty()) {
    Res r = rq.front(), n = nq.front();
    rq.pop_front(); nq.pop_front();
    n_cmp++;
    bool wr = (r.fl >> 22) & 1;
    if (!wr) n_nowr++;
    if (r.tag != n.tag || r.div != n.div || r.fl != n.fl) mis("tag/div/flags", r, n);
    else if (r.res != n.res) {
      if (wr) mis("value", r, n);
      else { n_resx++; mis("value (not written)", r, n); }
    }
  }
}

}  // namespace

int main(int argc, char **argv) {
  Verilated::commandArgs(argc, argv);
  long n_res = argc > 1 ? atol(argv[1]) : 1000000;
  rng.seed(argc > 2 ? atol(argv[2]) : 1);
  int issue_pct = argc > 3 ? atoi(argv[3]) : 85;

  top = new Vmiter_top;
  top->rst = 1;
  for (int i = 0; i < 4; i++) tick();
  top->rst = 0;

  int fdp_arg = argc > 4 ? atoi(argv[4]) : 6;
  const int FDP = fdp_arg < 0 ? -fdp_arg : fdp_arg; // cf_fpu_units: a double op's issue to S4b (today's: 5)
  solo = fdp_arg >= 0 && FDP < 5;                   // (a negative fdp: both units checked anyway, to see today's reorder)
  uint64_t last_dbl = 0;                // the cycle of the last double op (0: none yet)
  bool have = false;
  Op next;
  int ftag = 0, dtag = 0;
  // the divide: 1 leaving EX this cycle (its d_start next), then each unit's hand-over: 0 none, 1 out (waiting for
  // d_inj_req to rise and fall), 2 fell this cycle (f_* still blocked this cycle)
  bool d_ex = false;
  Op d_next;
  int dst_r = 0, dst_n = 0;
  bool req_r = false, req_n = false, seen_r = false, seen_n = false;
  long issued = 0, stall_cycles = 0;
  while (n_cmp < n_res) {
    top->f_valid = 0; top->f_fast = 0; top->f_cvt = 0; top->d_start = 0;
    // the hand-overs
    auto step = [](int &st, bool req, bool &prev, bool &seen) {
      if (st == 2) st = 0;
      else if (st == 1) {
        if (req) seen = true;
        if (seen && prev && !req) st = 2;
      }
      prev = req;
    };
    step(dst_r, top->r_inj_req, req_r, seen_r);
    step(dst_n, top->n_inj_req, req_n, seen_n);
    bool f_block = d_ex || dst_r != 0 || dst_n != 0;
    if (d_ex) {                                      // the divide leaves EX: d_start
      top->d_start = 1;
      top->d_op = d_next.op; top->d_single = d_next.single; top->d_ctl = d_next.ctl;
      top->d_a = d_next.a; top->d_b = d_next.b;
      int tag = 128 | (dtag++ & 127);
      top->d_tag = tag;
      order_r.push_back(tag); order_n.push_back(tag);
      dst_r = dst_n = 1; seen_r = seen_n = false;
      d_ex = false; n_div++;
    } else if (!f_block && !top->r_busy && !top->n_busy && (cycle + 1 >= last_dbl + FDP + 1 || last_dbl == 0) &&
               P(4)) {
      d_next = gen_op(true);                         // a divide in EX this cycle; no f_* op with it
      d_ex = true;
    } else if (!f_block) {
      if (!have) { next = gen_op(false); have = true; }
      if (P(issue_pct)) {
        top->f_op = next.op; top->f_single = next.single; top->f_ctl = next.ctl;
        top->f_a = next.a; top->f_b = next.b; top->f_c = next.c;
        top->eval();
        if (!next.routed) {
          next.routed = true;
          next.fast = top->f_route;
          if (next.fast && next.op != O_RSQRTE && P(10)) next.fast = false;   // allowed: an eligible single op on the double unit
          next.cvt = !next.fast && (next.op == O_CTIW || next.op == O_CTIWZ || (next.op == O_RSP && !(next.ctl & 0x20))) && P(85);
        }
        bool fast = next.fast, cvt = next.cvt;
        bool ok = fast ? (top->r_fast_ok && top->n_fast_ok) : cvt ? (top->r_cvt_ok && top->n_cvt_ok)
                       : (top->r_dbl_ok && top->n_dbl_ok);
        if (ok) {
          int tag = ftag++ & 127;
          top->f_valid = 1; top->f_fast = fast; top->f_cvt = cvt; top->f_tag = tag;
          order_r.push_back(tag); order_n.push_back(tag);
          if (fast) { n_fast++; if (next.op == O_RSQRTE) n_rsq++; }
          else if (cvt) n_cvt++;
          else { n_dbl++; last_dbl = cycle; }
          have = false; issued++;
        } else n_wait++;
      }
    } else stall_cycles++;
    tick();
    collect();
    if (rq.size() > 64 || nq.size() > 64 || order_r.size() > 200 || order_n.size() > 200) {
      printf("FAIL results lost (ref queue %zu, new queue %zu, ref pending %zu, new pending %zu) at cycle %llu\n",
             rq.size(), nq.size(), order_r.size(), order_n.size(), (unsigned long long)cycle);
      n_mis++;
      break;
    }
    if (n_mis > 20 || n_ord > 20) break;
  }
  // drain
  for (int i = 0; i < 200; i++) { top->f_valid = 0; top->d_start = 0; tick(); collect(); }
  if (!rq.empty() || !nq.empty() || !order_r.empty() || !order_n.empty()) {
    printf("FAIL at the end: ref queue %zu, new queue %zu, ref pending %zu, new pending %zu\n", rq.size(), nq.size(),
           order_r.size(), order_n.size());
    n_mis++;
  }
  printf("divide rule: FDP %d\n", FDP);
  printf("miter: %ld results compared, %ld mismatches, %ld order errors (%ld of the mismatches in unwritten values); "
         "%llu cycles\n", n_cmp, n_mis, n_ord, n_resx, (unsigned long long)cycle);
  printf("  issued: %ld fast (%ld frsqrte), %ld conversions, %ld double, %ld divides; %ld issue waits, %ld cycles blocked "
         "by a divide; %ld results not written\n", n_fast, n_rsq, n_cvt, n_dbl, n_div, n_wait, stall_cycles, n_nowr);
  delete top;
  return (n_mis || n_ord) ? 1 : 0;
}
