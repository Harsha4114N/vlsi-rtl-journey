# 16-Bit Load-Store Programmable RISC CPU (`cpu_top_v2`)

Single-cycle Harvard-architecture RISC processor expanded to a 16-bit instruction word (`imem_16x16`), 4-bit Program Counter (`PC`), 11-opcode Control Unit (`control_unit_v2`), 4-bit ALU, 4×4 Register File, and 8×4 synchronous Data Memory (`dmem_8x4`) supporting base+offset `LW` and `SW` instructions.

## 16-Bit Load-Store ISA
| Opcode `[15:12]` | Mnemonic | Format | Operation |
| :---: | :---: | :--- | :--- |
| `4'h0` | `LDI` | `{4'h0, rd[1:0], 6'b0, imm[3:0]}` | `R[rd] <= imm` |
| `4'h1`–`4'h6` | `ADD/SUB/AND/OR/XOR/SLT` | `{op, rd[1:0], rs1[1:0], rs2[1:0], 6'b0}` | `R[rd] <= R[rs1] op R[rs2]` |
| `4'h8` | `LW` | `{4'h8, rd[1:0], rs1[1:0], 4'b0, off[3:0]}` | `R[rd] <= DMEM[(R[rs1] + off)[2:0]]` |
| `4'h9` | `SW` | `{4'h9, 2'b0, rs1[1:0], rs2[1:0], 2'b0, off[3:0]}` | `DMEM[(R[rs1] + off)[2:0]] <= R[rs2]` |
| `4'hE` | `BEQ` | `{4'hE, 2'b0, rs1[1:0], rs2[1:0], 2'b0, tgt[3:0]}` | `if (R[rs1] == R[rs2]) PC <= tgt` |
| `4'hF` | `HALT` | `{4'hF, 12'd0}` | Freeze `PC` and assert `halted = 1` |

## Verification
Verified in both behavioral RTL simulation (`cpu_v2_sim.out`) and CMOS standard-cell Gate-Level Simulation (`cpu_v2_gls.out`) across a 14-instruction `SW`, `LW`, `ADD`, conditional `BEQ`, and `HALT` benchmark.
