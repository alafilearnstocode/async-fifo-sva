module async_fifo_sva (
    input logic wclk, wrst_n, winc, wfull,
    input logic rclk, rrst_n, rinc, rempty
);

   
    /* verilator lint_off SYNCASYNCNET */
    property p_no_write_on_full;
        @(posedge wclk) disable iff (!wrst_n)
        wfull && winc |=> wfull;
    endproperty
    assert_no_write_on_full: assert property (p_no_write_on_full)
        else $error("[SVA ERROR] Write attempted while FIFO is FULL!");

  
    property p_no_read_on_empty;
        @(posedge rclk) disable iff (!rrst_n)
        rempty && rinc |=> rempty;
    endproperty
    assert_no_read_on_empty: assert property (p_no_read_on_empty)
        else $error("[SVA ERROR] Read attempted while FIFO is EMPTY!");
    /* verilator lint_on SYNCASYNCNET */

endmodule



bind async_fifo async_fifo_sva sva_inst (
    .wclk(wclk), .wrst_n(wrst_n), .winc(winc), .wfull(wfull),
    .rclk(rclk), .rrst_n(rrst_n), .rinc(rinc), .rempty(rempty)
);

