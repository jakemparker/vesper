#!/bin/bash
# Brings a new Handy release into Vesper on a branch for you to review.
#
#   scripts/vesper/sync-upstream.sh              newest stable release
#   scripts/vesper/sync-upstream.sh v0.11.0      a release you choose
#   scripts/vesper/sync-upstream.sh --continue   after fixing listed conflicts
#
# It never pushes and never touches the vesper branch. See VESPER.md.
set -euo pipefail
cd "$(dirname "$0")/../.."

LOCALES=src/i18n/locales
CONFIG=src-tauri/tauri.conf.json
# Handy's changes to these are never wanted: they hold Vesper's artwork and
# README, and Handy's funding file was removed.
OURS=(
  src-tauri/icons
  src-tauri/resources/tray_{idle,recording,transcribing,idle_warning}{,_dark}.png
  src-tauri/resources/{handy,handy_warning,recording,transcribing}.png
  src/components/icons/{HandyTextLogo,HandyHand,HandyMascot,TrayIcon}.tsx
  README.md
  .github/FUNDING.yml
)

stop() {
  echo "✗ $*" >&2
  exit 1
}

finish() {
  local tag=$1
  echo "→ Reapplying Vesper's name"
  bun install --frozen-lockfile >/dev/null
  if ! bun scripts/vesper/rebrand.ts; then
    stop "Settle the text above (usually in scripts/vesper/rebrand.ts), then run: scripts/vesper/sync-upstream.sh --continue"
  fi
  bunx prettier --write "$CONFIG" "$LOCALES" >/dev/null
  git add -A
  if [ -e "$(git rev-parse --git-path MERGE_HEAD)" ]; then
    git commit --quiet -m "chore: merge Handy $tag"
  elif ! git diff --cached --quiet; then
    git commit --quiet -m "chore: finish merging Handy $tag"
  fi

  # New artwork from Handy arrives without a conflict, so point it out.
  local art
  art=$(git diff --name-only --diff-filter=A vesper HEAD -- src-tauri/icons 'src-tauri/resources/*.png' src/components/icons)
  if [ -n "$art" ]; then
    echo "! New artwork from Handy. It may need a Vesper version:"
    echo "$art" | sed 's/^/    /'
  fi

  # So do new colors.
  local styles
  styles=$(git diff --name-only "$(git merge-base "$tag" vesper)" "$tag" -- 'src/*.css')
  if [ -n "$styles" ]; then
    echo "! Handy changed these styles. Look for new pinks and purples:"
    echo "$styles" | sed 's/^/    /'
  fi

  echo "→ Running every check"
  if ! scripts/vesper/check.sh; then
    stop "Merged, but checks failed. Fix them on $(git branch --show-current) before using it."
  fi
  echo
  echo "✓ Handy $tag is merged on $(git branch --show-current), and all checks pass."
  echo "  Nothing was pushed. VESPER.md says how to review, build and adopt it."
}

if [ "${1:-}" = "--continue" ]; then
  branch=$(git branch --show-current)
  case $branch in sync/*) ;; *) stop "Not on a sync/ branch" ;; esac
  left=$(git diff --name-only --diff-filter=U)
  [ -z "$left" ] || stop "Still in conflict (fix, then git add): $left"
  if git grep -nE '^(<<<<<<<|>>>>>>>) ' -- ':!*.md'; then stop "Conflict markers are left above"; fi
  finish "${branch#sync/}"
  exit
fi

[ -z "$(git status --porcelain)" ] || stop "You have uncommitted changes. Commit or stash them first."
[ "$(git branch --show-current)" != main ] || stop "Switch off main first: git switch vesper"

echo "→ Fetching Handy"
git fetch --quiet upstream --tags
# Without a leading "+", git refuses anything but a fast-forward.
git fetch --quiet upstream main:main || stop "main has commits Handy doesn't. It should be an untouched copy of Handy's main."

git fetch --quiet origin vesper
git merge-base --is-ancestor origin/vesper vesper || stop "Your vesper branch is behind GitHub's. First run: git switch vesper && git pull"

tag=${1:-$(gh api repos/cjpais/Handy/releases/latest --jq .tag_name)}
git rev-parse --quiet --verify "refs/tags/$tag^{commit}" >/dev/null || stop "No such release: $tag"
if git merge-base --is-ancestor "$tag" vesper; then
  echo "✓ Vesper already includes Handy $tag. Nothing to do."
  exit
fi
branch=sync/$tag
! git rev-parse --quiet --verify "refs/heads/$branch" >/dev/null || stop "$branch already exists. Finish it with --continue, or delete it to start over."

echo "→ Merging Handy $tag into $branch"
git switch --quiet -c "$branch" vesper
git merge --no-commit --no-ff "$tag" >/dev/null 2>&1 || true
[ -e "$(git rev-parse --git-path MERGE_HEAD)" ] || stop "The merge didn't start. Try: git merge $tag"
conflicts=$(git diff --name-only --diff-filter=U)
if [ -n "$conflicts" ]; then
  echo "  Conflicts:"
  echo "$conflicts" | sed 's/^/    /'
fi

# Always Handy's version, conflict or not; finish() reapplies our changes.
git rm -rfq --cached "$LOCALES" "$CONFIG"
rm -rf "$LOCALES"
git checkout "$tag" -- "$LOCALES" "$CONFIG"

# Always ours. Handy's workflows are turned off here, and a new one would run
# next to Vesper's signing keys.
git rm -rfq --cached .github/workflows
rm -rf .github/workflows
git checkout vesper -- .github/workflows

for file in "${OURS[@]}"; do
  git diff --name-only --diff-filter=U -- "$file" | sort -u | while read -r f; do
    if git cat-file -e "vesper:$f" 2>/dev/null; then
      git checkout vesper -- "$f"
    else
      git rm -fq --cached "$f"
      rm -f "$f"
    fi
  done
done

left=$(git diff --name-only --diff-filter=U)
if [ -n "$left" ]; then
  echo
  echo "✗ These need a person. Fix each one, git add it, then run:"
  echo "    scripts/vesper/sync-upstream.sh --continue"
  echo "$left" | sed 's/^/    /'
  echo "  To give up instead: git merge --abort && git switch vesper && git branch -D $branch"
  exit 1
fi
finish "$tag"
