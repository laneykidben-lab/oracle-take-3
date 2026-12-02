#!/bin/sh
set -e
cd "$(dirname "$0")"
command -v cargo >/dev/null || { echo "Install Rust first: https://rustup.rs"; exit 1; }
cargo tauri --version >/dev/null 2>&1 || cargo install tauri-cli --version "^2" --locked
cargo tauri build
if [ "$(uname -s)" != Darwin ]; then
  rm -rf portable/ORACLE; mkdir -p portable/ORACLE
  cp src-tauri/target/release/ORACLE portable/ORACLE/ && cp -R src-tauri/engine portable/ORACLE/engine
fi
echo "Installers: src-tauri/target/release/bundle    Portable (Linux/Windows): portable/ORACLE"
