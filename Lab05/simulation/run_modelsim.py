import os
import shutil
import subprocess
import glob

LAB8 = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT = os.path.join(LAB8, "sim", "out")
os.makedirs(OUT, exist_ok=True)

# Copy data / vector files into sim/out so $readmemh finds them
shutil.copy2(os.path.join(LAB8, "tb", "alu.tv"), OUT)
for pattern in ("*.dat", "*_trace.tv"):
    for src in glob.glob(os.path.join(LAB8, "prog", pattern)):
        shutil.copy2(src, OUT)

R = os.path.join(LAB8, "rtl")
E = os.path.join(LAB8, "exp6")
B = os.path.join(LAB8, "board")
T = os.path.join(LAB8, "tb")

CPU = [
    f"{R}/mux2.v", f"{R}/adder.v", f"{R}/sl2.v", f"{R}/signext.v",
    f"{R}/flopenr.v", f"{R}/regfile.v", f"{R}/alu.v", f"{R}/aludec.v",
    f"{R}/maindec.v", f"{R}/controller.v", f"{R}/datapath.v", f"{R}/mips.v",
    f"{R}/imem.v", f"{R}/dmem.v", f"{R}/top.v"
]

EXT = [
    f"{R}/mux2.v", f"{R}/adder.v", f"{R}/sl2.v", f"{E}/immext.v",
    f"{R}/flopenr.v", f"{R}/regfile.v", f"{R}/alu.v", f"{E}/aludec.v",
    f"{E}/maindec.v", f"{E}/controller.v", f"{E}/datapath.v", f"{E}/mips.v",
    f"{R}/imem.v", f"{R}/dmem.v", f"{R}/top.v"
]

TESTS = [
    ("== Experiment 1: building blocks", None, None, None),
    ("tb_mux2",    [f"{R}/mux2.v", f"{T}/tb_mux2.v"], "tb_mux2", []),
    ("tb_adder",   [f"{R}/adder.v", f"{T}/tb_adder.v"], "tb_adder", []),
    ("tb_signext", [f"{R}/signext.v", f"{R}/sl2.v", f"{T}/tb_signext.v"], "tb_signext", []),
    ("tb_flopenr", [f"{R}/flopr.v", f"{R}/flopenr.v", f"{T}/tb_flopenr.v"], "tb_flopenr", []),
    ("tb_regfile", [f"{R}/regfile.v", f"{T}/tb_regfile.v"], "tb_regfile", []),
    ("tb_alu",     [f"{R}/alu.v", f"{T}/tb_alu.v"], "tb_alu", []),
    ("tb_aludec",  [f"{R}/aludec.v", f"{T}/tb_aludec.v"], "tb_aludec", []),
    ("tb_maindec", [f"{R}/maindec.v", f"{T}/tb_maindec.v"], "tb_maindec", []),
    ("tb_mem",     [f"{R}/imem.v", f"{R}/dmem.v", f"{T}/tb_mem.v"], "tb_mem", []),

    ("== Experiment 2: controller", None, None, None),
    ("tb_controller", [f"{R}/maindec.v", f"{R}/aludec.v", f"{R}/controller.v", f"{T}/tb_controller.v"], "tb_controller", []),

    ("== Experiment 3: datapath step by step", None, None, None),
    ("tb_fetch",          [f"{R}/flopenr.v", f"{R}/adder.v", f"{R}/imem.v", f"{R}/fetch.v", f"{T}/tb_fetch.v"], "tb_fetch", []),
    ("tb_top_prog_b_alu",    CPU + [f"{T}/tb_top.v"], "tb_top", ['-GPROG="prog_b_alu"']),
    ("tb_top_prog_c_mem",    CPU + [f"{T}/tb_top.v"], "tb_top", ['-GPROG="prog_c_mem"']),
    ("tb_top_prog_d_branch", CPU + [f"{T}/tb_top.v"], "tb_top", ['-GPROG="prog_d_branch"']),

    ("== Experiment 4: complete processor", None, None, None),
    ("tb_top_manual",  CPU + [f"{T}/tb_top_manual.v"], "tb_top_manual", []),
    ("tb_top_memfile", CPU + [f"{T}/tb_top.v"], "tb_top", ['-GPROG="memfile"']),
    ("tb_top_fib",     CPU + [f"{T}/tb_top.v"], "tb_top", ['-GPROG="fib"']),

    ("== Experiment 5: DE2 board top level", None, None, None),
    ("tb_lab8_top", CPU + [f"{B}/lab8_board.v", f"{B}/lab8_top.v", f"{T}/tb_lab8_top.v"], "tb_lab8_top", []),

    ("== Experiment 6: bne and ori", None, None, None),
    ("tb_controller_x", [f"{E}/maindec.v", f"{E}/aludec.v", f"{E}/controller.v", f"{T}/tb_controller_x.v"], "tb_controller_x", []),
    ("tb_topx_test_ext",   EXT + [f"{T}/tb_top.v"], "tb_top", ['-GPROG="test_ext"']),
    ("tb_topx_lab6_prog1", EXT + [f"{T}/tb_top.v"], "tb_top", ['-GPROG="lab6_prog1"']),
    ("tb_topx_lab6_prog2", EXT + [f"{T}/tb_top.v"], "tb_top", ['-GPROG="lab6_prog2"']),
    ("tb_topx_memfile",    EXT + [f"{T}/tb_top.v"], "tb_top", ['-GPROG="memfile"']),

    ("== Base processor (without Exp 6) cannot run bne:", None, None, None),
    ("tb_top_base_lab6", CPU + [f"{T}/tb_top.v"], "tb_top", ['-GPROG="lab6_prog1"']),
]

def run_test(name, files, top, vsim_args):
    work = os.path.join(OUT, f"work_{name}")
    if os.path.exists(work):
        shutil.rmtree(work)
    subprocess.run(["vlib", work], cwd=OUT, check=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    comp = subprocess.run(["vlog", "-work", work, "-lint"] + files, cwd=OUT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    with open(os.path.join(OUT, f"{name}.compile.log"), "w", encoding="utf-8") as f:
        f.write(comp.stdout)
    if comp.returncode != 0:
        print(f"  [{name}] COMPILE FAILED!\n{comp.stdout}")
        return False
    sim = subprocess.run(
        ["vsim", "-c", "-lib", work] + vsim_args + [top, "-do", "run -all; quit -f"],
        cwd=OUT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True
    )
    with open(os.path.join(OUT, f"{name}.log"), "w", encoding="utf-8") as f:
        f.write(sim.stdout)
    # Extract key summary lines
    lines = [l.strip() for l in sim.stdout.splitlines() if l.strip().startswith("#")]
    cleaned = [l[1:].strip() for l in lines]
    summary = [l for l in cleaned if any(k in l for k in ("PASS", "FAIL", "ERROR", "Wrote", "Timeout", "too many"))]
    if summary:
        for s in summary[-3:]:
            print(f"  [{name}] {s}")
    else:
        print(f"  [{name}] (done, last line: {cleaned[-1] if cleaned else 'empty'})")
    shutil.rmtree(work, ignore_errors=True)
    return True

for entry in TESTS:
    name, files, top, vsim_args = entry
    if files is None:
        print(name)
    else:
        run_test(name, files, top, vsim_args)
