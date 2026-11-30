module imem_16x16 (
    input  wire [3:0]  addr,
    output reg  [15:0] instr
);

    always @(*) begin
        case (addr)
            4'd0:    instr = 16'h0002; // LDI R0, 2        (base address = 2)
            4'd1:    instr = 16'h0405; // LDI R1, 5
            4'd2:    instr = 16'h0809; // LDI R2, 9
            4'd3:    instr = 16'h9040; // SW  R1, 0(R0)    -> mem[2] <= 5
            4'd4:    instr = 16'h9081; // SW  R2, 1(R0)    -> mem[3] <= 9
            4'd5:    instr = 16'h8C00; // LW  R3, 0(R0)    -> R3 <= mem[2] (5)
            4'd6:    instr = 16'h8401; // LW  R1, 1(R0)    -> R1 <= mem[3] (9)
            4'd7:    instr = 16'h1B40; // ADD R2, R3, R1   -> R2 <= 5 + 9 = 14
            4'd8:    instr = 16'h9082; // SW  R2, 2(R0)    -> mem[4] <= 14
            4'd9:    instr = 16'hE18C; // BEQ R1, R2, 12   -> 9 != 14 (not taken)
            4'd10:   instr = 16'h8002; // LW  R0, 2(R0)    -> R0 <= mem[4] (14)
            4'd11:   instr = 16'hE08D; // BEQ R0, R2, 13   -> 14 == 14 (jump to 13!)
            4'd12:   instr = 16'h0000; // LDI R0, 0        (trap: skipped if branch works)
            4'd13:   instr = 16'hF000; // HALT
            default: instr = 16'hF000;
        endcase
    end

endmodule
