#!/bin/sh
# Resumable gates. A pass marker is kept per commit. Full output is
# kept under gates/<commit>/out. Re-running a passed gate skips it.
set -eu
cd "$(dirname "$0")"
sha=$(git rev-parse HEAD)
short=$(git rev-parse --short=12 HEAD)
base="gates/$sha"
mkdir -p "$base/out"

gate () {
   name=$1
   shift
   mark="$base/$name.ok"
   out="$base/out/$name.txt"
   if [ -f "$mark" ] && [ "$(cat "$mark")" = "$sha" ]; then
      echo "PASS $name (already, $short)"
      return 0
   fi
   echo "RUN  $name"
   if "$@" >"$out" 2>&1; then
      printf '%s\n' "$sha" > "$mark"
      echo "PASS $name"
   else
      echo "FAIL $name"
      echo "     log: $out"
      tail -30 "$out" >&2 || true
      exit 1
   fi
}

gate native ./biosphere/run-tests.sh
gate wasm ./biosphere/build.sh
gate browser-chromium node biosphere/tests/browser_test.mjs chromium
gate browser-webkit node biosphere/tests/browser_test.mjs webkit
gate clean node biosphere/tests/clean_test.mjs
printf '%s\n' "$sha" > "$base/pass"
echo "gates passed for $sha"
