#!/bin/bash
# Builds Vesper's .deb for Linux Mint 21 or later, then checks it with
# check-linux.sh. Follows Handy's own steps in .github/workflows/build.yml.
# For GitHub's ubuntu-22.04 machines: an older system's build runs on newer
# ones, not the reverse.
#
#   scripts/vesper/build-linux.sh <version> <out>
set -euo pipefail
cd "$(dirname "$0")/../.."
version=$1 out=$2

echo "→ Installing build tools"
# For glslc, which builds the graphics card support. Ubuntu 22.04 has none.
wget -qO- https://packages.lunarg.com/lunarg-signing-key-pub.asc | sudo tee /etc/apt/trusted.gpg.d/lunarg.asc >/dev/null
sudo wget -qO /etc/apt/sources.list.d/lunarg-vulkan-1.3.290-jammy.list \
  https://packages.lunarg.com/vulkan/1.3.290/lunarg-vulkan-1.3.290-jammy.list
sudo apt-get update -q
sudo apt-get install -yq vulkan-sdk libwebkit2gtk-4.1-dev libappindicator3-dev librsvg2-dev patchelf \
  libasound2-dev libx11-dev libxtst-dev libxrandr-dev libgtk-layer-shell0 libgtk-layer-shell-dev

echo "→ Building"
bun install --frozen-lockfile
bun scripts/vesper/rebrand.ts --check
bun run tauri build --bundles deb --config "{\"version\":\"$version\"}"
mkdir -p "$out"
cp "src-tauri/target/release/bundle/deb/Vesper_${version}_amd64.deb" "$out/Vesper_amd64.deb"
scripts/vesper/check-linux.sh "$out/Vesper_amd64.deb"
