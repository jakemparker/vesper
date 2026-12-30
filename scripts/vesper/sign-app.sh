#!/bin/bash
# Signs a packed Vesper.app with Vesper's own certificate, and repacks it as
# <out>/Vesper.app.tar.gz. Used by the Release Vesper workflow.
#
#   CERTIFICATE=<base64 .p12> CERTIFICATE_PASSWORD=… sign-app.sh <in.tar.gz> <out>
set -euo pipefail
in=$1 out=$2
entitlements=$(cd "$(dirname "$0")/../.." && pwd)/src-tauri/Entitlements.plist
work=$(mktemp -d)
keychain=$work/sign.keychain-db
trap 'security delete-keychain "$keychain" 2>/dev/null; rm -rf "$work"' EXIT

base64 --decode <<<"$CERTIFICATE" >"$work/cert.p12"
security create-keychain -p "$CERTIFICATE_PASSWORD" "$keychain"
security unlock-keychain -p "$CERTIFICATE_PASSWORD" "$keychain"
security import "$work/cert.p12" -k "$keychain" -P "$CERTIFICATE_PASSWORD" -T /usr/bin/codesign
security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$CERTIFICATE_PASSWORD" "$keychain" >/dev/null
# On GitHub's Macs codesign only finds the certificate if the keychain is on the
# search list, even with --keychain. Deleting the keychain takes it off again.
# Read the list on its own line, so a failure stops here and doesn't wipe it.
listed=$(security list-keychains -d user)
searched=()
while IFS= read -r path; do
  [ -z "$path" ] || searched+=("$path")
done < <(sed -E 's/^ *"(.*)"$/\1/' <<<"$listed")
security list-keychains -d user -s "$keychain" ${searched[@]+"${searched[@]}"}
# No -v: the certificate is self-signed, so macOS never lists it as "valid".
identity=$(security find-identity -p codesigning "$keychain" | awk '/^ *1\)/ {print $2; exit}')
[ -n "$identity" ]

tar -xzf "$in" -C "$work"
app=$work/Vesper.app
codesign --force --options runtime --entitlements "$entitlements" \
  --keychain "$keychain" --sign "$identity" "$app"
codesign --verify --deep --strict "$app"
# macOS ties permissions to this line. It must name the certificate.
requirement=$(codesign -dr - "$app" 2>/dev/null)
echo "$requirement"
[[ $requirement == *'identifier "io.github.jakemparker.vesper" and certificate leaf = H"'* ]]

mkdir -p "$out"
COPYFILE_DISABLE=1 tar -czf "$out/Vesper.app.tar.gz" -C "$work" Vesper.app
