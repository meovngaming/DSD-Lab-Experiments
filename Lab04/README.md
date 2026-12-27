# Lab 04: Basic Building Blocks of the Single-Cycle Microprocessor on FPGA

> **Status:** `In Progress` — All RTL modules, board wrappers for DE10-Standard, testbenches, VCD waveforms, and Quartus synthesis summaries are complete and uploaded; final PDF laboratory report is pending hardware test photos.

## 1. Experiment Number and Title
- **Experiment:** Lab 04
- **Title:** Basic Building Blocks of the Single-Cycle Microprocessor on Terasic DE10-Standard FPGA
- **Target Hardware:** Terasic DE10-Standard (Intel Cyclone V SX `5CSXFC6D6F31C6`)
- **Toolchain:** Intel Quartus Prime Lite, Icarus Verilog / ModelSim, Python 3

## 2. Objectives
- Design and unit-test every combinational and sequential datapath component required for a 32-bit MIPS single-cycle processor.
- Port and adapt the board-level wrappers from DE2-115 (18 switches, 8 HEX) to **Terasic DE10-Standard** (10 switches `SW[9:0]`, 10 `LEDR[9:0]`, 6 `HEX[5:0]`, 4 `KEY[3:0]`).
- Assemble and verify an R-type instruction stream using a custom Python MIPS assembler (`mipsasm.py`).

## 3. Design Specifications
Ten progressive hardware exercises (`lab4_e1_top` through `lab4_e10_top`):
1. **Ex. 1 (`flopr`, `flopenr`):** 32-bit resettable PC register with enable.
2. **Ex. 2 (`adder`):** 32-bit combinational adder.
3. **Ex. 3 (`pc_inc`):** Program Counter incrementer (`PC = PC + 4`).
4. **Ex. 4 (`imem`):** Word-addressed instruction memory initialized from `lab4_prog.dat`.
5. **Ex. 5 (`fetch`):** Complete instruction fetch stage (`pc_inc` + `imem`).
6. **Ex. 6 (`mux2`, `signext`, `sl2`):** Parameterized 2:1 multiplexer, 16-to-32-bit sign extender, and shift-left-2 unit.
7. **Ex. 7 (`regfile`):** 32 × 32-bit three-port register file (`$0` hardwired to zero).
8. **Ex. 8 (`alu`):** 32-bit ALU supporting ADD, SUB, AND, OR, SLT with `zero` flag.
9. **Ex. 9 (`dmem`):** Word-addressed synchronous-write / combinational-read data memory.
10. **Ex. 10 (`rtype_dp`):** Integrated R-type execution datapath (`regfile` + `mux2` + `alu`).

## 4. Design Methodology
- Bottom-up modular design: each primitive in [`src/rtl/`](./src/rtl/) has a dedicated self-checking testbench in [`testbench/`](./testbench/).
- Board wrappers in [`src/board/`](./src/board/) reuse `lab4_board.v` (debouncer, hex7seg drivers, and view multiplexing) to inspect 32-bit values cleanly on DE10-Standard's six 7-segment displays (`HEX5:0`).

## 5. Source Code Description
| Directory / File | Description |
|---|---|
| [`src/rtl/`](./src/rtl/) | 13 core Verilog RTL modules (`adder.v`, `alu.v`, `dmem.v`, `fetch.v`, `flopenr.v`, `flopr.v`, `imem.v`, `mux2.v`, `pc_inc.v`, `regfile.v`, `rtype_dp.v`, `signext.v`, `sl2.v`). |
| [`src/board/`](./src/board/) | DE10-Standard top-level wrappers (`lab4_e1_top.v`–`lab4_e10_top.v`), shared board utilities (`lab4_board.v`), and timing constraints (`lab4.sdc`). |
| [`src/prog/`](./src/prog/) | MIPS assembly test program (`lab4_prog.asm`), assembled hex (`lab4_prog.dat`), golden trace (`lab4_prog_trace.tv`), and Python assembler (`mipsasm.py`). |
| [`src/lab4.qsf`](./src/lab4.qsf) | Quartus Prime project settings and Cyclone V DE10-Standard pin assignments. |
| [`testbench/`](./testbench/) | 12 Verilog testbenches (`tb_*.v`) and ALU test vector table (`alu.tv`). |

## 6. Simulation Procedure
Run all unit and board-level testbenches using [`simulation/run_all.sh`](./simulation/run_all.sh) (Icarus Verilog) or ModelSim:
```sh
sh simulation/run_all.sh
```

## 7. Simulation Results
- Functional waveforms generated and stored in [`simulation/`](./simulation/): `flopenr.vcd`, `pc_inc.vcd`, `fetch.vcd`, `dmem.vcd`, `rtype_dp.vcd`, and ModelSim `transcript`.
- Unit testbenches verify register reset/enable priority, ALU 16-vector coverage (`alu.tv`), `$0` write protection in `regfile`, instruction fetching from `lab4_prog.dat`, and R-type datapath execution.

## 8. Hardware Implementation Results
Compiled in Quartus Prime Lite for **Terasic DE10-Standard Cyclone V (`5CSXFC6D6F31C6`)** (see [`evidence/quartus/`](./evidence/quartus/)):

| Metric (`lab4_e2_top`) | Value |
|---|---|
| Family / Device | Cyclone V / `5CSXFC6D6F31C6` |
| Logic Utilization (ALMs) | `35 / 41,910` (`< 1%`) |
| Total Registers | `22` |
| Total Pins | `67 / 499` (`13%`) |
| TimeQuest Worst Setup Slack | `+16.846 ns` (`0` failed paths) |
| TimeQuest Worst Hold Slack | `+0.462 ns` (`0` failed paths) |

## 9. Problems Encountered and Solutions
- **Hardware I/O differences between DE2-115 and DE10-Standard:** DE10-Standard provides only 10 switches (`SW[9:0]`), 10 red LEDs (`LEDR[9:0]`), and 6 HEX digits (`HEX5:0`) instead of 18 switches and 8 HEX digits. Solved by redesigning `lab4_e1_top.v`–`lab4_e10_top.v` to paginate 32-bit signals cleanly across `HEX5:0` and `LEDR[9:0]`, and updating all pin locations to 3.3-V LVTTL in `lab4.qsf`.

## 10. Conclusion
All 10 single-cycle microprocessor building blocks and their DE10-Standard top-level wrappers have been implemented, simulated, and compiled cleanly with positive timing margins. Final PDF report and physical board photos will be added to [`report/`](./report/) and [`evidence/`](./evidence/) once completed.
