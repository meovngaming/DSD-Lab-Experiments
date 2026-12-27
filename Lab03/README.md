# Lab 03: Finite State Machines, Controller-Datapath Design and Memories (ROM, RAM) in FPGA Using Verilog and VHDL

## 1. Experiment Number and Title
- **Experiment:** Lab 03
- **Title:** Finite State Machines, Controller-Datapath Design and Memories (ROM, RAM) in FPGA Using Verilog and VHDL
- **Target Hardware:** Altera DE2 Development Board (Cyclone II `EP2C35F672C6`)
- **Toolchain:** Altera Quartus II 9.0, ModelSim-Altera 6.4a

## 2. Objectives
- Design robust asynchronous button input conditioning (2-FF synchronizer, debouncer, and rising/falling edge detector).
- Implement and compare **Moore** and **Mealy** Finite State Machines (FSMs) in both Verilog and VHDL.
- Partition a digital system cleanly into a **Controller (FSM)** and **Datapath** (traffic-light controller).
- Infer and utilize on-chip **ROM** (message scroller) and **RAM** (button/switch event recorder and playback) in Quartus II.

## 3. Design Specifications
| Experiment | Top Module | Description |
|---|---|---|
| Ex. 1 | `lab3_ex1` | 2-FF synchronizer + debouncer + single-cycle edge-detector pulse generator (`key_pulse.v`): one press produces exactly one clock-cycle pulse. |
| Ex. 2 | `lab3_ex2` / `lab3_ex2_vhd` | Overlapping `"1011"` serial sequence detector comparing Moore and Mealy FSMs in Verilog (`lab3_ex2.v`) and Moore FSM in VHDL (`seq1011_moore_vhd.vhd`). |
| Ex. 3 | `lab3_ex3` | Traffic-light controller separated into an FSM controller and programmable timer datapath with pedestrian/emergency handling. |
| Ex. 4 | `lab3_ex4` | ROM-based scrolling message display across 7-segment indicators (`HEX0`–`HEX7`) with speed/pause controls. |
| Ex. 5 | `lab3_ex5` | Synchronous RAM-based sequence recorder and playback engine (`128` memory bits inferred on Cyclone II). |

## 4. Design Methodology
- Clean two-process / three-process synchronous FSM coding style with explicit next-state logic and safe default transitions.
- Shared reusable utilities (`lab3_common.v`, `key_pulse.v`) avoid code duplication across experiments.
- TimeQuest timing constraints defined in [`src/lab3.sdc`](./src/lab3.sdc) for the 50 MHz system clock (`CLOCK_50`).

## 5. Source Code Description
- **Verilog & VHDL Sources (`src/`):** `key_pulse.v`, `lab3_common.v`, `lab3_ex1.v`, `lab3_ex2.v`, `lab3_ex2_vhd.v`, `lab3_ex3.v`, `lab3_ex4.v`, `lab3_ex5.v`, `seq1011_moore_vhd.vhd`, `lab3.sdc`, `lab3.qsf`.
- **Testbenches (`testbench/`):**
  - `tb_lab3.v` – Comprehensive Verilog testbench testing Experiments 1–5 (synchronizer, Moore/Mealy `"1011"` overlap detection, traffic light timing, ROM scroller, RAM record/playback).
  - `tb_seq1011_vhd.vhd` – Self-checking VHDL testbench for `seq1011_moore_vhd.vhd`.

## 6. Simulation Procedure
Both Verilog and VHDL simulations were executed in ModelSim-Altera 6.4a, generating text logs (`sim_verilog.log`, `sim_vhdl.log`), VCD dump (`tb_lab3.vcd`), and waveform captures (`simulation/waveforms/ms_ex1.png`–`ms_ex5.png`).

## 7. Simulation Results
- [`simulation/sim_verilog.log`](./simulation/sim_verilog.log): All five Verilog experiment test suites passed with zero mismatches.
- [`simulation/sim_vhdl.log`](./simulation/sim_vhdl.log): VHDL Moore `"1011"` sequence detector passed all overlapping and non-overlapping test vectors.
- Waveforms for each exercise (`ms_ex1.png`, `ms_ex2.png`, `ms_ex2_vhd.png`, `ms_ex3.png`, `ms_ex4.png`, `ms_ex5.png`) are available in [`simulation/waveforms/`](./simulation/waveforms/).

## 8. Hardware Implementation Results
Compiled in Quartus II 9.0 for **Altera DE2 Cyclone II (`EP2C35F672C6`)**:

| Experiment | Top Entity | Logic Elements (LEs) | Registers | Memory Bits | Status |
|---|---|---:|---:|---:|---|
| Ex. 1 | `lab3_ex1` | `88 / 33,216` (`< 1%`) | `46` | `0` | Successful |
| Ex. 2 (Verilog) | `lab3_ex2` | `53 / 33,216` (`< 1%`) | `28` | `0` | Successful |
| Ex. 2 (VHDL) | `lab3_ex2_vhd` | `53 / 33,216` (`< 1%`) | `28` | `0` | Successful |
| Ex. 3 | `lab3_ex3` | `139 / 33,216` (`< 1%`) | `60` | `0` | Successful |
| Ex. 4 | `lab3_ex4` | `257 / 33,216` (`< 1%`) | `155` | `0` | Successful |
| Ex. 5 | `lab3_ex5` | `120 / 33,216` (`< 1%`) | `44` | `128` | Successful |

- **TimeQuest Timing (`lab3_ex5`, `CLOCK_50`):** Slow Model Setup Slack = `+15.050 ns` (`TNS = 0.000`), Hold Slack = `+0.391 ns` (`TNS = 0.000`).
- Architecture diagrams, Quartus summary charts, and five DE2 hardware photos are in [`evidence/`](./evidence/).

## 9. Problems Encountered and Solutions
- **Mechanical button bounce causing multiple state transitions:** Solved by chaining a 2-FF synchronizer with a counter-based debouncer and single-cycle edge pulse generator (`key_pulse.v`).
- **One-cycle latency difference between Mealy and Moore outputs:** Observed in `ms_ex2.png` that the Mealy output asserts immediately on the final `'1'` bit whereas the Moore output asserts on the next rising clock edge; verified overlapping pattern `1011011` triggers twice in both designs.

## 10. Conclusion
All five FSM, controller-datapath, ROM, and RAM experiments were verified in ModelSim and successfully implemented on the Altera DE2 Cyclone II FPGA with positive setup/hold timing margins. See [`report/Lab3_Report_FSM_Controller_Datapath_Memories_FPGA_final.pdf`](./report/Lab3_Report_FSM_Controller_Datapath_Memories_FPGA_final.pdf).
