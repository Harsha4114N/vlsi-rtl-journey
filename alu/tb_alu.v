`timescale 1ns / 1ps

module tb_alu;

    reg  [3:0] a;
    reg  [3:0] b;
    reg  [2:0] alu_op;
    wire [3:0] result;
    wire       carry;
    wire       overflow;
    wire       zero;
    wire       negative;

`ifdef GATE_LEVEL
    alu uut (
`else
    alu #(.WIDTH(4)) uut (
`endif
        .a        (a),
        .b        (b),
        .alu_op   (alu_op),
        .result   (result),
        .carry    (carry),
        .overflow (overflow),
        .zero     (zero),
        .negative (negative)
    );

    integer op, i, j;
    reg [3:0] exp_result;
    reg       exp_carry;
    reg       exp_overflow;
    reg       exp_zero;
    reg       exp_negative;

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, tb_alu);

        for (op = 0; op < 8; op = op + 1) begin
            alu_op = op[2:0];
            for (i = 0; i < 16; i = i + 1) begin
                a = i[3:0];
                for (j = 0; j < 16; j = j + 1) begin
                    b = j[3:0];
                    #5;

                    exp_result   = 4'd0;
                    exp_carry    = 1'b0;
                    exp_overflow = 1'b0;

                    case (alu_op)
                        3'b000: begin // ADD
                            {exp_carry, exp_result} = {1'b0, a} + {1'b0, b};
                            exp_overflow = (a[3] == b[3]) && (exp_result[3] != a[3]);
                        end
                        3'b001: begin // SUB
                            {exp_carry, exp_result} = {1'b0, a} - {1'b0, b};
                            exp_overflow = (a[3] != b[3]) && (exp_result[3] != a[3]);
                        end
                        3'b010: exp_result = a & b;                         // AND
                        3'b011: exp_result = a | b;                         // OR
                        3'b100: exp_result = a ^ b;                         // XOR
                        3'b101: exp_result = (a < b) ? 4'd1 : 4'd0;         // SLT
                        3'b110: {exp_carry, exp_result} = {a, 1'b0};        // SLL
                        3'b111: {exp_result, exp_carry} = {1'b0, a};        // SRL
                    endcase

                    exp_zero     = (exp_result == 4'd0);
                    exp_negative = exp_result[3];

                    if ({result, carry, overflow, zero, negative} !==
                        {exp_result, exp_carry, exp_overflow, exp_zero, exp_negative}) begin
                        $display("ERROR at %0t: op=%b a=%h b=%h | got res=%h C=%b V=%b Z=%b N=%b | exp res=%h C=%b V=%b Z=%b N=%b",
                                 $time, alu_op, a, b,
                                 result, carry, overflow, zero, negative,
                                 exp_result, exp_carry, exp_overflow, exp_zero, exp_negative);
                        $finish;
                    end
                end
            end
        end

        $display("SUCCESS: All 2,048 ALU opcode, result, and flag combinations passed!");
        $finish;
    end

endmodule
