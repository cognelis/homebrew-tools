#!/usr/bin/env bash
# Called on a clean Actions checkout after rechecking the tested formula digest.
set -euo pipefail

[[ "$1" =~ ^[a-z0-9-]+$ ]]
file="Formula/$1.rb"
git ls-files --error-unmatch -- "$file" >/dev/null
git diff --check -- "$file"
if git diff --quiet HEAD -- "$file"; then
  git push --dry-run origin HEAD:refs/heads/main
  exit 0
fi

base=$(git rev-parse HEAD)
git config user.name 'github-actions[bot]'
git config user.email '41898282+github-actions[bot]@users.noreply.github.com'
git commit --only -m "chore: Sync $1 with npm" -- "$file"

# Other formulae and the M5 Fans cask can land while the install test runs.
# Never rebase over an intervening edit to this formula or to the release checks.
for attempt in 1 2 3 4 5 6; do
  git fetch --no-tags origin main
  git diff --quiet "$base" FETCH_HEAD -- "$file" scripts tests .github/workflows || {
    echo "The formula or its checks changed on main. Run a fresh sync." >&2
    exit 1
  }
  git rebase FETCH_HEAD
  if git push origin HEAD:refs/heads/main; then exit 0; fi
  sleep "$attempt"
done
exit 1
