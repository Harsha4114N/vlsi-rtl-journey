module ripple_carry_adder #(
    parameter WIDTH = 4
) (
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    input  wire             cin,
    output wire [WIDTH-1:0] sum,
    output wire             cout
);

    wire [WIDTH:0] carry_chain;
    assign carry_chain[0] = cin;

    genvar i;

    generate
        for (i = 0; i < WIDTH; i = i + 1) begin : gen_fa
            full_adder fa_inst (
                .a    (a[i]),
                .b    (b[i]),
                .cin  (carry_chain[i]),
                .sum  (sum[i]),
                .cout (carry_chain[i+1])
            );
        end
    endgenerate

    assign cout = carry_chain[WIDTH];

endmodule
