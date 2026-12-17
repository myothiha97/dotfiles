#!/usr/bin/env bash
# Builds ~/.local/bin/workmux-jumpkeys: the same workmux version Homebrew has,
# with jump-keys.patch applied, so `l` and Ctrl+l jump to the selected agent in
# the dashboard like Enter. Homebrew's own workmux is not touched.
#
# Run again after `brew upgrade workmux`. Until then prefix + i opens the plain
# dashboard (see dashboard.sh). Needs Rust (`brew install rust`); a build takes
# a few minutes. Drop this, dashboard.sh and the patch once upstream has the keys.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
version="$(workmux --version | awk '{print $2}')"
dest="$HOME/.local/bin/workmux-jumpkeys"
src="$(mktemp -d)"
trap 'rm -rf "$src"' EXIT

echo "Building workmux $version with l / Ctrl+l jump keys..."
git clone --quiet --depth 1 --branch "v$version" \
  https://github.com/raine/workmux.git "$src" 2>/dev/null
# Fails loudly when a new release changed the lines the patch touches.
git -C "$src" apply "$here/jump-keys.patch"
cargo build --release --locked --manifest-path "$src/Cargo.toml"

mkdir -p "$(dirname "$dest")"
install -m 755 "$src/target/release/workmux" "$dest"
echo "Installed: $("$dest" --version) -> $dest"
