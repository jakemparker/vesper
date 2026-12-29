#!/bin/bash
# One-time setup for Vesper's weekly check and automatic updates. Run it
# yourself: it creates Vesper's signing keys and stores them in GitHub.
#
#   scripts/vesper/setup-updates.sh            set everything up
#   scripts/vesper/setup-updates.sh --new-keys replace the keys (see VESPER.md)
#
# The private keys go straight to GitHub's secrets and are never shown or kept
# on this Mac.
set -euo pipefail
cd "$(dirname "$0")/../.."
REPO=jakemparker/vesper
openssl=/usr/bin/openssl # Homebrew's writes a .p12 that macOS can't read

have=$(gh secret list --repo $REPO --env release --json name --jq 'length' 2>/dev/null || echo 0)
# updater.pub counts too, in case GitHub couldn't be reached just now.
if { [ "$have" != 0 ] || [ -e scripts/vesper/updater.pub ]; } && [ "${1:-}" != --new-keys ]; then
  echo "✗ The keys already exist. Replacing them means installing Vesper by hand once"
  echo "  on every Mac and granting its permissions again. If you want that: --new-keys"
  exit 1
fi
[ -x node_modules/.bin/tauri ] || bun install --frozen-lockfile

cat <<TEXT
This changes github.com/$REPO:
  • creates a signing certificate, an update key and a deploy key, and stores them as secrets
  • turns on GitHub Actions and issues, and turns off Handy's own workflows
  • lets Actions open pull requests
  • allows only merge commits (squashing would break the next Handy update)
TEXT
read -r -p "Continue? [y/N] " answer
[[ $answer == [yY]* ]] || exit 1

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
chmod 700 "$work"

echo "→ GitHub settings"
gh api --silent -X PATCH "repos/$REPO" -F has_issues=true \
  -F allow_merge_commit=true -F allow_squash_merge=false -F allow_rebase_merge=false
gh api --silent -X PUT "repos/$REPO/actions/permissions" -F enabled=true -f allowed_actions=all
gh api --silent -X PUT "repos/$REPO/actions/permissions/workflow" \
  -f default_workflow_permissions=read -F can_approve_pull_request_reviews=true
gh api "repos/$REPO/actions/workflows" --paginate --jq '.workflows[] | [.id, .path, .state] | @tsv' |
  while IFS=$'\t' read -r id path state; do
    case $path in
      .github/workflows/vesper-*) ;;
      .github/*) [ "$state" != active ] || gh api --silent -X PUT "repos/$REPO/actions/workflows/$id/disable" ;;
    esac
  done
# Only workflows on the vesper branch may use the secrets.
for env in release updates; do
  gh api --silent -X PUT "repos/$REPO/environments/$env" --input - <<<'{"deployment_branch_policy":{"protected_branches":false,"custom_branch_policies":true}}'
  gh api "repos/$REPO/environments/$env/deployment-branch-policies" --jq '.branch_policies[].name' | grep -qx vesper ||
    gh api --silent -X POST "repos/$REPO/environments/$env/deployment-branch-policies" -f name=vesper
done

echo "→ Signing certificate"
password=$($openssl rand -hex 24)
cat >"$work/cert.cnf" <<'CNF'
[req]
distinguished_name = dn
x509_extensions = v3
prompt = no
[dn]
CN = Vesper Signing
[v3]
basicConstraints = critical, CA:false
keyUsage = critical, digitalSignature
extendedKeyUsage = critical, codeSigning
CNF
$openssl req -x509 -newkey rsa:2048 -nodes -days 7300 -config "$work/cert.cnf" \
  -keyout "$work/cert.key" -out "$work/cert.pem" 2>/dev/null
P12_PASSWORD=$password $openssl pkcs12 -export -inkey "$work/cert.key" -in "$work/cert.pem" \
  -out "$work/cert.p12" -passout env:P12_PASSWORD -name "Vesper Signing"
base64 -i "$work/cert.p12" | gh secret set SIGNING_CERTIFICATE --repo $REPO --env release
printf %s "$password" | gh secret set SIGNING_CERTIFICATE_PASSWORD --repo $REPO --env release

echo "→ Update key"
password=$($openssl rand -hex 24)
node_modules/.bin/tauri signer generate --ci -p "$password" -w "$work/update.key" >/dev/null
gh secret set UPDATE_KEY --repo $REPO --env release <"$work/update.key"
printf %s "$password" | gh secret set UPDATE_KEY_PASSWORD --repo $REPO --env release

echo "→ Deploy key"
title="Vesper weekly check"
gh repo deploy-key list --repo $REPO --json id,title --jq ".[] | select(.title == \"$title\") | .id" |
  while read -r id; do gh repo deploy-key delete "$id" --repo $REPO; done
ssh-keygen -q -t ed25519 -N "" -C "$title" -f "$work/deploy"
gh repo deploy-key add "$work/deploy.pub" --repo $REPO --title "$title" --allow-write
gh secret set UPDATE_DEPLOY_KEY --repo $REPO --env updates <"$work/deploy"

# Last, so a failure above leaves the app's key alone.
tr -d '\n' <"$work/update.key.pub" >scripts/vesper/updater.pub
echo >>scripts/vesper/updater.pub
bun scripts/vesper/rebrand.ts
bunx prettier --write src-tauri/tauri.conf.json >/dev/null

echo
echo "✓ Done. The public half of the update key is in scripts/vesper/updater.pub and"
echo "  src-tauri/tauri.conf.json. Commit both."
