# RTL-to-GDSII Physical Design (`cpu_top_pipe` on SkyWater 130nm)

End-to-end physical implementation (Synthesis, Floorplanning, Placement, Clock Tree Synthesis, Routing, Parasitic Extraction, STA, DRC, and LVS) of the **3-Stage Pipelined 16-Bit RISC CPU (`cpu_top_pipe`)** using **OpenLane 2 (`v2.3.10`)** and the open-source **SkyWater 130nm PDK (`sky130_fd_sc_hd`)**.

## Post-Route Silicon Sign-Off Summary (`100 MHz` / `10.0 ns` Clock)
| Metric | Value | Sign-Off Status |
| :--- | :---: | :---: |
| **Process Node / Library** | SkyWater 130nm (`sky130_fd_sc_hd`) | Verified |
| **Die Dimensions (`W × H`)** | `120.35 µm × 131.07 µm` (`0.0158 mm²`) | Clean |
| **Core Area & Utilization** | `11,861.4 µm²` (`50.61%` across `725` stdcells) | Clean |
| **Worst Setup Slack (`WNS`)** | `+0.0143 ns` (`+14.3 ps` at `100 MHz`) | **0 Violations** |
| **Worst Hold Slack (`WHS`)** | `+0.1039 ns` (`+103.9 ps`) | **0 Violations** |
| **Worst Clock Skew (Setup / Hold)** | `0.2538 ns` / `-0.2539 ns` | Balanced CTS |
| **Total Routed Wirelength** | `12,146 µm` (`12.15 mm` across `li1`–`met4`) | Clean |
| **Physical Verification** | Magic DRC, Netgen LVS, Antenna Check | **100% Passed** |

## Sign-Off Deliverables (`tapeout_results/`)
- `cpu_top_pipe.gds` — Final foundry-ready GDSII layout (`1.7 MB`)
- `cpu_top_pipe.nl.v` — Post-route physical gate-level Verilog netlist
- `metrics.json` — Complete OpenLane 2 timing, power, area, and routing metrics
