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
   echo "gnatmake (GNAT 12.3 or GNAT 14) not found" >&2
   exit 1
fi
ver=$($GM --version | head -n 1)
printf '%s\n' "$ver"
case $ver in
   *12.3*|*14.[0-9]*) ;;
   *) echo "GNAT 12.3 or GNAT 14 is required, got: $ver" >&2; exit 1 ;;
esac
bindir=${OBJDIR:-obj/native}
report=${ENGINE_OUT:-obj/native-engine.txt}
auto=${AUTO_OUT:-obj/native-auto.txt}
mkdir -p "$bindir" "$(dirname "$report")" "$(dirname "$auto")"
# Prefer this compiler's own gcc, gnatbind, and gnatlink.
PATH=$(dirname "$GM"):$PATH
export PATH
$GM -q -gnat2022 -gnata -gnatwa -gnatwe -O1 \
   -D "$bindir" -Isrc tests/biosphere_check.adb -o "$bindir/biosphere" \
   -bargs -static
$GM -q -c -gnat2022 -gnata -gnatwa -gnatwe -O1 \
   -D "$bindir" -Isrc -Isrc/wasm src/biosphere-api.adb
$GM -q -c -gnat2022 -gnata -gnatwa -gnatwe -O1 \
   -D "$bindir" -Isrc -Isrc/wasm src/wasm/biosphere-last_chance.adb
if ldd "$bindir/biosphere" 2>/dev/null | grep -q libgnat; then
   echo "libgnat is dynamically linked" >&2
   exit 1
fi
"$bindir/biosphere" > "$report"
if ! cmp -s "$report" tests/fixtures/engine.expect; then
   echo "engine lines differ from tests/fixtures/engine.expect:" >&2
   diff -u tests/fixtures/engine.expect "$report" >&2 || true
   exit 1
fi
echo "engine ok ($ver)"
"$bindir/biosphere" --auto > "$auto"
if ! cmp -s "$auto" tests/fixtures/auto.expect; then
   echo "auto lines differ from tests/fixtures/auto.expect:" >&2
   diff -u tests/fixtures/auto.expect "$auto" >&2 || true
   exit 1
fi
echo "auto ok ($ver)"
