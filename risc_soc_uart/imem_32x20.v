module imem_32x20 (
    input  wire [4:0]  addr,
    output reg  [19:0] instr
);

    always @(*) begin
        case (addr)
            // Setup MMIO Base Address R0 = 0x08 (0x08 = UART_TX, 0x09 = UART_STATUS)
            5'd0:    instr = 20'h00008; // LDI R0, 0x08
            5'd1:    instr = 20'h04001; // LDI R1, 0x01 (busy mask)

            // 1. Transmit 'O' (0x4F)
            5'd2:    instr = 20'h0804F; // LDI R2, 'O' (0x4F)
            5'd3:    instr = 20'h90800; // SW  R2, 0(R0) -> UART_TX <= 'O'
            5'd4:    instr = 20'h8C001; // LW  R3, 1(R0) -> R3 <= UART_STATUS (0x09)
            5'd5:    instr = 20'hE3404; // BEQ R3, R1, 4 -> spin while busy == 1

            // 2. Transmit 'K' (0x4B)
            5'd6:    instr = 20'h0804B; // LDI R2, 'K' (0x4B)
            5'd7:    instr = 20'h90800; // SW  R2, 0(R0) -> UART_TX <= 'K'
            5'd8:    instr = 20'h8C001; // LW  R3, 1(R0) -> R3 <= UART_STATUS
            5'd9:    instr = 20'hE3408; // BEQ R3, R1, 8 -> spin while busy == 1

            // 3. Transmit '!' (0x21)
            5'd10:   instr = 20'h08021; // LDI R2, '!' (0x21)
            5'd11:   instr = 20'h90800; // SW  R2, 0(R0) -> UART_TX <= '!'
            5'd12:   instr = 20'h8C001; // LW  R3, 1(R0) -> R3 <= UART_STATUS
            5'd13:   instr = 20'hE340C; // BEQ R3, R1, 12 -> spin while busy == 1

            // 4. Transmit '\n' (0x0A)
            5'd14:   instr = 20'h0800A; // LDI R2, '\n' (0x0A)
            5'd15:   instr = 20'h90800; // SW  R2, 0(R0) -> UART_TX <= '\n'
            5'd16:   instr = 20'h8C001; // LW  R3, 1(R0) -> R3 <= UART_STATUS
            5'd17:   instr = 20'hE3410; // BEQ R3, R1, 16 -> spin while busy == 1

            // 5. Store completion signature 0xA5 into Data RAM[0] and HALT
            5'd18:   instr = 20'h00000; // LDI R0, 0x00
            5'd19:   instr = 20'h080A5; // LDI R2, 0xA5
            5'd20:   instr = 20'h90800; // SW  R2, 0(R0) -> DMEM[0] <= 0xA5
            5'd21:   instr = 20'hF0000; // HALT
            default: instr = 20'hF0000;
        endcase
    end

endmodule
