<!-- SPDX-License-Identifier: MIT -->
<!-- Copyright (c) 2026 Sternenfisch -->

# Changelog

## 0.5.0 — grid, digest, and test pattern

The core is a 128 by 64 grid of cell records, a seeded xoshiro256**
generator, and an FNV-1a state digest. Native and wasm print the same
lines for seed 42. The page in `biosphere/index.html` shows the build
stamp, the module's probe, and the test-pattern map. F9 downloads a
short debug report. Auto plays the page's own controls from the seed
shown beside the button. Stop downloads that action list and the
F9 report.

The build, the embedded page, the test runner, and the resumable
gates follow the Colony4X layout.
