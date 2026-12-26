`ifndef _UART_RESET_V_
`define _UART_RESET_V_

`timescale 1ns / 1ps

module uart_reset(input wire  i_clock_25mhz,
                  input wire  i_launch,
                  output wire o_reset);

  reg [3:0] reg_reset = 4'b0000;
   
  always @(posedge i_clock_25mhz)
    if (i_launch)
      reg_reset <= { reg_reset[2:0], 1'b1 };
    else
      reg_reset <= 4'b0000;
    
  assign o_reset = ~(&reg_reset) & i_launch;
              
endmodule

`endif /* _UART_RESET_V_ */
