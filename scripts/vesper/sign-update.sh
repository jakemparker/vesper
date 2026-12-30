#!/bin/bash
# Signs an update with Vesper's update key, writing <file>.sig beside it. Used
# by the Release Vesper workflow.
#
#   TAURI_SIGNING_PRIVATE_KEY=… TAURI_SIGNING_PRIVATE_KEY_PASSWORD=… sign-update.sh <file>
set -euo pipefail
update=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
public=$(cd "$(dirname "$0")" && pwd)/updater.pub

# Run outside the checkout, so nothing in it can redirect npx.
(cd "$(mktemp -d)" && npx --yes @tauri-apps/cli@2.11.4 signer sign "$update" >/dev/null)
key_id() { base64 --decode <"$1" | sed -n 2p | base64 --decode | od -An -tx1 -j2 -N8; }
if [ "$(key_id "$update.sig")" != "$(key_id "$public")" ]; then
  echo "::error::GitHub's update key doesn't match scripts/vesper/updater.pub, so no installed copy would accept this update."
  exit 1
fi
