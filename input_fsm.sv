module input_fsm(input clk, input rst, input [3:0] ready,
    input packet_start, input packet_stop, input [3:0] packet_dest_addr, 
    output logic [3:0] is_data_available,
    output logic [3:0] packet_complete,
    output logic read_enable, output logic [3:0] is_read_valid);

    logic [1:0] state, next_state;
    logic [3:0] cur_dest;

    parameter logic [1:0] IDLE = 2'b00;
    parameter logic [1:0] WAIT_FOR_ARBITER = 2'b01;
    parameter logic [1:0] TRANSMIT_PACKET = 2'b11;

    always_comb begin
        next_state = state;
        is_data_available = 4'b0000;
        read_enable = 1'b0;
        packet_complete = 4'b0000;
        is_read_valid = 4'b0000;

        case(state)
            IDLE: begin
                if (packet_start) begin
                    is_data_available = packet_dest_addr;
                    next_state = WAIT_FOR_ARBITER;
                end
            end

            WAIT_FOR_ARBITER: begin
                is_data_available = cur_dest;

                if (ready & cur_dest)
                    next_state = TRANSMIT_PACKET;
            end

            TRANSMIT_PACKET: begin
                read_enable = 1'b1;
                is_read_valid = cur_dest;
                if (packet_stop) begin
                    packet_complete = cur_dest;
                    next_state = IDLE;
                end
            end
        endcase
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            cur_dest <= 4'b0000;
        end
        else begin
            state <= next_state;

            if (state == IDLE && packet_start)
                cur_dest <= packet_dest_addr;
        end
    end

endmodule