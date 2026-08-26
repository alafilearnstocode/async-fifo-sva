module async_fifo #(
    parameter DSIZE = 8,
    parameter ASIZE = 4
)(
    input  logic             wclk, wrst_n,
    input  logic             winc,
    input  logic [DSIZE-1:0] wdata,
    output logic             wfull,

    input  logic             rclk, rrst_n,
    input  logic             rinc,
    output logic [DSIZE-1:0] rdata,
    output logic             rempty
);

    logic [ASIZE-1:0] waddr, raddr;
    logic [ASIZE:0]   wptr, rptr, wq2_rptr, rq2_wptr;


    sync_ptr #(ASIZE) sync_r2w (
        .clk(wclk), .rst_n(wrst_n), .din(rptr), .dout(wq2_rptr)
    );

    sync_ptr #(ASIZE) sync_w2r (
        .clk(rclk), .rst_n(rrst_n), .din(wptr), .dout(rq2_wptr)
    );


    fifo_mem #(DSIZE, ASIZE) fifomem (
        .wclk(wclk), .wclken(winc), .wfull(wfull),
        .waddr(waddr), .wdata(wdata),
        .raddr(raddr), .rdata(rdata)
    );

    rptr_empty #(ASIZE) rptr_empty_inst (
        .rclk(rclk), .rrst_n(rrst_n), .rinc(rinc),
        .rq2_wptr(rq2_wptr), .rempty(rempty),
        .raddr(raddr), .rptr(rptr)
    );

    wptr_full #(ASIZE) wptr_full_inst (
        .wclk(wclk), .wrst_n(wrst_n), .winc(winc),
        .wq2_rptr(wq2_rptr), .wfull(wfull),
        .waddr(waddr), .wptr(wptr)
    );
endmodule

