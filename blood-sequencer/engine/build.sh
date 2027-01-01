#!/bin/sh
# Runs the engine tests, then rebuilds ../web/seq.wasm from main.blood.
# Needs the Blood toolchain on PATH (https://blood-lang.org, 0.0.29).
set -e
cd "$(dirname "$0")"
blood test
blood build bloodseq.main --cdylib --target wasm32-unknown-unknown --opt 3 --lto full -o ../web/seq.wasm
echo "built ../web/seq.wasm"
