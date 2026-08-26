# Dual-Clock Asynchronous FIFO with SystemVerilog Assertions (SVA)

This is a fully synthesizable SystemVerilog Dual-Clock Asynchronous FIFO designed for safe Clock Domain Crossing (CDC). It features binary-to-Gray pointer encoding, 2-stage flip-flop synchronizers, concurrent SystemVerilog Assertions (SVA) for runtime formal verification, and a Verilator C++ testbench environment.

---

## Technical Features

* **Safe Clock Domain Crossing (CDC):** Uses dual 2-stage flip-flop synchronizers (`sync_ptr.sv`) to synchronize Gray-coded read/write pointers across asynchronous clock boundaries, mitigating metastability risk.
* **Gray-Code Pointer Arithmetic:** Eliminates multi-bit bus transitions during domain crossings, reducing pointer evaluation to single-bit changes per cycle.
* **Concurrent SVA Bindings:** Modular SVA properties (`async_fifo_sva.sv`) dynamically bound to the top-level module to detect underflow/overflow conditions during simulation.
* **Verilator Testbench Integration:** Fully automated C++ driver (`tb_async_fifo.cpp`) simulating concurrent 100 MHz write and 40 MHz read clock domains.

---

## Architecture Block Diagram

```text
               +-------------------------------------------------------+
               |                  Dual-Clock Async FIFO                |
               |                                                       |
  wclk/wrst_n  |  +------------+     +-------------------+             |
 ------------->|->| wptr_full  |---->|     fifo_mem      |             |
  winc/wdata   |  | (Write Ptr)|     | (Dual-Port Array) |             |
 ------------->|->+------------+     +-------------------+             |
               |       |                       ^                       |
               |       v (wptr Gray)           | (raddr)               |
               |  +------------+               |                       |
               |  | sync_w2r   |---------------+--------+              |
               |  +------------+                        |              |
               |       | (rq2_wptr)                     v              |
               |       v                         +------------+        |  rclk/rrst_n
               |  +------------+                 | rptr_empty |------->|------------->
               |  | sync_r2w   |<----------------| (Read Ptr) |        |  rinc/rdata
               |  +------------+   (rptr Gray)   +------------+        |
               +-------------------------------------------------------+

```
## Directory Structure

```text
async-fifo-sva/
├── rtl/
│   ├── async_fifo.sv          # Top-level FIFO wrapper & interconnect
│   ├── fifo_mem.sv            # Dual-port RAM array
│   ├── sync_ptr.sv            # 2-stage flip-flop synchronizer
│   ├── wptr_full.sv           # Write pointer logic & FULL signal generator
│   └── rptr_empty.sv          # Read pointer logic & EMPTY signal generator
├── sva/
│   └── async_fifo_sva.sv      # Concurrent SystemVerilog assertions & binding
├── tb/
│   └── tb_async_fifo.cpp      # Verilator C++ testbench driver
├── sim/
│   └── Makefile               # Automation script for build & execution
└── README.md
```

## To Start

### Prerequisites
- Verilator
- C++ Compiler
- Make

### Run
```bash
cd sim
make sim
```