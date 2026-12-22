
module arbiter_tb;

    logic clk;
    logic rst; 
    logic [3:0] start; 
    logic [3:0] stop; 
    logic [3:0] ready; 
    logic [1:0] mux_out;

    arbiter dut(.clk(clk), .rst(rst), .start(start), .stop(stop), 
        .ready(ready), .mux_out(mux_out));

    always #5 clk = ~clk;

    initial begin
        clk = 1'b0;
        rst = 1'b1;
        start = 4'b0000;
        stop = 4'b0000;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        start = 4'b1010;
        repeat (5) @(posedge clk);

        @(negedge clk);
        stop = 4'b0010;
        @(negedge clk);
        stop = 4'b0000;

        repeat (5) @(posedge clk);

        @(negedge clk);
        stop = 4'b1000;
        @(negedge clk);
        stop = 4'b0000;
        start = 4'b0000;

        repeat (2) @(posedge clk);
        @(negedge clk);
        start = 4'b0100;
        repeat (10) @(posedge clk);

        @(negedge clk);
        stop = 4'b0100;
        @(negedge clk);
        stop = 4'b0000;
        start = 4'b0000;

        repeat (2) @(posedge clk);

        $finish;
    end

endmodule
