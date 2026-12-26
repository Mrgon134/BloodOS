/* BloodOS Phase 1 boot stub.
 * Multiboot1 header so QEMU -kernel loads this ELF.
 * Enters 32-bit protected mode, identity-maps the first 1 GiB with 2 MiB pages,
 * switches to 64-bit long mode, enables SSE, points FS at a TLS block, then
 * calls the Blood C-ABI export blood_boot_banner and writes the result to COM1.
 */
.set MB_MAGIC, 0x1BADB002
.set MB_FLAGS, 0x00000000
.set MB_CHECKSUM, -(MB_MAGIC + MB_FLAGS)

.section .multiboot, "a"
.align 4
.long MB_MAGIC
.long MB_FLAGS
.long MB_CHECKSUM

.section .bss, "aw", @nobits
.align 4096
pml4:
.skip 4096
pdpt:
.skip 4096
pd:
.skip 4096
.align 16
stack_bottom:
.skip 16384
stack_top:
.align 16
tls_block:
.skip 4096
.align 16
tcb_self:
.skip 16

.section .rodata, "a"
.align 8
gdt:
.quad 0
gdt_code32:
.quad 0x00CF9A000000FFFF
gdt_data32:
.quad 0x00CF92000000FFFF
gdt_code64:
.quad 0x00AF9A000000FFFF
gdt_data64:
.quad 0x00CF92000000FFFF
gdt_end:
gdt_ptr:
.word gdt_end - gdt - 1
.long gdt

.section .text
.code32
.global _start
_start:
    cli
    mov $stack_top, %esp

    /* identity map 0..1GiB: pml4[0] -> pdpt, pdpt[0] -> pd, pd[i] = 2MiB pages */
    mov $pdpt, %eax
    or $0x3, %eax
    mov %eax, pml4
    mov $pd, %eax
    or $0x3, %eax
    mov %eax, pdpt
    mov $pd, %edi
    mov $0x83, %eax          /* present | writable | page size (2MiB) */
    mov $512, %ecx
1:
    mov %eax, (%edi)
    movl $0, 4(%edi)
    add $0x200000, %eax
    add $8, %edi
    loop 1b

    lgdt gdt_ptr

    mov %cr4, %eax
    or $0x20, %eax           /* CR4.PAE */
    mov %eax, %cr4

    mov $pml4, %eax
    mov %eax, %cr3

    mov $0xC0000080, %ecx    /* EFER */
    rdmsr
    or $0x100, %eax          /* EFER.LME */
    wrmsr

    mov %cr0, %eax
    or $0x80000001, %eax     /* PG | PE */
    mov %eax, %cr0

    ljmp $0x18, $long_mode

.code64
long_mode:
    mov $0x20, %ax
    mov %ax, %ds
    mov %ax, %es
    mov %ax, %ss
    mov %ax, %fs
    mov %ax, %gs
    mov $stack_top, %rsp

    /* SSE: clear CR0.EM, set CR0.MP, set CR4.OSFXSR | CR4.OSXMMEXCPT */
    mov %cr0, %rax
    and $0xFFFB, %ax
    or $0x2, %rax
    mov %rax, %cr0
    mov %cr4, %rax
    or $0x600, %rax
    mov %rax, %cr4

    /* FS base = thread pointer. Variant II: [TP] holds TP, TLS data sits below TP. */
    mov $tcb_self, %rax
    mov %rax, tcb_self
    mov %rax, %rdx
    shr $32, %rdx
    mov $0xC0000100, %ecx
    wrmsr

    call kernel_main

2:
    hlt
    jmp 2b

serial_init:
    mov $0x3F9, %dx
    mov $0x00, %al
    out %al, %dx
    mov $0x3FB, %dx
    mov $0x80, %al
    out %al, %dx
    mov $0x3F8, %dx
    mov $0x03, %al
    out %al, %dx
    mov $0x3F9, %dx
    mov $0x00, %al
    out %al, %dx
    mov $0x3FB, %dx
    mov $0x03, %al
    out %al, %dx
    mov $0x3FA, %dx
    mov $0xC7, %al
    out %al, %dx
    mov $0x3FC, %dx
    mov $0x0B, %al
    out %al, %dx
    ret

/* al = byte */
serial_putc:
    push %rax
    push %rdx
    mov %al, %ah
3:
    mov $0x3FD, %dx
    in %dx, %al
    test $0x20, %al
    jz 3b
    mov $0x3F8, %dx
    mov %ah, %al
    out %al, %dx
    pop %rdx
    pop %rax
    ret

/* rsi = buf, ecx = len */
serial_write:
    push %rbx
    mov %ecx, %ebx
    test %ebx, %ebx
    jz 5f
4:
    mov (%rsi), %al
    call serial_putc
    inc %rsi
    dec %ebx
    jnz 4b
5:
    pop %rbx
    ret

/* eax = value, prints 8 hex digits */
serial_hex32:
    push %rbx
    mov %eax, %ebx
    mov $8, %ecx
6:
    rol $4, %ebx
    mov %ebx, %eax
    and $0xF, %eax
    cmp $10, %al
    jb 7f
    add $('a' - 10), %al
    jmp 8f
7:
    add $'0', %al
8:
    call serial_putc
    dec %ecx
    jnz 6b
    pop %rbx
    ret

.section .rodata
msg_sum:
.ascii "checksum=0x"
.set msg_sum_len, . - msg_sum

.section .bss
.align 16
banner_buf:
.skip 128
