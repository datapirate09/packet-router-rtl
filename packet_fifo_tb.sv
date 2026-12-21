`timescale 1ns/1ps

module packet_fifo_tb;

    logic clk;
    logic rst;
    logic [17:0] write_entry;
    logic write_enable;
    logic read_enable;
    logic [17:0] read_data;
    logic fifo_full;
    logic fifo_empty;

    packet_fifo dut (
        .clk(clk),
        .rst(rst),
        .write_entry(write_entry),
        .write_enable(write_enable),
        .read_enable(read_enable),
        .read_data(read_data),
        .fifo_full(fifo_full),
        .fifo_empty(fifo_empty)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst = 1'b1;
        write_entry = 18'd0;
        write_enable = 1'b0;
        read_enable = 1'b0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        // Case 1: write without read
        write_entry = 18'h15555;
        write_enable = 1'b1;
        read_enable = 1'b0;
        @(negedge clk);
        write_enable = 1'b0;
        if (fifo_empty !== 1'b0)
            $fatal(1, "Write-only case failed: FIFO should not be empty");
        $display("PASS: write-only case");

        // Case 2: read without write
        read_enable = 1'b1;
        @(negedge clk);
        read_enable = 1'b0;
        if (read_data !== 18'h15555)
            $fatal(1, "Read-only case failed: got 0x%h, expected 0x15555", read_data);
        if (fifo_empty !== 1'b1)
            $fatal(1, "Read-only case failed: FIFO should be empty");
        $display("PASS: read-only case");

        write_entry = 18'h26666;
        write_enable = 1'b1;
        @(negedge clk);
        write_enable = 1'b0;

        // Case 3: write and read at the same time
        write_entry = 18'h3AAAA;
        write_enable = 1'b1;
        read_enable = 1'b1;
        @(negedge clk);
        write_enable = 1'b0;
        read_enable = 1'b0;

        if (read_data !== 18'h26666)
            $fatal(1, "Simultaneous case failed: got 0x%h, expected 0x26666", read_data);
        if (fifo_empty !== 1'b0)
            $fatal(1, "Simultaneous case failed: FIFO should contain the new entry");
        $display("PASS: write and read simultaneously");

        $display("All packet FIFO test cases passed");
        $finish;
    end

endmodule
