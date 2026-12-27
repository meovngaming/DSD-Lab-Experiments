# Lab 06: Design of a Multicycle MIPS Microprocessor on an FPGA Kit

> **Status:** `In Progress` — All RTL modules, FPGA wrappers, fault-injection cases, 23 testbenches, passing simulation logs, and Quartus synthesis summaries are complete and uploaded; final PDF laboratory report is pending hardware test photos.

## 1. Experiment Number and Title
- **Experiment:** Lab 06
- **Title:** Design of a Multicycle MIPS Microprocessor on an FPGA Kit
- **Target Hardware:** Altera DE2 Development Board (Cyclone II `EP2C35F672C6`)
- **Toolchain:** Altera Quartus II 9.0, Icarus Verilog / ModelSim, Python 3

## 2. Objectives
- Refactor the single-cycle MIPS architecture into a **Multicycle MIPS** processor sharing a single unified memory and a single ALU across multiple clock cycles per instruction.
- Design the multi-state finite state machine controller (`maindec.v` + `aludec.v`) controlling instruction fetch, decode, address computation, execution, memory access, and writeback states (`S0`–`S11`).
- Build and verify the datapath incrementally (`dp_fetch` → `dp_rtype` → `dp_mem` → full `datapath`).
- Practice hardware fault diagnosis using intentional bug injection (`maindec_bug1.v`, `datapath_bug2.v`).

## 3. Design Specifications
- **Unified Memory (`mem.v`):** Single word-addressed instruction + data memory accessed via `IorD` mux.
- **Non-Architectural Registers:** `Instr`, `Data`, `A`, `B`, `ALUOut` using `flopr` and `flopenr` to hold intermediate values across cycles.
- **Controller FSM (`maindec.v`):** Controls `PCEn`, `IorD`, `MemWrite`, `IRWrite`, `RegDst`, `MemtoReg`, `RegWrite`, `ALUSrcA`, `ALUSrcB`, `ALUOp`, `PCSrc` across variable CPI per instruction class (3 cycles for `j`/`beq`, 4 cycles for R-type/`addi`/`sw`, 5 cycles for `lw`).
- **FPGA Wrappers (`src/fpga/`):** Supports DE2/DE2-115 (`top_de2_115.v`, `top_de2_115_lab.v`), DE10-Lite, and Basys 3 with live cycle, state, PC, register, and memory inspection.

## 4. Design Methodology
- Incremental datapath verification: each datapath stage (`dp_fetch`, `dp_rtype`, `dp_mem`, full `datapath`) is verified independently against cycle-accurate expected traces (`prog/*/cpu_expected.tv`, `cpu_cycles.txt`) before full processor integration.
- Fault-injection testing (`src/bug/`) validates that the self-checking monitor (`tb/mips_monitor.v`) catches subtle FSM and datapath errors.

## 5. Source Code Description
| Directory / File | Description |
|---|---|
| [`src/rtl/`](./src/rtl/) | 19 core Verilog modules (`top.v`, `mips.v`, `controller.v`, `maindec.v`, `aludec.v`, `datapath.v`, `dp_fetch.v`, `dp_rtype.v`, `dp_mem.v`, `mem.v`, `alu.v`, `regfile.v`, `flopr.v`, `flopenr.v`, `mux2.v`, `mux3.v`, `mux4.v`, `signext.v`, `sl2.v`). |
| [`src/fpga/`](./src/fpga/) | Debuggable CPU wrappers (`cpu_board.v`, `mips_dbg.v`, `datapath_dbg.v`, `mem_dbg.v`, `regfile_dbg.v`, `lab_demos.v`, `debounce.v`, `hex7seg.v`) and board top-level files (`top_de2_115.v`, `top_de2_115_lab.v`, constraints). |
| [`src/bug/`](./src/bug/) | Intentional bug variants (`maindec_bug1.v`, `datapath_bug2.v`) for debugging labs. |
| [`src/prog/`](./src/prog/) | Assembler (`asm.py`) and test suites (`main`, `fpga`, `memtest`, `rtype`) with golden cycle/register/memory vectors. |
| [`testbench/`](./testbench/) | 24 testbench files (`tb_*.v`, `mips_monitor.v`, `ctrl_words.vh`, `alu.tv`). |

## 6. Simulation Procedure
Run all 23 unit, datapath, controller, full-CPU, and board-wrapper simulations via [`simulation/run_lab.sh`](./simulation/run_lab.sh):
```sh
sh simulation/run_lab.sh
```

## 7. Simulation Results
All 23 simulation logs in [`simulation/logs/`](./simulation/logs/) verified cleanly:
- **Primitives:** `tb_flopr`, `tb_flopenr`, `tb_mux2` (512 tests), `tb_mux3` (16,384 tests), `tb_mux4` (262,144 tests), `tb_signext_sl2` (65,536 tests), `tb_alu` (16 vectors), `tb_regfile`, `tb_mem` — all **0 errors -> PASS**.
- **Controller & Incremental Datapath:** `tb_aludec`, `tb_maindec`, `tb_controller`, `tb_dp_fetch`, `tb_dp_rtype` (32 cycles), `tb_dp_mem` (34 cycles), `tb_dp_full` — all **0 errors -> PASS**.
- **Full Processor & FPGA Board:** `tb_top` (**0 errors -> PASS**), `tb_top_cov` (**0 errors -> PASS**), `tb_top_manual` (*"Wrote 7 to address 84 after 62 cycles - expected value 7"*), `tb_cpu_board` (`done LED = 1`, **0 errors -> PASS**), `tb_lab_demos` (**0 errors -> PASS**).
- **Bug Detection Check (`tb_top_bug1.log`):** Correctly detected injected bug at `pc 00000030` (`$7 = 0x00000003`, expected `0x00000007`).

## 8. Hardware Implementation Results
Compiled in Quartus II 9.0 for **Altera DE2 Cyclone II (`EP2C35F672C6`)** (see [`evidence/quartus/`](./evidence/quartus/)):

| Metric (`top_de2_115_lab`) | Value |
|---|---|
| Family / Device | Cyclone II / `EP2C35F672C6` |
| Total Logic Elements | `74 / 33,216` (`< 1%`) |
| Total Registers | `52` |
| Total Pins | `95 / 475` (`20%`) |
| Worst-case `tsu` / `tco` | `4.898 ns` / `11.912 ns` (`0` failed paths) |

## 9. Problems Encountered and Solutions
- **DE2-115 vs. DE2 Cyclone II pin mapping:** Adapted the top-level pin assignments in [`src/LAB6.qsf`](./src/LAB6.qsf) to match Altera DE2 Cyclone II (`EP2C35F672C6`) switches, keys, LEDs, and 7-segment displays cleanly with zero timing failures.
- **Multi-cycle state sequencing bugs:** Verified with `maindec_bug1.v` how a missing ALU source control bit corrupts downstream register results (`$7`) and confirmed how cycle-by-cycle monitor traces pinpoint the exact failing cycle and state.

## 10. Conclusion
The Multicycle MIPS microprocessor passed all 23 simulation suites, bug-detection checks, and Quartus II synthesis on the Altera DE2 Cyclone II FPGA. The final PDF report and board test photos will be added to [`report/`](./report/) and [`evidence/`](./evidence/) once completed.
