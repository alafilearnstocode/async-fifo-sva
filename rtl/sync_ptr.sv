module sync_ptr #(
    parameter ASIZE = 4
)(
    input  logic           clk,
    input  logic           rst_n,
    input  logic [ASIZE:0] din,
    output logic [ASIZE:0] dout
);

    logic [ASIZE:0] sync_stage1;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sync_stage1 <= '0;
            dout        <= '0;
        end else begin
            sync_stage1 <= din;
            dout        <= sync_stage1;
        end
    end
endmodule


