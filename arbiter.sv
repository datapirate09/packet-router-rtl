
module arbiter(input clk, input rst, input [3:0] start, input [3:0] stop, input [3:0] is_read_valid, 
    output logic [3:0] ready, output logic [1:0] mux_out, output logic out_valid);

    logic [1:0] cur_input;
    logic output_busy;

    parameter logic [1:0] input_0 = 2'b00;
    parameter logic [1:0] input_1 = 2'b01;
    parameter logic [1:0] input_2 = 2'b10;
    parameter logic [1:0] input_3 = 2'b11;

    always_ff @(posedge clk) begin
        if (rst) begin
            ready <= 4'd0;
            mux_out <= 2'd0;
            cur_input <= 2'd0;
            output_busy <= 1'b0;
            out_valid <= 1'b0;
        end
        else begin
            case (cur_input)
                input_0: begin
                    if (start[0] && !output_busy) begin
                        ready <= 4'b0001;
                        output_busy <= 1'b1;
                        mux_out <= 2'd0;
                        out_valid <= 1'b0;
                    end
                    else if (!start[0] && !output_busy) begin
                        out_valid <= 1'b0;
                        cur_input <= input_1;
                    end
                    else if (stop[0] && output_busy) begin
                        ready <= 4'd0;
                        output_busy <= 1'b0;
                        out_valid <= is_read_valid[0];
                        cur_input <= input_1;
                    end
                    else if (output_busy) begin
                        out_valid <= is_read_valid[0];
                    end
                end

                input_1: begin
                    if (start[1] && !output_busy) begin
                        ready <= 4'b0010;
                        output_busy <= 1'b1;
                        mux_out <= 2'd1;
                        out_valid <= 1'b0;
                    end
                    else if (!start[1] && !output_busy) begin
                        out_valid <= 1'b0;
                        cur_input <= input_2;
                    end
                    else if (stop[1] && output_busy) begin
                        ready <= 4'd0;
                        output_busy <= 1'b0;
                        out_valid <= is_read_valid[1];
                        cur_input <= input_2;
                    end
                    else if (output_busy) begin
                        out_valid <= is_read_valid[1];
                    end
                end

                input_2: begin
                    if (start[2] && !output_busy) begin
                        ready <= 4'b0100;
                        output_busy <= 1'b1;
                        mux_out <= 2'd2;
                        out_valid <= 1'b0;
                    end
                    else if (!start[2] && !output_busy) begin
                        out_valid <= 1'b0;
                        cur_input <= input_3;
                    end
                    else if (stop[2] && output_busy) begin
                        ready <= 4'd0;
                        output_busy <= 1'b0;
                        out_valid <= is_read_valid[2];
                        cur_input <= input_3;
                    end
                    else if (output_busy) begin
                        out_valid <= is_read_valid[2];
                    end
                end

                input_3: begin
                    if (start[3] && !output_busy) begin
                        ready <= 4'b1000;
                        output_busy <= 1'b1;
                        mux_out <= 2'd3;
                        out_valid <= 1'b0;
                    end
                    else if (!start[3] && !output_busy) begin
                        out_valid <= 1'b0;
                        cur_input <= input_0;
                    end
                    else if (stop[3] && output_busy) begin
                        ready <= 4'd0;
                        output_busy <= 1'b0;
                        out_valid <= is_read_valid[3];
                        cur_input <= input_0;
                    end
                    else if (output_busy) begin
                        out_valid <= is_read_valid[3];
                    end
                end
            endcase
        end
    end
endmodule
