# Biosphere Forge

A planet simulator in Plain Ada, played in the browser. Version 0.5.0
is the 128 by 64 grid, its digest, and the test-pattern map.

The commit-pinned page for a commit is:

<https://rawcdn.githack.com/RobertBoettcherSF/Biosphere-Forge/FULLSHA/biosphere/index.html>

`FULLSHA` is the full commit. The link is never a branch name.
Auto plays the controls on that page from the seed shown next to the
button. Stop downloads the actions it took and the F9 report.

## Build and test

GNAT 12.3 and GNAT 14 (`gnatmake` reporting `12.3` or `14`), and
AdaWebPack 24 at `$HOME/toolchains/adawebpack-24`
(`usr/bin/llvm-gcc`). `wasm-ld` comes from `lld`. The browser checks
need `playwright-core`, with Chromium and WebKit installed. A GNAT 14
install from Alire (`gnat_native` 14) is used when `gnatmake-14` is
not on `PATH`.

```sh
./run-tests.sh
./gates.sh
python3 play.py
```

`./run-tests.sh` prints a pass or fail line for GNAT 12.3, GNAT 14,
the wasm hash match, Chromium, WebKit, and the name check.
`./gates.sh` runs those gates and skips a gate whose pass marker
already holds the current commit. Logs are under
`gates/<commit>/out/`. The work tree must be clean. `biosphere/build.sh`
stamps the version, builds the module, and writes `biosphere/index.html`.

The design notes are in [docs/DESIGN.md](docs/DESIGN.md). The Ada
core is in [biosphere/README.md](biosphere/README.md).

## Licence

MIT. Copyright (c) 2026 Sternenfisch. See [LICENSE](LICENSE).
The wasm module is linked with the GNAT runtime from AdaWebPack,
GPL-3.0 with the GCC Runtime Library Exception 3.1. See [NOTICE](NOTICE).
