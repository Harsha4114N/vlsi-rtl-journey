# 8-Bit Memory-Mapped UART RISC System-on-Chip (`soc_top`)

3-stage pipelined 8-bit RISC processor (`IF` $\rightarrow$ `ID/EX` $\rightarrow$ `WB`) with a 20-bit instruction word (`imem_32x20`), EX/WB data forwarding, branch flushing, 4×8 Register File, 8×8 Data RAM, and a memory-mapped **8N1 UART Serial Transmitter (`uart_tx`)**.

## Memory-Mapped I/O (MMIO) Address Map
| Address (`addr[3:0]`) | Peripheral | Access | Function |
| :---: | :--- | :---: | :--- |
| `0x0` – `0x7` | **8×8 Data RAM (`dmem_8x8`)** | `LW` / `SW` | Byte-addressable general-purpose RAM (`64 DFF` bits) |
| `0x8` | **UART TX Data (`uart_tx`)** | `SW` (Write) | Triggers 8N1 serial frame (`Start + 8 LSB-first bits + Stop`) |
| `0x9` | **UART Status (`uart_busy`)** | `LW` (Read) | Returns `{7'd0, uart_busy}` for firmware transmit polling |

## Verification
Verified in both behavioral RTL simulation (`soc_sim.out`) and CMOS standard-cell Gate-Level Simulation (`soc_gls.out`): firmware polls `UART_STATUS` via `LW` + `BEQ` loops and transmits `"OK!\n"` (`0x4F, 0x4B, 0x21, 0x0A`) bit-by-bit over `uart_tx` in `670` clock cycles.
