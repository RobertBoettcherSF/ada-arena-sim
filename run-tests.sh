#!/bin/sh
# Native -gnata smoke of the same sources as the wasm build (D-027, D-015).
# When AdaWebPack is installed, the wasm sim hash must match the native one.
# Set REQUIRE_WASM=1 to fail if the toolchain is missing.
set -e
cd "$(dirname "$0")"
if [ -n "${GNATMAKE:-}" ]; then
  GM=$GNATMAKE
elif command -v gnatmake >/dev/null 2>&1; then
  GM=gnatmake
elif command -v gnatmake-12 >/dev/null 2>&1; then
  GM=gnatmake-12
else
  echo "gnatmake (GNAT 12) not found" >&2
  exit 1
fi
mkdir -p obj/native
"$GM" -gnat2022 -gnata -gnatwa -gnatwe \
  -D obj/native -Isrc tests/smoke.adb -o obj/native/smoke \
  -bargs -static
if ldd obj/native/smoke | grep -q libgnat; then
  echo "libgnat is dynamically linked" >&2
  exit 1
fi
./obj/native/smoke > obj/native/smoke.out
cat obj/native/smoke.out
echo "native ok"
A=${ADAWEBPACK:-$HOME/toolchains/adawebpack-24}
if [ -x "$A/usr/bin/llvm-gcc" ]; then
  ./build.sh >/tmp/arena-wasm-build.log
  node tools/hash_wasm.mjs > obj/native/wasm.out
  cat obj/native/wasm.out
  N42=$(awk '/^hash 42 / && !/sponsor/ {print $3}' obj/native/smoke.out)
  W42=$(awk '/^hash 42 / && !/sponsor/ {print $3}' obj/native/wasm.out)
  NS=$(awk '/^hash 42 sponsor / {print $4}' obj/native/smoke.out)
  WS=$(awk '/^hash 42 sponsor / {print $4}' obj/native/wasm.out)
  if [ -z "$N42" ] || [ "$N42" != "$W42" ] || [ "$NS" != "$WS" ]; then
    echo "wasm hash mismatch native=$N42/$NS wasm=$W42/$WS" >&2
    exit 1
  fi
  echo "wasm hash ok"
elif [ "${REQUIRE_WASM:-}" = 1 ]; then
  echo "AdaWebPack not found at $A" >&2
  exit 1
else
  echo "wasm hash not run (AdaWebPack absent)"
fi
echo "smoke ok"
