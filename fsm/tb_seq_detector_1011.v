`timescale 1ns / 1ps

module tb_seq_detector_1011;

    reg  clk;
    reg  rst_n;
    reg  din;
    wire detected;

    seq_detector_1011 uut (
        .clk      (clk),
        .rst_n    (rst_n),
        .din      (din),
        .detected (detected)
    );

    // 100 MHz Clock (10 ns period)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Reusable task: drive 1 serial bit and check detected after posedge clk
    task send_bit;
        input bit_val;
        input exp_det;
        begin
            din = bit_val;
            @(negedge clk);
            if (detected !== exp_det) begin
                $display("ERROR at %0t: after din=%b | got detected=%b expected=%b",
                         $time, bit_val, detected, exp_det);
                $finish;
            end
        end
    endtask

    initial begin
        $dumpfile("fsm.vcd");
        $dumpvars(0, tb_seq_detector_1011);

        // Synchronous reset
        rst_n = 1'b0;
        din   = 1'b0;
        @(negedge clk);
        if (detected !== 1'b0) begin $display("ERROR: Reset failed"); $finish; end
        rst_n = 1'b1;

        // Drive bit stream: 1 - 0 - 1 - 0 (near miss) - 1 - 1 (1st 1011) - 0 - 1 - 1 (overlapping 1011) - 1
        send_bit(1'b1, 1'b0); // S_1
        send_bit(1'b0, 1'b0); // S_10
        send_bit(1'b1, 1'b0); // S_101
        send_bit(1'b0, 1'b0); // S_10 (near-miss recovery)
        send_bit(1'b1, 1'b0); // S_101
        send_bit(1'b1, 1'b1); // S_1011 -> 1st match!
        send_bit(1'b0, 1'b0); // S_10   (overlap)
        send_bit(1'b1, 1'b0); // S_101  (overlap)
        send_bit(1'b1, 1'b1); // S_1011 -> 2nd overlapping match!
        send_bit(1'b1, 1'b0); // S_1    (exit S_1011)

        $display("SUCCESS: All overlapping 1011 Moore FSM checks passed!");
        $finish;
    end

endmodule
