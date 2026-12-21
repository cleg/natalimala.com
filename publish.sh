#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
remote=$(git remote get-url --push origin)
python3 build.py
node --check script.js
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
if [[ -n $(git ls-remote --heads "$remote" refs/heads/gh-pages) ]]; then
  git clone --quiet --single-branch --branch gh-pages "$remote" "$stage"
else
  git -C "$stage" init --quiet -b gh-pages
  git -C "$stage" remote add origin "$remote"
fi
rsync -a --delete --exclude=/.git/ dist/ "$stage/"
printf '%s\n' natalimala.com > "$stage/CNAME"
touch "$stage/.nojekyll"
git -C "$stage" add -A
if git -C "$stage" diff --cached --quiet; then
  echo 'No changes to publish.'
  exit 0
fi
git -C "$stage" commit -m 'Publish static site'
git -C "$stage" push origin HEAD:gh-pages
