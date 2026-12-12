// The What's new table (AudioFlip/WhatsNew.lua) is never ahead of the version that ships it: its newest entry is
// at most the newest release in CHANGELOG.md, or, while that version is still under [Unreleased], at most the
// next major version. (tools/smoke-whatsnew.lua checks the table's shape.)
const fs = require("fs"), path = require("path");
const root = path.join(__dirname, "..");
const lua = fs.readFileSync(path.join(root, "AudioFlip", "WhatsNew.lua"), "utf8");
const log = fs.readFileSync(path.join(root, "CHANGELOG.md"), "utf8");
const v = (s) => s.split(".").map(Number);
const cmp = (a, b) => { const x = v(a), y = v(b); for (let i = 0; i < 3; i++) if (x[i] !== y[i]) return x[i] < y[i] ? -1 : 1; return 0; };
const newest = (lua.match(/\{\s*v\s*=\s*"(\d+\.\d+\.\d+)"/) || [])[1];
const released = (log.match(/^## \[(\d+\.\d+\.\d+)\]/m) || [])[1] || "0.0.0";
const unreleased = (log.match(/^## \[Unreleased\]\s*\n([\s\S]*?)(?=^## \[)/m) || [])[1] || "";
let ok = true, why = "";
if (!newest) why = "no entry (fine while nothing is new)";
else if (cmp(newest, released) <= 0) why = `${newest} <= ${released} (released)`;
else if (unreleased.trim() && v(newest)[0] <= v(released)[0] + 1) why = `${newest}: the version under [Unreleased]`;
else { ok = false; why = `${newest} is ahead of CHANGELOG.md (newest release ${released}, nothing under [Unreleased])`; }
console.log((ok ? "OK: What's new " : "FAIL: What's new ") + why);
process.exit(ok ? 0 : 1);
