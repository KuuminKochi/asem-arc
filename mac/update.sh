#!/bin/bash
# Fetch the latest S-version from GitHub and check it out.
#   update.sh        -> latest sN tag
#   update.sh s1     -> that exact version (roll back)
#   update.sh --list -> list versions
cd "$(dirname "$0")/.." || exit 1
git fetch origin --tags --force --prune || { echo "Could not reach GitHub. Check the internet and retry."; exit 1; }
tags=$(git tag --list 's[0-9]*' | sort -V)
[ -z "$tags" ] && { echo "No S-versions published yet."; exit 1; }
current=$(git tag --points-at HEAD --list 's[0-9]*' | head -n1)
if [ "$1" = "--list" ]; then
  for t in $tags; do [ "$t" = "$current" ] && echo "$t  <- installed" || echo "$t"; done; exit 0
fi
target=${1:-$(echo "$tags" | tail -n1)}
echo "$tags" | grep -qx "$target" || { echo "No such version '$target'. Available: $(echo $tags)"; exit 1; }
[ "$current" = "$target" ] && { echo "Already on $target."; exit 0; }
if [ -n "$(git status --porcelain)" ]; then
  name="local-changes-$(date +%Y%m%d-%H%M%S)"; git stash push -u -m "$name" >/dev/null
  echo "Local edits stashed as '$name' (git stash list)."
fi
git checkout -q "$target" 2>/dev/null || { echo "Checkout of $target failed."; exit 1; }
ver=$(sed -n 's/^version *= *"\(.*\)"/\1/p' agent.toml | head -n1)
id=$(sed -n 's/^id *= *"\(.*\)"/\1/p' agent.toml | head -n1)
echo "Now on $target  ($id $ver)"
echo "In Booster Studio: reopen the project, then build > deploy > run."
