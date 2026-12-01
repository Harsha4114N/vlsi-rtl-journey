# VLSI RTL-to-GDSII Design & Verification Portfolio

Complete front-end to back-end digital VLSI portfolio progressing from single-bit Boolean primitives to a **4-Stage Pipelined 32-Bit RISC-V RV32I Microcontroller SoC** with **UART, SPI Master, Hardware Timer, and Machine-Mode CSR Interrupts** taped out to a **zero-violation DRC/LVS/Antenna/STA GDSII layout on SkyWater 130nm (`sky130_fd_sc_hd`)**.

## Repository Structure
1. `libs/` — Educational CMOS standard-cell Liberty (`cmos_cells.lib`) and Verilog behavioral (`cmos_cells.v`) models
2. `full_adder/` — 1-bit Full Adder (Dataflow RTL & testbench)
3. `ripple_carry_adder/` — Parameterized N-bit Ripple Carry Adder (512-vector RTL/GLS verification, Yosys mapping, & `ltp` critical path analysis)
4. `multiplexer/` — 2:1 and 4:1 Multiplexers (Behavioral `always @(*)` RTL, 72-vector RTL/GLS verification, & CMOS gate mapping)
5. `decoder_encoder/` — 2:4 Decoder with Enable & 4:2 Priority Encoder (`casez` RTL, 24-vector RTL/GLS verification, & CMOS gate mapping)
6. `sequential_basics/` — D Flip-Flop with Synchronous Reset/Enable & 4-Bit Up/Down Counter with Parallel Load (RTL/GLS verification & sequential mapping)
7. `fsm/` — Overlapping `1011` Sequence Detectors (Moore vs. Mealy 2-Block FSMs, task-based clocked RTL/GLS verification, & one-hot CMOS mapping)
8. `alu/` — Parameterized N-Bit ALU (8 opcodes, `C/V/Z/N` flags, 2,048-vector RTL/GLS verification, & critical path analysis)
9. `cpu_datapath/` — Single-Cycle RISC Execution Datapath (4×4 Dual-Read Register File + ALU + Write-Back Mux, hierarchical synthesis & GLS)
10. `risc_cpu/` — Autonomous Programmable 4-Bit RISC CPU (12-bit ISA, PC + 8×12 ROM + Control Unit + Datapath, loop/branch RTL & GLS sign-off)
11. `risc_cpu_v2/` — 16-Bit Load-Store RISC CPU (PC + 16×16 ROM + Control Unit + ALU + RegFile + 8×4 Data RAM, `LW`/`SW` RTL & GLS sign-off)
12. `risc_cpu_pipelined/` — 3-Stage Pipelined RISC CPU (`IF` $\rightarrow$ `ID/EX` $\rightarrow$ `WB`, EX/WB data forwarding, branch flushing, RTL & GLS sign-off)
13. `physical_design/` — SkyWater 130nm RTL-to-GDSII Tape-Out (`cpu_top_pipe` at `100 MHz`, post-route SkyWater netlist sim, SDF extraction, & `cpu_top_pipe.gds`)
14. `risc_soc_uart/` — 8-Bit Memory-Mapped UART RISC SoC (`soc_top`, 8N1 UART TX peripheral, polling firmware transmitting `"OK!\n"`, RTL & GLS sign-off)
15. `physical_design_soc/` — Multi-Corner Clean SkyWater 130nm RTL-to-GDSII Tape-Out (`soc_top`, `1,295` stdcells, 0 setup/hold/DRC/LVS violations, & `soc_top.gds`)
16. `rv32i_soc/` — 4-Stage Pipelined 32-Bit RV32I Microcontroller SoC (`rv32_soc_top`, full RV32I ISA, dual-stage forwarding, load-use stalling, SPI Master, Timer, Machine CSR Interrupts, UART, RTL & GLS sign-off)
17. `physical_design_rv32i/` — Zero-Violation SkyWater 130nm RTL-to-GDSII Tape-Out (`rv32_soc_top`, `0.306 mm²` die, `29,130` stdcells, 0 DRC/LVS/Antenna/Setup/Hold violations)
