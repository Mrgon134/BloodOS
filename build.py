#!/usr/bin/env python3
"""Assemble the offline single-file BloodOS browser demo."""
import base64
from pathlib import Path

root = Path(__file__).resolve().parent
wasm = (root / "build" / "bloodos.wasm").read_bytes()
font = Path("/usr/share/fonts/truetype/sand-box/google/JetBrains Mono/JetBrainsMono-VariableFont_wght.ttf").read_bytes()
tpl = (root / "web" / "index.template.html").read_text()
html = (
    tpl.replace("__WASM_B64__", base64.b64encode(wasm).decode())
    .replace("__FONT_B64__", base64.b64encode(font).decode())
    .replace("__WASM_SIZE__", f"{len(wasm)} B")
)
out = root / "web" / "index.html"
out.write_text(html)
print(f"wrote {out} ({out.stat().st_size} bytes), wasm {len(wasm)} bytes")
