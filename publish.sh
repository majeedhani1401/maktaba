#!/usr/bin/env bash
# Publish the «مكتبة الإحقاقي» PWA package to GitHub Pages.
#
# DO NOT RUN until Majeed has:
#   1. created his own GitHub account, and
#   2. completed the one-time device-code login:  gh auth login
#
# Usage:
#   ./publish.sh <github-username> <repo-name>
# Example:
#   ./publish.sh majeed-username maktaba
#
# Strategy: every publish is a SINGLE orphan commit that is force-pushed,
# so the repository stays ~20 MB no matter how many library versions are
# published over time (no accumulating 20 MB history).
# The repo must be PUBLIC — free GitHub Pages requires it.
set -euo pipefail
cd "$(dirname "$0")"

GH_USER="${1:?usage: publish.sh <github-username> <repo-name>}"
REPO="${2:?usage: publish.sh <github-username> <repo-name>}"
REMOTE="https://github.com/${GH_USER}/${REPO}.git"

# Create the repo (public, empty) if it does not exist yet.
if ! gh repo view "${GH_USER}/${REPO}" >/dev/null 2>&1; then
  gh repo create "${GH_USER}/${REPO}" --public --description "مكتبة الإحقاقي — تطبيق ويب قابل للتثبيت"
fi

# Fresh single-commit history on every publish, then force-push.
rm -rf .git
git init -q -b main
git add -A
git -c user.name="Majeed" \
    -c user.email="${GH_USER}@users.noreply.github.com" \
    commit -q -m "مكتبة الإحقاقي — نشر $(date +%F)"
git push -f "${REMOTE}" main

# Enable GitHub Pages (branch main, root) — harmless if already enabled.
gh api -X POST "repos/${GH_USER}/${REPO}/pages" \
  -f source.branch=main -f source.path=/ >/dev/null 2>&1 || \
gh api -X PUT "repos/${GH_USER}/${REPO}/pages" \
  -f source.branch=main -f source.path=/ >/dev/null 2>&1 || true

echo "Published at: https://${GH_USER}.github.io/${REPO}/"
