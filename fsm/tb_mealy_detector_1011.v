`timescale 1ns / 1ps

module tb_mealy_detector_1011;

    reg  clk;
    reg  rst_n;
    reg  din;
    wire detected;

    mealy_detector_1011 uut (
        .clk      (clk),
        .rst_n    (rst_n),
        .din      (din),
        .detected (detected)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Mealy output responds combinationally as soon as din arrives in S_101
    task send_bit;
        input bit_val;
        input exp_det;
        begin
            din = bit_val;
            #1;
            if (detected !== exp_det) begin
                $display("ERROR at %0t: with din=%b | got detected=%b expected=%b",
                         $time, bit_val, detected, exp_det);
                $finish;
            end
            @(negedge clk);
        end
    endtask

    initial begin
        $dumpfile("mealy.vcd");
        $dumpvars(0, tb_mealy_detector_1011);

        rst_n = 1'b0;
        din   = 1'b0;
        @(negedge clk);
        if (detected !== 1'b0) begin $display("ERROR: Reset failed"); $finish; end
        rst_n = 1'b1;

        // Same 10-bit stream: 1 - 0 - 1 - 0 (near miss) - 1 - 1 (1st match) - 0 - 1 - 1 (overlap match) - 1
        send_bit(1'b1, 1'b0); // S_IDLE -> S_1
        send_bit(1'b0, 1'b0); // S_1    -> S_10
        send_bit(1'b1, 1'b0); // S_10   -> S_101
        send_bit(1'b0, 1'b0); // S_101  -> S_10 (near-miss)
        send_bit(1'b1, 1'b0); // S_10   -> S_101
        send_bit(1'b1, 1'b1); // S_101 + din=1 -> detected=1 immediately! Transitions to S_1
        send_bit(1'b0, 1'b0); // S_1    -> S_10
        send_bit(1'b1, 1'b0); // S_10   -> S_101
        send_bit(1'b1, 1'b1); // S_101 + din=1 -> 2nd overlapping match! Transitions to S_1
        send_bit(1'b1, 1'b0); // S_1    -> S_1

        $display("SUCCESS: All overlapping 1011 Mealy FSM checks passed!");
        $finish;
    end

endmodule
