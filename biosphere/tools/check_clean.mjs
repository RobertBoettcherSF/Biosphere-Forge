#!/usr/bin/env node
// Fails if a blocked name appears in the public tree. The names are
// stored encoded so this file does not contain them.
// Usage: node tools/check_clean.mjs [--sources] [ROOT]
import { execFileSync } from "node:child_process";
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join, relative, resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const ENCODED = [
  "c2ltZWFydGgKbWF4aXMKZ2FpYQ=="
].join("");

const decode = () => Buffer.from(ENCODED, "base64").toString("utf8").split("\n").filter(Boolean);
const terms = decode().map((t) => ({ t, re: new RegExp(t, "i") }));
const here = dirname(fileURLToPath(import.meta.url));
const args = process.argv.slice(2).filter((a) => !a.startsWith("--"));
const sourcesOnly = process.argv.includes("--sources");
const root = resolve(args[0] || join(here, "..", ".."));

function listFiles() {
  try {
    const out = execFileSync("git", ["-C", root, "ls-files", "-z", "--cached", "--others", "--exclude-standard"], { maxBuffer: 1 << 28 });
    return out.toString("utf8").split("\0").filter(Boolean);
  } catch (e) {
    const acc = [];
    const walk = (d) => {
      for (const n of readdirSync(d)) {
        if (n === ".git" || n === "obj" || n === "node_modules") continue;
        const p = join(d, n);
        if (statSync(p).isDirectory()) walk(p); else acc.push(relative(root, p));
      }
    };
    walk(root);
    return acc;
  }
}

const hits = [];
let scanned = 0;
for (const f of listFiles()) {
  if (f.startsWith(".git/") || f.startsWith("biosphere/obj/") || f.startsWith("gates/") || f.includes("/obj/")) continue;
  if (sourcesOnly && f === "biosphere/index.html") continue;
  for (const { re } of terms) if (re.test(f)) hits.push(f);
  let buf;
  try { buf = readFileSync(join(root, f)); } catch (e) { continue; }
  if (buf.includes(0)) continue;
  scanned++;
  const lines = buf.toString("latin1").split("\n");
  for (let i = 0; i < lines.length; i++) {
    const text = lines[i].length > 2000 ? lines[i].replace(/[A-Za-z0-9+/=]{2000,}/g, "") : lines[i];
    for (const { re } of terms) if (re.test(text)) { hits.push(f + ":" + (i + 1)); break; }
  }
}
if (hits.length) {
  console.error("clean-room check FAILED: " + hits.length + " hits");
  for (const hit of hits.slice(0, 40)) console.error("  " + hit);
  process.exit(1);
}
console.log("clean-room check ok: " + terms.length + " terms, " + scanned + " text files scanned, no hits");
