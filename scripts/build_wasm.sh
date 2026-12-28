#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# Keep compiler paths stable across local machines and CI runners while
# preserving any flags supplied by the caller.
CARGO_HOME="${CARGO_HOME:-$HOME/.cargo}"
# Rust 1.101 can expand the virtual /rustc/<commit> paths to local rust-src
# paths when the optional source component is installed. Restore the compiler's
# virtual prefix so hosts with and without rust-src produce the same artifact.
RUST_SYSROOT="$(rustc --print sysroot)"
RUST_COMMIT="$(rustc -vV | sed -n 's/^commit-hash: //p')"
test -n "$RUST_COMMIT"
export RUSTFLAGS="${RUSTFLAGS:-} --remap-path-prefix=${REPO_ROOT}=/workspace --remap-path-prefix=${CARGO_HOME}=/cargo --remap-path-prefix=${RUST_SYSROOT}/lib/rustlib/src/rust=/rustc/${RUST_COMMIT}"

# Build from the locked sources and materialize an ignored local artifact.
TARGET_DIR="${CARGO_TARGET_DIR:-target}"
cargo build --locked --release --target wasm32-wasip2 --target-dir "$TARGET_DIR"
cp "$TARGET_DIR/wasm32-wasip2/release/zed_css_variables.wasm" extension.wasm
