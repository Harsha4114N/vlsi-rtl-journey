# RTL-to-GDSII Physical Design: 8-Bit UART RISC SoC (`soc_top`)

Full back-end physical implementation (Synthesis, Floorplanning, Placement, Clock Tree Synthesis, Routing, Parasitic RC Extraction, Multi-Corner STA, DRC, and LVS) of `soc_top` on **SkyWater 130nm (`sky130_fd_sc_hd`)** using **OpenLane 2 (`v2.3.10`)**.

## Multi-Corner Silicon Sign-Off Summary (`83.3 MHz` / `12.0 ns` Clock)
| Metric | Value | Sign-Off Status |
| :--- | :---: | :---: |
| **Process Node / Library** | SkyWater 130nm (`sky130_fd_sc_hd`) | Verified |
| **Die Dimensions (`W × H`)** | `158.60 µm × 169.32 µm` (`0.0269 mm²`) | Clean |
| **Core Area & Utilization** | `21,620.7 µm²` (`49.22%` across `1,295` stdcells) | Clean |
| **Worst Setup Slack (`WNS`)** | `+0.0888 ns` (`+88.8 ps` across all PVT corners) | **0 Violations** |
| **Worst Hold Slack (`WHS`)** | `+0.1030 ns` (`+103.0 ps`) | **0 Violations** |
| **Worst Clock Skew (Setup / Hold)** | `0.2624 ns` / `-0.2625 ns` | Balanced CTS |
| **Total Routed Wirelength** | `25,633 µm` (`25.63 mm` across `li1`–`met4`) | Clean |
| **Physical Verification** | Magic DRC, Netgen LVS, Antenna Check | **100% Passed** |
