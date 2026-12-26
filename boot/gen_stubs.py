#!/usr/bin/env python3
"""Emit freestanding stubs for symbols the Blood IR leaves undefined."""
import subprocess
import sys

obj, dest = sys.argv[1], sys.argv[2]
nm = subprocess.check_output(["nm", "-u", obj], text=True)
syms = []
for line in nm.splitlines():
    parts = line.split()
    if parts and parts[0] == "U":
        syms.append(parts[1])
    elif len(parts) >= 2 and parts[-2] == "U":
        syms.append(parts[-1])

lines = [".text"]
lines += [
    ".global __blood_export_enter", "__blood_export_enter:", "    ret",
    ".global __blood_export_leave", "__blood_export_leave:", "    ret",
    ".global __blood_arena_foreign_exit", "__blood_arena_foreign_exit:", "    ret",
    ".global __blood_arena_restore", "__blood_arena_restore:", "    ret",
    ".global memcpy", "memcpy:",
    "    mov %rdi, %rax", "    test %rdx, %rdx", "    jz 2f", "    xor %rcx, %rcx",
    "1:", "    mov (%rsi,%rcx), %r8b", "    mov %r8b, (%rdi,%rcx)", "    inc %rcx", "    cmp %rdx, %rcx", "    jb 1b",
    "2:", "    ret",
    ".global memset", "memset:",
    "    mov %rdi, %rax", "    test %rdx, %rdx", "    jz 4f", "    xor %rcx, %rcx",
    "3:", "    mov %sil, (%rdi,%rcx)", "    inc %rcx", "    cmp %rdx, %rcx", "    jb 3b",
    "4:", "    ret",
]
traps = [
    "__blood_trap_assertion_failed", "__blood_trap_bounds_check", "__blood_trap_bounds",
    "__blood_trap_integer_overflow", "__blood_trap_arena_out_of_memory",
    "__blood_trap_division_by_zero", "__blood_trap_overflow_among",
]
for t in traps:
    lines.append(".global " + t)
lines += [
    "trap_common:",
    "    lea trap_msg(%rip), %rsi",
    "5:", "    mov (%rsi), %al", "    test %al, %al", "    jz 7f", "    mov %al, %ah",
    "6:", "    mov $0x3FD, %dx", "    in %dx, %al", "    test $0x20, %al", "    jz 6b",
    "    mov $0x3F8, %dx", "    mov %ah, %al", "    out %al, %dx", "    inc %rsi", "    jmp 5b",
    "7:", "    hlt", "    jmp 7b",
]
for t in traps:
    lines += [t + ":", "    jmp trap_common"]
for s in syms:
    if s.startswith("blood$"):
        lines += [".global " + s, s + ":", "    xor %eax, %eax", "    ret"]
lines += [".section .rodata", "trap_msg:", '.asciz "Blood trap"', '.section .blood_blame, "a"']
for s in syms:
    if s.startswith(".fn_"):
        lines += [".global " + s, s + ":", ".byte 0"]
lines += [
    '.section .tbss, "awT", @nobits',
    ".align 16",
    ".global __blood_rt_tls",
    "__blood_rt_tls:",
    ".skip 512",
    ".section .rodata",
    ".align 8",
    ".global __blood_arena_cap",
    "__blood_arena_cap:",
    ".quad 0",
    ".global __blood_buf_empty",
    "__blood_buf_empty:",
    ".quad 0",
]
open(dest, "w").write("\n".join(lines) + "\n")
print(f"stubs: {len(syms)} undefined symbols covered")
