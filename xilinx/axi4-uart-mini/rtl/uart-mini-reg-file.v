`ifndef _UART_MINI_REG_FILE_V_
`define _UART_MINI_REG_FILE_V_

`timescale 1ns / 1ps

`include "axi4-lite-slave/s-axi4l-wr-channel.v"
`include "axi4-lite-slave/s-axi4l-rd-channel.v"
`include "reset-sync.v"
`include "dff-sync-rst.v"
`include "uart-reg-file-impl.v"

module uart_mini_reg_file
(
    input  wire        i_axi_clock,
    input  wire        i_axi_aresetn,
    // write address channel
    input  wire [3:0]  i_axi_awaddr,
    input  wire [2:0]  i_axi_awprot,
    input  wire        i_axi_awaddr_valid,
    output wire        o_axi_awaddr_ready,
    // write data channel
    input  wire [31:0] i_axi_wdata,
    input  wire [ 3:0] i_axi_wstrb,
    input  wire        i_axi_wdata_valid,
    output wire        o_axi_wdata_ready,
    // write response channel	
    output wire [1:0]  o_axi_bresp,
    output wire        o_axi_bvalid,
    input  wire        i_axi_bready,
    // read address channel
    input  wire [3:0]  i_axi_araddr,
    input  wire [3:0]  i_axi_arcache,
    input  wire [2:0]  i_axi_arprot,
    input  wire        i_axi_araddr_valid,
    output wire        o_axi_araddr_ready,
    // read data channel
    output wire [31:0] o_axi_rdata,
    output wire [ 1:0] o_axi_rresp,
    output wire        o_axi_rdata_valid,
    input  wire        i_axi_rdata_ready,

    output wire        o_uart_tx,
    input  wire        i_uart_rx,
    output wire        o_interrupt
);

    wire [31:0] write_data;
    wire [ 3:0] write_addr;
    wire        write_data_valid;

    s_axi4l_wr_channel slave_write_channel(
        .i_axi_clock        ( i_axi_clock        ),
        .i_axi_aresetn      ( i_axi_aresetn      ),
        .i_axi_awaddr       ( i_axi_awaddr       ),
        .i_axi_awprot       ( i_axi_awprot       ),
        .i_axi_awaddr_valid ( i_axi_awaddr_valid ),
        .o_axi_awaddr_ready ( o_axi_awaddr_ready ),
        .i_axi_wdata        ( i_axi_wdata        ),
        .i_axi_wstrb        ( i_axi_wstrb        ),
        .i_axi_wdata_valid  ( i_axi_wdata_valid  ),
        .o_axi_wdata_ready  ( o_axi_wdata_ready  ),
        .o_axi_bresp        ( o_axi_bresp        ),
        .o_axi_bvalid       ( o_axi_bvalid       ),
        .i_axi_bready       ( i_axi_bready       ),

        .o_waddr            ( write_addr         ),
        .o_wdata            ( write_data         ),
        .o_wvalid           ( write_data_valid   )
    );

    wire [ 3:0] read_addr;
    wire        read_addr_valid;
    wire [31:0] read_data;
    wire        read_data_valid;
    wire        read_data_error;

    wire [31:0] write_data_sr;
    wire [ 3:0] write_addr_sr;
    wire        write_data_valid_sr;
    wire [ 3:0] read_addr_sr;
    wire        read_addr_valid_sr;
    wire [31:0] read_data_sr;
    wire        read_data_valid_sr;
    wire        read_data_error_sr;

    s_axi4l_rd_channel slave_read_channel(
        .i_axi_clock        ( i_axi_clock        ),
        .i_axi_aresetn      ( i_axi_aresetn      ),
        .i_axi_araddr       ( i_axi_araddr       ),
        .i_axi_arcache      ( i_axi_arcache      ),
        .i_axi_arprot       ( i_axi_arprot       ),
        .i_axi_araddr_valid ( i_axi_araddr_valid ),
        .o_axi_araddr_ready ( o_axi_araddr_ready ),
        .o_axi_rdata        ( o_axi_rdata        ),
        .o_axi_rresp        ( o_axi_rresp        ),
        .o_axi_rdata_valid  ( o_axi_rdata_valid  ),
        .i_axi_rdata_ready  ( i_axi_rdata_ready  ),

        .o_raddr            ( read_addr          ),
        .o_raddr_valid      ( read_addr_valid    ),
        .i_rdata            ( read_data_sr       ),
        .i_rdata_valid      ( read_data_valid_sr ),
        .i_rdata_error      ( read_data_error_sr )
    );

    wire sync_reset;

    reset_sync reset_sync0(
        .i_clock           ( i_axi_clock   ),
        .i_aresetn         ( i_axi_aresetn ),
        .o_reset           ( sync_reset    )
    );

    dff_sync_rst #(.WIDTH(32)) dff0(.i_clock(i_axi_clock), .i_reset(sync_reset), .i_en(1'b1), .i_d(write_data), .o_q(write_data_sr));
    dff_sync_rst #(.WIDTH(32)) dff1(.i_clock(i_axi_clock), .i_reset(sync_reset), .i_en(1'b1), .i_d(read_data),  .o_q(read_data_sr));

    dff_sync_rst #(.WIDTH(4))  dff2(.i_clock(i_axi_clock), .i_reset(sync_reset), .i_en(1'b1), .i_d(write_addr), .o_q(write_addr_sr));
    dff_sync_rst #(.WIDTH(4))  dff3(.i_clock(i_axi_clock), .i_reset(sync_reset), .i_en(1'b1), .i_d(read_addr),  .o_q(read_addr_sr));

    dff_sync_rst dff4(.i_clock(i_axi_clock), .i_reset(sync_reset), .i_en(1'b1), .i_d(write_data_valid), .o_q(write_data_valid_sr));
    dff_sync_rst dff5(.i_clock(i_axi_clock), .i_reset(sync_reset), .i_en(1'b1), .i_d(read_addr_valid),  .o_q(read_addr_valid_sr));
    dff_sync_rst dff6(.i_clock(i_axi_clock), .i_reset(sync_reset), .i_en(1'b1), .i_d(read_data_valid),  .o_q(read_data_valid_sr));
    dff_sync_rst dff7(.i_clock(i_axi_clock), .i_reset(sync_reset), .i_en(1'b1), .i_d(read_data_error),  .o_q(read_data_error_sr));

    uart_reg_file_impl uart_reg_file_impl0(
        .i_clock           ( i_axi_clock         ),
        .i_reset           ( sync_reset          ),
        .i_write_data      ( write_data_sr       ),
        .i_write_addr      ( write_addr_sr       ),
        .i_write_enable    ( write_data_valid_sr ),
        .i_read_addr       ( read_addr_sr        ),
        .i_read_enable     ( read_addr_valid_sr  ),
        .o_read_data       ( read_data           ),
        .o_read_data_valid ( read_data_valid     ),
        .o_read_data_error ( read_data_error     ),

        .o_uart_tx         ( o_uart_tx           ),
        .i_uart_rx         ( i_uart_rx           ),
        .o_interrupt       ( o_interrupt         )
    );

endmodule

`endif //  _UART_MINI_REG_FILE_V_
