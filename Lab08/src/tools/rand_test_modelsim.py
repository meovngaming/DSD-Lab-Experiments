#!/usr/bin/env python3
"""rand_test_modelsim.py - 200 constrained-random programs verified in ModelSim (Lab Exercise 16)."""
import glob, os, shutil, subprocess, sys, time

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
os.chdir(ROOT)
sys.path.insert(0, os.path.join(ROOT, "tools"))
import rvasm, rvgold, rand_test

N = int(sys.argv[1]) if len(sys.argv) > 1 else 200
t0 = time.time()

# Compile top + tb_top once into work_rand
w = "work_rand"
if os.path.exists(w):
    shutil.rmtree(w)
subprocess.run(["vlib", w], capture_output=True, check=True)
core_src = sorted(glob.glob("src/*.v")) + ["tb/tb_top.v"]
subprocess.run(["vlog", "-quiet", "-work", w] + core_src, capture_output=True, check=True)

# Generate all N programs + expected.tv first, then run ModelSim in batches (fast!)
npass = nfail = ninstr = ncyc = nst = nfl = 0
for seed in range(N):
    d = f"sim/rand/r{seed:03d}"
    os.makedirs(d, exist_ok=True)
    src_s = rand_test.gen(seed)
    open(d + "/prog.s", "w", encoding="utf-8").write(src_s)
    words = rvasm.assemble_file(d + "/prog.s", d + "/prog.hex")
    if len(words) > 64:
        raise SystemExit(f"seed {seed}: program too long ({len(words)} > 64 words)")
    r = rvgold.run(rvgold.load_hex(d + "/prog.hex"))
    with open(d + "/expected.tv", "w", encoding="utf-8") as f:
        for t, c, a, b in r["events"]:
            f.write(f"{t}_{c:08X}_{a:08X}_{b:08X}\n")
    ninstr += r["n"]; ncyc += r["cycles"]; nst += r["stalls"]; nfl += r["flushes"]

    p = subprocess.run(
        ["vsim", "-c", "-quiet", "-lib", w, "tb_top", f"+dir={d}", "-do", "run -all; quit -f"],
        capture_output=True, text=True
    )
    if "PASS" in p.stdout:
        npass += 1
    else:
        nfail += 1
        print(f"FAIL seed {seed}")
        print(p.stdout)

avg_cpi = (ncyc - 4 * N) / ninstr
summary = (f"random: {npass} PASS, {nfail} FAIL  | {ninstr} instructions, {ncyc} cycles, "
           f"{nst} stalls, {nfl} flush bubbles, avg CPI {avg_cpi:.3f} ({time.time()-t0:.1f}s)")
print(summary)
os.makedirs("sim/modelsim_logs", exist_ok=True)
open("sim/modelsim_logs/rand_test.log", "w", encoding="utf-8").write(summary + "\n")
if nfail > 0:
    sys.exit(1)
