module rptr_empty #(
    parameter ASIZE = 4
)(
    input  logic           rclk,
    input  logic           rrst_n,
    input  logic           rinc,
    input  logic [ASIZE:0] rq2_wptr,
    output logic           rempty,
    output logic [ASIZE-1:0] raddr,
    output logic [ASIZE:0] rptr
);

    logic [ASIZE:0] rbin;
    logic [ASIZE:0] rbin_next;
    logic [ASIZE:0] rgray_next;
    logic           rempty_val;

    always_ff @(posedge rclk or negedge rrst_n) begin
        if (!rrst_n) begin
            rbin   <= '0;
            rptr   <= '0;
            rempty <= 1'b1;
        end else begin
            rbin   <= rbin_next;
            rptr   <= rgray_next;
            rempty <= rempty_val;
        end
    end

    assign raddr      = rbin[ASIZE-1:0];
    assign rbin_next  = rbin + {{(ASIZE){1'b0}}, (rinc & ~rempty)};
    assign rgray_next = (rbin_next >> 1) ^ rbin_next;

    assign rempty_val = (rgray_next == rq2_wptr);

endmodule

