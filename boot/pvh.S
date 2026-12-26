/* Xen PVH note: lets QEMU -kernel load a 64-bit ELF and enter at _start in 32-bit mode. */
.section .note.Xen, "a", @note
.align 4
.long 4
.long 4
.long 18
.asciz "Xen"
.long _start
