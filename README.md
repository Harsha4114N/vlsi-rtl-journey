# VLSI RTL Design & Verification Journey

End-to-end digital logic, RTL design, synthesis, and gate-level verification portfolio built in Verilog, verified with Icarus Verilog and GTKWave, and technology-mapped with Yosys against an educational CMOS standard-cell library.

## Projects & Libraries
- `libs/` — Educational CMOS standard-cell Liberty (`cmos_cells.lib`) and Verilog behavioral (`cmos_cells.v`) models
- `full_adder/` — 1-bit Full Adder (Dataflow RTL & testbench)
- `ripple_carry_adder/` — Parameterized N-bit Ripple Carry Adder (512-vector RTL/GLS verification, Yosys mapping, & `ltp` critical path analysis)
- `multiplexer/` — 2:1 and 4:1 Multiplexers (Behavioral `always @(*)` RTL, 72-vector RTL/GLS verification, & CMOS gate mapping)
- `decoder_encoder/` — 2:4 Decoder with Enable & 4:2 Priority Encoder (`casez` RTL, 24-vector RTL/GLS verification, & CMOS gate mapping)
- `sequential_basics/` — D Flip-Flop with Synchronous Reset/Enable & 4-Bit Up/Down Counter with Parallel Load (RTL/GLS verification & sequential mapping)
- `fsm/` — Overlapping `1011` Sequence Detectors (Moore vs. Mealy 2-Block FSMs, task-based clocked RTL/GLS verification, & one-hot CMOS mapping)
- `alu/` — Parameterized N-Bit ALU (8 opcodes, `C/V/Z/N` flags, 2,048-vector RTL/GLS verification, & critical path analysis)
- `cpu_datapath/` — Single-Cycle RISC Execution Datapath (4×4 Dual-Read Register File + ALU + Write-Back Mux, hierarchical synthesis & GLS)
- `risc_cpu/` — Autonomous Programmable 4-Bit RISC CPU (12-bit ISA, PC + 8×12 ROM + Control Unit + Datapath, loop/branch RTL & GLS sign-off)
- `risc_cpu_v2/` — 16-Bit Load-Store RISC CPU (PC + 16×16 ROM + Control Unit + ALU + RegFile + 8×4 Data RAM, `LW`/`SW` RTL & GLS sign-off)
- `risc_cpu_pipelined/` — 3-Stage Pipelined RISC CPU (`IF` $\rightarrow$ `ID/EX` $\rightarrow$ `WB`, EX/WB data forwarding, branch flushing, RTL & GLS sign-off)
