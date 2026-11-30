# CPU rebuild, work in progress

This folder is a backup of the 603e rebuild while it is under way. Nothing here
is built into the core; main's `rtl/cpu/` is still today's CPU. The branch is
never merged as it stands: when the rebuild is finished it goes in through its
own branch into `rtl/cpu/`, and this folder is dropped.

- `proto/ipipeNN/` — each prototype version (`ipipe.sv`) with its Verilator benches.
- `tools/` — build, bench, probe and fit scripts.
- `patches/` — the stub patches used to measure each group of today's CPU.
- `wt/fpu/` — the FP units in their 140 MHz form; `wt/probe/` — the probe wrapper.
- `NOTES.md` — the working log, section by section. `R-entry.md` — the draft
  findings entry for the design study.

The game snapshots the benches run from are ROM-derived and are not here.
