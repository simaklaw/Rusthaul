#!/usr/bin/env bash
set -euo pipefail
OWNER="simaklaw"
REPO="Rusthaul"
FULL_NAME="${OWNER}/${REPO}"
REMOTE="https://github.com/${FULL_NAME}.git"
command -v git >/dev/null 2>&1 || { echo 'Git is required.' >&2; exit 1; }
command -v gh >/dev/null 2>&1 || { echo 'GitHub CLI (gh) is required.' >&2; exit 1; }
command -v rsync >/dev/null 2>&1 || { echo 'Install rsync: pkg install rsync' >&2; exit 1; }
gh auth status >/dev/null 2>&1 || { echo 'Run: gh auth login' >&2; exit 1; }
AUTH_USER="$(gh api user --jq '.login')"
[ "$AUTH_USER" = "$OWNER" ] || { echo "Authenticated as $AUTH_USER; expected $OWNER." >&2; exit 1; }
ROOT="$(pwd)"
[ -f "$ROOT/package.json" ] && [ -d "$ROOT/web" ] || { echo 'Run from the extracted rusthaul-convoy project root.' >&2; exit 1; }
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
git clone "$REMOTE" "$TMP/repo"
USER_ID="$(gh api user --jq '.id')"
cd "$TMP/repo"
git config user.name "$AUTH_USER"
git config user.email "${USER_ID}+${AUTH_USER}@users.noreply.github.com"
rsync -a --delete --exclude='.git' --exclude='node_modules' --exclude='android/.gradle' "$ROOT/" "$TMP/repo/"
git add -A
if git diff --cached --quiet; then echo 'No changes to publish.'; else git commit -m "Publish RUSTHAUL Android and HTML5 game"; git push origin main; fi
echo "Published: https://github.com/${FULL_NAME}"
