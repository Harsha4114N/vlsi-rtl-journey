# 4-Stage Pipelined 32-Bit RV32I Microcontroller SoC (`rv32_soc_top`)

4-stage pipelined **RISC-V RV32I** processor (`IF` $\rightarrow$ `ID/EX` $\rightarrow$ `MEM` $\rightarrow$ `WB`) featuring standard binary instruction decoding (`LUI`, `AUIPC`, `JAL`, `JALR`, `BEQ`–`BGEU`, `LW`, `SW`, `ADDI`–`SRAI`, `ADD`–`AND`, `EBREAK`), dual-stage `MEM`/`WB` data forwarding, automatic 1-cycle load-use hazard stalling, Machine-Mode CSR interrupt/trap handling (`mstatus`, `mie`, `mtvec`, `mepc`, `mcause`, `mip`, `MRET`), and memory-mapped **UART**, **SPI Master**, and **Timer** peripherals.

## Memory-Mapped I/O (MMIO) Address Map
| Address (`addr[31:0]`) | Peripheral / Register | Access | Hardware Function |
| :---: | :--- | :---: | :--- |
| `0x0000_0000`–`0x0000_003F` | **16×32 Data RAM (`rv32_dmem`)** | `LW` / `SW` | 64-byte synchronous word-addressable RAM |
| `0x1000_0000` / `0x1000_0004` | **`UART_TX` / `UART_STATUS`** | `SW` / `LW` | 8N1 serial transmitter (`wdata[7:0]`) & busy flag |
| `0x1000_0010` / `0x1000_0014` | **`SPI_TX` / `SPI_STATUS`** | `SW` / `LW` | Full-duplex Mode-0 SPI Master (`SCLK`, `MOSI`, `MISO`, `CS_N`) |
| `0x1000_0018` | **`SPI_RX`** | `LW` | Received 8-bit SPI slave byte (`{24'd0, rx_data}`) |
| `0x1000_0020` / `0x1000_0024` | **`TIMER_CMP` / `TIMER_CNT`** | `LW` / `SW` | Triggers Machine Timer Interrupt (`mcause = 0x8000_0007`) |

## Verification
Verified in both behavioral RTL simulation (`rv32_soc_sim.out`) and CMOS standard-cell Gate-Level Simulation (`rv32_soc_gls.out`): executes full-duplex SPI command/response (`0x9F` $\rightarrow$ `0x3C`), services both a preemptive **Timer IRQ** (`'T'`) and an asynchronous **External IRQ** (`'E'`) via `mtvec`/`MRET`, verifies RAM read-back, and halts cleanly on `EBREAK` in `646` clock cycles.
