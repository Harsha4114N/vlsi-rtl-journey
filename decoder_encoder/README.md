# 2:4 Decoder & 4:2 Priority Encoder

Behavioral combinational RTL designs using `if-else`, `case`, and `casez` wildcard priority resolution, verified with 24-vector exhaustive RTL/GLS testbenches and mapped to `cmos_cells.lib`.

## Synthesis & Area Summary (`cmos_cells.lib`)
| Module | Cell Breakdown | Total Gates | Total Area |
| :--- | :--- | :---: | :---: |
| `decoder2to4` | 2 `NOT`, 2 `NAND`, 4 `NOR` | 8 | 30 |
| `priority_encoder4to2` | 3 `NOT`, 3 `NAND`, 2 `NOR` | 8 | 29 |
