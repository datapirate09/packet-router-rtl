module arbiter_fifo_handshake_tb;

    logic clk;
    logic rst;
    logic [3:0] packet_start;
    logic [3:0] packet_stop;
    logic [3:0] read_enable;
    logic [1:0] mux_out;

    arbiter_fifo_handshake dut(.clk(clk), .rst(rst), .packet_start(packet_start),
        .packet_stop(packet_stop), .read_enable(read_enable), .mux_out(mux_out));

    always #5 clk = ~clk;

    initial begin
        clk = 1'b0;
        rst = 1'b1;
        packet_start = 4'b0000;
        packet_stop = 4'b0000;

        repeat(2) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        packet_start = 4'b0010;
        @(negedge clk);
        packet_start = 4'b0000;

        repeat(2) @(negedge clk);
        packet_start = 4'b0100;
        @(negedge clk);
        packet_start = 4'b0000;

        repeat(2) @(negedge clk);
        packet_stop = 4'b0010;
        @(negedge clk);
        packet_stop = 4'b0000;

        repeat(4) @(negedge clk);

        packet_stop = 4'b0100;
        @(negedge clk);
        packet_stop = 4'b0000;

        repeat(3) @(negedge clk);
        $finish;
    end

endmodule