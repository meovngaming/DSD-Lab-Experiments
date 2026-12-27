#!/usr/bin/env python3
"""rvasm.py - Minimal pure-Python RV32I assembler for DSD Lab 8 (Pipelined RISC-V).

Usage: python tools/rvasm.py prog.s out.hex

Supports all instructions of the Lab 8 subset + Lab 18 extension:
  R-type: add, sub, and, or, slt
  I-type: addi, andi, ori, slti, lw, jalr, nop
  S-type: sw
  B-type: beq, bne
  J-type: jal
Supports numeric registers (x0..x31) and standard RISC-V ABI register names.
"""
import re, sys

ABI_REGS = {
    "zero": 0, "ra": 1, "sp": 2, "gp": 3, "tp": 4,
    "t0": 5, "t1": 6, "t2": 7,
    "s0": 8, "fp": 8, "s1": 9,
    "a0": 10, "a1": 11, "a2": 12, "a3": 13, "a4": 14, "a5": 15, "a6": 16, "a7": 17,
    "s2": 18, "s3": 19, "s4": 20, "s5": 21, "s6": 22, "s7": 23,
    "s8": 24, "s9": 25, "s10": 26, "s11": 27,
    "t3": 28, "t4": 29, "t5": 30, "t6": 31,
}

def reg_num(tok):
    t = tok.strip().lower()
    if t in ABI_REGS:
        return ABI_REGS[t]
    if t.startswith("x") and t[1:].isdigit():
        n = int(t[1:])
        if 0 <= n <= 31:
            return n
    raise ValueError(f"Unknown register: {tok!r}")

def parse_imm(tok, labels, pc):
    t = tok.strip()
    if t in labels:
        return labels[t] - pc
    return int(t, 0)

def parse_mem(tok):
    m = re.match(r"^([^()]+)\(([^()]+)\)$", tok.strip())
    if not m:
        raise ValueError(f"Invalid memory operand: {tok!r}")
    return int(m.group(1).strip(), 0), reg_num(m.group(2))

def enc_r(f7, rs2, rs1, f3, rd, op=0x33):
    return ((f7 & 0x7F) << 25) | ((rs2 & 0x1F) << 20) | ((rs1 & 0x1F) << 15) | ((f3 & 0x7) << 12) | ((rd & 0x1F) << 7) | (op & 0x7F)

def enc_i(imm, rs1, f3, rd, op):
    return ((imm & 0xFFF) << 20) | ((rs1 & 0x1F) << 15) | ((f3 & 0x7) << 12) | ((rd & 0x1F) << 7) | (op & 0x7F)

def enc_s(imm, rs2, rs1, f3, op=0x23):
    imm &= 0xFFF
    return (((imm >> 5) & 0x7F) << 25) | ((rs2 & 0x1F) << 20) | ((rs1 & 0x1F) << 15) | ((f3 & 0x7) << 12) | ((imm & 0x1F) << 7) | (op & 0x7F)

def enc_b(imm, rs2, rs1, f3, op=0x63):
    if imm & 1:
        raise ValueError(f"Unaligned branch offset: {imm}")
    u = imm & 0x1FFF
    b12   = (u >> 12) & 1
    b11   = (u >> 11) & 1
    b10_5 = (u >> 5) & 0x3F
    b4_1  = (u >> 1) & 0xF
    return (b12 << 31) | (b10_5 << 25) | ((rs2 & 0x1F) << 20) | ((rs1 & 0x1F) << 15) | ((f3 & 0x7) << 12) | (b4_1 << 8) | (b11 << 7) | (op & 0x7F)

def enc_j(imm, rd, op=0x6F):
    if imm & 1:
        raise ValueError(f"Unaligned jal offset: {imm}")
    u = imm & 0x1FFFFF
    b20    = (u >> 20) & 1
    b19_12 = (u >> 12) & 0xFF
    b11    = (u >> 11) & 1
    b10_1  = (u >> 1) & 0x3FF
    return (b20 << 31) | (b10_1 << 21) | (b11 << 20) | (b19_12 << 12) | ((rd & 0x1F) << 7) | (op & 0x7F)

def assemble_text(text):
    labels = {}
    insns = []
    pc = 0
    for raw in text.splitlines():
        line = raw.split("#", 1)[0].strip()
        if not line:
            continue
        while ":" in line:
            lbl, rest = line.split(":", 1)
            labels[lbl.strip()] = pc
            line = rest.strip()
        if not line:
            continue
        insns.append((pc, line))
        pc += 4

    words = []
    for pc, line in insns:
        parts = re.split(r"[\s,]+", line.strip())
        op = parts[0].lower()
        args = [p for p in parts[1:] if p]
        if op == "nop":
            w = 0x00000013
        elif op in ("add", "sub", "and", "or", "slt"):
            rd, rs1, rs2 = reg_num(args[0]), reg_num(args[1]), reg_num(args[2])
            f3, f7 = {"add": (0, 0), "sub": (0, 0x20), "and": (7, 0), "or": (6, 0), "slt": (2, 0)}[op]
            w = enc_r(f7, rs2, rs1, f3, rd)
        elif op in ("addi", "andi", "ori", "slti"):
            rd, rs1, imm = reg_num(args[0]), reg_num(args[1]), parse_imm(args[2], labels, pc)
            f3 = {"addi": 0, "andi": 7, "ori": 6, "slti": 2}[op]
            w = enc_i(imm, rs1, f3, rd, 0x13)
        elif op == "lw":
            rd = reg_num(args[0])
            imm, rs1 = parse_mem(args[1])
            w = enc_i(imm, rs1, 2, rd, 0x03)
        elif op == "sw":
            rs2 = reg_num(args[0])
            imm, rs1 = parse_mem(args[1])
            w = enc_s(imm, rs2, rs1, 2)
        elif op in ("beq", "bne"):
            rs1, rs2, imm = reg_num(args[0]), reg_num(args[1]), parse_imm(args[2], labels, pc)
            f3 = 0 if op == "beq" else 1
            w = enc_b(imm, rs2, rs1, f3)
        elif op == "jal":
            if len(args) == 1:
                rd, imm = 1, parse_imm(args[0], labels, pc)
            else:
                rd, imm = reg_num(args[0]), parse_imm(args[1], labels, pc)
            w = enc_j(imm, rd)
        elif op == "jalr":
            rd = reg_num(args[0])
            if len(args) == 2 and "(" in args[1]:
                imm, rs1 = parse_mem(args[1])
            else:
                rs1, imm = reg_num(args[1]), parse_imm(args[2], labels, pc)
            w = enc_i(imm, rs1, 0, rd, 0x67)
        else:
            raise ValueError(f"Unsupported instruction at PC={pc:#x}: {line!r}")
        words.append(w)
    return words

def assemble_file(src_path, dst_path):
    words = assemble_text(open(src_path, "r", encoding="utf-8").read())
    with open(dst_path, "w", encoding="utf-8") as f:
        for w in words:
            f.write(f"{w:08x}\n")
    return words

if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("usage: python tools/rvasm.py prog.s out.hex")
    assemble_file(sys.argv[1], sys.argv[2])
