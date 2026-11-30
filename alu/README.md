# Parameterized N-Bit RISC-Style ALU

Parameterized combinational Arithmetic Logic Unit supporting 8 operations (`ADD`, `SUB`, `AND`, `OR`, `XOR`, `SLT`, `SLL`, `SRL`) and 4 status flags (`carry`, `overflow`, `zero`, `negative`), verified across all 2,048 input/opcode vectors in RTL and Gate-Level Simulation.

## Synthesis & Timing Summary (`WIDTH=4`, `cmos_cells.lib`)
| Cell Breakdown | Total Gates | Total Area | Longest Topological Path (`ltp`) |
| :--- | :---: | :---: | :---: |
| 31 `NOT`, 72 `NAND`, 73 `NOR` | 176 | 673 | 14 gates (`b[1]` $\rightarrow$ `zero`) |
