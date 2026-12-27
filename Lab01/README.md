# Lab 01: Implementation of Basic Combinational Logic Circuits in FPGA Using Verilog

## 1. Experiment Number and Title
- **Experiment:** Lab 01
- **Title:** Implementation of Basic Combinational Logic Circuits in FPGA Using Verilog
- **Target Hardware:** Altera DE2 Development Board (Cyclone II `EP2C35F672C6`)
- **Toolchain:** Altera Quartus II 9.0

## 2. Objectives
- Understand the complete FPGA design workflow in Quartus II (project creation, RTL coding, pin assignment, synthesis, fitting, timing analysis, and USB-Blaster JTAG programming).
- Model fundamental combinational circuits in Verilog using **Dataflow**, **Behavioral**, and **Gate-Level / Structural** abstraction styles.
- Verify hardware correctness on the Altera DE2 kit using slide switches (`SW[17:0]`), push buttons (`KEY[3:0]`), red LEDs (`LEDR[17:0]`), and green LEDs (`LEDG[7:0]`).

## 3. Design Specifications
Seven combinational experiments are implemented in [`src/Lab1.v`](./src/Lab1.v):
1. **Experiment 1 (`lab1_ex1`) – Basic Logic Gates:** Realizes AND, OR, NOT, NAND, NOR, XOR, and XNOR gates (`allgate_DF`, `allgate_BH`, `allgate_GL`).
2. **Experiment 2 (`lab1_ex2`) – Half Adder:** 1-bit sum and carry-out in dataflow, behavioral, and structural models.
3. **Experiment 3 (`lab1_ex3`) – Full Adder:** 1-bit full adder with carry-in using dataflow, behavioral (`case` and `if-else`), and structural instantiation of two half adders.
4. **Experiment 4 (`lab1_ex4`) – 4-Bit Ripple Carry Adder (RCA):** 4-bit binary addition (`A + B + Cin`) implemented structurally (cascading four 1-bit full adders), in dataflow, and behaviorally.
5. **Experiment 5 (`lab1_ex5`) – 2:1 Multiplexer:** 1-bit 2:1 MUX in dataflow, behavioral, and gate-level structural models.
6. **Experiment 6 (`lab1_ex6`) – 4:1 Multiplexer:** 1-bit 4:1 MUX in structural, dataflow, and behavioral (`case`) models.
7. **Experiment 7 (`lab1_ex7`) – 16:1 Multiplexer:** Hierarchical 16:1 MUX constructed structurally from five 4:1 multiplexers (`mux16to1_STRU`).

## 4. Design Methodology
- Every core building block is coded in multiple Verilog modeling levels to compare readability, synthesis mapping, and LUT resource usage.
- Top-level board wrappers (`lab1_ex1` through `lab1_ex7`) map module inputs/outputs directly to DE2 switches and LEDs using [`src/Lab1.qsf`](./src/Lab1.qsf) and [`src/DE2_pin_assignments_Cyclone_II.csv`](./src/DE2_pin_assignments_Cyclone_II.csv).
- Each experiment is compiled as the top-level entity in Quartus II 9.0, checked for zero synthesis errors, and programmed onto the Cyclone II FPGA via JTAG.

## 5. Source Code Description
| File | Description |
|---|---|
| [`src/Lab1.v`](./src/Lab1.v) | Complete Verilog source containing all dataflow, behavioral, and structural modules and DE2 board wrappers (`lab1_ex1`–`lab1_ex7`). |
| [`src/Lab1.qsf`](./src/Lab1.qsf) | Quartus II project settings and DE2 Cyclone II pin assignments. |
| [`src/DE2_pin_assignments_Cyclone_II.csv`](./src/DE2_pin_assignments_Cyclone_II.csv) | Reference Cyclone II DE2 board pin-assignment table. |

## 6. Simulation Procedure
- Purely combinational modules were validated against exhaustive truth tables (2-input gates, 3-input full adder, 4-bit adder vectors, and MUX selector combinations) and Quartus II Classic Timing Analyzer (`Lab1.tan.rpt`) to verify propagation delay (`tpd`).
- See [`simulation/Lab1.tan.rpt`](./simulation/Lab1.tan.rpt) and [`testbench/README.md`](./testbench/README.md).

## 7. Simulation Results
- **Timing Analysis (`lab1_ex7` – 16:1 MUX):**
  - Worst-case pin-to-pin combinational propagation delay (`tpd`): **13.831 ns** (`SW[16]` to `LEDG[0]`)
  - Failed timing paths: **0**
- Truth-table verification tables for all seven experiments are recorded in the final PDF report.

## 8. Hardware Implementation Results
Synthesized and fitted on **Altera DE2 Cyclone II (`EP2C35F672C6`)** in Quartus II 9.0:

| Metric (`lab1_ex7` – 16:1 MUX) | Value |
|---|---|
| Analysis & Synthesis / Fitter Status | Successful |
| Total Logic Elements | `10 / 33,216` (`< 1%`) |
| Dedicated Logic Registers | `0 / 33,216` (`0%`) |
| Total Pins | `48 / 475` (`10%`) |
| Worst-case `tpd` | `13.831 ns` (`0` failed paths) |

- Board test photographs and Quartus reports are stored in [`evidence/`](./evidence/) and [`evidence/quartus/`](./evidence/quartus/).

## 9. Problems Encountered and Solutions
- **Port-name mismatch when switching top-level wrappers:** Switching between `lab1_ex1`..`lab1_ex7` in a single Quartus project initially triggered unconnected pin warnings for `KEY` on wrappers that only used `SW`. Resolved by matching the exact DE2 pin names in `Lab1.qsf` and setting the active top-level entity before each compile.
- **Incomplete sensitivity list / latch risk in behavioral blocks:** Ensured all behavioral combinational `always @(*)` blocks assign default values or cover every `case` branch to prevent unintended latch inference.

## 10. Conclusion
All seven basic combinational logic circuits were successfully designed in Verilog using dataflow, behavioral, and structural modeling styles, synthesized cleanly in Quartus II 9.0, and verified physically on the Altera DE2 Cyclone II FPGA kit. Complete results and photographs are documented in [`report/TranHuynhTrongDai_EEEEIU22009_Lab1.pdf`](./report/TranHuynhTrongDai_EEEEIU22009_Lab1.pdf).
