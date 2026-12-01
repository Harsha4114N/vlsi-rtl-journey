# RTL-to-GDSII Physical Design: 4-Stage 32-Bit RV32I SoC (`rv32_soc_top`)

Full back-end physical implementation (Synthesis, Floorplanning, Placement, Clock Tree Synthesis, Input/Heuristic Diode Insertion, `met5` Routing, Parasitic RC Extraction, Multi-Corner STA, DRC, and LVS) of `rv32_soc_top` on **SkyWater 130nm (`sky130_fd_sc_hd`)** using **OpenLane 2 (`v2.3.10`)**.

## Zero-Violation Silicon Sign-Off Summary (`40.0 MHz` / `25.0 ns` Clock)
| Metric | Value | Sign-Off Status |
| :--- | :---: | :---: |
| **Process Node / Library** | SkyWater 130nm (`sky130_fd_sc_hd`) | Verified |
| **Die Dimensions (`W × H`)** | `548.17 µm × 558.89 µm` (`0.306 mm²`) | Clean |
| **Core Area & Utilization** | `287,650 µm²` (`61.11%` across `29,130` stdcells) | Clean |
| **Worst Setup Slack (`WNS`)** | `+1.0311 ns` (`+1,031.1 ps` across all PVT corners) | **0 Violations** |
| **Worst Hold Slack (`WHS`)** | `+0.1091 ns` (`+109.1 ps` across all PVT corners) | **0 Violations** |
| **Worst Clock Skew (Setup / Hold)** | `0.3069 ns` / `-0.3071 ns` | Balanced CTS |
| **Total Routed Wirelength** | `569,543 µm` (`569.54 mm` across `li1`–`met5`) | Clean |
| **Physical Verification** | Magic DRC, Netgen LVS, Antenna Check | **100% Passed (0 Violations)** |
