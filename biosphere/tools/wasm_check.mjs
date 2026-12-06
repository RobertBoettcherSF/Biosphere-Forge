// Prints the same engine lines as the native biosphere program.
// build.sh compares the two files byte for byte.
import { readFileSync } from "node:fs";

const file = process.argv[2];
if (!file) {
  console.error("usage: node tools/wasm_check.mjs biosphere.wasm");
  process.exit(1);
}
const { instance } = await WebAssembly.instantiate(readFileSync(file), {
  env: {
    biosphere_host_crash: (_addr, line) => {
      throw new Error("Ada crash at line " + line);
    }
  }
});
const api = instance.exports;

function hex32(value) {
  return (value >>> 0).toString(16).padStart(8, "0");
}
function word(seed, index) {
  return hex32(api.biosphere_draw_high(seed, index))
    + hex32(api.biosphere_draw_low(seed, index));
}
function digest() {
  return hex32(api.biosphere_digest_high())
    + hex32(api.biosphere_digest_low());
}
const lines = [];
for (let i = 1; i <= 4; i += 1) {
  lines.push("R 42 " + i + " " + word(42, i));
}
lines.push("R 1 1 " + word(1, 1));
api.biosphere_init(42);
const first = digest();
lines.push("D 42 " + first);
lines.push("P 42 " + (api.biosphere_probe() >>> 0));
lines.push("C 0 0 " + api.biosphere_biome(0, 0));
lines.push("C 0 32 " + api.biosphere_biome(0, 32));
api.biosphere_init(99);
lines.push(digest() === first ? "N same" : "N differ");
process.stdout.write(lines.join("\n") + "\n");
