module input_fsm(input clk, input rst, input ready, input packet_start, input packet_stop, 
    output logic is_data_available, output logic packet_complete, output logic read_enable);

    logic [1:0] state, next_state;

    parameter logic [1:0] IDLE = 2'b00;
    parameter logic [1:0] WAIT_FOR_ARBITER = 2'b01;
    parameter logic [1:0] TRANSMIT_PACKET = 2'b11;

    always_comb begin
        next_state = state;
        is_data_available = 1'b0;
        read_enable = 1'b0;
        packet_complete = 1'b0;
        case(state)
            IDLE: begin
                if (packet_start) begin
                    is_data_available = 1'b1; // this signal is used by arbiter to give chance
                    next_state = WAIT_FOR_ARBITER;
                end
            end

            WAIT_FOR_ARBITER: begin
                is_data_available = 1'b1;
                if (ready) begin
                    next_state = TRANSMIT_PACKET;
                end
            end

            TRANSMIT_PACKET: begin
                read_enable =  1'b1;
                if (packet_stop) begin
                    packet_complete = 1'b1;
                    next_state = IDLE;
                end
            end
        endcase
    end

    always_ff @ (posedge clk) begin
        if (rst) state <= 2'b00;
        else state <= next_state;
    end
endmodule
