# 3-Stage Pipelined 16-Bit RISC CPU (`cpu_top_pipe`)

Pipelined Harvard-architecture RISC processor (`IF` $\rightarrow$ `ID/EX` $\rightarrow$ `WB`) featuring `IF/ID` and `EX/WB` pipeline registers, a dual-operand **EX/WB Data Forwarding Unit** for zero-stall Read-After-Write (RAW) hazard resolution, and **Branch Flushing** (`id_ex_valid` squashing) for taken `BEQ` control hazards.

## Pipeline Architecture & Hazard Resolution
- **Stage 1 (`IF`):** 4-bit Program Counter (`PC`) + 16×16 Instruction Memory ROM (`imem_16x16`).
- **Stage 2 (`ID/EX`):** Instruction decoder (`control_unit_v2`), 4×4 Register File read, EX/WB forwarding multiplexers (`fwd_a_sel`, `fwd_b_sel`), 4-bit ALU, 8×4 Data Memory (`dmem_8x4`), and branch resolution (`ex_pc_branch`).
- **Stage 3 (`WB`):** Registered write-back commit into `regfile_4x4`.

## Verification
Verified in both behavioral RTL simulation (`cpu_pipe_sim.out`) and CMOS standard-cell Gate-Level Simulation (`cpu_pipe_gls.out`), retiring 13 instructions in 14 cycles ($\text{CPI} \approx 1.08$) with zero data-hazard stalls and clean wrong-path branch squashing.
