#!/usr/bin/env python3
"""run_modelsim.py - Complete ModelSim-Altera 6.4a regression for DSD Lab 8 (Pipelined RISC-V).

Replaces Icarus Verilog + riscv64-unknown-elf-as on Windows with ModelSim (vlib/vlog/vsim)
and pure-Python RV32I assembler (tools/rvasm.py). Runs Labs 1-18 and saves logs + VCDs.
"""
import glob, os, shutil, subprocess, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
os.chdir(ROOT)
sys.path.insert(0, os.path.join(ROOT, "tools"))
import rvasm, rvgold

LOGS = os.path.join(ROOT, "sim", "modelsim_logs")
os.makedirs(LOGS, exist_ok=True)
os.makedirs(os.path.join(ROOT, "logs"), exist_ok=True)

shutil.copyfile("tests/riscvtest.txt", "riscvtest.txt")
shutil.copyfile("fpga/riscvtest64.txt", "riscvtest64.txt")

def run_cmd(cmd, log_path=None):
    p = subprocess.run(cmd, capture_output=True, text=True)
    out = p.stdout + ("\n" + p.stderr if p.stderr else "")
    if log_path:
        with open(log_path, "w", encoding="utf-8") as f:
            f.write(out)
    return p.returncode, out

def reset_work(w="work_msim"):
    if os.path.exists(w):
        shutil.rmtree(w)
    run_cmd(["vlib", w])
    return w

def vlog(work, files, defines=None):
    cmd = ["vlog", "-quiet", "-work", work]
    for d in (defines or []):
        cmd.append(f"+define+{d}")
    cmd.extend(files)
    rc, out = run_cmd(cmd)
    if rc != 0:
        raise RuntimeError(f"vlog failed ({' '.join(cmd)}):\n{out}")

def vsim(work, top, plusargs=None, log_path=None):
    cmd = ["vsim", "-c", "-quiet", "-lib", work, top]
    for pa in (plusargs or []):
        cmd.append(pa)
    cmd.extend(["-do", "run -all; quit -f"])
    rc, out = run_cmd(cmd, log_path)
    return rc, out

def extract_pass(out):
    for line in out.splitlines():
        s = line.strip()
        if s.startswith("# "):
            s = s[2:]
        if s.startswith("PASS"):
            return s
    return None

def clean_log(out):
    lines = []
    for line in out.splitlines():
        if line.startswith("# "):
            s = line[2:]
            if any(s.startswith(p) for p in ("vsim ", "Loading ", "Time:", "End time:", "//", "Reading ", "do ", "run -all", "quit -f", "** Note:")):
                continue
            lines.append(s)
    return "\n".join(lines)

all_src = sorted(glob.glob("src/*.v"))
lib_src = [f for f in all_src if os.path.basename(f) not in ("riscv.v", "top.v")]
core_src = lib_src + ["src/riscv.v", "src/top.v"]

pass_cnt = 0
fail_cnt = 0

def record(name, out, log_file):
    global pass_cnt, fail_cnt
    cleaned = clean_log(out)
    with open(os.path.join(LOGS, log_file), "w", encoding="utf-8") as f:
        f.write(cleaned + "\n")
    p = extract_pass(out)
    if p:
        pass_cnt += 1
        print(f"  {p}")
    else:
        fail_cnt += 1
        print(f"  FAIL  {name} (see {log_file})")

print("=== Lab 1-6: unit tests of the building blocks (ModelSim) ===")
w = reset_work()
vlog(w, core_src)
for tb in ["tb_flops", "tb_mux", "tb_extend", "tb_alu", "tb_regfile", "tb_mem", "tb_decoders", "tb_controller", "tb_hazard"]:
    vlog(w, [f"tb/{tb}.v"])
    _, out = vsim(w, tb)
    record(tb, out, f"{tb}.log")

print("\n=== Test programs: assemble (rvasm.py) + golden model (rvgold.py) ===")
progs = ["riscvtest", "riscvtest_nops", "riscvtest_fwd", "riscvtest_br", "t1_forward", "t2_lwstall", "t3_branch"]
for t in progs:
    d = os.path.join("sim", t)
    os.makedirs(d, exist_ok=True)
    rvasm.assemble_file(f"tests/{t}.s", f"{d}/prog.hex")
    rc, out = run_cmd([sys.executable, "tools/rvgold.py", f"{d}/prog.hex", d])
    print("  " + out.strip())

rc, out = run_cmd([sys.executable, "tools/step_expect.py", "tests/riscvtest.txt"])
print("  " + out.strip())

print("\n=== Lab 7-11: steps 1-5 (partial pipelines) ===")
step_files = {
    1: "steps/step1_fetch.v",
    2: "steps/step2_decode.v",
    3: "steps/step3_decode_ctrl.v",
    4: "steps/step4_execute.v",
    5: "steps/step5_memory.v",
}
for n in range(1, 6):
    w = reset_work()
    vlog(w, lib_src + [step_files[n], f"tb/tb_step{n}.v"])
    _, out = vsim(w, f"tb_step{n}")
    record(f"tb_step{n}", out, f"tb_step{n}.log")

print("\n=== Lab 12-15: steps 6-9, every core with every program ===")
cores = {
    "step6": (lib_src + ["steps/step6_writeback.v", "tb/tb_top.v"], ["DUT=step6_top"]),
    "step7": (lib_src + ["steps/forward.v", "steps/step7_forward.v", "tb/tb_top.v"], ["DUT=step7_top"]),
    "step8": (lib_src + ["steps/forward.v", "steps/hazard_ls.v", "steps/step8_stall.v", "tb/tb_top.v"], ["DUT=step8_top"]),
    "top":   (core_src + ["tb/tb_top.v"], []),
}
for cname, (files, defs) in cores.items():
    w = reset_work(f"work_{cname}")
    vlog(w, files, defs)

