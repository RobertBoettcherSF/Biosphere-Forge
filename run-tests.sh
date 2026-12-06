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
echo "$pass passed, $fail failed"
if [ "$fail" -ne 0 ]; then
   exit 1
fi
