`ifndef _UART_STATUS_REG_V_
`define _UART_STATUS_REG_V_

module uart_status_reg(
    input wire         i_clock,
    input wire         i_aresetn,
    input wire         i_clear_status,
                       
    input wire         i_rx_frame_error,
    input wire         i_rx_fifo_full,
    input wire         i_rx_fifo_empty,
    input wire         i_rx_fifo_overrun,
                       
    input wire         i_tx_fifo_full,
    input wire         i_tx_fifo_empty,
                       
    input wire         i_enable_intr,

    output wire [31:0] o_status_data
);

    reg [31:0] next_status;
    reg [31:0] reg_status;

    always @(*)
        next_status = reg_status | { 25'b0,
                                     i_enable_intr,
                                     i_rx_frame_error,
                                     i_rx_fifo_full,
                                     i_rx_fifo_empty,
                                     i_rx_fifo_overrun,
                                     i_tx_fifo_full,
                                     i_tx_fifo_empty };

    always @(posedge i_clock or negedge i_aresetn)
        if (~i_aresetn)
            reg_status <= 32'h00;
        else if (i_clear_status)
            reg_status <= 32'h00;
        else
            reg_status <= next_status;

    assign o_status_data = reg_status;
 
endmodule

`endif // _UART_STATUS_REG_V_
