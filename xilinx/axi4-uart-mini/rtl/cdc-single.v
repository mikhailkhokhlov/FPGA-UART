`ifndef _CDC_SINGLE_V_
`define _CDC_SINGLE_V_

module cdc_single(
    input wire  i_src_clock,
    input wire  i_src,
    input wire  i_dst_clock,
    output wire o_dst
);
    xpm_cdc_single #(
        .DEST_SYNC_FF   (2),
        .INIT_SYNC_FF   (1),
        .SIM_ASSERT_CHK (1),
        .SRC_INPUT_REG  (0)
    ) uart_rx_sync_inst (
        .src_clk  ( i_src_clock ),
        .src_in   ( i_src       ),
        .dest_clk ( i_dst_clock ),
        .dest_out ( o_dst       )
    );

endmodule

`endif /* _CDC_SINGLE_V_ */
