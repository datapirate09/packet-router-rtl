module arbiter_fifo_handshake(
    input clk,
    input rst,
    input [3:0] packet_start,
    input [3:0] packet_stop,
    output logic [3:0] read_enable,
    output logic [1:0] mux_out
);

    logic [3:0] ready;
    logic [3:0] is_data_available;
    logic [3:0] packet_complete;

    genvar i;
    generate
        for (i = 0; i < 4; i++) begin : FSM_INST
            input_fsm ifsm (
                .clk(clk),
                .rst(rst),
                .ready(ready[i]),
                .packet_start(packet_start[i]),
                .packet_stop(packet_stop[i]),
                .is_data_available(is_data_available[i]),
                .packet_complete(packet_complete[i]),
                .read_enable(read_enable[i])
            );
        end
    endgenerate

    arbiter a (
        .clk(clk),
        .rst(rst),
        .start(is_data_available),
        .stop(packet_complete),
        .ready(ready),
        .mux_out(mux_out)
    );

endmodule