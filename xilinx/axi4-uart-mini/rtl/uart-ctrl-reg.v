`ifndef _UART_CONTROL_REG_V_
`define _UART_CONTROL_REG_V_

module uart_ctrl_reg(
    input wire        i_clock,
    input wire        i_reset,
    input wire        i_en,
    input wire [31:0] i_ctrl_data,
    output wire       o_reset_tx_fifo,
    output wire       o_reset_rx_fifo,
    output wire       o_enable_intr
);
    reg q;

    always @(posedge i_clock)
        if (i_reset)
            q <= 1'b1; // enable inrrupts on power reset
        else if (i_en)
            q <= i_ctrl_data[0];

    assign o_enable_intr = q;
    assign o_reset_tx_fifo = i_ctrl_data[1] & i_en;
    // TODO: rx_fifo reset signal shuld be synced to 25 Mhz  
    assign o_reset_rx_fifo = i_ctrl_data[2] & i_en;

endmodule

`endif
