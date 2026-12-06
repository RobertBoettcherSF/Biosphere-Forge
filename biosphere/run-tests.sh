#!/bin/sh
# Native checks. Warnings fail the build. The engine lines must match
# tests/fixtures/engine.expect.
set -eu
cd "$(dirname "$0")"
if [ -n "${GNATMAKE:-}" ]; then
   GM=$GNATMAKE
elif command -v gnatmake >/dev/null 2>&1; then
   GM=gnatmake
else
   echo "gnatmake (GNAT 12.3) not found" >&2
   exit 1
fi
ver=$($GM --version | head -n 1)
printf '%s\n' "$ver"
case $ver in
   *12.3*) ;;
   *) echo "GNAT 12.3 is required, got: $ver" >&2; exit 1 ;;
esac
mkdir -p obj/native
$GM -q -gnat2022 -gnata -gnatwa -gnatwe -O1 \
   -D obj/native -Isrc tests/biosphere_check.adb -o obj/native/biosphere \
   -bargs -static
$GM -q -c -gnat2022 -gnata -gnatwa -gnatwe -O1 \
   -D obj/native -Isrc -Isrc/wasm src/biosphere-api.adb
$GM -q -c -gnat2022 -gnata -gnatwa -gnatwe -O1 \
   -D obj/native -Isrc -Isrc/wasm src/wasm/biosphere-last_chance.adb
if ldd obj/native/biosphere 2>/dev/null | grep -q libgnat; then
   echo "libgnat is dynamically linked" >&2
   exit 1
fi
./obj/native/biosphere > obj/native-engine.txt
if ! cmp -s obj/native-engine.txt tests/fixtures/engine.expect; then
   echo "engine lines differ from tests/fixtures/engine.expect:" >&2
   diff -u tests/fixtures/engine.expect obj/native-engine.txt >&2 || true
   exit 1
fi
echo "engine ok"
