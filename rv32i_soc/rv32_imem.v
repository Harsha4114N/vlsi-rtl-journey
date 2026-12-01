module rv32_imem (
    input  wire [5:0]  word_addr,
    output reg  [31:0] instr
);

    always @(*) begin
        case (word_addr)
            // 1. Setup MMIO Base (x5 = 0x1000_0000) and Machine CSRs (mtvec=0x80, mie=MEIE|MTIE, mstatus.MIE=1)
            6'd0:  instr = 32'h1000_02B7; // 0x00: LUI   x5, 0x10000
            6'd1:  instr = 32'h0800_0313; // 0x04: ADDI  x6, x0, 0x80
            6'd2:  instr = 32'h3053_1073; // 0x08: CSRRW x0, mtvec, x6
            6'd3:  instr = 32'h0000_1337; // 0x0C: LUI   x6, 0x1          (0x1000)
            6'd4:  instr = 32'h0013_5313; // 0x10: SRLI  x6, x6, 4        (0x0800 = MEIE)
            6'd5:  instr = 32'h0803_6313; // 0x14: ORI   x6, x6, 0x80     (0x0880 = MEIE | MTIE)
            6'd6:  instr = 32'h3043_1073; // 0x18: CSRRW x0, mie, x6
            6'd7:  instr = 32'h0080_0313; // 0x1C: ADDI  x6, x0, 8        (mstatus.MIE = 1)
            6'd8:  instr = 32'h3003_1073; // 0x20: CSRRW x0, mstatus, x6

            // 2. SPI Master Transaction: Send 0x9F, poll SPI_STATUS, read SPI_RX into DMEM[0]
            6'd9:  instr = 32'h09F0_0513; // 0x24: ADDI  x10, x0, 0x9F
            6'd10: instr = 32'h00A2_A823; // 0x28: SW    x10, 16(x5)      (SPI_TX <= 0x9F)
            6'd11: instr = 32'h0142_A383; // 0x2C: LW    x7, 20(x5)       (x7 <= SPI_STATUS)
            6'd12: instr = 32'hFE03_9EE3; // 0x30: BNE   x7, x0, -4       (poll while spi_busy)
            6'd13: instr = 32'h0182_A583; // 0x34: LW    x11, 24(x5)      (x11 <= SPI_RX)
            6'd14: instr = 32'h00B0_2023; // 0x38: SW    x11, 0(x0)       (DMEM[0] <= SPI_RX)

            // 3. Arm Timer (TIMER_CMP = 200 cycles) & wait for 2 interrupts (Timer + External)
            6'd15: instr = 32'h0C80_0613; // 0x3C: ADDI  x12, x0, 200
            6'd16: instr = 32'h0202_A223; // 0x40: SW    x0, 36(x5)       (TIMER_CNT <= 0)
            6'd17: instr = 32'h02C2_A023; // 0x44: SW    x12, 32(x5)      (TIMER_CMP <= 200)
            6'd18: instr = 32'h0020_0693; // 0x48: ADDI  x13, x0, 2       (target IRQ count = 2)
            6'd19: instr = 32'h00D7_1063; // 0x4C: BNE   x14, x13, 0      (wait until x14 == 2)
            6'd20: instr = 32'h0000_2583; // 0x50: LW    x11, 0(x0)       (x11 <= DMEM[0] = 0x3C)
            6'd21: instr = 32'h0010_0073; // 0x54: EBREAK                 (HALT)

            // 4. Trap Handler / ISR @ mtvec = 0x80 (word 32)
            6'd32: instr = 32'h3420_27F3; // 0x80: CSRRS x15, mcause, x0
            6'd33: instr = 32'h0017_0713; // 0x84: ADDI  x14, x14, 1      (irq_count++)
            6'd34: instr = 32'h00F7_F813; // 0x88: ANDI  x16, x15, 0x0F
            6'd35: instr = 32'h0070_0893; // 0x8C: ADDI  x17, x0, 7       (7 = Timer IRQ)
            6'd36: instr = 32'h0118_1863; // 0x90: BNE   x16, x17, +16    (if != 7, jump to 0xA0)

            // Timer IRQ Handler (0x94): disarm timer & load 'T'
            6'd37: instr = 32'h0202_A023; // 0x94: SW    x0, 32(x5)       (TIMER_CMP <= 0)
            6'd38: instr = 32'h0540_0513; // 0x98: ADDI  x10, x0, 'T'     (0x54)
            6'd39: instr = 32'h0100_006F; // 0x9C: JAL   x0, +16          (jump to 0xAC)

            // External IRQ Handler (0xA0): mask MEIE & load 'E'
            6'd40: instr = 32'h0800_0913; // 0xA0: ADDI  x18, x0, 0x80
            6'd41: instr = 32'h3049_1073; // 0xA4: CSRRW x0, mie, x18     (disable MEIE)
            6'd42: instr = 32'h0450_0513; // 0xA8: ADDI  x10, x0, 'E'     (0x45)

            // Common ISR Tail (0xAC): transmit IRQ character over UART & MRET
            6'd43: instr = 32'h00A2_A023; // 0xAC: SW    x10, 0(x5)       (UART_TX <= 'T' or 'E')
            6'd44: instr = 32'h0042_A903; // 0xB0: LW    x18, 4(x5)       (UART_STATUS)
            6'd45: instr = 32'hFE09_1EE3; // 0xB4: BNE   x18, x0, -4      (poll while uart_busy)
            6'd46: instr = 32'h3020_0073; // 0xB8: MRET
            default: instr = 32'h0010_0073;
        endcase
    end

endmodule
