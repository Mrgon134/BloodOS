# BloodOS

A small hybrid OS kernel written in Blood. One zero-alloc, zero-float kernel source is compiled twice:

- a freestanding x86_64 kernel that boots in QEMU
- a `wasm32-unknown-unknown` module that runs the same kernel in the browser

The kernel keeps all of its state in a caller-provided 64 KB byte arena. Bare metal passes a static `.bss` arena. The browser passes a slice of WASM linear memory.

Blood toolchain used: **0.0.23** (`#304e45c1`).

## Architecture

```
                 blood/main.blood
                  zero-alloc kernel
                   /            \
                  /              \
     LLVM IR -> llc-19        wasm32 cdylib
     freestanding x86_64       bloodos.wasm
            |                      |
     boot stub + host          web/index.html
     multiboot, long mode      offline single file
     serial, VGA, PS/2
            |
     bloodos.elf (ELF64)
     bloodos32.elf (ELF32 container for qemu -kernel)
     bloodos.iso (GRUB, boots the ELF64 image)
```

Blood 0.0.23 has no bare-metal target. `blood build --emit ir` emits hosted `x86_64-unknown-linux-gnu` IR. The build retargets the kernel shard to baseline x86-64 and links it with `ld.lld -nostdlib`, plus small stubs for `memcpy`, the export-wrapper runtime, trap handlers, and TLS.

The C ABI export wrappers use local-exec TLS (`__blood_rt_tls`). The boot stub sets the FS base before calling into Blood.

QEMU `-kernel` refuses a 64-bit multiboot ELF (`Cannot load x86-64 image, give a 32bit one.`). `bloodos32.elf` is an ELF32 container with the same load addresses and the same machine code as `bloodos.elf`. The GRUB ISO boots the ELF64 image directly.

## Kernel

The arena is 256 frames of 256 bytes.

- Tasks: 16 slots. `kernel_init` seeds `idle`, `init`, `tty0`, `vfsd`, and `ksh`. `kernel_tick` advances uptime and rotates runnable tasks round-robin. `spawn` allocates 4 frames. `kill` frees them. PIDs 0 and 1 are protected.
- VFS: 16 files, up to 512 bytes each. Boot files: `/etc/motd`, `/etc/version`, `/proc/cpuinfo`, `/proc/meminfo`, `/README`.
- Frame bitmap: `0` free, `1` kernel, `2` process, `3` VFS.
- Shell: `help`, `uname`, `uptime`, `ps`, `spawn`, `kill`, `ls`, `cat`, `write`, `rm`, `mem`, `echo`, `clear`, `reboot`, `halt`.

`kernel_input_char` returns bit 0 when `halt` was requested and bit 1 when `reboot` was requested.

## Build

```sh
./build.sh
```

This runs `blood check`, `blood test`, and `blood lint`, then produces:

| File | Role |
| --- | --- |
| `build/bloodos.elf` | ELF64 freestanding kernel |
| `build/bloodos32.elf` | ELF32 multiboot container of the same code |
| `build/bloodos.iso` | GRUB ISO that boots `bloodos.elf` |
| `build/bloodos.wasm` | wasm32 kernel |
| `web/index.html` | offline browser console with the wasm embedded |

## Run

```sh
qemu-system-x86_64 -kernel build/bloodos32.elf -nographic -serial stdio -no-reboot
qemu-system-x86_64 -cdrom build/bloodos.iso -nographic -serial stdio -no-reboot
```

Open `web/index.html` directly in a browser. No server is required.

Serial input and PS/2 keyboard input both reach `ksh`. Output is mirrored to COM1 and the VGA text buffer.


## Verified sizes

Measured after `./build.sh` on this machine:

| File | Bytes |
| --- | ---: |
| `build/bloodos.elf` | 75032 |
| `build/bloodos32.elf` | 44176 |
| `build/bloodos.iso` | 5197824 |
| `build/bloodos.wasm` | 17216 |
| `build/bloodos.wasm` gzip | 7052 |
| `web/index.html` | 291288 |

`web/index.html` includes the embedded wasm and an embedded JetBrains Mono font, so it works offline.

## License

MIT
