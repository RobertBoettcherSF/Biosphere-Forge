#!/bin/sh
# Full suite. Prints one pass or fail line per part.
set -eu
cd "$(dirname "$0")"
# shellcheck disable=SC1091
. ./biosphere/tools/compilers.sh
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
gm12=$(gnat_make 12)
gm14=$(gnat_make 14)
run gnat12 env PATH="$(dirname "$gm12"):$PATH" GNATMAKE="$gm12" \
   OBJDIR=obj/native ENGINE_OUT=obj/native-engine.txt \
   AUTO_OUT=obj/native-auto.txt \
   ./biosphere/run-tests.sh
run gnat14 env PATH="$(dirname "$gm14"):$PATH" GNATMAKE="$gm14" \
   OBJDIR=obj/native-14 ENGINE_OUT=obj/native-14-engine.txt \
   AUTO_OUT=obj/native-14-auto.txt \
   ./biosphere/run-tests.sh
run wasm ./biosphere/build.sh
run browser-chromium node biosphere/tests/browser_test.mjs chromium
run browser-webkit node biosphere/tests/browser_test.mjs webkit
run clean node biosphere/tests/clean_test.mjs
echo "$pass passed, $fail failed"
if [ "$fail" -ne 0 ]; then
   exit 1
fi
