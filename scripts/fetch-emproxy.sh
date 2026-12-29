#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
git clone https://github.com/SideStore/em_proxy "$tmp"
git -C "$tmp" checkout 6e117e140ca7cff4ff106bdefa18147552a0e592
cargo build --release --locked --target aarch64-apple-ios --manifest-path "$tmp/Cargo.toml"
mkdir -p "$root/Vendor/emproxy"
cp "$tmp/target/aarch64-apple-ios/release/libem_proxy.a" "$root/Vendor/emproxy/"
