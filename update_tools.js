const fs = require("fs");
const path = require("path");
const { execSync } = require("child_process");

const pkgDir = "tools-package";
const pkgPath = path.join(pkgDir, "package.json");
const binDir = path.join(pkgDir, "bin");

const pkg = JSON.parse(fs.readFileSync(pkgPath, "utf8"));
const files = fs.readdirSync(binDir).sort();

pkg.bin = Object.fromEntries(
  files.map((name) => [name, `./bin/${name}`])
);

// Get emcc version and store in package.json
try {
  const emccVersion = execSync("emcc -dumpversion", { encoding: "utf8" }).trim();
  pkg.emscripten = emccVersion;
} catch (err) {
  console.warn("Could not get emcc version:", err.message);
}

fs.writeFileSync(pkgPath, JSON.stringify(pkg, null, 2) + "\n");