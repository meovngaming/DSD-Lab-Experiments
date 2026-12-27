# Lab 08: Design of a Pipelined RISC-V Processor on an FPGA Kit

## 1. Experiment Number and Title
- **Experiment:** Lab 08
- **Title:** Design of a Pipelined RISC-V Processor on an FPGA Kit
- **Target Hardware:** Altera DE2 Development Board (Cyclone II `EP2C35F672C6`)
- **Toolchain:** Altera Quartus II 9.0, ModelSim-Altera 6.4a, Python 3

## 2. Objectives
- Design and assemble a complete **5-stage Pipelined RISC-V (RV32I)** processor across nine verified incremental steps (Lab Exercises 0–18).
- Implement RV32I immediate decoding (`extend.v` for I, S, B, J types), ALU, 32-register file (`x0` hardwired to 0), pipelined control unit, and complete forwarding/stalling/flushing hazard unit.
- Perform rigorous verification combining unit tests, directed hazard tests, **200 constrained-random RV32I programs**, and **18-mutant mutation analysis**.
- Implement, time-close, and test both component demos (`LAB0`–`LAB5`) and the full pipelined RISC-V processor (`LAB17`) on the **Altera DE2 Cyclone II** FPGA kit.
- Extend the processor with `bne` and `jalr` instructions (Lab Exercise 18).

## 3. Design Specifications
- **ISA Subset (RV32I):** `lw`, `sw`, `add`, `sub`, `and`, `or`, `slt`, `addi`, `andi`, `ori`, `slti`, `beq`, `jal`; extended in [`src/ext/`](./src/ext/) with `bne` and `jalr`.
- **Nine-Step Incremental Pipeline (`src/steps/` → `src/rtl/`):**
  - Steps 1–5 (Labs 7–11): Fetch → Decode + RegFile → Control + Extend → Execute → Memory.
  - Step 6 (Lab 12): Full 5-stage pipeline without hazard unit (passes `riscvtest_nops`).
  - Step 7 (Lab 13): Add EX-stage forwarding (`forward.v`) — passes `riscvtest_fwd` & `t1_forward`.
  - Step 8 (Lab 14): Add load-use stall (`hazard_ls.v`) — passes `t2_lwstall`.
  - Step 9 (Lab 15): Add control-hazard branch/jump flushing (`hazard.v`) — passes all directed tests and textbook `riscvtest`.
- **FPGA Implementation (Lab 17):** Interactive DE2 Cyclone II wrapper (`top_de2.v`, `cpu_board.v`, `imem_rom_de2.v`) supporting single-step and continuous execution, register/memory inspection (`Mem[100] = 0x0019`), and 5 standalone component demos (`LAB0`, `LAB1`, `LAB2`, `LAB3`, `LAB5`).

## 4. Design Methodology
- Built an end-to-end Python toolchain ([`src/tools/`](./src/tools/)): custom RV32I assembler (`rvasm.py`), cycle-accurate golden reference simulator (`rvgold.py`), stage table generator (`step_expect.py`), constrained-random program generator (`rand_test.py`), mutation tester (`mutate.py`), and automated ModelSim driver (`run_modelsim.py`).
- Followed strict single-clock synchronous FPGA methodology on Cyclone II with clean timing closure (`0` failed timing paths).

## 5. Source Code Description
| Directory / File | Description |
|---|---|
| [`src/rtl/`](./src/rtl/) | Complete 5-stage pipelined RISC-V core (19 Verilog files: `top.v`, `riscv.v`, `controller.v`, `maindec.v`, `aludec.v`, `datapath.v`, `hazard.v`, `extend.v`, `alu.v`, `regfile.v`, `imem.v`, `dmem.v`, `flopr/c`, `flopenr/c`, `mux2/3`, `adder.v`). |
| [`src/steps/`](./src/steps/) | Incremental pipeline stages (`step1_fetch.v`–`step8_stall.v`, `forward.v`, `hazard_ls.v`). |
| [`src/ext/`](./src/ext/) | Lab 18 `bne` and `jalr` ISA extension (`controller.v`, `datapath.v`, `maindec.v`, `riscv.v`). |
| [`src/fpga/`](./src/fpga/) | Altera DE2 Cyclone II wrappers (`top_de2.v`, `top_de2_lab0..lab17.v`, `cpu_board.v`, `imem_rom_de2.v`, `lab_demos.v`, `debounce.v`, `hex7seg.v`) plus DE10-Lite / Basys 3 files. |
| [`src/tests/`](./src/tests/) & [`src/tests_ext/`](./src/tests_ext/) | Directed RV32I assembly tests (`riscvtest`, `t1_forward`, `t2_lwstall`, `t3_branch`, `t4_bne`, `t5_call`). |
| [`src/tools/`](./src/tools/) | Python assembler, golden model, ModelSim runner, constrained-random & mutation test scripts. |
| [`testbench/`](./testbench/) | 18 self-checking Verilog testbenches (`tb_*.v`, `testbench.v`). |

