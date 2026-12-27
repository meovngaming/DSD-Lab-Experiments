# Digital System Design Laboratory Experiments

A structured GitHub repository containing all eight laboratory experiments for the **Digital System Design Laboratory** course, progressing from basic combinational and sequential circuits to single-cycle, multicycle, and 5-stage pipelined MIPS and RISC-V processors implemented on Altera/Intel FPGA kits.

---

## Student & Course Information

| Field | Details |
|---|---|
| **Student Name** | Trần Huỳnh Trọng Đài |
| **Student ID** | `EEEEIU22009` |
| **GitHub Username** | [@meovngaming](https://github.com/meovngaming) |
| **Email** | `eeeeiu22009@student.hcmiu.edu.vn` |
| **Course Name** | Digital System Design Laboratory |
| **Institution** | School of Electrical Engineering, International University – VNU-HCMC |
| **Course Instructor** | Vo Minh Thanh, M.Eng |
| **Semester** | Semester I – Academic Year 2026–2027 |
| **Target Hardware** | Altera DE2 (Cyclone II `EP2C35F672C6`), Terasic DE10-Standard (Cyclone V `5CSXFC6D6F31C6`) |
| **EDA Toolchain** | Quartus II 9.0 / Quartus Prime Lite, ModelSim-Altera 6.4a, Icarus Verilog, Python 3 |

---

## Course Objectives

Through these eight laboratory experiments, students develop hands-on digital hardware engineering skills:

1. Model combinational and sequential digital circuits in **Verilog HDL** and **VHDL** using dataflow, behavioral, and structural styles.
2. Design, simulate, and verify finite state machines (Moore/Mealy), controller-datapath architectures, and on-chip memories (ROM/RAM).
3. Construct and verify complete 32-bit processor microarchitectures step by step: **Single-Cycle MIPS**, **Multicycle MIPS**, **5-Stage Pipelined MIPS**, and **5-Stage Pipelined RISC-V (RV32I)** with data forwarding, load-use stalling, and control-hazard flushing.
4. Build self-checking testbenches backed by Python golden models, constrained-random tests, and fault-injection/mutation analysis.
5. Synthesize, constrain timing (SDC/TAN/TimeQuest), assign pins, program, and validate digital designs on physical FPGA development kits.
6. Maintain reproducible engineering documentation and version-controlled source code using Git and GitHub.

---

## Summary of Laboratory Experiments

| Experiment | Title | Target FPGA Kit | Status |
|---|---|---|---|
| [Lab01](./Lab01) | Implementation of Basic Combinational Logic Circuits in FPGA Using Verilog | Altera DE2 (Cyclone II) | **Completed** |
| [Lab02](./Lab02) | Arithmetic, Display and Sequential Building Blocks in FPGA Using Verilog and VHDL | Altera DE2 (Cyclone II) | **Completed** |
| [Lab03](./Lab03) | Finite State Machines, Controller-Datapath Design and Memories (ROM, RAM) in FPGA Using Verilog and VHDL | Altera DE2 (Cyclone II) | **Completed** |
| [Lab04](./Lab04) | Basic Building Blocks of the Single-Cycle Microprocessor on FPGA | Terasic DE10-Standard (Cyclone V) | **In Progress** *(awaiting final PDF report)* |
| [Lab05](./Lab05) | Single-Cycle MIPS Microprocessor Design Using Verilog on Altera DE2 FPGA Kit | Altera DE2 (Cyclone II) | **Completed** |
| [Lab06](./Lab06) | Design of a Multicycle MIPS Microprocessor on an FPGA Kit | Altera DE2 (Cyclone II) | **In Progress** *(awaiting final PDF report)* |
| [Lab07](./Lab07) | Design of a Pipelined MIPS Processor on an FPGA Kit | Altera DE2 (Cyclone II) | **Completed** |
| [Lab08](./Lab08) | Design of a Pipelined RISC-V Processor on an FPGA Kit | Altera DE2 (Cyclone II) | **Completed** |

---

## Repository Directory Structure

```text
DSD-Lab-Experiments/
│
├── README.md
├── .gitignore
│
├── Lab01/                      # Basic Combinational Logic Circuits (Verilog)
│   ├── README.md
│   ├── src/                    # HDL design files & Quartus pin assignments (.qsf, .csv)
│   ├── testbench/              # Verification notes / testbench files
│   ├── simulation/             # Timing reports / waveforms / logs
│   ├── evidence/               # FPGA board test photos & Quartus synthesis/fit summaries
│   └── report/                 # Final PDF lab report
│
├── Lab02/                      # Arithmetic, Display & Sequential Building Blocks (Verilog & VHDL)
│   ├── README.md
│   ├── src/
│   ├── testbench/
│   ├── simulation/
│   ├── evidence/
│   └── report/
│
├── Lab03/                      # FSMs, Controller-Datapath & ROM/RAM Memories (Verilog & VHDL)
│   ├── README.md
│   ├── src/
│   ├── testbench/
│   ├── simulation/
│   ├── evidence/
│   └── report/
│
├── Lab04/                      # Single-Cycle Processor Building Blocks (DE10-Standard)
│   ├── README.md
│   ├── src/
│   ├── testbench/
│   ├── simulation/
│   ├── evidence/
│   └── report/
│
├── Lab05/                      # Single-Cycle MIPS Microprocessor (DE2 Cyclone II)
│   ├── README.md
│   ├── src/
│   ├── testbench/
│   ├── simulation/
│   ├── evidence/
│   └── report/
│
├── Lab06/                      # Multicycle MIPS Microprocessor (DE2 Cyclone II)
│   ├── README.md
│   ├── src/
│   ├── testbench/
│   ├── simulation/
│   ├── evidence/
│   └── report/
│
├── Lab07/                      # 5-Stage Pipelined MIPS Processor (DE2 Cyclone II)
│   ├── README.md
│   ├── src/
│   ├── testbench/
│   ├── simulation/
│   ├── evidence/
│   └── report/
│
└── Lab08/                      # 5-Stage Pipelined RISC-V Processor (DE2 Cyclone II)
    ├── README.md
    ├── src/
    ├── testbench/
    ├── simulation/
    ├── evidence/
    └── report/
```

---

## Quick Verification Overview

- **Labs 01–03:** Combinational gates, adders, multiplexers, 7-segment display decoders, 4-bit ALU, counters (Verilog & VHDL), Moore/Mealy `"1011"` sequence detectors, traffic-light controller, ROM message scroller, and RAM recorder — all verified in simulation and tested on the Altera DE2 Cyclone II kit.
- **Labs 04–05:** Modular MIPS datapath blocks (DE10-Standard) integrated into a complete 32-bit Single-Cycle MIPS processor (`6,769 LEs` on DE2 Cyclone II) passing all self-checking testbenches (`memfile`, `fib`, `prog_b_alu`, `prog_c_mem`, `prog_d_branch`, and Exp. 6 extensions `ori`, `slti`, `bne`, `jal`, `jr`).
- **Lab 06:** Multicycle MIPS processor with unified memory and 12-state controller FSM passing 23/23 simulation testbenches (`0 errors`, `mem[84] = 7` in 62 cycles).
- **Lab 07:** 5-Stage Pipelined MIPS processor built incrementally (Labs 1–13) with forwarding, load-use stalling, branch stalls/flushes, and 100% fault-injection detection (`lab12_faults.log`).
- **Lab 08:** 5-Stage Pipelined RISC-V (RV32I) processor built across 9 stages (Lab Exercises 0–18), passing 200/200 constrained-random programs (`11,294` instructions, `0` failures, avg CPI `1.112`), mutation testing, `bne`/`jalr` extensions, and Altera DE2 Cyclone II synthesis (`5,616 LEs`, `Fmax = 71.13 MHz`, `0` failed timing paths).
