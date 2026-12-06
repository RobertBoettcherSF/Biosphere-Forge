# Biosphere Forge

A planet simulator in Plain Ada, played in the browser. Version 0.5.0
is the grid, its digest, and the test-pattern map.

The commit-pinned page for a commit is:

<https://rawcdn.githack.com/RobertBoettcherSF/Biosphere-Forge/FULLSHA/biosphere/index.html>

`FULLSHA` is the full commit. The link is never a branch name.

## Build and test

GNAT 12.3 (`gnatmake` reporting `12.3`) and, for the module,
AdaWebPack 24 at `$HOME/toolchains/adawebpack-24` (the `usr/bin/llvm-gcc`
layout). `wasm-ld` comes from `lld`.

```sh
./run-tests.sh
./gates.sh
```

`biosphere/run-tests.sh` is the native half: zero warnings, static
runtime, and the pinned engine lines. `biosphere/build.sh` builds the
wasm module and checks it against that native output.

The design notes are in [docs/DESIGN.md](docs/DESIGN.md).

## Licence

MIT. Copyright (c) 2026 Sternenfisch. See [LICENSE](LICENSE).
The wasm module is linked with the GNAT runtime from AdaWebPack,
GPL-3.0 with the GCC Runtime Library Exception 3.1. See [NOTICE](NOTICE).
