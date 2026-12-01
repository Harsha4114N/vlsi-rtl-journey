# RTL-to-GDSII Physical Design: 32-Bit RV32I SoC (`rv32_soc_top`)

Full back-end physical implementation (Synthesis, Floorplanning, Placement, Clock Tree Synthesis, Heuristic Diode Insertion, Routing, Parasitic RC Extraction, STA, DRC, and LVS) of `rv32_soc_top` on **SkyWater 130nm (`sky130_fd_sc_hd`)** using **OpenLane 2 (`v2.3.10`)**.

## Silicon Implementation Summary
| Metric | Value | Sign-Off Status |
| :--- | :---: | :---: |
| **Process Node / Library** | SkyWater 130nm (`sky130_fd_sc_hd`) | Verified |
| **Die Dimensions (`W × H`)** | `530.20 µm × 540.92 µm` (`0.287 mm²`) | Clean |
| **Core Area & Utilization** | `268,157 µm²` (`62.73%` across `28,077` stdcells) | Clean |
| **Worst Hold Slack (`WHS`)** | `+0.1070 ns` (`+107.0 ps` across all PVT corners) | **0 Violations** |
| **Worst Setup Slack (`WNS`)** | `-4.9566 ns` @ `24.0 ns` (`28.96 ns` `ss_100C_1v60` critical path) | Flat DFF RF/RAM bound |
| **Total Routed Wirelength** | `552,024 µm` (`552.02 mm` across `li1`–`met4`) | Clean |
| **Physical Verification** | Magic DRC & Netgen LVS | **100% Passed** (`1` antenna net) |
