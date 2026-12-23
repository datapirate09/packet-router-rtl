module packet_transmit_controller_tb;

    logic clk;
    logic rst;
    logic [17:0] write_entry [3:0];
    logic [3:0] write_enable;
    logic [17:0] output_data [3:0];
    logic [3:0] out_valid;

    packet_transmit_controller dut(
        .clk(clk),
        .rst(rst),
        .write_entry(write_entry),
        .write_enable(write_enable),
        .output_data(output_data),
        .out_valid(out_valid)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 1'b0;
        rst = 1'b1;
        write_enable = 4'b0000;

        for (int i = 0; i < 4; i++)
            write_entry[i] = 18'd0;

        @(negedge clk);
        rst = 1'b0;

        repeat (2) @(posedge clk);

        // Test 1: Two different output destinations

        @(negedge clk);
        write_enable = 4'b0011;
        write_entry[0] = {1'b0, 1'b1, 2'b00, 14'h1234};
        write_entry[1] = {1'b0, 1'b1, 2'b10, 14'h2345};

        @(negedge clk);
        write_entry[0] = 18'd17476;
        write_entry[1] = 18'd43690;

        @(negedge clk);
        write_entry[0] = 18'd34952;
        write_entry[1] = 18'd48059;

        @(negedge clk);
        write_entry[0] = {1'b1, 1'b0, 2'b00, 14'h3333};
        write_entry[1] = {1'b1, 1'b0, 2'b00, 14'h3333};

        @(negedge clk);
        write_enable = 4'b0000;

        repeat (5) @(negedge clk);

        // Test 2: Two inputs requesting the same output

        @(negedge clk);
        write_enable = 4'b0011;
        write_entry[0] = {1'b0, 1'b1, 2'b00, 14'h1234};
        write_entry[1] = {1'b0, 1'b1, 2'b00, 14'h2345};

        @(negedge clk);
        write_entry[0] = 18'd17476;
        write_entry[1] = 18'd43690;

        @(negedge clk);
        write_entry[0] = 18'd34952;
        write_entry[1] = 18'd48059;

        @(negedge clk);
        write_entry[0] = {1'b1, 1'b0, 2'b00, 14'h3333};
        write_entry[1] = {1'b1, 1'b0, 2'b00, 14'h3333};

        @(negedge clk);
        write_enable = 4'b0000;

        repeat (20) @(negedge clk);
        $finish;
    end

endmodule