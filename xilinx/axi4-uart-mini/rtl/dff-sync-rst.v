`ifndef _DFF_SYNC_RST_V_
`define _DFF_SYNC_RST_V_

module dff_sync_rst #(
    parameter WIDTH = 1,
    parameter RESET = {WIDTH{1'b0}}
)(
    input  wire                 i_clock,
    input  wire                 i_reset,
    input  wire                 i_en,
    input  wire [(WIDTH - 1):0] i_d,
    output reg  [(WIDTH - 1):0] o_q
);

    always @(posedge i_clock)
        if (i_reset)
            o_q <= RESET;
        else if (i_en)
            o_q <= i_d;

endmodule

`endif // _DFF_SYNC_RST_V_
