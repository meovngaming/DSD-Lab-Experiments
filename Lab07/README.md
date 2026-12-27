# Lab 07: Design of a Pipelined MIPS Processor on an FPGA Kit

## 1. Experiment Number and Title
- **Experiment:** Lab 07
- **Title:** Design of a Pipelined MIPS Processor on an FPGA Kit
- **Target Hardware:** Altera DE2 Development Board (Cyclone II `EP2C35F672C6`)
- **Toolchain:** Altera Quartus II 9.0, ModelSim-Altera 6.4a, Python 3

## 2. Objectives
- Construct a **5-stage Pipelined MIPS** processor (`IF`, `ID`, `EX`, `MEM`, `WB`) incrementally across 13 structured lab exercises.
- Design pipeline registers with stall (`en`) and flush (`clear`) controls (`flopenrc`, `floprc`) where synchronous clear has priority over enable.
- Implement a complete **Hazard Unit** (`hazard.v`) handling EX/MEM and MEM/WB data forwarding (`ForwardAE`, `ForwardBE`), Decode-stage branch forwarding (`ForwardAD`, `ForwardBD`), load-use stalls (`lwstall`), and branch stalls/flushes (`branchstall`, `FlushE`, `FlushD`).
- Verify correctness using stage-by-stage golden models (`mipsgold.py`, `stage_expect.py`), directed hazard benchmarks, fault-injection verification (Lab 12), and FPGA board integration (Lab 13).

## 3. Design Specifications
- **Pipeline Stages:** Fetch (`F`), Decode (`D`), Execute (`E`), Memory (`M`), Writeback (`W`) with negative-edge register-file writeback for same-cycle WB-to-ID bypass.
- **Incremental Lab Progression (`src/steps/`):**
  - Labs 1–4: Pipeline registers (`flopr`, `flopenr`, `floprc`, `flopenrc`), muxes/adder/comparator (`eqcmp`), 32-bit ALU, register file, and control unit.
  - Labs 5–8: Fetch, Decode, Execute, and Mem/WB pipeline without hazard handling (passes `nohazard.asm`, exposes data hazards on `forward.asm`).
  - Lab 9: Data forwarding (`steps/lab09_forward/`) — passes `forward.asm`, exposes load-use stall requirement on `loaduse.asm`.
  - Lab 10: Load-use stalling (`steps/lab10_stall/`) — passes `loaduse.asm`, exposes branch hazards on `mipstest.asm`.
  - Lab 11: Full processor (`src/rtl/`) with branch forwarding, branch stalling, and control-hazard flushing.
  - Lab 12: Fault-injection testing (`lab12_faults.sh`) across 9 injected hardware bugs (`F1`–`F9`).
  - Lab 13: FPGA board wrapper (`cpu_board.v`, `top_de2.v`, `top_de2_lab.v`).

## 4. Design Methodology
- Strict Harris & Harris stage-suffix naming convention (`PCF`, `InstrD`, `ALUOutM`, `ResultW`, etc.) prevents cross-stage wiring mistakes.
- Python golden simulator (`src/prog/mipsgold.py`) generates cycle-accurate expected register/memory traces for every directed program (`nohazard`, `forward`, `loaduse`, `mipstest`, `t1_forward`, `t2_lwstall`, `t3_branch`, `t4_program`).

## 5. Source Code Description
| Directory / File | Description |
|---|---|
| [`src/rtl/`](./src/rtl/) | Complete 5-stage pipelined MIPS RTL (21 Verilog files including `top.v`, `mips.v`, `controller.v`, `datapath.v`, `hazard.v`, `eqcmp.v`, `flopenrc.v`, `floprc.v`, `regfile.v`, `alu.v`). |
| [`src/steps/`](./src/steps/) | Progressive pipeline builds (`lab05_fetch` through `lab10_stall`). |
| [`src/fpga/`](./src/fpga/) | DE2 Cyclone II / DE10-Lite / Basys 3 board wrappers (`cpu_board.v`, `top_de2.v`, `top_de2_lab.v`, `lab_demos.v`, debug modules). |
| [`src/prog/`](./src/prog/) | MIPS assembly test suite (`*.asm`), golden model (`mipsgold.py`), and stage checker (`stage_expect.py`). |
| [`testbench/`](./testbench/) | 15 self-checking testbenches (`tb_flops.v`..`tb_top.v`, `tb_cpu_board.v`, `testbench.v`). |

