import { execSync } from "node:child_process";
import { readFileSync } from "node:fs";

const banned = [
  "pan" + "em",
  "capi" + "tol",
  "kat" + "niss",
  "pee" + "ta",
  "mocking" + "jay",
  "finn" + "ick",
  "hay" + "mitch",
  "district " + "12"
];
const files = execSync("git ls-files", { encoding: "utf8" })
  .split("\n")
  .map((s) => s.trim())
  .filter((s) => s && !s.startsWith("dist/"));
let fail = 0;
for (const file of files) {
  let text;
  try { text = readFileSync(file, "utf8").toLowerCase(); }
  catch { continue; }
  for (const word of banned) {
    if (text.includes(word)) {
      console.error(file + ": banned term");
      fail = 1;
    }
  }
}
if (!fail) console.log("clean ok");
process.exit(fail);
