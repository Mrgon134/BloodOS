#!/usr/bin/env python3
"""Wrap the ELF64 BloodOS image in an ELF32 multiboot container.

QEMU -kernel refuses 64-bit ELF multiboot images. The container keeps the
same load addresses and the same machine code; only the ELF header class changes.
"""
import struct
import sys

src_path, dst_path = sys.argv[1], sys.argv[2]
src = open(src_path, "rb").read()

def loads(blob):
    e_phoff = struct.unpack_from("<Q", blob, 32)[0]
    e_phentsize, e_phnum = struct.unpack_from("<HH", blob, 54)
    out = []
    for i in range(e_phnum):
        off = e_phoff + i * e_phentsize
        p_type, p_flags = struct.unpack_from("<II", blob, off)
        p_offset, p_vaddr, p_paddr, p_filesz, p_memsz, p_align = struct.unpack_from("<QQQQQQ", blob, off + 8)
        if p_type == 1:
            out.append((p_offset, p_vaddr, p_paddr, p_filesz, p_memsz, p_flags, p_align))
    return out

segs = loads(src)
entry = struct.unpack_from("<Q", src, 24)[0]
# Place payload at file offset 0x1000, preserving relative file offsets from the first segment.
first_off = segs[0][0]
payload_end = max(off + fsz for off, _, _, fsz, _, _, _ in segs)
payload = src[first_off:payload_end]

ehsize, phentsize, phnum = 52, 32, len(segs)
data_off = 0x1000
out = bytearray(data_off + len(payload))
out[0:4] = b"\x7fELF"
out[4] = 1
out[5] = 1
out[6] = 1
struct.pack_into("<H", out, 16, 2)
struct.pack_into("<H", out, 18, 3)
struct.pack_into("<I", out, 20, 1)
struct.pack_into("<I", out, 24, entry)
struct.pack_into("<I", out, 28, ehsize)
struct.pack_into("<H", out, 40, ehsize)
struct.pack_into("<H", out, 42, phentsize)
struct.pack_into("<H", out, 44, phnum)

for i, (p_offset, p_vaddr, p_paddr, p_filesz, p_memsz, p_flags, p_align) in enumerate(segs):
    file_off = data_off + (p_offset - first_off)
    struct.pack_into(
        "<IIIIIIII",
        out,
        ehsize + i * phentsize,
        1,
        file_off,
        p_vaddr,
        p_paddr,
        p_filesz,
        p_memsz,
        p_flags,
        p_align if p_align else 0x1000,
    )
out[data_off:data_off + len(payload)] = payload
open(dst_path, "wb").write(out)
print(f"elf32 container: {len(out)} bytes, entry {entry:#x}, loads {len(segs)}")
