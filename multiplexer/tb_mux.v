`timescale 1ns / 1ps

module tb_mux;

    // Signals for 2:1 MUX
    reg  in0, in1, sel_2;
    wire y_2;

    // Signals for 4:1 MUX
    reg  [3:0] in_4;
    reg  [1:0] sel_4;
    wire       y_4;

    // Instantiate 2:1 MUX
    mux2to1 uut_2to1 (
        .in0 (in0),
        .in1 (in1),
        .sel (sel_2),
        .y   (y_2)
    );

    // Instantiate 4:1 MUX
    mux4to1 uut_4to1 (
        .in  (in_4),
        .sel (sel_4),
        .y   (y_4)
    );

    integer i, j;
    reg expected_2, expected_4;

    initial begin
        $dumpfile("mux.vcd");
        $dumpvars(0, tb_mux);

        // Initialize 4:1 MUX inputs to 0 while testing 2:1 MUX
        in_4  = 4'b0000;
        sel_4 = 2'b00;

        // 1. Exhaustive test for 2:1 MUX (8 combinations)
        for (i = 0; i < 8; i = i + 1) begin
            {sel_2, in1, in0} = i[2:0];
            #5;

            expected_2 = (sel_2 == 1'b0) ? in0 : in1;

            if (y_2 !== expected_2) begin
                $display("ERROR in 2:1 MUX at %0t: sel=%b in1=%b in0=%b | got=%b expected=%b",
                         $time, sel_2, in1, in0, y_2, expected_2);
                $finish;
            end
        end

        // 2. Exhaustive test for 4:1 MUX (64 combinations)
        for (j = 0; j < 64; j = j + 1) begin
            {sel_4, in_4} = j[5:0];
            #5;

            expected_4 = in_4[sel_4];

            if (y_4 !== expected_4) begin
                $display("ERROR in 4:1 MUX at %0t: sel=%b in=%b | got=%b expected=%b",
                         $time, sel_4, in_4, y_4, expected_4);
                $finish;
            end
        end

        $display("SUCCESS: All 8 (2:1 MUX) and 64 (4:1 MUX) combinations passed!");
        $finish;
    end

endmodule
