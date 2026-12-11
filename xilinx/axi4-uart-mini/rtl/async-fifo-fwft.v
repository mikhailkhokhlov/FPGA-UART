`ifndef _ASYNC_FIFO_FWFT_V_
`define _ASYNC_FIFO_FWFT_V_

`timescale 1ns / 1ps

module async_fifo_fwft #(
    parameter integer FIFO_DEPTH = 1024
)(
    // Write interface
    input  wire       i_wr_clk,
    input  wire       i_wr_en,
    input  wire [7:0] i_din,
    output wire       o_full,
    output wire       o_wr_rst_busy,

    // Read interface
    input  wire       i_rd_clk,
    input  wire       i_rd_en,
    output wire [7:0] o_dout,
    output wire       o_empty,
    output wire       o_rd_rst_busy,

    // Common reset (active HIGH)
    input  wire       i_rst
);

    xpm_fifo_async #(
        .CDC_SYNC_STAGES    (2),
        .DOUT_RESET_VALUE   ("0"),
        .ECC_MODE           ("no_ecc"),
        .FIFO_MEMORY_TYPE   ("block"),
        .FIFO_READ_LATENCY  (0),
        .FIFO_WRITE_DEPTH   (FIFO_DEPTH),
        .FULL_RESET_VALUE   (0),
        .PROG_EMPTY_THRESH  (10),
        .PROG_FULL_THRESH   (10),
        .RD_DATA_COUNT_WIDTH($clog2(FIFO_DEPTH) + 1),
        .READ_DATA_WIDTH    (8),
        .READ_MODE          ("fwft"),
        .RELATED_CLOCKS     (0),
        .SIM_ASSERT_CHK     (1),
        .USE_ADV_FEATURES   ("0000"),
        .WAKEUP_TIME        (0),
        .WRITE_DATA_WIDTH   (8),
        .WR_DATA_COUNT_WIDTH($clog2(FIFO_DEPTH) + 1)
    ) fifo_inst (

        // Reset and clocks
        .rst            (i_rst),
        .wr_clk         (i_wr_clk),
        .rd_clk         (i_rd_clk),

        // Write interface
        .din            (i_din),
        .wr_en          (i_wr_en),
        .full           (o_full),
        .wr_rst_busy    (o_wr_rst_busy),

        // Read interface
        .dout           (o_dout),
        .rd_en          (i_rd_en),
        .empty          (o_empty),
        .rd_rst_busy    (o_rd_rst_busy),

        // Unused status outputs
        .almost_empty   (),
        .almost_full    (),
        .data_valid     (),
        .dbiterr        (),
        .overflow       (),
        .prog_empty     (),
        .prog_full      (),
        .rd_data_count  (),
        .sbiterr        (),
        .underflow      (),
        .wr_ack         (),
        .wr_data_count  (),

        // Unused control inputs
        .injectdbiterr  (1'b0),
        .injectsbiterr  (1'b0),
        .sleep          (1'b0)
    );

endmodule

`endif // _ASYNC_FIFO_FWFT_V_
