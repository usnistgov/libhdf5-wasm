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