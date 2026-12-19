`ifndef _UART_STATUS_REG_V_
`define _UART_STATUS_REG_V_

module uart_status_reg(
    input wire         i_clock,
    input wire         i_aresetn, // TODO: change to sync reset
    input wire         i_clear_status,
    input wire [31:0]  i_q,
    output reg [31:0] o_status_data
);

    reg [31:0] next_status;

    always @(posedge i_clock or negedge i_aresetn) // TODO: cheange to sync reset
        if (~i_aresetn)
            o_status_data <= 32'h00;
        else if (i_clear_status)
            o_status_data <= 32'h00;
        else
            o_status_data <= i_q;
 
endmodule

`endif // _UART_STATUS_REG_V_
