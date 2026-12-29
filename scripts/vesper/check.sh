#!/bin/bash
# Runs every automated check on Vesper and prints one line for each.
# Logs go to a temporary folder, named when something fails.
set -uo pipefail
cd "$(dirname "$0")/../.." || exit
logs=$(mktemp -d)

check() { # name, command...
  local name=$1
  shift
  if "$@" >"$logs/$name.log" 2>&1; then
    echo "✓ $name"
  else
    echo "✗ $name (see $logs/$name.log)"
    touch "$logs/failed"
  fi
}
keyboard_tests() {
  local t
  for t in $(git ls-files 'src/*.test.ts' 'src/*.test.tsx'); do bun "$t" || return 1; done
}
browser_tests() {
  # Each Playwright version needs its own browser. Does nothing if it's there.
  bunx playwright install chromium --only-shell && bunx playwright test --reporter=line
}
rust() { (cd src-tauri && "$@"); }

# None of these depend on each other, and only the Rust tests are heavy.
check lint bun run lint &
check format-frontend bunx prettier --check . &
check format-backend rust cargo fmt -- --check &
check translations bun run check:translations &
check color-fallbacks bun run check:color-fallbacks &
check rebrand bun scripts/vesper/rebrand.ts --check &
check frontend-build bun run build &
check unit-tests keyboard_tests &
wait
check playwright browser_tests &
check cargo-test rust cargo test &
wait

[ ! -e "$logs/failed" ]
