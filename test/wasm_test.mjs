import fs from "fs";
const buf = fs.readFileSync(new URL("../build/bloodos.wasm", import.meta.url));
const { instance } = await WebAssembly.instantiate(buf, {});
const ex = instance.exports;
if (ex.__wasm_call_ctors) ex.__wasm_call_ctors();
const ARENA = 65536;
const arena = ex.blood_alloc(ARENA, 16) >>> 0;
const outPtr = ex.blood_alloc(8192, 16) >>> 0;
const namePtr = ex.blood_alloc(64, 16) >>> 0;

function drain() {
  let text = "";
  for (;;) {
    const n = ex.kernel_read_output(arena, ARENA, outPtr, 8192) >>> 0;
    if (!n) break;
    text += new TextDecoder().decode(new Uint8Array(ex.memory.buffer, outPtr, n));
  }
  return text;
}
function cmd(s) {
  for (const ch of s) ex.kernel_input_char(arena, ARENA, ch.charCodeAt(0));
  const flags = ex.kernel_input_char(arena, ARENA, 10) >>> 0;
  return { flags, text: drain() };
}
function assert(cond, msg) {
  if (!cond) { console.error("FAIL", msg); process.exitCode = 1; }
  else console.log("ok", msg);
}

assert((ex.kernel_init(arena, ARENA) >>> 0) === 0, "kernel_init");
const boot = drain();
assert(boot.includes("BloodOS 0.2.0"), "boot banner");
assert((ex.kernel_process_count(arena, ARENA) >>> 0) === 5, "5 seeded tasks");
assert((ex.kernel_file_count(arena, ARENA) >>> 0) === 5, "5 seeded files");
assert((ex.kernel_frames_total() >>> 0) === 256, "256 frames");

let r = cmd("uname");
assert(r.text.includes("BloodOS 0.2.0 blood-kernel x86_64+wasm32"), "uname");
r = cmd("ps");
assert(r.text.includes("idle") && r.text.includes("ksh") && r.text.includes("vfsd"), "ps");
const before = ex.kernel_frames_used(arena, ARENA) >>> 0;
r = cmd("spawn netd");
assert(r.text.includes("spawned netd pid 5 pages 4"), "spawn");
assert((ex.kernel_process_count(arena, ARENA) >>> 0) === 6, "process count after spawn");
assert((ex.kernel_frames_used(arena, ARENA) >>> 0) === before + 4, "spawn allocates 4 frames");
r = cmd("ps");
assert(r.text.includes("netd"), "ps shows netd");
r = cmd("ls");
assert(r.text.includes("/etc/motd") && r.text.includes("/README"), "ls");
r = cmd("cat /etc/motd");
assert(r.text.includes("Welcome to BloodOS."), "cat motd");
r = cmd("write /hello Blood bare-metal works!");
assert(r.text.includes("wrote 23 bytes to /hello"), "write");
r = cmd("cat /hello");
assert(r.text.includes("Blood bare-metal works!"), "cat hello");
r = cmd("mem");
assert(r.text.includes("frames 256") && r.text.includes("bitmap:"), "mem");
r = cmd("kill 0");
assert(r.text.includes("pid 0 is protected"), "protect pid 0");
r = cmd("kill 5");
assert(r.text.includes("killed pid 5"), "kill 5");
assert((ex.kernel_process_count(arena, ARENA) >>> 0) === 5, "process count after kill");
r = cmd("rm /hello");
assert(r.text.includes("removed /hello"), "rm");

const n = ex.kernel_process_name(arena, ARENA, 0, namePtr, 64) >>> 0;
const pname = new TextDecoder().decode(new Uint8Array(ex.memory.buffer, namePtr, n));
assert(pname === "idle", "process name telemetry");
const fn = ex.kernel_file_name(arena, ARENA, 0, namePtr, 64) >>> 0;
const fname = new TextDecoder().decode(new Uint8Array(ex.memory.buffer, namePtr, fn));
assert(fname.startsWith("/"), "file name telemetry " + fname);
assert((ex.kernel_frame_state(arena, ARENA, 0) >>> 0) === 1, "frame 0 is kernel");
const sum = ex.kernel_checksum(arena, ARENA) >>> 0;
assert(sum !== 0, "checksum " + sum.toString(16));
ex.kernel_tick(arena, ARENA);
assert((ex.kernel_uptime(arena, ARENA) >>> 0) >= 1, "uptime after tick");
r = cmd("halt");
assert(r.flags === 1, "halt flag");
ex.kernel_init(arena, ARENA);
drain();
r = cmd("reboot");
assert(r.flags === 2, "reboot flag");
console.log(process.exitCode ? "WASM TEST FAILED" : "WASM TEST PASSED");
