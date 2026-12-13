#!/bin/sh
# Ada sources -> wasm32 -> one self-contained dist/index.html.
# Stops if AdaWebPack is missing. It never downloads the toolchain (D-016).
# Wasm is built with -gnatp (D-027). Contracts stay in the source and run
# in ./run-tests.sh (-gnata).
set -e
cd "$(dirname "$0")"
A=${ADAWEBPACK:-$HOME/toolchains/adawebpack-24}
if [ ! -x "$A/usr/bin/llvm-gcc" ]; then
  echo "AdaWebPack not found at $A." >&2
  echo "After you agree to the download: ./tools/get-toolchain.sh" >&2
  exit 1
fi
export LD_LIBRARY_PATH="$A/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
LD=$(command -v wasm-ld || ls /usr/bin/wasm-ld-* | tail -1)
RTS="$A/usr/lib/rts-native"
rm -rf obj/wasm
mkdir -p obj/wasm dist
touch dist/.nojekyll
cd obj/wasm
echo "cc ../../src/arena.ads"
"$A/usr/bin/llvm-gcc" -c --target=wasm32 -O2 -gnat2022 -gnatwa -gnatwe -gnatp \
  --RTS="$RTS" -I../../src ../../src/arena.ads
for F in ../../src/*.adb ../../src/wasm/*.adb; do
  echo "cc $F"
  "$A/usr/bin/llvm-gcc" -c --target=wasm32 -O2 -gnat2022 -gnatwa -gnatwe -gnatp \
    --RTS="$RTS" -I../../src -I../../src/wasm "$F"
done
python3 - "$RTS/adalib/libgnat.a" libgnat-wasm.a << 'PY'
import os, subprocess, sys
src, dst = sys.argv[1:]
os.makedirs("rts-pick", exist_ok=True)
members = subprocess.check_output(["ar", "t", src], text=True).split()
keep = []
for i, member in enumerate(members):
    data = subprocess.check_output(["ar", "p", src, member])
    if data.startswith(b"\0asm") or data.startswith(b"BC\xc0\xde"):
        path = os.path.join("rts-pick", f"{i:04d}-{member}")
        open(path, "wb").write(data)
        keep.append(path)
if not keep:
    sys.exit("no wasm objects in libgnat.a")
subprocess.check_call(["ar", "rcs", dst, *keep])
print(f"rts archive {len(keep)} wasm members, skipped {len(members) - len(keep)}")
PY
EXPORTS=$(python3 - << 'PY'
import re, pathlib
names = []
for path in list(pathlib.Path("../../src").glob("*.ads")) + list(pathlib.Path("../../src/wasm").glob("*.ads")):
    names.extend(re.findall(r'External_Name => "([^"]+)"', path.read_text()))
print(" ".join(f"--export={name}" for name in names))
PY
)
# shellcheck disable=SC2086
"$LD" --no-entry --allow-undefined --export-memory --strip-all \
  $EXPORTS \
  -z stack-size=1048576 --initial-memory=16777216 \
  -o arena.wasm ./*.o libgnat-wasm.a
cd ../..
node -e '
const fs = require("fs");
const m = new WebAssembly.Module(fs.readFileSync("obj/wasm/arena.wasm"));
const allow = new Set(["aa_host_crash", "__gnat_put_exception"]);
const bad = WebAssembly.Module.imports(m).filter((i) => !allow.has(i.name));
if (bad.length) {
  console.error("unexpected wasm imports:", bad.map((i) => i.module + "." + i.name).join(" "));
  process.exit(1);
}
console.log("wasm imports:", WebAssembly.Module.imports(m).map((i) => i.name).join(" ") || "(none)");
'
python3 tools/embed.py obj/wasm/arena.wasm web/template.html dist/index.html dist/version.txt
echo "Built dist/index.html ($(wc -c < obj/wasm/arena.wasm) bytes of WebAssembly)"
