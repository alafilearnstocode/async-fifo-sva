# Dual-Clock Asynchronous FIFO with SystemVerilog Assertions

A synthesizable SystemVerilog dual-clock FIFO for safe clock-domain crossing (CDC), verified with bound SystemVerilog Assertions and a self-checking, randomized Verilator testbench.

The RTL architecture follows Clifford E. Cummings, *"Simulation and Synthesis Techniques for Asynchronous FIFO Design"* (SNUG 2002).

---

## Design

* **Gray-coded pointers:** read and write pointers are kept in binary for addressing and converted to Gray code, **registered**, before crossing domains, so only one bit changes per increment and no combinational glitches cross.
* **2-flop synchronizers** (`sync_ptr.sv`) bring each pointer into the opposite clock domain.
* **N+1-bit pointers:** the extra wrap bit distinguishes full from empty. Empty: synchronized pointers are equal. Full: the top two Gray bits differ and the rest are equal.
* **Conservative flags:** `wfull` and `rempty` are computed from a delayed copy of the other domain's pointer, so they can only be late, never wrong.
* **Memory:** asynchronous-read dual-port array (first-word fall-through; infers LUT RAM on FPGAs).

## Verification

**Assertions** (`sva/async_fifo_sva.sv`, bound into `async_fifo`), each checked in its own clock domain:

| Assertion | Checks |
|---|---|
| `a_no_wptr_adv_when_full` | Write pointer never advances while full (no overflow) |
| `a_no_rptr_adv_when_empty` | Read pointer never advances while empty (no underflow) |
| `a_wptr_moves_only_on_write`, `a_rptr_moves_only_on_read` | Pointers move only on an accepted write or read |
| `a_wptr_gray_onehot`, `a_rptr_gray_onehot` | Each pointer changes by exactly one bit per step (CDC safety) |

**Testbench** (`tb/tb_async_fifo.cpp`):
* A reference-model scoreboard records every accepted write and checks every accepted read, in order.
* Randomized traffic in phases (fill to full, drain to empty, mixed) deliberately attempts writes while full and reads while empty.
* Resets are released at different times in the two domains.
* A run fails on any data mismatch or flag error, or if a coverage goal (full, empty, blocked write, blocked read) is never reached.

**Regression:** 5 seeds × 5 clock-period ratios (fast writer, fast reader, near-equal, co-prime).

**Mutation-checked:** the environment was confirmed to catch injected bugs: writes ignoring `wfull` (scoreboard and assertion), a binary instead of Gray pointer crossing (assertion), and a corrupted read address (scoreboard).

## Run

Prerequisites: Verilator 5.x, a C++ compiler, make.

```bash
cd sim
make sim        # one run, default clocks
make regress    # 25 randomized runs across 5 clock ratios
make wave       # short run with a VCD, opens GTKWave
```

## Structure

```text
rtl/  async_fifo.sv  fifo_mem.sv  sync_ptr.sv  wptr_full.sv  rptr_empty.sv
sva/  async_fifo_sva.sv
tb/   tb_async_fifo.cpp
sim/  Makefile
```

## Limitations and next steps

* Depth must be a power of two.
* Reset deassertion is not synchronized per domain; a reset synchronizer would be added for real silicon or FPGA use.
* FPGA use needs `ASYNC_REG` on synchronizer flops and CDC constraints (`set_clock_groups -asynchronous` or `set_max_delay -datapath_only`).
* Next: formal property checking (for example SymbiYosys) and an on-board run with independent clocks.
