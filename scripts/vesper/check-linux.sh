#!/bin/bash
# Checks what's in Vesper's .deb, then installs and starts it on clean copies of
# the Ubuntu releases Linux Mint is made from. Needs Docker.
#
#   scripts/vesper/check-linux.sh <deb>
set -euo pipefail
deb=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")

echo "→ Checking the package"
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
# Each step has a time limit, because a stuck one would block the release.
try_on() {
  docker run --rm -v "$deb:/tmp/Vesper_amd64.deb:ro" "$1" bash -euc '
    export DEBIAN_FRONTEND=noninteractive
    limit() {
      local seconds=$1 step=$2 status=0
      shift 2
      timeout -k 10 "$seconds" "$@" || status=$?
      [ "$status" != 124 ] && [ "$status" != 137 ] || echo "Stuck for $seconds seconds: $step"
      return "$status"
    }
    apt="apt-get -yq -o Acquire::Retries=3 -o Acquire::http::Timeout=20"
    limit 120 "reading the package lists" $apt update >/tmp/log 2>&1 || { tail -n 40 /tmp/log; exit 1; }
    limit 420 "installing" $apt install /tmp/Vesper_amd64.deb xvfb xauth >/tmp/log 2>&1 || { tail -n 40 /tmp/log; exit 1; }
    if ldd /usr/bin/vesper | grep "not found"; then exit 1; fi
    export HANDY_NO_GTK_LAYER_SHELL=1
    limit 60 "starting Vesper" xvfb-run -a vesper --list-devices >/tmp/devices || { cat /tmp/devices; exit 1; }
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
