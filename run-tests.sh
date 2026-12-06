#!/bin/sh
# Full suite. Prints one pass or fail line per part.
set -eu
cd "$(dirname "$0")"
pass=0
fail=0
run () {
   name=$1
   shift
   if "$@"; then
      echo "PASS $name"
      pass=$((pass + 1))
   else
      echo "FAIL $name"
      fail=$((fail + 1))
   fi
}
run native ./biosphere/run-tests.sh
run wasm sh -c 'node biosphere/tools/wasm_check.mjs biosphere/obj/wasm/biosphere.wasm > biosphere/obj/wasm-engine.txt && cmp -s biosphere/obj/native-engine.txt biosphere/obj/wasm-engine.txt'
run browser-chromium node biosphere/tests/browser_test.mjs chromium
run browser-webkit node biosphere/tests/browser_test.mjs webkit
run clean node biosphere/tests/clean_test.mjs
echo "$pass passed, $fail failed"
if [ "$fail" -ne 0 ]; then
   exit 1
fi
