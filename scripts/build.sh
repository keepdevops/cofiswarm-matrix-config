#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$ROOT/bin"
c++ -std=c++17 -O2 -o "$ROOT/bin/cofiswarm-matrix-config" \
  "$ROOT/cpp_core/src/config_service_main.cpp" \
  -I"$ROOT/cpp_core/src" -pthread
echo "built $ROOT/bin/cofiswarm-matrix-config"
