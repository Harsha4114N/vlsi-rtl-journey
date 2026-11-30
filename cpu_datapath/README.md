# Single-Cycle CPU Execution Datapath (`regfile_4x4` + `alu`)

Hierarchical RISC-style execution datapath combining a 4-register × 4-bit dual-read/single-write register file (`regfile_4x4`), write-back multiplexer, and parameterized 4-bit ALU (`../alu/alu.v`), verified across chained load/arithmetic/logic instructions in RTL and Gate-Level Simulation.

## Hierarchical Synthesis & Area Summary (`cmos_cells.lib`)
| Module | Sequential Cells | Combinational Cells | Total Cells | Total Area |
| :--- | :---: | :--- | :---: | :---: |
| `regfile_4x4` | 16 `DFF` | 13 `NOT`, 125 `NAND`, 14 `NOR` | 168 | 883 |
| `alu` (`WIDTH=4`) | — | 22 `NOT`, 71 `NAND`, 74 `NOR` | 167 | 646 |
| `cpu_datapath` (Top Glue) | — | 1 `NOT`, 12 `NAND` | 13 | 51 |
| **Total Hierarchy** | **16 `DFF`** | **36 `NOT`, 208 `NAND`, 88 `NOR`** | **348** | **1,580** |
