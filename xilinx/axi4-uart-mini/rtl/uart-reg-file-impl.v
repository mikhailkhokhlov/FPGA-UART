`ifndef _UART_REG_FILE_IMPL_V_
`define _UART_REG_FILE_IMPL_V_

`default_nettype none

`timescale 1ns / 1ps

`include "../../../lib/uart_tx.v"
`include "../../../lib/uart_rx.v"
`include "axi4-lite-slave/dff-async-rst-n.v"
`include "uart-ctrl-reg.v"
`include "uart-status-reg.v"
`include "uart-mmcm-25mhz.v"
`include "async-fifo-fwft.v"

module uart_reg_file_impl(
    input  wire        i_clock,
    input  wire        i_aresetn,
    input  wire [31:0] i_write_data,
    input  wire [ 3:0] i_write_addr,
    input  wire        i_write_enable,
    input  wire [ 3:0] i_read_addr,
    input  wire        i_read_enable,
    output wire [31:0] o_read_data,

    output wire        o_uart_tx,
    input  wire        i_uart_rx,
    output wire        o_interrupt
);
    wire clock_25mhz;

    uart_mmcm uart_mmcm0(
        .i_clock_50mhz ( i_clock     ),
        .o_clock_25mhz ( clock_25mhz ),
        .o_clock_50mhz (             ),
        .o_locked      (             )
    );

    wire reset_tx_fifo;
    wire reset_rx_fifo;
    wire enable_intr;

    wire ctrl_reg_en = (i_write_enable & i_write_addr == 4'h00);

    uart_ctrl_reg ctrl_reg( 
        .i_clock         ( i_clock       ),
        .i_aresetn       ( i_aresetn     ),
        .i_en            ( ctrl_reg_en   ),
        .i_ctrl_data     ( i_write_data  ),
        .o_reset_tx_fifo ( reset_tx_fifo ),
        .o_reset_rx_fifo ( reset_rx_fifo ),
        .o_enable_intr   ( enable_intr   )
    );

    wire tx_wr_en;

    assign tx_wr_en = (i_write_enable & i_write_addr == 4'h08);

    wire fifo_tx_full;
    wire fifo_tx_wr_rst_busy;
    wire fifo_tx_wr_en;
   
    assign fifo_tx_wr_en = tx_wr_en & (~fifo_tx_full & ~fifo_tx_wr_rst_busy);

    wire fifo_tx_empty;
    wire fifo_tx_rd_rst_busy;
    wire uart_tx_ready;
    wire uart_tx_data_valid;
    wire [7:0] uart_tx_data;
    wire fifo_tx_rd_en;
   
    assign fifo_tx_rd_en = uart_tx_ready & (~fifo_tx_empty & ~fifo_tx_rd_rst_busy);

    async_fifo_fwft #(.FIFO_DEPTH(16)) tx_fifo(
        .i_wr_clk       ( i_clock             ),
        .i_wr_en        ( fifo_tx_wr_en       ),
        .i_din          ( i_write_data[7:0]   ),
        .o_full         ( fifo_tx_full        ),
        .o_wr_rst_busy  ( fifo_tx_wr_rst_busy ),

        .i_rd_clk       ( clock_25mhz         ),
        .i_rd_en        ( fifo_tx_rd_en       ),
        .o_dout         ( uart_tx_data        ),
        .o_empty        ( fifo_tx_empty       ),
        .o_rd_rst_busy  ( fifo_tx_rd_rst_busy ),
        .i_rst          ( reset_tx_fifo       )
    );

    assign uart_tx_data_valid = fifo_tx_rd_en; //TODO: check it

    uart_tx uart_tx_0(
        .i_clk25MHz ( clock_25mhz        ),
        .i_reset    ( ~i_aresetn         ), // TODO: use uart_mmcm0 locked for reset uart
        .i_tx_data  ( uart_tx_data       ),
        .i_valid    ( uart_tx_data_valid ),
        .o_tx       ( o_uart_tx          ),
        .o_ready    ( uart_tx_ready      )
    );

    wire status;
    wire fifo_rx_empty;
    wire fifo_rx_rd_rst_busy;
    wire fifo_rx_rd_en;
    reg read_rx_fifo;
    reg read_status_reg;

    wire fifo_rx_rw_en;
    wire fifo_rx_full;
    wire fifo_rx_wr_rst_busy;
    wire fifo_rx_overrun_error;
 
    wire uart_frame_error;
    wire rx_uart_data_valid;
    wire [7:0] rx_data_upstream;
    wire [7:0] rx_data_downstream;

    reg [31:0] reg_read_data;

    always @(*) begin
        reg_read_data = 32'b0;
	read_rx_fifo = 1'b0;
        read_status_reg = 1'b0;

        if (i_read_enable) begin
            case (i_read_addr)
                4'h04:
                    begin
                        reg_read_data = status;
                        read_status_reg = 1'b1;
                    end
                4'h0C:
                    begin
                        reg_read_data = {24'b0, rx_data_downstream};
                        read_rx_fifo = 1'b1;
                    end
            endcase
        end
    end

    assign o_read_data = reg_read_data;

    uart_status_reg reg_status(
        .i_clock           ( i_clock                 ),
        .i_aresetn         ( i_aresetn               ),
        .i_clear_status    ( read_status_reg         ),
        .i_rx_frame_error  ( uart_frame_error        ),
        .i_rx_fifo_full    ( fifo_rx_full            ), // TODO: CDC, sync it
        .i_rx_fifo_empty   ( fifo_rx_empty           ),
        .i_rx_fifo_overrun ( fifo_rx_overrun_error   ), // TODO: CDC, sync it
        .i_tx_fifo_full    ( fifo_tx_full            ),
        .i_tx_fifo_empty   ( fifo_tx_empty           ), // TODO: CDC, sync it
        .i_enable_intr     ( enable_intr             ),
        .o_status_data     ( status                  )
    );

    assign fifo_rx_rw_en = rx_uart_data_valid & (!fifo_rx_full & !fifo_rx_wr_rst_busy);
    assign fifo_rx_overrun_error = rx_uart_data_valid & (fifo_rx_full | fifo_rx_wr_rst_busy);

    assign fifo_rx_rd_en = read_rx_fifo & (~fifo_rx_empty & ~fifo_rx_rd_rst_busy);
    // TODO: in case of true (read_rx_fifo & fifo_rx_empty) we have to return
    // bus error BRESP=SLVERR. Need to modify axi4 lite module

    async_fifo_fwft #(.FIFO_DEPTH(16)) rx_fifo(
        .i_wr_clk       ( clock_25mhz         ),
        .i_wr_en        ( fifo_rx_rw_en       ),
        .i_din          ( rx_data_upstream    ),
        .o_full         ( fifo_rx_full        ),
        .o_wr_rst_busy  ( fifo_rx_wr_rst_busy ),

        .i_rd_clk       ( i_clock             ),
        .i_rd_en        ( fifo_rx_rd_en       ),
        .o_dout         ( rx_data_downstream  ),
        .o_empty        ( fifo_rx_empty       ),
        .o_rd_rst_busy  ( fifo_rx_rd_rst_busy ),
        .i_rst          ( reset_rx_fifo       )  //TODO: CDC: sync it!
    );

    uart_rx uart_rx_0(
        .i_clk25MHz ( clock_25mhz        ),
        .i_reset    ( ~i_aresetn         ), // TODO: use uart_mmcm0 locked for reset uart
        .i_rx       ( i_uart_rx          ),
        .o_stop_err ( uart_frame_error   ),
        .o_valid    ( rx_uart_data_valid ),
        .o_rx_data  ( rx_data_upstream   )
    );

    // TODO:
    assign o_interrupt = 1'b0;

endmodule

`endif  // _UART_REG_FILE_IMPL_V_

