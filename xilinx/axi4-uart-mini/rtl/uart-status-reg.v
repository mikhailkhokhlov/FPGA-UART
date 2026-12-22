`ifndef _UART_STATUS_REG_V_
`define _UART_STATUS_REG_V_

module uart_status_reg(
    input  wire        i_clock,
    input  wire        i_aresetn, // TODO: change to sync reset
    input  wire        i_clear_status,
    input  wire [31:0] i_q,
    output wire [31:0] o_status_data
);
    // overrun_error and frame_error flags deassert only with clear status
    localparam [31:0] errors_mask = 32'b00000000_00000000_00000000_00100100;

    reg [31:0] reg_status;
    reg [31:0] next_status;

    always @(*)
        next_status = (reg_status & errors_mask) | i_q;

    always @(posedge i_clock or negedge i_aresetn) // TODO: cheange to sync reset
        if (~i_aresetn)
            reg_status <= 32'h00;
        else if (i_clear_status)
            reg_status <= 32'h00;
        else
            reg_status <= next_status;
 
    assign o_status_data = reg_status;

endmodule

`endif // _UART_STATUS_REG_V_
