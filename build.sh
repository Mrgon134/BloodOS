#!/bin/sh
# One-command rebuild of BloodOS: bare-metal x86_64 images + wasm32 browser demo.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
BLOOD=/home/box/.blood/toolchains/v0.0.23/blood
cd "$ROOT/blood"
"$BLOOD" check
"$BLOOD" test
"$BLOOD" lint
rm -rf "$ROOT/build/ir"
"$BLOOD" build bloodos.main --emit ir -o "$ROOT/build/ir"
"$BLOOD" build bloodos.main --target wasm32-unknown-unknown --emit cdylib --opt z -o "$ROOT/build/bloodos.wasm"

mkdir -p "$ROOT/build/freestanding"
sed 's/"target-cpu"="x86-64-v3"/"target-cpu"="x86-64"/' "$ROOT/build/ir/0022-shard_0.ll" > "$ROOT/build/freestanding/shard.ll"
llc-19 -O2 -mtriple=x86_64-unknown-none -mcpu=x86-64 -relocation-model=static -code-model=kernel -filetype=obj \
  "$ROOT/build/freestanding/shard.ll" -o "$ROOT/build/freestanding/shard.o"

python3 "$ROOT/boot/gen_stubs.py" "$ROOT/build/freestanding/shard.o" "$ROOT/boot/stubs.S"

clang -m64 -ffreestanding -c "$ROOT/boot/boot.S" -o "$ROOT/build/freestanding/boot.o"
clang -m64 -ffreestanding -c "$ROOT/boot/pvh.S" -o "$ROOT/build/freestanding/pvh.o"
clang -m64 -ffreestanding -fno-stack-protector -mno-red-zone -fno-pic -mcmodel=kernel -O2 -c "$ROOT/boot/host.c" -o "$ROOT/build/freestanding/host.o"
clang -m64 -ffreestanding -c "$ROOT/boot/stubs.S" -o "$ROOT/build/freestanding/stubs.o"

ld.lld -nostdlib -static --gc-sections -T "$ROOT/boot/linker.ld" -o "$ROOT/build/bloodos.elf" \
  "$ROOT/build/freestanding/boot.o" "$ROOT/build/freestanding/pvh.o" \
  "$ROOT/build/freestanding/host.o" "$ROOT/build/freestanding/shard.o" "$ROOT/build/freestanding/stubs.o"

python3 "$ROOT/boot/mkelf32.py" "$ROOT/build/bloodos.elf" "$ROOT/build/bloodos32.elf"

rm -rf "$ROOT/build/iso"
mkdir -p "$ROOT/build/iso/boot/grub"
cp "$ROOT/build/bloodos.elf" "$ROOT/build/iso/boot/bloodos.elf"
cp "$ROOT/boot/grub/grub.cfg" "$ROOT/build/iso/boot/grub/grub.cfg"
grub-mkrescue -o "$ROOT/build/bloodos.iso" "$ROOT/build/iso" >/dev/null

python3 "$ROOT/build.py"
ls -l "$ROOT/build/bloodos.elf" "$ROOT/build/bloodos32.elf" "$ROOT/build/bloodos.iso" "$ROOT/build/bloodos.wasm" "$ROOT/web/index.html"
