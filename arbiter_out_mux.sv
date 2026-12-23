module arbiter_out_mux(
    input clk,
    input rst,
    input [1:0] mux_sel,
    input [17:0] in [3:0],
    output logic [17:0] read_out
);

    always_comb begin
        read_out = 18'd0;
        case (mux_sel)
            2'b00: read_out = in[0];
            2'b01: read_out = in[1];
            2'b10: read_out = in[2];
            2'b11: read_out = in[3];
            default: read_out = 18'd0;
        endcase
    end

endmodule