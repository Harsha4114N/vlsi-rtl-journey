`timescale 1ns / 1ps

module tb_rca;

    localparam WIDTH = 4;

    reg  [WIDTH-1:0] a;
    reg  [WIDTH-1:0] b;
    reg              cin;
    wire [WIDTH-1:0] sum;
    wire             cout;

`ifdef GLS
    ripple_carry_adder uut (
`else
    ripple_carry_adder #(
        .WIDTH(WIDTH)
    ) uut (
`endif
        .a    (a),
        .b    (b),
        .cin  (cin),
        .sum  (sum),
        .cout (cout)
    );

    integer i, j, k;
    reg [WIDTH:0] expected;

    initial begin
        $dumpfile("rca.vcd");
        $dumpvars(0, tb_rca);

        // Test all 512 possible input combinations (2 * 16 * 16)
        for (k = 0; k < 2; k = k + 1) begin
            for (i = 0; i < 16; i = i + 1) begin
                for (j = 0; j < 16; j = j + 1) begin
                    cin = k[0];
                    a   = i[WIDTH-1:0];
                    b   = j[WIDTH-1:0];
                    #5;

                    expected = {1'b0, a} + {1'b0, b} + cin;

                    if ({cout, sum} !== expected) begin
                        $display("ERROR at time %0t: a=%b b=%b cin=%b | got=%b%b expected=%b",
                                 $time, a, b, cin, cout, sum, expected);
                        $finish;
                    end
                end
            end
        end

        $display("SUCCESS: All 512 input combinations passed!");

        // Highlight worst-case ripple carry (1111 + 0001) at the end of waveform
        cin = 1'b0;
        a   = 4'b1111;
        b   = 4'b0001;
        #10;

        expected = {1'b0, a} + {1'b0, b} + cin;
        $display("Ripple test: a=%b + b=%b + cin=%b -> cout=%b sum=%b (Expected=%b)",
                 a, b, cin, cout, sum, expected);

        $finish;
    end

endmodule
