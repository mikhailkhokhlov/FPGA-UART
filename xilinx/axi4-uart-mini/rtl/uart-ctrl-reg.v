`ifndef _UART_CONTROL_REG_V_
`define _UART_CONTROL_REG_V_

module uart_ctrl_reg(
    input wire        i_clock,
    input wire        i_uart_clock,
    input wire        i_reset,
    input wire        i_en,
    input wire [31:0] i_ctrl_data,
    output wire       o_reset_tx_fifo,
    output wire       o_reset_rx_fifo,
    output wire       o_enable_intr
);
    reg       reg_en_intr;
    reg       reg_rx_fifo_rst;
    reg [2:0] reg_rst_uart;

    wire rst_rx_fifo;
    wire rst_tx_fifo;

    assign rst_tx_fifo = (i_en & i_ctrl_data[1]);
    assign rst_rx_fifo = (i_en & i_ctrl_data[2]);

    always @(posedge i_clock)
        if (i_reset)
	    begin
                reg_en_intr     <= 1'b1; // enable interrupts on power reset
                reg_rx_fifo_rst <= 1'b0;
	    end
        else if (i_en)
            begin
                reg_en_intr     <= i_ctrl_data[0];
                reg_rx_fifo_rst <= reg_rx_fifo_rst ^ rst_rx_fifo;
            end

    always @(posedge i_uart_clock)
        if (i_reset)
            reg_rst_uart <= 3'b000;
        else
            reg_rst_uart <= { reg_rst_uart[1:0], reg_rx_fifo_rst };


    assign o_enable_intr = reg_en_intr;
    assign o_reset_tx_fifo = rst_tx_fifo;
    // rx fifo reset signal synced to uart clock
    assign o_reset_rx_fifo = (reg_rst_uart[2] ^ reg_rst_uart[1]);

endmodule

`endif /* _UART_CONTROL_REG_V_ */
