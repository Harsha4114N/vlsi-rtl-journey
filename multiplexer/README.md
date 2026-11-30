# 2:1 & 4:1 Multiplexers

Behavioral combinational RTL designs (`always @(*)`) using `if-else` and `case` statements, verified via exhaustive simulation and technology-mapped to `cmos_cells.lib`.

## Synthesis & Area Summary (`cmos_cells.lib`)
| Module | Cell Breakdown | Total Gates | Total Area |
| :--- | :--- | :---: | :---: |
| `mux2to1` | 1 `NOT`, 3 `NAND` | 4 | 15 |
| `mux4to1` | 2 `NOT`, 9 `NOR` | 11 | 42 |
