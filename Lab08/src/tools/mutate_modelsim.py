#!/usr/bin/env python3
"""mutate_modelsim.py - 18-mutant fault injection analysis in ModelSim (Lab Exercise 16)."""
import os, shutil, subprocess, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
os.chdir(ROOT)
sys.path.insert(0, os.path.join(ROOT, "tools"))
import mutate

UNIT = ["tb_flops", "tb_mux", "tb_extend", "tb_alu", "tb_regfile", "tb_decoders", "tb_hazard", "tb_controller"]
SYSTEM = ["riscvtest", "t1_forward", "t2_lwstall", "t3_branch"]

def run_cmd(cmd):
    return subprocess.run(cmd, capture_output=True, text=True).stdout

def check(srcdir):
    w = "work_mut"
    if os.path.exists(w):
        shutil.rmtree(w)
    run_cmd(["vlib", w])
    files = sorted(os.path.join(srcdir, f) for f in os.listdir(srcdir) if f.endswith(".v"))
    tb_files = [f"tb/{t}.v" for t in UNIT] + ["tb/tb_top.v"]
    run_cmd(["vlog", "-quiet", "-work", w] + files + tb_files)

    unit = None
    for t in UNIT:
        out = run_cmd(["vsim", "-c", "-quiet", "-lib", w, t, "-do", "run -all; quit -f"])
        if "PASS" not in out:
            unit = t
            break

    system = None
    for t in SYSTEM:
        out = run_cmd(["vsim", "-c", "-quiet", "-lib", w, "tb_top", f"+dir=sim/{t}", "-do", "run -all; quit -f"])
        if "PASS" not in out:
            system = t
            break
    if system is None:
        # Check subset of constrained-random programs if directed tests didn't kill it
        for seed in range(200):
            d = f"sim/rand/r{seed:03d}"
            if os.path.exists(d):
                out = run_cmd(["vsim", "-c", "-quiet", "-lib", w, "tb_top", f"+dir={d}", "-do", "run -all; quit -f"])
                if "PASS" not in out:
                    system = f"random r{seed:03d}"
                    break
    return unit, system

if __name__ == "__main__":
    os.makedirs("sim/mut", exist_ok=True)
    os.makedirs("sim/modelsim_logs", exist_ok=True)
    lines = []
    hdr = f"{'':4s} {'design error':44s} {'unit tests':15s} system tests"
    print(hdr); lines.append(hdr)
    ku = ks = 0
    for mid, desc, fn, old, new in mutate.MUTANTS:
        d = "sim/mut/src"
        shutil.rmtree(d, ignore_errors=True)
        shutil.copytree("src", d)
        p = os.path.join(d, fn)
        s = open(p, encoding="utf-8").read()
        assert s.count(old) >= 1, (mid, "pattern not found")
        open(p, "w", encoding="utf-8").write(s.replace(old, new, 1))
        unit, system = check(d)
        ku += unit is not None
        ks += system is not None
        row = f"{mid:4s} {desc:44s} {(unit or '-- alive --'):15s} {system or '-- alive --'}"
        print(row); lines.append(row)
    summary = f"killed by unit tests: {ku} of {len(mutate.MUTANTS)}    killed by system tests: {ks} of {len(mutate.MUTANTS)}"
    print(summary); lines.append(summary)
    open("sim/modelsim_logs/mutate.log", "w", encoding="utf-8").write("\n".join(lines) + "\n")
