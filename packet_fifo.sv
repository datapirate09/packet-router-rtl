module packet_fifo(input clk, input rst, input [17:0] write_entry, input write_enable,
    input read_enable, output logic [17:0] read_data, output logic fifo_full,
    output logic fifo_empty);

    logic [17:0] fifo_storage [7:0]; //depth 8 for fifo
    logic [2:0] write_pointer;
    logic [2:0] read_pointer;
    logic [3:0] fifo_filled_count;

    assign fifo_full = (fifo_filled_count == 4'd8);
    assign fifo_empty = (fifo_filled_count == 4'd0);

    always_ff @ (posedge clk) begin
        if (rst) begin
            read_data <= 18'd0;
            fifo_filled_count <= 4'd0;
            write_pointer <= 3'd0;
            read_pointer <= 3'd0;
        end
        else begin
            if (write_enable && !fifo_full) begin
                fifo_storage[write_pointer] <= write_entry;
                write_pointer <= write_pointer + 1'b1;
            end
            if (read_enable && !fifo_empty) begin
                read_data <= fifo_storage[read_pointer];
                read_pointer <= read_pointer + 1'b1;
            end

            case({write_enable && !fifo_full, read_enable && !fifo_empty}) 
                2'b01: fifo_filled_count <= fifo_filled_count - 1'b1;
                2'b10: fifo_filled_count <= fifo_filled_count + 1'b1;
                default: fifo_filled_count <= fifo_filled_count;
            endcase

        end
    end

endmodule
