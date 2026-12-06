# Biosphere Forge 0.5.0

Plain Ada core for Biosphere Forge. The plan is in
[`../docs/DESIGN.md`](../docs/DESIGN.md).

The page is `index.html` in this directory. `build.sh` embeds the
wasm module into that file and writes `version.txt`. Both show the
same stamp as `obj/native/biosphere --version`.

## Build and test

From this directory, with GNAT 12.3 or GNAT 14:

```sh
./run-tests.sh
./build.sh
```

`run-tests.sh` compiles with `-gnat2022 -gnata -gnatwa -gnatwe`,
links the runtime statically, and compares the engine lines with
`tests/fixtures/engine.expect`. Warnings fail the build. It accepts
GNAT 12.3 and GNAT 14. Set `GNATMAKE` to pick the driver, and
`OBJDIR` when both are built in one tree.

`build.sh` repeats that check, compiles the same sources to wasm32
with AdaWebPack 24 (`-gnatp` on the module), and requires the wasm
lines to match the native lines. The toolchain is
`$HOME/toolchains/adawebpack-24` and is not downloaded by the script.

From the repository root, `./run-tests.sh` also runs the Chromium
and WebKit page checks and the name check. `./gates.sh` is the
resumable form of that suite.

## What 0.5.0 contains

`Biosphere.RNG` is xoshiro256** seeded by SplitMix64. The fixture
locks the first draws of seeds 42 and 1.

`Biosphere.Grid` is 128 by 64 cell records. `Establish` fills a
latitude test pattern from the seed. The digest is an FNV-1a hash of
the seed, the generator state, and every cell field. Seed 42 repeats.
Seed 99 does not.

`Biosphere.API` is the integer export list the page calls. The map
is drawn from those values. F9 downloads a short JSON report: version,
sha, seed, grid size, and digest.

`Biosphere.Auto` turns an auto seed into player actions. This build
can apply a seed, resize the map, and save the F9 report. Later
builds add a code at the end of that list. The page performs each
code through the same control a person uses. Stop downloads the
action list, the digest after each action, and the F9 report.
