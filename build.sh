#!/usr/bin/env bash
set -euo pipefail

TOOLS_OUT="tools-package/bin"

rm -rf build dist
emcmake cmake -C wasm-settings.cmake -S hdf5 -B build
cmake --build build --parallel
cpack -G TGZ --config build/CPackConfig.cmake -B dist \
  -D CPACK_PACKAGING_INSTALL_PREFIX=/ \
  -D CPACK_INCLUDE_TOPLEVEL_DIRECTORY=OFF

mkdir -p $TOOLS_OUT
cp build/bin/h5* $TOOLS_OUT

# add all tools to bin list in package.json:
node -e '
const fs = require("fs");
const path = require("path");

const pkgDir = "tools-package";
const pkgPath = path.join(pkgDir, "package.json");
const binDir = path.join(pkgDir, "bin");

const pkg = JSON.parse(fs.readFileSync(pkgPath, "utf8"));
const files = fs.readdirSync(binDir).sort();

pkg.bin = Object.fromEntries(
  files.map((name) => [name, `./bin/${name}`])
);

fs.writeFileSync(pkgPath, JSON.stringify(pkg, null, 2) + "\n");
'

EMCC_VERSION="$(emcc -dumpversion)"
npm --prefix tools-package pkg set emscripten="${EMCC_VERSION}"