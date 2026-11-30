module alu #(
    parameter WIDTH = 4
) (
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    input  wire [2:0]       alu_op,
    output reg  [WIDTH-1:0] result,
    output reg              carry,
    output reg              overflow,
    output wire             zero,
    output wire             negative
);

    localparam [2:0] OP_ADD = 3'b000,
                     OP_SUB = 3'b001,
                     OP_AND = 3'b010,
                     OP_OR  = 3'b011,
                     OP_XOR = 3'b100,
                     OP_SLT = 3'b101,
                     OP_SLL = 3'b110,
                     OP_SRL = 3'b111;

    wire [WIDTH:0] sum_ext = {1'b0, a} + {1'b0, b};
    wire [WIDTH:0] sub_ext = {1'b0, a} - {1'b0, b};

    always @(*) begin
        result   = {WIDTH{1'b0}};
        carry    = 1'b0;
        overflow = 1'b0;

        case (alu_op)
            OP_ADD: begin
                {carry, result} = sum_ext;
                overflow = (a[WIDTH-1] == b[WIDTH-1]) && (result[WIDTH-1] != a[WIDTH-1]);
            end
            OP_SUB: begin
                {carry, result} = sub_ext;
                overflow = (a[WIDTH-1] != b[WIDTH-1]) && (result[WIDTH-1] != a[WIDTH-1]);
            end
            OP_AND: result = a & b;
            OP_OR:  result = a | b;
            OP_XOR: result = a ^ b;
            OP_SLT: result = (a < b) ? {{(WIDTH-1){1'b0}}, 1'b1} : {WIDTH{1'b0}};
            OP_SLL: {carry, result} = {a, 1'b0};
            OP_SRL: {result, carry} = {1'b0, a};
            default: result = {WIDTH{1'b0}};
        endcase
    end

    assign zero     = (result == {WIDTH{1'b0}});
    assign negative = result[WIDTH-1];

endmodule
