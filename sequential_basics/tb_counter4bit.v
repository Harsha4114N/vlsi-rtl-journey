`timescale 1ns / 1ps

module tb_counter4bit;

    reg        clk;
    reg        rst_n;
    reg        en;
    reg        load;
    reg        up_down;
    reg  [3:0] data_in;
    wire [3:0] count;
    wire       tc;

    counter4bit uut (
        .clk     (clk),
        .rst_n   (rst_n),
        .en      (en),
        .load    (load),
        .up_down (up_down),
        .data_in (data_in),
        .count   (count),
        .tc      (tc)
    );

    // 100 MHz Clock (10 ns period)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    integer step;

    initial begin
        $dumpfile("counter4bit.vcd");
        $dumpvars(0, tb_counter4bit);

        // 1. Synchronous Reset
        rst_n   = 1'b0;
        en      = 1'b0;
        load    = 1'b0;
        up_down = 1'b1;
        data_in = 4'h0;
        @(negedge clk);
        if (count !== 4'h0) begin $display("ERROR: Reset failed"); $finish; end

        // 2. Count UP for 17 cycles (0 -> 15 -> wrap around to 0 -> 1)
        rst_n = 1'b1;
        en    = 1'b1;
        for (step = 1; step <= 17; step = step + 1) begin
            @(negedge clk);
            if (count !== step[3:0]) begin
                $display("ERROR Up-Count at step %0d: got=%h expected=%h", step, count, step[3:0]);
                $finish;
            end
            if (tc !== (count == 4'hF)) begin
                $display("ERROR TC flag at count=%h: tc=%b", count, tc);
                $finish;
            end
        end

        // 3. Parallel Load 4'hA (10)
        load    = 1'b1;
        data_in = 4'hA;
        @(negedge clk);
        if (count !== 4'hA) begin $display("ERROR: Parallel load failed"); $finish; end
        load = 1'b0;

        // 4. Count DOWN twice (10 -> 9 -> 8)
        up_down = 1'b0;
        @(negedge clk);
        if (count !== 4'h9) begin $display("ERROR: Count down to 9 failed"); $finish; end
        @(negedge clk);
        if (count !== 4'h8) begin $display("ERROR: Count down to 8 failed"); $finish; end

        // 5. Hold state when en=0
        en = 1'b0;
        @(negedge clk);
        if (count !== 4'h8) begin $display("ERROR: Hold failed"); $finish; end

        $display("SUCCESS: All Up/Down Counter reset, wrap-around, load, and hold checks passed!");
        $finish;
    end

endmodule
