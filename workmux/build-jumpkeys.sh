#!/usr/bin/env bash
# Builds ~/.local/bin/workmux-jumpkeys: the same workmux version Homebrew has,
# with every *.patch here applied. jump-keys.patch: `l` and Ctrl+l jump to the
# selected agent like Enter. select-current-agent.patch: the dashboard opens on
# the agent you are on instead of row 1. Homebrew's own workmux is not touched.
#
# Run again after `brew upgrade workmux`. Until then prefix + i opens the plain
# dashboard (see dashboard.sh). Needs Rust (`brew install rust`); a build takes
# a few minutes. Drop a patch file to drop that change; all of it once nothing is left.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
version="$(workmux --version | awk '{print $2}')"
dest="$HOME/.local/bin/workmux-jumpkeys"
src="$(mktemp -d)"
trap 'rm -rf "$src"' EXIT

echo "Building workmux $version with the dashboard patches..."
git clone --quiet --depth 1 --branch "v$version" \
  https://github.com/raine/workmux.git "$src" 2>/dev/null
# Fails loudly when a new release changed the lines a patch touches.
for patch in "$here"/*.patch; do
  git -C "$src" apply "$patch"
done
cargo build --release --locked --manifest-path "$src/Cargo.toml"

mkdir -p "$(dirname "$dest")"
install -m 755 "$src/target/release/workmux" "$dest"
echo "Installed: $("$dest" --version) -> $dest"
