# Finite State Machines (Moore vs. Mealy)

Synchronous 2-block overlapping `1011` sequence detectors comparing Moore (state-only output) and Mealy (state + input output) architectures, verified via task-driven clocked RTL/GLS testbenches and mapped to `cmos_cells.lib`.

## Synthesis & Area Comparison (`cmos_cells.lib`)
| Module | Architecture | Sequential Cells | Combinational Cells | Total Cells | Total Area | Output Latency |
| :--- | :--- | :---: | :--- | :---: | :---: | :---: |
| `seq_detector_1011` | 5-State Moore FSM (One-Hot) | 5 `DFF` | 7 `NOT`, 5 `NAND`, 8 `NOR` | 25 | 163 | 1 cycle |
| `mealy_detector_1011` | 4-State Mealy FSM (One-Hot) | 4 `DFF` | 6 `NOT`, 5 `NAND`, 7 `NOR` | 22 | 138 | 0 cycles |
