module imem_8x12 (
    input  wire [2:0]  addr,
    output reg  [11:0] instr
);

    always @(*) begin
        case (addr)
            3'd0:    instr = 12'b000_00_000_0000; // LDI R0, 0
            3'd1:    instr = 12'b000_01_000_0001; // LDI R1, 1
            3'd2:    instr = 12'b000_10_000_0011; // LDI R2, 3
            3'd3:    instr = 12'b001_00_00_01_000; // ADD R0, R0, R1
            3'd4:    instr = 12'b110_00_00_10_110; // BEQ R0, R2, 6
            3'd5:    instr = 12'b110_00_00_00_011; // BEQ R0, R0, 3
            3'd6:    instr = 12'b001_11_00_10_000; // ADD R3, R0, R2
            3'd7:    instr = 12'b111_000000000;    // HALT
            default: instr = 12'b111_000000000;
        endcase
    end

endmodule
