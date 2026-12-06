// Browser check for the embedded page. Chromium and WebKit.
// usage: node tests/browser_test.mjs chromium
//        node tests/browser_test.mjs webkit
import { createServer } from "node:http";
import { readFileSync, existsSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const name = process.argv[2];
if (name !== "chromium" && name !== "webkit") {
  console.error("usage: node tests/browser_test.mjs chromium|webkit");
  process.exit(1);
}
const biosphere = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const pagePath = path.join(biosphere, "index.html");
if (!existsSync(pagePath)) {
  console.error("missing " + pagePath);
  process.exit(1);
}
const pw = await import("playwright-core");
const stamp = readFileSync(path.join(biosphere, "version.txt"), "utf8").trim();
const engine = readFileSync(path.join(biosphere, "obj/native-engine.txt"), "utf8");
const digest = engine.split("\n").find((line) => line.startsWith("D 42 ")).split(" ").pop();
const probe = engine.split("\n").find((line) => line.startsWith("P 42 ")).split(" ").pop();
const sha = stamp.split(" ").pop();

const server = createServer((req, res) => {
  const url = new URL(req.url, "http://127.0.0.1");
  const file = url.pathname === "/" ? "/index.html" : url.pathname;
  const full = path.join(biosphere, path.normalize(file));
  if (!full.startsWith(biosphere) || !existsSync(full)) {
    res.writeHead(404);
    res.end("missing");
    return;
  }
  const body = readFileSync(full);
  const type = full.endsWith(".html") ? "text/html" : "text/plain";
  res.writeHead(200, { "Content-Type": type, "Cache-Control": "no-store" });
  res.end(body);
});
await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
const port = server.address().port;
const exe = {
  chromium: process.env.PW_CHROMIUM,
  webkit: process.env.PW_WEBKIT
};
const browser = await pw[name].launch(exe[name] ? { executablePath: exe[name] } : {});
const bad = [];
try {
  const page = await browser.newPage({ viewport: { width: 1100, height: 800 } });
  await page.goto("http://127.0.0.1:" + port + "/index.html", { waitUntil: "networkidle" });
  await page.waitForFunction(() => document.getElementById("probe").textContent !== "…");
  const shown = await page.evaluate(() => ({
    stamp: document.getElementById("stamp").textContent,
    sha: document.getElementById("sha").textContent,
    probe: document.getElementById("probe").textContent,
    digest: document.getElementById("digest").textContent,
    grid: document.getElementById("grid").textContent,
    width: document.getElementById("map").width
  }));
  if (shown.stamp !== stamp) bad.push("stamp " + shown.stamp);
  if (shown.sha !== sha) bad.push("sha " + shown.sha);
  if (shown.probe !== probe) bad.push("probe " + shown.probe);
  if (shown.digest !== digest) bad.push("digest " + shown.digest);
  if (shown.grid !== "128 x 64") bad.push("grid " + shown.grid);
  const varied = await page.evaluate(() => {
    const canvas = document.getElementById("map");
    const ctx = canvas.getContext("2d");
    const data = ctx.getImageData(0, 0, canvas.width, canvas.height).data;
    let min = 255;
    let max = 0;
    for (let i = 2; i < data.length; i += 4) {
      if (data[i] < min) min = data[i];
      if (data[i] > max) max = data[i];
    }
    return max - min;
  });
  if (varied < 20) bad.push("map is flat " + varied);
  const wide = shown.width;
  await page.setViewportSize({ width: 480, height: 700 });
  await page.waitForTimeout(100);
  const narrow = await page.evaluate(() => document.getElementById("map").width);
  if (narrow >= wide) bad.push("resize did not shrink the map " + wide + " to " + narrow);
  const download = page.waitForEvent("download");
  await page.keyboard.press("F9");
  const file = await download;
  const stream = await file.createReadStream();
  const chunks = [];
  for await (const chunk of stream) {
    chunks.push(chunk);
  }
  const report = JSON.parse(Buffer.concat(chunks).toString("utf8"));
  if (report.sha !== sha) bad.push("report sha " + report.sha);
  if (report.digest !== digest) bad.push("report digest " + report.digest);
  if (report.seed !== 42) bad.push("report seed " + report.seed);
  if (report.columns !== 128 || report.rows !== 64) bad.push("report grid");
  if (await page.locator("#auto").count() !== 1 || await page.locator("#auto-seed").count() !== 1) {
    bad.push("auto controls are not on the page");
  } else {
  await page.fill("#auto-seed", "7");
  const downloads = [];
  page.on("download", (item) => { downloads.push(item); });
  await page.click("#auto");
  await page.waitForFunction(() => document.getElementById("auto").textContent === "Stop");
  await page.waitForTimeout(500);
  await page.click("#auto");
  await page.waitForFunction(() => document.getElementById("auto").textContent === "Auto");
  await page.waitForTimeout(300);
  const autoFile = downloads.find((item) => item.suggestedFilename() === "biosphere-auto.json");
  if (!autoFile) {
    bad.push("no auto report download");
  } else {
    const stream = await autoFile.createReadStream();
    const chunks = [];
    for await (const chunk of stream) chunks.push(chunk);
    const body = JSON.parse(Buffer.concat(chunks).toString("utf8"));
    if (body.sha !== sha) bad.push("auto sha " + body.sha);
    if (body.auto_seed !== 7) bad.push("auto seed " + body.auto_seed);
    if (!Array.isArray(body.actions) || body.actions.length < 1) bad.push("auto actions");
    else {
      const last = body.actions[body.actions.length - 1];
      if (!last.tick || !last.action || typeof last.value !== "number" || !/^[0-9a-f]{16}$/.test(last.digest)) {
        bad.push("auto action " + JSON.stringify(last));
      }
      if (!body.report || body.report.digest !== last.digest || body.report.sha !== sha) {
        bad.push("auto final report");
      }
    }
  }
  }
} finally {
  await browser.close();
  server.close();
}
if (bad.length) {
  console.error(name + " failed:");
  for (const item of bad) console.error("  " + item);
  process.exit(1);
}
console.log(name + " ok");
