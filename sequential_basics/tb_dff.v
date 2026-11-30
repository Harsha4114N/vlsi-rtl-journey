`timescale 1ns / 1ps

module tb_dff;

    reg  clk;
    reg  rst_n;
    reg  en;
    reg  d;
    wire q;

    dff uut (
        .clk   (clk),
        .rst_n (rst_n),
        .en    (en),
        .d     (d),
        .q     (q)
    );

    // 100 MHz Clock Generator (10 ns period: rises at 5ns, 15ns, 25ns...)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("dff.vcd");
        $dumpvars(0, tb_dff);

        // 1. Assert active-low reset at t=0 (even with d=1)
        rst_n = 1'b0;
        en    = 1'b0;
        d     = 1'b1;
        @(negedge clk); // Check at t=10ns after 5ns posedge
        if (q !== 1'b0) begin $display("ERROR: Reset failed at %0t", $time); $finish; end

        // 2. Release reset and capture d=1
        rst_n = 1'b1;
        en    = 1'b1;
        d     = 1'b1;
        @(negedge clk); // Check at t=20ns after 15ns posedge
        if (q !== 1'b1) begin $display("ERROR: Capture 1 failed at %0t", $time); $finish; end

        // 3. Capture d=0
        d = 1'b0;
        @(negedge clk); // Check at t=30ns after 25ns posedge
        if (q !== 1'b0) begin $display("ERROR: Capture 0 failed at %0t", $time); $finish; end

        // 4. Disable enable (en=0) and change d=1 -> q must HOLD 0
        en = 1'b0;
        d  = 1'b1;
        @(negedge clk); // Check at t=40ns after 35ns posedge
        if (q !== 1'b0) begin $display("ERROR: Hold 0 failed at %0t", $time); $finish; end

        // 5. Enable (en=1) to load 1, then disable (en=0) and change d=0 -> q must HOLD 1
        en = 1'b1;
        d  = 1'b1;
        @(negedge clk); // t=50ns: q is now 1
        en = 1'b0;
        d  = 1'b0;
        @(negedge clk); // Check at t=60ns after 55ns posedge
        if (q !== 1'b1) begin $display("ERROR: Hold 1 failed at %0t", $time); $finish; end

        // 6. Assert reset (rst_n=0) while en=0 -> reset must override hold
        rst_n = 1'b0;
        @(negedge clk); // Check at t=70ns after 65ns posedge
        if (q !== 1'b0) begin $display("ERROR: Reset override failed at %0t", $time); $finish; end

        $display("SUCCESS: All D Flip-Flop reset, capture, and hold checks passed!");
        $finish;
    end

endmodule
