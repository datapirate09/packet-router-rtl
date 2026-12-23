
module packet_transmit_controller(
    input clk,
    input rst,
    input [17:0] write_entry [3:0],
    input [3:0] write_enable,
    output logic [17:0] output_data [3:0],
    output logic [3:0] out_valid
);
    
    logic [3:0] is_read_valid [3:0];
    logic [3:0] read_enable, fifo_full, fifo_empty;
    logic [3:0] packet_start, packet_stop;

    logic [17:0] read_data [3:0];
    logic [3:0] packet_dest_addr [3:0];

    logic [3:0] is_data_available [3:0];
    logic [3:0] packet_complete [3:0];

    logic [3:0] ready [3:0];
    logic [1:0] mux_out [3:0];

    genvar i;

    generate
        for (i = 0; i < 4; i++) begin : gen_fifos
            packet_fifo pf (
                .clk(clk),
                .rst(rst),
                .write_entry(write_entry[i]),
                .write_enable(write_enable[i]),
                .read_enable(read_enable[i]),
                .read_data(read_data[i]),
                .fifo_full(fifo_full[i]),
                .fifo_empty(fifo_empty[i]),
                .packet_start(packet_start[i]),
                .packet_stop(packet_stop[i]),
                .packet_dest_addr(packet_dest_addr[i])
            );
        end
    endgenerate

    generate
        for (i = 0; i < 4; i++) begin : gen_input_fsms
            input_fsm ifsm (
                .clk(clk),
                .rst(rst),
                .ready({
                    ready[3][i],
                    ready[2][i],
                    ready[1][i],
                    ready[0][i]
                }),
                .packet_start(packet_start[i]),
                .packet_stop(packet_stop[i]),
                .packet_dest_addr(packet_dest_addr[i]),
                .is_data_available(is_data_available[i]),
                .packet_complete(packet_complete[i]),
                .read_enable(read_enable[i]),
                .is_read_valid(is_read_valid[i])
            );
        end
    endgenerate

    generate
        for (i = 0; i < 4; i++) begin : gen_arbiters
            arbiter arb (
                .clk(clk),
                .rst(rst),
                .start({
                    is_data_available[3][i],
                    is_data_available[2][i],
                    is_data_available[1][i],
                    is_data_available[0][i]
                }),
                .stop({
                    packet_complete[3][i],
                    packet_complete[2][i],
                    packet_complete[1][i],
                    packet_complete[0][i]
                }),
                .is_read_valid({
                    is_read_valid[3][i],
                    is_read_valid[2][i],
                    is_read_valid[1][i],
                    is_read_valid[0][i]
                }),
                .ready(ready[i]),
                .mux_out(mux_out[i]),
                .out_valid(out_valid[i])
            );
        end
    endgenerate

    generate
        for (i = 0; i < 4; i++) begin : gen_output_muxes
            arbiter_out_mux out_mux (
                .clk(clk),
                .rst(rst),
                .mux_sel(mux_out[i]),
                .in(read_data),
                .read_out(output_data[i])
            );
        end
    endgenerate

endmodule
