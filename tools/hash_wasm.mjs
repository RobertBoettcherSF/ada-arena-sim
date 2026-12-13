// Same two sequences as tests/smoke.adb. Prints sim hashes as unsigned decimals.
import { readFileSync } from "fs";

const bytes = readFileSync("obj/wasm/arena.wasm");
const imports = {
  env: new Proxy({
    aa_host_crash() { throw new Error("aa_host_crash"); },
    __gnat_put_exception() { throw new Error("__gnat_put_exception"); }
  }, {
    get(target, prop) {
      if (prop in target) return target[prop];
      return () => { throw new Error("unexpected import " + String(prop)); };
    }
  })
};
let mod;
try {
  mod = await WebAssembly.instantiate(bytes, imports);
} catch (err) {
  const listed = WebAssembly.Module.imports(new WebAssembly.Module(bytes));
  const env = {};
  for (const item of listed) env[item.name] = () => 0;
  env.aa_host_crash = () => { throw new Error("crash"); };
  mod = await WebAssembly.instantiate(bytes, { [listed[0].module]: env });
}
const ada = mod.instance.exports;

function u(n) { return n >>> 0; }

function plain(seed) {
  ada.aa_init();
  if (ada.aa_set_seed(seed) !== 0) throw new Error("set seed");
  if (ada.aa_begin() !== 0) throw new Error("begin");
  if (ada.aa_run_all() !== 1) throw new Error("run");
  return u(ada.aa_sim_hash());
}

function sponsored(seed) {
  ada.aa_init();
  if (ada.aa_set_seed(seed) !== 0) throw new Error("set seed");
  if (ada.aa_begin() !== 0) throw new Error("begin");
  if (ada.aa_sponsor(1) !== 0) throw new Error("sponsor");
  if (ada.aa_run_all() !== 1) throw new Error("run");
  return u(ada.aa_sim_hash());
}

const a = plain(42);
const b = sponsored(42);
if (a === b) throw new Error("sponsor did not change the hash");
process.stdout.write("hash 42 " + a + "\n");
process.stdout.write("hash 42 sponsor " + b + "\n");
