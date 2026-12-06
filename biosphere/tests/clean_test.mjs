// The clean-room checker must accept this repo and reject the three
// blocked names. The names are built here so this file does not
// contain them.
import { execFileSync } from "node:child_process";
import { mkdtempSync, writeFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const checker = path.resolve(here, "../tools/check_clean.mjs");
const repo = path.resolve(here, "../..");
const names = Buffer.from("U2ltRWFydGgKTWF4aXMKR2FpYQ==", "base64")
  .toString("utf8")
  .split("\n");

execFileSync(process.execPath, [checker, repo], { stdio: "inherit" });

for (const name of names) {
  const dir = mkdtempSync(path.join(tmpdir(), "bf-clean-"));
  writeFileSync(path.join(dir, "note.txt"), "blocked " + name + "\n");
  let rejected = false;
  try {
    execFileSync(process.execPath, [checker, dir], { stdio: "pipe" });
  } catch (err) {
    rejected = err.status === 1;
  }
  rmSync(dir, { recursive: true, force: true });
  if (!rejected) {
    console.error("clean check accepted a blocked name");
    process.exit(1);
  }
}
console.log("clean-room self-check ok");
