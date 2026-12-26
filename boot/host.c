/* BloodOS bare-metal host: serial, VGA, keyboard, and the kernel loop. */
typedef unsigned char u8;
typedef unsigned short u16;
typedef unsigned int u32;
typedef unsigned long u64;

extern u32 kernel_init(u8 *arena, u64 len);
extern u32 kernel_input_char(u8 *arena, u64 len, u8 ch);
extern u32 kernel_read_output(u8 *arena, u64 len, u8 *out, u64 out_len);
extern u32 kernel_tick(u8 *arena, u64 len);

#define ARENA_LEN 65536
static u8 arena[ARENA_LEN] __attribute__((aligned(16)));
static u8 outbuf[4096];

static inline void outb(u16 port, u8 val) {
    __asm__ volatile ("outb %0, %1" : : "a"(val), "Nd"(port));
}
static inline u8 inb(u16 port) {
    u8 v;
    __asm__ volatile ("inb %1, %0" : "=a"(v) : "Nd"(port));
    return v;
}

static void serial_init(void) {
    outb(0x3F9, 0x00);
    outb(0x3FB, 0x80);
    outb(0x3F8, 0x01);
    outb(0x3F9, 0x00);
    outb(0x3FB, 0x03);
    outb(0x3FA, 0xC7);
    outb(0x3FC, 0x0B);
}

static void serial_putc(u8 c) {
    while ((inb(0x3FD) & 0x20) == 0) { }
    outb(0x3F8, c);
}

static int serial_has(void) { return inb(0x3FD) & 1; }
static u8 serial_getc(void) { return inb(0x3F8); }

static volatile u16 *const vga = (volatile u16 *)0xB8000;
static int vga_row = 0;
static int vga_col = 0;
static u8 vga_attr = 0x07;

static void vga_cell(int row, int col, u8 ch) {
    vga[row * 80 + col] = (u16)ch | ((u16)vga_attr << 8);
}

static void vga_clear(void) {
    for (int i = 0; i < 80 * 25; i++) vga[i] = (u16)' ' | ((u16)vga_attr << 8);
    vga_row = 0;
    vga_col = 0;
}

static void vga_scroll(void) {
    if (vga_row < 25) return;
    for (int r = 1; r < 25; r++) {
        for (int c = 0; c < 80; c++) vga[(r - 1) * 80 + c] = vga[r * 80 + c];
    }
    for (int c = 0; c < 80; c++) vga[24 * 80 + c] = (u16)' ' | ((u16)vga_attr << 8);
    vga_row = 24;
}

static void vga_putc(u8 ch) {
    if (ch == 12) { vga_clear(); return; }
    if (ch == '\n') {
        vga_col = 0;
        vga_row++;
        vga_scroll();
        return;
    }
    if (ch == '\r') { vga_col = 0; return; }
    if (ch == 8) {
        if (vga_col > 0) vga_col--;
        else if (vga_row > 0) { vga_row--; vga_col = 79; }
        vga_cell(vga_row, vga_col, ' ');
        return;
    }
    if (ch < 32) return;
    vga_cell(vga_row, vga_col, ch);
    vga_col++;
    if (vga_col >= 80) {
        vga_col = 0;
        vga_row++;
        vga_scroll();
    }
}

static void emit(u8 ch) {
    if (ch == 12) {
        const char *seq = "\x1b[2J\x1b[H";
        for (const char *p = seq; *p; p++) serial_putc((u8)*p);
        vga_clear();
        return;
    }
    if (ch == '\n') {
        serial_putc('\r');
        serial_putc('\n');
        vga_putc('\n');
        return;
    }
    serial_putc(ch);
    vga_putc(ch);
}

static void flush_output(void) {
    for (;;) {
        u32 n = kernel_read_output(arena, ARENA_LEN, outbuf, sizeof outbuf);
        if (n == 0) break;
        for (u32 i = 0; i < n; i++) emit(outbuf[i]);
    }
}

static void serial_puts(const char *s) {
    for (; *s; s++) {
        u8 c = (u8)*s;
        if (c == '\n') { serial_putc('\r'); serial_putc('\n'); vga_putc('\n'); }
        else { serial_putc(c); vga_putc(c); }
    }
}

static const char sc_plain[128] = {
    0, 27, '1','2','3','4','5','6','7','8','9','0','-','=', 8, '\t',
    'q','w','e','r','t','y','u','i','o','p','[',']', '\n', 0,
    'a','s','d','f','g','h','j','k','l',';', '\'', 96, 0, '\\',
    'z','x','c','v','b','n','m',',','.','/', 0, '*', 0, ' ',
};
static const char sc_shift[128] = {
    0, 27, '!','@','#','$','%','^','&','*','(',')','_','+', 8, '\t',
    'Q','W','E','R','T','Y','U','I','O','P','{','}', '\n', 0,
    'A','S','D','F','G','H','J','K','L',':','"', '~', 0, '|',
    'Z','X','C','V','B','N','M','<','>','?', 0, '*', 0, ' ',
};
static int shift_down = 0;

static int kbd_poll(u8 *out) {
    if ((inb(0x64) & 1) == 0) return 0;
    u8 sc = inb(0x60);
    if (sc == 0x2A || sc == 0x36) { shift_down = 1; return 0; }
    if (sc == 0xAA || sc == 0xB6) { shift_down = 0; return 0; }
    if (sc & 0x80) return 0;
    char c = shift_down ? sc_shift[sc] : sc_plain[sc];
    if (c == 0) return 0;
    *out = (u8)c;
    return 1;
}

static void shutdown(void) {
    serial_puts("\nBloodOS halted.\n");
    outb(0xf4, 0x10);
    for (;;) __asm__ volatile ("cli; hlt");
}

void kernel_main(void) {
    serial_init();
    vga_clear();
    kernel_init(arena, ARENA_LEN);
    flush_output();

    u32 spin = 0;
    for (;;) {
        int got = 0;
        u8 ch = 0;
        if (serial_has()) {
            ch = serial_getc();
            got = 1;
        } else if (kbd_poll(&ch)) {
            got = 1;
        }
        if (got) {
            u32 flags = kernel_input_char(arena, ARENA_LEN, ch);
            flush_output();
            if (flags & 1) shutdown();
            if (flags & 2) {
                kernel_init(arena, ARENA_LEN);
                flush_output();
            }
        }
        spin++;
        if (spin >= 200000u) {
            spin = 0;
            kernel_tick(arena, ARENA_LEN);
        }
    }
}
