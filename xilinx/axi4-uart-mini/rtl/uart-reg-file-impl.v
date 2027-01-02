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
`include "uart-reset.v"
`include "async-fifo-fwft.v"
`include "cdc-single.v"

module uart_reg_file_impl(
    input  wire        i_clock,
    input  wire        i_reset,
    input  wire [31:0] i_write_data,
    input  wire [ 3:0] i_write_addr,
    input  wire        i_write_enable,
    input  wire [ 3:0] i_read_addr,
    input  wire        i_read_enable,
    output wire [31:0] o_read_data,
    output wire        o_read_data_valid,
    output wire        o_read_data_error,

    output wire        o_uart_tx,
    input  wire        i_uart_rx,
    output wire        o_interrupt
);
    wire clock_25mhz;
    wire locked_25mhz;
    wire uart_sreset;

    uart_mmcm uart_mmcm0(
        .i_clock_50mhz ( i_clock      ),
        .o_clock_25mhz ( clock_25mhz  ),
        .o_clock_50mhz (              ),
        .o_locked      ( locked_25mhz )
    );

    uart_reset uart_reset0(
        .i_clock_25mhz ( clock_25mhz  ),
        .i_launch      ( locked_25mhz ),
        .o_reset       ( uart_sreset  )
    );

    wire fifo_tx_full;
    wire fifo_tx_wr_rst_busy;
    wire fifo_tx_wr_en;

    wire fifo_tx_empty;
    wire fifo_tx_rd_rst_busy;

    reg reg_wr_enable [1:0];
    wire [31:0] reg_data_out [1:0];

    always @(*) begin
        reg_wr_enable[0] = 1'b0;
        reg_wr_enable[1] = 1'b0;
        case (i_write_addr)
            4'h00: reg_wr_enable[0] = (i_write_enable) ? 1'b1 : 1'b0;
            4'h08: reg_wr_enable[1] = (i_write_enable & (~fifo_tx_full & ~fifo_tx_wr_rst_busy)) ? 1'b1 : 1'b0;
        endcase
    end

    wire reset_tx_fifo;
    wire reset_rx_fifo;
    wire enable_intr;

    uart_ctrl_reg ctrl_reg( 
        .i_clock         ( i_clock          ),
        .i_uart_clock    ( clock_25mhz      ),
        .i_reset         ( i_reset          ),
        .i_en            ( reg_wr_enable[0] ),
        .i_ctrl_data     ( i_write_data     ),
        .o_reset_tx_fifo ( reset_tx_fifo    ),
        .o_reset_rx_fifo ( reset_rx_fifo    ),
        .o_enable_intr   ( enable_intr      )
    );

    wire uart_tx_ready;
    wire uart_tx_data_valid;
    wire [7:0] uart_tx_data;

    wire fifo_tx_rd_en;

    assign fifo_tx_rd_en = uart_tx_ready & (~fifo_tx_empty & ~fifo_tx_rd_rst_busy);

    async_fifo_fwft #(.FIFO_DEPTH(16)) tx_fifo(
        .i_wr_clk       ( i_clock             ),
        .i_wr_en        ( reg_wr_enable[1]    ),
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

    assign uart_tx_data_valid = fifo_tx_rd_en;

    uart_tx uart_tx_0(
        .i_clk25MHz ( clock_25mhz        ),
        .i_reset    ( uart_sreset        ),
        .i_tx_data  ( uart_tx_data       ),
        .i_valid    ( uart_tx_data_valid ),
        .o_tx       ( o_uart_tx          ),
        .o_ready    ( uart_tx_ready      )
    );

    wire [31:0] status;
    wire [31:0] read_status;
    wire fifo_rx_empty;
    wire fifo_rx_rd_rst_busy;

    reg fifo_rx_rd_en;
    reg clear_status_reg;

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

        fifo_rx_rd_en = 1'b0;
        clear_status_reg = 1'b0;

        if (i_read_enable) begin
            case (i_read_addr)
                4'h04:
                    begin
                        reg_read_data = read_status;
                        clear_status_reg = 1'b1;
                    end
                4'h0C:
                    begin
                        reg_read_data = (~fifo_rx_empty & ~fifo_rx_rd_rst_busy) ? { 24'b0, rx_data_downstream } : 32'h00;
                        fifo_rx_rd_en = (~fifo_rx_empty & ~fifo_rx_rd_rst_busy) ? 1'b1 : 1'b0;
                    end
            endcase
        end
    end

    assign status = { 25'b0, enable_intr, uart_frame_error, fifo_rx_full, fifo_rx_empty, fifo_rx_overrun_error, fifo_tx_full, fifo_tx_empty };

    uart_status_reg reg_status(
        .i_clock           ( i_clock          ),
        .i_reset           ( i_reset          ),
        .i_clear_status    ( clear_status_reg ),
        .i_q               ( status           ),
        .o_status_data     ( read_status      )
    );

    assign fifo_rx_rw_en = (rx_uart_data_valid & (!fifo_rx_full & !fifo_rx_wr_rst_busy)) ? 1'b1 : 1'b0;
    assign fifo_rx_overrun_error = (rx_uart_data_valid & (fifo_rx_full | fifo_rx_wr_rst_busy)) ? 1'b1 : 1'b0;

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

        .i_rst          ( reset_rx_fifo       )
    );

    // Syncronize async i_uart_rx to 25 MHz clock
    wire uart_rx_sync;

    cdc_single cdc_rx_uart(
        .i_src_clock ( 1'b0         ),
        .i_src       ( i_uart_rx    ),
        .i_dst_clock ( clock_25mhz  ),
        .o_dst       ( uart_rx_sync )
    );

    uart_rx uart_rx_0(
        .i_clk25MHz ( clock_25mhz        ),
        .i_reset    ( uart_sreset        ),
        .i_rx       ( uart_rx_sync       ),
        .o_stop_err ( uart_frame_error   ),
        .o_valid    ( rx_uart_data_valid ),
        .o_rx_data  ( rx_data_upstream   )
    );

    wire fifo_rx_intr;
    wire fifo_tx_intr;

    reg fifo_rx_empty_delayed;
    reg fifo_tx_empty_delayed;

    always @(posedge i_clock)
        if (i_reset)
            fifo_rx_empty_delayed <= 1'b1;
        else
            fifo_rx_empty_delayed <= fifo_rx_empty;

    // falling edge
    assign fifo_rx_intr = ~fifo_rx_empty & fifo_rx_empty_delayed;

    always @(posedge clock_25mhz)
        if (i_reset)
            fifo_tx_empty_delayed <= 1'b1;
        else
            fifo_tx_empty_delayed <= fifo_tx_empty;

    // rising edge
    assign fifo_tx_intr = fifo_tx_empty & ~fifo_tx_empty_delayed;

    // module outputs
    assign o_read_data_valid = (fifo_rx_rd_en | clear_status_reg) ? 1'b1 : 1'b0;
    assign o_read_data = reg_read_data;
    assign o_read_data_error = (fifo_rx_empty & i_read_enable & (i_read_addr == 32'h0C));
    assign o_interrupt = (~i_reset & enable_intr & (fifo_rx_intr | fifo_tx_intr));

endmodule

`endif  // _UART_REG_FILE_IMPL_V_
