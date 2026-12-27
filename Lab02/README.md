# Lab 02: Arithmetic, Display and Sequential Building Blocks in FPGA Using Verilog and VHDL

## 1. Experiment Number and Title
- **Experiment:** Lab 02
- **Title:** Arithmetic, Display and Sequential Building Blocks in FPGA Using Verilog and VHDL
- **Target Hardware:** Altera DE2 Development Board (Cyclone II `EP2C35F672C6`)
- **Toolchain:** Altera Quartus II 9.0, ModelSim-Altera 6.4a

## 2. Objectives
- Design combinational display decoders (hex-to-7-segment) and a 4-bit ALU with status flags (N, Z, C, V).
- Understand the hardware differences between level-sensitive latches, edge-triggered flip-flops, synchronous vs. asynchronous reset, and clock-enable registers.
- Implement clock-divided BCD counters, shift registers, and Linear Feedback Shift Registers (LFSRs).
- Practice mixed-language HDL design by implementing and simulating a BCD counter in **VHDL** alongside **Verilog** wrappers.

## 3. Design Specifications
| Module / File | Description |
|---|---|
| `lab2_ex1.v` | Hex-to-7-segment decoder driving multi-digit active-low 7-segment displays (`HEX0`–`HEX7`). |
| `lab2_ex2.v` | 4-bit ALU supporting arithmetic/logic operations with status flags (`N`, `Z`, `C`, `V`) displayed on LEDs and 7-segment digits. |
| `lab2_ex3.v` | Comparison of D-latch vs. D flip-flop, synchronous vs. asynchronous reset, and register with enable. |
| `lab2_ex4.v` | Clock-enable tick generator (50 MHz to 1 Hz / selectable rate) driving a 2-digit BCD counter. |
| `lab2_ex5.v` | Universal shift register and maximal-length LFSR pseudo-random pattern generator. |
| `lab2_ex6.v` + `bcd_counter_vhd.vhd` | Mixed-language top-level Verilog wrapper instantiating a VHDL BCD counter (`bcd_counter_vhd`). |
| `lab2_bonus_countdown.v` | Bonus programmable 2-digit countdown timer with start/pause/reload and zero-reached indicator. |

## 4. Design Methodology
- Synchronous sequential design best practices are enforced throughout: a single `CLOCK_50` clock domain constrained by [`src/lab2.sdc`](./src/lab2.sdc), using 1-cycle clock-enable ticks instead of ripple-divided clocks.
- Both Verilog and VHDL blocks are first verified via self-checking testbenches in ModelSim before FPGA synthesis and pin mapping via [`src/lab2.qsf`](./src/lab2.qsf).

## 5. Source Code Description
- **Design files (`src/`):** `lab2_ex1.v`–`lab2_ex6.v`, `lab2_bonus_countdown.v`, `bcd_counter_vhd.vhd`, `lab2.sdc`, `lab2.qsf`.
- **Testbenches (`testbench/`):**
  - `tb_lab2.v` – Unified Verilog testbench covering Experiments 1–5.
  - `tb_bonus_countdown.v` – Testbench verifying countdown timer load, pause, wrap/stop, and alarm flags.
  - `tb_bcd_vhd.vhd` & `tb_bcd_vhd_m93.vhd` – VHDL testbenches (VHDL-93 compatible) for `bcd_counter_vhd.vhd`.

## 6. Simulation Procedure
Run ModelSim-Altera commands from [`simulation/run_sim.txt`](./simulation/run_sim.txt):
```tcl
vlib work
vlog lab2_ex1.v lab2_ex2.v lab2_ex3.v lab2_ex4.v lab2_ex5.v tb_lab2.v
vsim -c tb_lab2 -do "run -all; quit"

vcom -93 bcd_counter_vhd.vhd tb_bcd_vhd_m93.vhd
vsim -c tb_bcd_vhd -do "run -all; quit"
```

## 7. Simulation Results
- All Verilog testbenches (`tb_lab2`, `tb_bonus_countdown`) and VHDL testbenches (`tb_bcd_vhd_m93`) passed functional verification with expected 7-segment patterns, ALU flags, flip-flop/latch timing, BCD wraparound (`9 → 0` with carry), and LFSR sequence cycling.
- Captured simulation waveforms are stored in [`simulation/`](./simulation/).

## 8. Hardware Implementation Results
- All 7 designs (`lab2_ex1` through `lab2_ex6` and `lab2_bonus_countdown`) were compiled cleanly in Quartus II 9.0 for **Cyclone II `EP2C35F672C6`** and physically tested on the Altera DE2 kit.
- Example Quartus Fitter summary (`lab2_ex3`): `17 / 33,216 LEs (< 1%)`, `10 registers`, `106 pins`, `0` memory bits.
- Eight DE2 hardware test photographs and Quartus compilation summaries are stored in [`evidence/`](./evidence/) and [`evidence/quartus/`](./evidence/quartus/).

## 9. Problems Encountered and Solutions
- **VHDL-2008 vs. VHDL-93 compatibility in ModelSim-Altera 6.4a:** ModelSim 6.4a defaults to VHDL-93; created `tb_bcd_vhd_m93.vhd` compatible with `-93` compilation flags so simulation runs cleanly without syntax errors.
- **Active-low DE2 push buttons (`KEY`) and 7-segment displays (`HEX`):** Inverted active-low key inputs internally and verified active-low segment encoding (`0` = LED ON) to avoid inverted digits on the DE2 board.

## 10. Conclusion
Lab 02 established the essential arithmetic, display, and synchronous sequential building blocks in both Verilog and VHDL, verified through ModelSim simulation and DE2 FPGA hardware execution. Full analysis is documented in [`report/Lab2_Report_Arithmetic_Display_Sequential_FPGA.pdf`](./report/Lab2_Report_Arithmetic_Display_Sequential_FPGA.pdf).
