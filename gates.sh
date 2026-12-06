#!/bin/sh
# Resumable gates for this repository.
# Logs: gates/<full HEAD>/out/<gate>.txt
# A gate is skipped when gates/<full HEAD>/<gate>.pass holds that HEAD.
# The work tree must be clean. Pass gate names to run a subset.
set -eu
cd "$(dirname "$0")"
repo=$(pwd)
# shellcheck disable=SC1091
. "$repo/biosphere/tools/compilers.sh"

sha=$(git rev-parse HEAD)
if [ -n "$(git status --porcelain)" ]; then
   echo "tree not clean, commit first" >&2
   exit 2
fi
base=$repo/gates/$sha
mkdir -p "$base/out"

ALL="gnat12 gnat14 wasm check_clean browser-chromium browser-webkit"
if [ $# -gt 0 ]; then
   ALL=$*
fi

failed=0
run_gate () {
   name=$1
   command=$2
   mark=$base/$name.pass
   log=$base/out/$name.txt
   if [ -f "$mark" ] && [ "$(cat "$mark")" = "$sha" ]; then
      echo "skip $name (pass for $sha)"
      return 0
   fi
   rm -f "$mark" "$base/$name.fail"
   echo "start $name $(date -u +%Y-%m-%dT%H:%M:%SZ) head $sha" > "$log"
   if sh -c "$command" >> "$log" 2>&1; then
      printf '%s\n' "$sha" > "$mark"
      echo "pass $name"
   else
      touch "$base/$name.fail"
      echo "FAIL $name"
      failed=1
   fi
   echo "end $(date -u +%Y-%m-%dT%H:%M:%SZ)" >> "$log"
}

for gate in $ALL; do
   case $gate in
      gnat12)
         run_gate gnat12 ". '$repo/biosphere/tools/compilers.sh' && gm=\$(gnat_make 12) && cd '$repo/biosphere' && PATH=\$(dirname \"\$gm\"):\$PATH GNATMAKE=\$gm OBJDIR=obj/native ENGINE_OUT=obj/native-engine.txt ./run-tests.sh"
         ;;
      gnat14)
         run_gate gnat14 ". '$repo/biosphere/tools/compilers.sh' && gm=\$(gnat_make 14) && cd '$repo/biosphere' && PATH=\$(dirname \"\$gm\"):\$PATH GNATMAKE=\$gm OBJDIR=obj/native-14 ENGINE_OUT=obj/native-14-engine.txt ./run-tests.sh"
         ;;
      wasm)
         run_gate wasm "cd '$repo/biosphere' && ./build.sh"
         ;;
      check_clean)
         run_gate check_clean "cd '$repo' && node biosphere/tests/clean_test.mjs"
         ;;
      browser-chromium)
         run_gate browser-chromium "cd '$repo' && node biosphere/tests/browser_test.mjs chromium"
         ;;
      browser-webkit)
         run_gate browser-webkit "cd '$repo' && node biosphere/tests/browser_test.mjs webkit"
         ;;
      *)
         echo "unknown gate $gate" >&2
         failed=1
         ;;
   esac
done

if [ "$failed" -ne 0 ]; then
   echo "gates failed for $sha" >&2
   exit 1
fi
echo "gates passed for $sha"
