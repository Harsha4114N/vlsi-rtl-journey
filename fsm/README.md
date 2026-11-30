# Finite State Machines (FSMs)

Synchronous 2-block FSM implementations using `localparam` state definitions, verified with task-driven clocked testbenches and synthesized/mapped with Yosys.

## Synthesis & Area Summary (`cmos_cells.lib`)
| Module | Architecture | Sequential Cells | Combinational Cells | Total Cells | Total Area |
| :--- | :--- | :---: | :--- | :---: | :---: |
| `seq_detector_1011` | 5-State Overlapping Moore FSM (One-Hot Recoded) | 5 `DFF` | 7 `NOT`, 5 `NAND`, 8 `NOR` | 25 | 163 |
