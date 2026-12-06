#!/bin/sh
# Ada sources -> wasm32 -> one self-contained biosphere/index.html.
# Uses AdaWebPack 24 at $HOME/toolchains/adawebpack-24 and does not
# download it. Wasm is built with -gnatp. Contracts run in run-tests.sh.
# Then the native engine lines and the wasm lines must match.
set -eu
cd "$(dirname "$0")"
A=${ADAWEBPACK:-$HOME/toolchains/adawebpack-24}
if [ ! -x "$A/usr/bin/llvm-gcc" ]; then
   echo "AdaWebPack not found at $A." >&2
   exit 1
fi
python3 tools/stamp.py
./run-tests.sh
export LD_LIBRARY_PATH="$A/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
LD=$(command -v wasm-ld || ls /usr/bin/wasm-ld-* 2>/dev/null | tail -1)
[ -n "$LD" ] || { echo "wasm-ld not found (install lld)" >&2; exit 1; }
RTS="$A/usr/lib/rts-native"
rm -rf obj/wasm
mkdir -p obj/wasm
cd obj/wasm
for F in ../../src/*.adb ../../src/wasm/*.adb; do
   "$A/usr/bin/llvm-gcc" -c --target=wasm32 -O2 -gnat2022 -gnatwa -gnatwe -gnatp \
      --RTS="$RTS" -I../../src -I../../src/wasm "$F"
done
ar x "$RTS/adalib/libgnat.a" s-memcop.o s-memmov.o s-memset.o
EXPORTS=$(sed -n 's/.*External_Name => "\(biosphere_[a-z0-9_]*\)".*/--export=\1/p' ../../src/biosphere-api.ads | tr '\n' ' ')
# shellcheck disable=SC2086
"$LD" --no-entry --allow-undefined --strip-all \
   $EXPORTS --export=memory \
   -z stack-size=1048576 --initial-memory=16777216 \
   -o biosphere.wasm ./*.o
cd ../..
node tools/wasm_check.mjs obj/wasm/biosphere.wasm > obj/wasm-engine.txt
cmp -s obj/native-engine.txt obj/wasm-engine.txt || {
   echo "native and wasm engine lines differ" >&2
   diff -u obj/native-engine.txt obj/wasm-engine.txt >&2 || true
   exit 1
}
node tools/wasm_check.mjs obj/wasm/biosphere.wasm auto > obj/wasm-auto.txt
cmp -s obj/native-auto.txt obj/wasm-auto.txt || {
   echo "native and wasm auto lines differ" >&2
   diff -u obj/native-auto.txt obj/wasm-auto.txt >&2 || true
   exit 1
}
echo "native = wasm: $(wc -l < obj/wasm-engine.txt) engine lines, $(wc -l < obj/wasm-auto.txt) auto lines"
python3 tools/embed.py obj/wasm/biosphere.wasm web/template.html index.html version.txt
node tools/check_clean.mjs --sources
