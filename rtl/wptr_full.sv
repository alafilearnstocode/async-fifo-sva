module wptr_full #(
    parameter ASIZE = 4
)(
    input  logic           wclk,
    input  logic           wrst_n,
    input  logic           winc,
    input  logic [ASIZE:0] wq2_rptr,
    output logic           wfull,
    output logic [ASIZE-1:0] waddr,
    output logic [ASIZE:0] wptr
);

    logic [ASIZE:0] wbin;
    logic [ASIZE:0] wbin_next;
    logic [ASIZE:0] wgray_next;
    logic           wfull_val;

    always_ff @(posedge wclk or negedge wrst_n) begin
        if (!wrst_n) begin
            wbin  <= '0;
            wptr  <= '0;
            wfull <= 1'b0;
        end else begin
            wbin  <= wbin_next;
            wptr  <= wgray_next;
            wfull <= wfull_val;
        end
    end

    assign waddr     = wbin[ASIZE-1:0];
    assign wbin_next  = wbin + {{(ASIZE){1'b0}}, (winc & ~wfull)};
    assign wgray_next = (wbin_next >> 1) ^ wbin_next;

    assign wfull_val = (wgray_next == {~wq2_rptr[ASIZE:ASIZE-1], wq2_rptr[ASIZE-2:0]});

endmodule

