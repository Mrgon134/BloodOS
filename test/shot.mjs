import { chromium } from "/usr/local/lib/pnpm/5/.pnpm/playwright@1.63.0-alpha-2026-08-31/node_modules/playwright/index.mjs";
const browser = await chromium.launch({ executablePath: "/usr/bin/google-chrome", args: ["--no-sandbox"] });
const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
const errors = [];
page.on("console", (m) => { if (m.type() === "error") errors.push(m.text()); });
page.on("pageerror", (e) => errors.push(String(e)));
await page.goto("file:///workspace/bloodos/web/index.html");
await page.waitForFunction(() => document.getElementById("term").textContent.includes("ksh ready"));
async function run(cmd) {
  await page.fill("#line", cmd);
  await page.press("#line", "Enter");
  await page.waitForTimeout(60);
}
await run("ps");
await run("spawn netd");
await run("mem");
await page.waitForTimeout(200);
const term = await page.textContent("#term");
const procs = await page.locator("#procs tr").count();
const files = await page.locator("#files .file").count();
const frames = await page.locator("#frames .cell").count();
const procText = await page.locator("#procs").innerText();
console.log(JSON.stringify({
  procs, files, frames,
  uptime: await page.textContent("#uptime"),
  wasm: await page.textContent("#wasmSize"),
  hasNetd: procText.includes("netd"),
  hasMem: term.includes("bitmap:"),
  errors
}, null, 2));
await page.screenshot({ path: "/workspace/bloodos/audit-desktop.png" });

// interactive checks
await page.click("#files .file");
await page.waitForTimeout(80);
const afterCat = await page.textContent("#term");
await page.click("#tickBtn");
const up1 = Number(await page.textContent("#uptime"));
await page.click("#resetBtn");
await page.waitForTimeout(80);
const afterReset = await page.textContent("#term");
const procsAfterReset = await page.locator("#procs tr").count();
console.log(JSON.stringify({
  catWorked: afterCat.includes("Welcome to BloodOS.") || afterCat.includes("cat "),
  up1,
  resetBanner: afterReset.includes("ksh ready"),
  procsAfterReset,
  errors
}));

const mob = await browser.newPage({ viewport: { width: 390, height: 844 } });
const merr = [];
mob.on("pageerror", (e) => merr.push(String(e)));
mob.on("console", (m) => { if (m.type() === "error") merr.push(m.text()); });
await mob.goto("file:///workspace/bloodos/web/index.html");
await mob.waitForTimeout(700);
await mob.screenshot({ path: "/workspace/bloodos/audit-mobile.png", fullPage: true });
console.log("mobile errors", merr);
await browser.close();
