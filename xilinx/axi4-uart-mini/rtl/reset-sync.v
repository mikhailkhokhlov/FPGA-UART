`ifndef _RESET_SYNC_V_
`define _RESET_SYNC_V_

module reset_sync (
    input  wire i_clock,
    input  wire i_aresetn,
    output wire o_reset
);

    (* ASYNC_REG = "TRUE" *)
    reg [3:0] reg_sync;

    always @(posedge i_clock or negedge i_aresetn) begin
        if (!i_aresetn)
            reg_sync <= 4'b0000;
        else
            reg_sync <= { reg_sync[2:0], 1'b1 };
    end

    assign o_reset = ~(reg_sync[3]);

endmodule

`endif //  _RESET_SYNC_V_
