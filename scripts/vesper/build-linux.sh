#!/bin/bash
# Builds Vesper's .deb for Linux Mint 21 or later, then installs it on clean
# copies of the Ubuntu releases Mint is made from, and starts it. Follows
# Handy's own steps in .github/workflows/build.yml. For GitHub's ubuntu-22.04
# machines: an older system's build runs on newer ones, not the reverse.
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

echo "→ Checking the package"
deb=$(cd "$out" && pwd)/Vesper_amd64.deb
dpkg-deb -f "$deb"
files=$(dpkg-deb -c "$deb")
echo "$files"
for wanted in usr/bin/vesper usr/lib/Vesper/libtranscribe.so usr/lib/Vesper/libggml-cpu usr/lib/Vesper/libggml-vulkan.so; do
  grep -qF "./$wanted" <<<"$files" || grep -qF " $wanted" <<<"$files" ||
    { echo "::error::The package has no $wanted"; exit 1; }
done
if grep -q 'usr/lib/Handy' <<<"$files"; then
  echo "::error::The package uses Handy's folder, so the two couldn't both be installed"
  exit 1
fi
# Starts Vesper and expects it to find the processor, or it couldn't transcribe.
try_on() {
  docker run --rm -v "$deb:/tmp/Vesper_amd64.deb:ro" "$1" bash -euc '
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -q >/dev/null
    apt-get install -yq /tmp/Vesper_amd64.deb xvfb xauth >/tmp/log 2>&1 || { tail -n 40 /tmp/log; exit 1; }
    if ldd /usr/bin/vesper | grep "not found"; then exit 1; fi
    HANDY_NO_GTK_LAYER_SHELL=1 xvfb-run -a vesper --list-devices >/tmp/devices
    cat /tmp/devices
    grep -A99 "compute devices:" /tmp/devices | grep -qi "kind=cpu"'
}
read -ra systems <<<"${TEST_SYSTEMS:-ubuntu:22.04 ubuntu:24.04}"
logs=$(mktemp -d) pids=()
for i in "${!systems[@]}"; do
  try_on "${systems[i]}" >"$logs/$i" 2>&1 &
  pids+=($!)
done
failed=
for i in "${!systems[@]}"; do
  wait "${pids[i]}" && result=ok || result=failed failed=1
  echo "→ Installing on ${systems[i]}: $result"
  cat "$logs/$i"
done
[ -z "$failed" ] || { echo "::error::The package doesn't work on every system above"; exit 1; }
