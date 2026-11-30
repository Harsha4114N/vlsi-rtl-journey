# Sequential Building Blocks (D Flip-Flop & 4-Bit Up/Down Counter)

Synchronous edge-triggered RTL designs (`always @(posedge clk)`) using non-blocking assignments (`<=`), verified with clocked testbenches and technology-mapped onto `DFF`, `NOT`, `NAND`, and `NOR` cells in `cmos_cells.lib`.

## Synthesis & Area Summary (`cmos_cells.lib`)
| Module | Sequential Cells | Combinational Cells | Total Cells | Total Area |
| :--- | :---: | :--- | :---: | :---: |
| `dff` | 1 `DFF` | 3 `NOT`, 1 `NAND`, 3 `NOR` | 8 | 43 |
| `counter4bit` | 4 `DFF` | 15 `NOT`, 21 `NAND`, 34 `NOR` | 74 | 337 |