print(f"  {'program':16s} {'step6':8s} {'step7':8s} {'step8':8s} {'step9(top)':10s}")
matrix_lines = []
for t in ["riscvtest_nops", "riscvtest_fwd", "t1_forward", "riscvtest_br", "t2_lwstall", "riscvtest", "t3_branch"]:
    row = f"  {t:16s}"
    for cname in ["step6", "step7", "step8", "top"]:
        _, out = vsim(f"work_{cname}", "tb_top", [f"+dir=sim/{t}"])
        cleaned = clean_log(out)
        with open(os.path.join(LOGS, f"{cname}_{t}.log"), "w", encoding="utf-8") as f:
            f.write(cleaned + "\n")
        row += " PASS    " if extract_pass(out) else " fail    "
    print(row)
    matrix_lines.append(row)

for t in ["riscvtest", "t1_forward", "t2_lwstall", "t3_branch"]:
    out = open(os.path.join(LOGS, f"top_{t}.log"), encoding="utf-8").read()
    if any(l.strip().startswith("PASS") for l in out.splitlines()):
        pass_cnt += 1
        print("  " + [l.strip() for l in out.splitlines() if l.strip().startswith("PASS")][0])
    else:
        fail_cnt += 1
        print(f"  FAIL top_{t}")

# Detailed traces + VCDs for key steps
for cname, t, lname in [
    ("step6", "riscvtest_nops", "trace_step6_nops.log"),
    ("step7", "riscvtest_fwd",  "trace_step7_fwd.log"),
    ("step7", "t1_forward",     "trace_step7_t1.log"),
    ("step8", "t2_lwstall",     "trace_step8_t2.log"),
    ("top",   "riscvtest",      "trace_top_riscvtest.log"),
    ("top",   "t3_branch",      "trace_top_t3.log"),
]:
    _, out = vsim(f"work_{cname}", "tb_top", [f"+dir=sim/{t}", "+trace", "+vcd"])
    with open(os.path.join(LOGS, lname), "w", encoding="utf-8") as f:
        f.write(clean_log(out) + "\n")

# Textbook testbench
w = reset_work()
vlog(w, core_src + ["tb/testbench.v"])
_, out = vsim(w, "testbench")
cleaned = clean_log(out)
with open(os.path.join(LOGS, "testbench.log"), "w", encoding="utf-8") as f:
    f.write(cleaned + "\n")
for l in cleaned.splitlines():
    if "Simulation" in l:
        print(f"  textbook testbench: {l.strip()}")

print("\n=== Lab 17: FPGA wrapper & demos ===")
fpga_files = [
    "fpga/imem_rom.v", "fpga/debounce.v", "fpga/hex7seg.v",
    "fpga/regfile_dbg.v", "fpga/dmem_dbg.v", "fpga/datapath_dbg.v",
    "fpga/riscv_dbg.v", "fpga/cpu_board.v"
]
flib = [f for f in all_src if os.path.basename(f) not in ("riscv.v", "top.v", "regfile.v", "dmem.v", "datapath.v", "imem.v")]
w = reset_work()
vlog(w, flib + fpga_files + ["tb/tb_board.v"])
_, out = vsim(w, "tb_board")
record("tb_board", out, "tb_board.log")

w = reset_work()
vlog(w, lib_src + ["fpga/lab_demos.v", "tb/tb_demos.v"])
_, out = vsim(w, "tb_demos")
record("tb_demos", out, "tb_demos.log")

print("\n=== Lab 18: extension bne / jalr ===")
ext_src = [f for f in all_src if os.path.basename(f) not in ("maindec.v", "controller.v", "datapath.v", "riscv.v")] + [
    "ext/maindec.v", "ext/controller.v", "ext/datapath.v", "ext/riscv.v", "tb/tb_top.v"
]
w_ext = reset_work("work_ext")
vlog(w_ext, ext_src)
for t in ["t4_bne", "t5_call"]:
    d = os.path.join("sim", f"ext_{t}")
    os.makedirs(d, exist_ok=True)
    rvasm.assemble_file(f"tests_ext/{t}.s", f"{d}/prog.hex")
    run_cmd([sys.executable, "tools/rvgold.py", f"{d}/prog.hex", d, "--ext"])
for t in ["riscvtest", "t1_forward", "t2_lwstall", "t3_branch"]:
    d = os.path.join("sim", f"ext_{t}")
    os.makedirs(d, exist_ok=True)
    shutil.copyfile(f"sim/{t}/prog.hex", f"{d}/prog.hex")
    run_cmd([sys.executable, "tools/rvgold.py", f"{d}/prog.hex", d, "--ext"])
for t in ["riscvtest", "t1_forward", "t2_lwstall", "t3_branch", "t4_bne", "t5_call"]:
    _, out = vsim(w_ext, "tb_top", [f"+dir=sim/ext_{t}"])
    record(f"ext_{t}", out, f"ext_{t}.log")

# Also check base processor on t4_bne (expected fail)
_, out = vsim("work_top", "tb_top", ["+dir=sim/ext_t4_bne"])
with open(os.path.join(LOGS, "top_on_t4.log"), "w", encoding="utf-8") as f:
    f.write(clean_log(out) + "\n")

print(f"\n=== ModelSim regression summary: {pass_cnt} PASS, {fail_cnt} FAIL ===")
if fail_cnt > 0:
    sys.exit(1)