## 6. Simulation Procedure
Run the complete regression suite (Labs 1–18) via ModelSim (`src/tools/run_modelsim.py`) or Icarus Verilog (`simulation/run_all.sh`):
```sh
python src/tools/run_modelsim.py
```

## 7. Simulation Results
Verified across all 19 lab exercises (see [`simulation/logs/run_all.log`](./simulation/logs/run_all.log) and [`simulation/modelsim_logs/`](./simulation/modelsim_logs/)):
- **Unit & Incremental Steps (Labs 1–14):** All unit testbenches (`tb_flops`, `tb_mux`, `tb_extend`, `tb_alu`, `tb_regfile`, `tb_mem`, `tb_decoders`, `tb_controller`, `tb_hazard`) and step checks (`tb_step1`–`tb_step5`, Step 6–8 staircase matrix) **PASS**.
- **Complete Processor (Lab 15):**
  - `PASS sim/riscvtest` (16 events, last cycle 26), `PASS sim/t1_forward` (14 events, cycle 18), `PASS sim/t2_lwstall` (19 events, cycle 29), `PASS sim/t3_branch` (18 events, cycle 50).
  - Textbook testbench: **`Simulation succeeded (cycle 25)`** (`Mem[100] = 25 = 0x19`).
- **Constrained-Random & Mutation Verification (Lab 16):**
  - **200 / 200 random RV32I programs PASS** (`0` failures across `11,294` instructions, `13,364` cycles, `206` stalls, `1,064` flush bubbles, **avg CPI = `1.112`**).
  - Mutation testing killed `15 / 18` mutants via unit tests and `16 / 18` mutants via system tests (`mutate.log`).
- **FPGA Wrapper & Extension (Labs 17–18):** `PASS tb_board`, `PASS tb_demos`; extended core passes all 6 programs including `t4_bne` and `t5_call` (`ext_t4_bne`, `ext_t5_call`).
- All 13 ModelSim waveform captures are in [`simulation/waveforms/`](./simulation/waveforms/).

## 8. Hardware Implementation Results
Synthesized and tested on **Altera DE2 Cyclone II (`EP2C35F672C6`)** in Quartus II 9.0 (full test checklist in [`evidence/HUONG_DAN_TEST_DE2.md`](./evidence/HUONG_DAN_TEST_DE2.md)):

| Build | Top Entity | Logic Elements (LEs) | Registers | Max Frequency (`Fmax`) | Failed Timing Paths |
|---|---|---:|---:|---:|---:|
| Full Pipelined RISC-V (`LAB17`) | `top_de2` | `5,616 / 33,216` (`17%`) | `3,665` | `71.13 MHz` | `0` |
| Lab 0 Demo | `top_de2_lab0` | `17 / 33,216` (`< 1%`) | `0` | — | `0` |
| Lab 1 Demo (`flopenrc`/`floprc`) | `top_de2_lab1` | `88 / 33,216` (`< 1%`) | `56` | — | `0` |
| Lab 2 Demo (`extend`) | `top_de2_lab2` | `48 / 33,216` (`< 1%`) | `0` | — | `0` |
| Lab 3 Demo (3-bit signed ALU) | `top_de2_lab3` | `27 / 33,216` (`< 1%`) | `0` | — | `0` |
| Lab 5 Demo (Control Decoders) | `top_de2_lab5` | `22 / 33,216` (`< 1%`) | `0` | — | `0` |

- On the physical DE2 kit, stepping/running `riscvtest64.txt` reaches `done = 1` (`LEDR[9]`) with `Mem[100] = 0x0019` (`25`), matching simulation cycle-for-cycle.

## 9. Problems Encountered and Solutions
- **Clock-domain hold violations on Cyclone II:** Auditing the original board wrapper on Cyclone II revealed 112 clock-hold violations caused by gated/derived clocking between the button stepper and CPU clock. Resolved by refactoring `cpu_board.v` / `top_de2.v` to a clean single-clock synchronous clock-enable architecture on `CLOCK_50`, achieving **`Fmax = 71.13 MHz`** and **0 failed timing paths**.
- **ROM initialization in Quartus II 9.0:** Created `imem_rom_de2.v` with `riscvtest64.txt` padded to 64 words (`pad64.py`) so Quartus II 9.0 synthesizes the instruction ROM cleanly without memory-size warnings.

## 10. Conclusion
All 19 lab exercises for the 5-stage Pipelined RISC-V (RV32I) processor — including incremental assembly, 200 constrained-random tests, mutation analysis, `bne`/`jalr` ISA extensions, and timing-closed Altera DE2 Cyclone II implementation — were completed and verified with zero errors. Full documentation is provided in [`report/Lab8_Report_Pipelined_RISCV_FPGA.pdf`](./report/Lab8_Report_Pipelined_RISCV_FPGA.pdf).
