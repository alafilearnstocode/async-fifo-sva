// Self-checking, randomized Verilator testbench for async_fifo.
//
// A software reference model (std::deque) records every accepted write and
// checks every accepted read against it, in order. Stimulus deliberately
// attempts writes while FULL and reads while EMPTY to prove the design
// blocks them. The run fails (non-zero exit) on any mismatch or if a
// coverage goal (full, empty, blocked write, blocked read) was never hit.
//
// Usage: ./Vasync_fifo [+seed=N] [+wper=N] [+rper=N] [+cycles=N]
//   wper / rper = write / read clock periods in simulation time units (even).

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <memory>
#include <random>
#include <string>
#include <verilated.h>
#include <verilated_vcd_c.h>
#include "Vasync_fifo.h"

static const int DEPTH = 16;  // 1 << ASIZE, keep in sync with the RTL default

static long arg(int argc, char** argv, const char* key, long dflt) {
    std::string k = std::string("+") + key + "=";
    for (int i = 1; i < argc; i++)
        if (std::strncmp(argv[i], k.c_str(), k.size()) == 0)
            return std::strtol(argv[i] + k.size(), nullptr, 10);
    return dflt;
}

int main(int argc, char** argv) {
    auto ctx = std::make_unique<VerilatedContext>();
    ctx->commandArgs(argc, argv);
    ctx->traceEverOn(true);

    const long seed   = arg(argc, argv, "seed", 1);
    const long wper   = arg(argc, argv, "wper", 10);   // e.g. 100 MHz
    const long rper   = arg(argc, argv, "rper", 24);   // e.g. ~42 MHz
    const long cycles = arg(argc, argv, "cycles", 200000);
    const bool trace  = arg(argc, argv, "trace", 0) != 0;

    std::mt19937 rng(static_cast<unsigned>(seed));
    std::uniform_real_distribution<double> coin(0.0, 1.0);

    auto top = std::make_unique<Vasync_fifo>(ctx.get());
    std::unique_ptr<VerilatedVcdC> tfp;
    if (trace) {
        tfp = std::make_unique<VerilatedVcdC>();
        top->trace(tfp.get(), 99);
        tfp->open("sim_build/waveform.vcd");
    }

    top->wclk = 0; top->rclk = 0;
    top->wrst_n = 0; top->rrst_n = 0;
    top->winc = 0; top->rinc = 0; top->wdata = 0;

    std::deque<int> model;
    long errors = 0, writes = 0, reads = 0;
    long blocked_writes = 0, blocked_reads = 0, full_seen = 0, empty_after_data = 0;
    double pw = 0.5, pr = 0.5;

    for (long t = 0; t < cycles && !ctx->gotFinish(); t++) {
        // Release the two resets at different times: the domains are independent.
        if (t == 37) top->wrst_n = 1;
        if (t == 53) top->rrst_n = 1;

        // Traffic phases: fill to FULL, drain to EMPTY, then mixed traffic.
        long phase = (t / 4000) % 3;
        if (phase == 0)      { pw = 0.9; pr = 0.1; }
        else if (phase == 1) { pw = 0.1; pr = 0.9; }
        else                 { pw = 0.5; pr = 0.5; }

        bool w_rise = (t % wper) == 0, w_fall = (t % wper) == wper / 2;
        bool r_rise = (t % rper) == 0, r_fall = (t % rper) == rper / 2;

        // Sample the pre-edge values: this is what the flops see on the edge.
        if (w_rise && top->wrst_n) {
            if (top->wfull) full_seen++;
            if (top->winc && !top->wfull) {
                if ((int)model.size() >= DEPTH) {
                    std::printf("[ERROR] t=%ld write accepted with %zu words stored (overflow)\n",
                                t, model.size());
                    errors++;
                }
                model.push_back(top->wdata);
                writes++;
            } else if (top->winc && top->wfull) {
                blocked_writes++;
            }
        }
        if (r_rise && top->rrst_n) {
            if (top->rempty && writes > 0) empty_after_data++;
            if (top->rinc && !top->rempty) {
                if (model.empty()) {
                    std::printf("[ERROR] t=%ld read accepted from an empty FIFO (underflow)\n", t);
                    errors++;
                } else {
                    int expected = model.front();
                    model.pop_front();
                    if ((int)top->rdata != expected) {
                        std::printf("[ERROR] t=%ld data mismatch: got 0x%02x, expected 0x%02x\n",
                                    t, (int)top->rdata, expected);
                        errors++;
                    }
                }
                reads++;
            } else if (top->rinc && top->rempty) {
                blocked_reads++;
            }
        }

        if (w_rise) top->wclk = 1;
        if (w_fall) top->wclk = 0;
        if (r_rise) top->rclk = 1;
        if (r_fall) top->rclk = 0;
        top->eval();
        if (tfp) tfp->dump(static_cast<uint64_t>(t));

        // Drive new inputs on the falling edge, away from the sampling edge.
        // winc/rinc ignore wfull/rempty on purpose to exercise the protection.
        if (w_fall) {
            top->winc  = coin(rng) < pw;
            top->wdata = rng() & 0xFF;
        }
        if (r_fall) top->rinc = coin(rng) < pr;
        top->eval();
    }

    top->final();
    if (tfp) tfp->close();

    bool coverage_ok = full_seen > 0 && empty_after_data > 0 &&
                       blocked_writes > 0 && blocked_reads > 0;
    std::printf("seed=%ld wper=%ld rper=%ld | writes=%ld reads=%ld | full=%ld "
                "empty=%ld blocked_w=%ld blocked_r=%ld | errors=%ld\n",
                seed, wper, rper, writes, reads, full_seen, empty_after_data,
                blocked_writes, blocked_reads, errors);
    if (errors == 0 && coverage_ok) { std::printf("PASS\n"); return 0; }
    std::printf(coverage_ok ? "FAIL: data/flag errors\n" : "FAIL: coverage goals not met\n");
    return 1;
}