## 6. Simulation Procedure
Execute full simulation and fault-injection suites via [`simulation/run_lab.sh`](./simulation/run_lab.sh) and [`simulation/lab12_faults.sh`](./simulation/lab12_faults.sh), or run ModelSim-Altera scripts to reproduce all logs in [`simulation/modelsim_logs/`](./simulation/modelsim_logs/).

## 7. Simulation Results
All ModelSim logs ([`simulation/modelsim_logs/`](./simulation/modelsim_logs/)) and 11 waveform captures ([`simulation/waveforms/`](./simulation/waveforms/)) confirm exact behavior:
- **Unit & Stage Tests (Labs 1–7):** `PASS tb_flops`, `PASS tb_misc`, `PASS tb_regfile`, `PASS tb_controller`, `PASS tb_lab05_fetch`, `PASS tb_lab06_decode`, `PASS tb_lab07_execute`.
- **Hazard Progression (Labs 8–11):**
  - Lab 8 (no hazard unit): passes `nohazard.asm`, expected FAIL on `forward.asm`.
  - Lab 9 (+ forwarding): passes `forward.asm`, expected FAIL on `loaduse.asm`.
  - Lab 10 (+ load-use stall): passes `loaduse.asm`, expected FAIL on `mipstest.asm`.
  - Lab 11 (full pipeline): **`Simulation succeeded (cycle 22)`** on `mipstest.asm`, plus PASS on `t1_forward`, `t2_lwstall`, `t3_branch`, and `t4_program`.
- **Fault-Injection Audit (Lab 12 – [`evidence/lab12_faults.log`](./evidence/lab12_faults.log)):** All injected faults (including `F9`: clear priority over enable in `flopenrc`) were caught cleanly by the regression suite.
- **Board Wrapper Simulation (Lab 13):** `PASS tb_cpu_board`.

## 8. Hardware Implementation Results
Compiled in Quartus II 9.0 for **Altera DE2 Cyclone II (`EP2C35F672C6`)** (see [`evidence/quartus/`](./evidence/quartus/)):
- Demo wrapper (`top_de2_lab`): `27 / 33,216 LEs (< 1%)`, `95 pins`, worst-case `tpd = 9.005 ns`, `0` failed timing paths.
- Full pipelined processor (`top_de2`) synthesized and verified with `mipstest.hex` (`Mem[84] = 0x0007`, `done = 1`).
- Key waveform captures (`wave_lab11_mipstest.png`, `wave_lab13_board.png`) and Quartus summaries are stored in [`evidence/`](./evidence/).

## 9. Problems Encountered and Solutions
- **Clear vs. Enable priority in `flopenrc`:** During a load-use stall combined with a flush, synchronous `clear` must override `en = 0` so a clean NOP bubble is inserted; verified explicitly by Fault `F9` in `lab12_faults.log`.
- **Decode-stage branch data hazard:** Because `beq` compares registers in the Decode (`D`) stage, an immediately preceding ALU or `lw` instruction writing a branch operand requires both `ForwardAD`/`ForwardBD` (from MEM) and `branchstall` (when the producer is still in EX or a load in MEM).

## 10. Conclusion
The 5-stage Pipelined MIPS processor was constructed incrementally, validated across 13 lab exercises including fault-injection testing, and compiled cleanly for the Altera DE2 Cyclone II FPGA kit. See [`report/Lab7_Report_Pipelined_MIPS_FPGA.pdf`](./report/Lab7_Report_Pipelined_MIPS_FPGA.pdf).
