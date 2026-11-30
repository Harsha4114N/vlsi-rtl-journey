# Autonomous 4-Bit Programmable RISC CPU (`cpu_top`)

Complete single-cycle Harvard-architecture RISC processor integrating a 3-bit Program Counter (`PC`), an 8×12-bit Instruction Memory ROM (`imem_8x12`), a combinational Control Unit & Instruction Decoder (`control_unit`), and the 4-bit execution datapath (`cpu_datapath` = `regfile_4x4` + `alu`).

## 12-Bit Instruction Set Architecture (ISA)
| Opcode `[11:9]` | Mnemonic | Format | Operation |
| :---: | :---: | :--- | :--- |
| `3'b000` | `LDI` | `{3'b000, rd[1:0], 3'b000, imm[3:0]}` | `R[rd] <= imm` |
| `3'b001` | `ADD` | `{3'b001, rd[1:0], rs1[1:0], rs2[1:0], 3'b000}` | `R[rd] <= R[rs1] + R[rs2]` |
| `3'b010` | `SUB` | `{3'b010, rd[1:0], rs1[1:0], rs2[1:0], 3'b000}` | `R[rd] <= R[rs1] - R[rs2]` |
| `3'b011` | `AND` | `{3'b011, rd[1:0], rs1[1:0], rs2[1:0], 3'b000}` | `R[rd] <= R[rs1] & R[rs2]` |
| `3'b100` | `XOR` | `{3'b100, rd[1:0], rs1[1:0], rs2[1:0], 3'b000}` | `R[rd] <= R[rs1] ^ R[rs2]` |
| `3'b101` | `SLT` | `{3'b101, rd[1:0], rs1[1:0], rs2[1:0], 3'b000}` | `R[rd] <= (R[rs1] < R[rs2])` |
| `3'b110` | `BEQ` | `{3'b110, 2'b00, rs1[1:0], rs2[1:0], target[2:0]}` | `if (R[rs1] == R[rs2]) PC <= target` |
| `3'b111` | `HALT` | `{3'b111, 9'd0}` | Freeze `PC` and assert `halted = 1` |

## Verification
Verified in both behavioral RTL simulation (`cpu_sim.out`) and standard-cell Gate-Level Simulation (`cpu_gls.out` mapped to `cmos_cells.lib`) executing an 8-instruction loop program (`LDI`, `ADD`, conditional `BEQ` exit, unconditional `BEQ` loop back, post-loop `ADD`, and `HALT`).
