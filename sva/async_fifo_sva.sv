// Concurrent assertions for async_fifo, bound into the top level.
// Each property is checked in the clock domain that owns the signals.
module async_fifo_sva #(
    parameter ASIZE = 4
)(
    input logic           wclk, wrst_n, winc, wfull,
    input logic           rclk, rrst_n, rinc, rempty,
    input logic [ASIZE:0] wptr, rptr
);

    // disable iff on the async resets is intended in assertions
    /* verilator lint_off SYNCASYNCNET */

    // ---------------- write domain ----------------
    // Overflow protection: while full, the write pointer must not advance.
    a_no_wptr_adv_when_full: assert property (
        @(posedge wclk) disable iff (!wrst_n)
        wfull |=> $stable(wptr)
    ) else $error("[SVA] write pointer advanced while FIFO was FULL (overflow)");

    // The write pointer only moves on an accepted write.
    a_wptr_moves_only_on_write: assert property (
        @(posedge wclk) disable iff (!wrst_n)
        !(winc && !wfull) |=> $stable(wptr)
    ) else $error("[SVA] write pointer moved without an accepted write");

    // CDC safety: the Gray-coded pointer changes by exactly one bit per step.
    a_wptr_gray_onehot: assert property (
        @(posedge wclk) disable iff (!wrst_n)
        (wptr != $past(wptr)) |-> $onehot(wptr ^ $past(wptr))
    ) else $error("[SVA] write pointer changed more than one bit (not Gray)");

    // ---------------- read domain ----------------
    // Underflow protection: while empty, the read pointer must not advance.
    a_no_rptr_adv_when_empty: assert property (
        @(posedge rclk) disable iff (!rrst_n)
        rempty |=> $stable(rptr)
    ) else $error("[SVA] read pointer advanced while FIFO was EMPTY (underflow)");

    a_rptr_moves_only_on_read: assert property (
        @(posedge rclk) disable iff (!rrst_n)
        !(rinc && !rempty) |=> $stable(rptr)
    ) else $error("[SVA] read pointer moved without an accepted read");

    a_rptr_gray_onehot: assert property (
        @(posedge rclk) disable iff (!rrst_n)
        (rptr != $past(rptr)) |-> $onehot(rptr ^ $past(rptr))
    ) else $error("[SVA] read pointer changed more than one bit (not Gray)");

    /* verilator lint_on SYNCASYNCNET */
endmodule

bind async_fifo async_fifo_sva #(.ASIZE(ASIZE)) sva_inst (
    .wclk(wclk), .wrst_n(wrst_n), .winc(winc), .wfull(wfull),
    .rclk(rclk), .rrst_n(rrst_n), .rinc(rinc), .rempty(rempty),
    .wptr(wptr), .rptr(rptr)
);
