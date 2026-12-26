ENTRY(_start)

PHDRS {
    text PT_LOAD FLAGS(5);
    data PT_LOAD FLAGS(6);
    tls PT_TLS FLAGS(4);
    note PT_NOTE FLAGS(4);
}

SECTIONS {
    . = 1M;

    .note.Xen : ALIGN(4) { KEEP(*(.note.Xen)) } :text :note
    .multiboot : ALIGN(4) { KEEP(*(.multiboot)) } :text
    .text : ALIGN(4K) { *(.text .text.*) } :text
    .rodata : ALIGN(4K) { *(.rodata .rodata.*) *(.blood_blame) } :text

    .data : ALIGN(4K) { *(.data .data.*) } :data
    .tdata : ALIGN(16) { *(.tdata .tdata.*) } :data :tls
    .tbss : ALIGN(16) { *(.tbss .tbss.*) *(.tcommon) } :data :tls
    .bss : ALIGN(4K) {
        *(COMMON)
        *(.bss .bss.*)
    } :data

    /DISCARD/ : { *(.eh_frame) *(.comment) }
}
