#!/usr/bin/env bash
# Merge upstream/main into local main, keeping the fork's steering files and listing what upstream
# changed in them, then gate the merge (USA build, 16 hashes, lint) before committing it.
#
#   tools/sync_upstream.sh
#
# Fork steering files (STEERING below) are restructured on this fork: CLAUDE.md is short and
# points into docs/AGENT_REFERENCE.md. On a conflict in one of them the fork's version is kept,
# and upstream's change to the file is written to .fzgx/sync/<name>.upstream.diff: port each new
# rule into docs/AGENT_REFERENCE.md (tooling, laws) or CLAUDE.md (owner rules), then commit.
# Any other conflict stops the script with the merge left in progress for manual resolution.
# Exit: 0 merged and committed (or already up to date), 1 gate failed (merge left uncommitted),
# 2 conflicts outside the steering files.
set -euo pipefail
STEERING=(CLAUDE.md AGENTS.md docs/MANUAL.md docs/FLEET.md tools/fleet_integrator.py)

root=$(git rev-parse --show-toplevel)
cd "$root"
[ "$(git symbolic-ref --short HEAD)" = main ] || { echo "check out main first" >&2; exit 2; }
git fetch -q upstream
base=$(git merge-base HEAD upstream/main)
if git merge-base --is-ancestor upstream/main HEAD; then
  echo "already contains upstream/main ($(git rev-parse --short upstream/main))"; exit 0
fi
echo "merging $(git rev-list --count HEAD..upstream/main) upstream commit(s) up to $(git rev-parse --short upstream/main)"

mkdir -p .fzgx/sync
rm -f .fzgx/sync/*.upstream.diff
for f in "${STEERING[@]}"; do
  if ! git diff --quiet "$base" upstream/main -- "$f"; then
    git diff "$base" upstream/main -- "$f" > ".fzgx/sync/$(basename "$f").upstream.diff"
  fi
done

git merge --no-ff --no-commit upstream/main >/dev/null 2>&1 || true
for f in "${STEERING[@]}"; do
  if git ls-files -u -- "$f" | grep -q .; then
    git show ":2:$f" > "$f"   # the fork's side of the conflict
    git add -- "$f"
    echo "kept the fork's $f (conflict)"
  fi
done
left=$(git diff --name-only --diff-filter=U)
if [ -n "$left" ]; then
  echo "conflicts outside the steering files; resolve, gate and commit by hand:" >&2
  printf '  %s\n' $left >&2
  exit 2
fi

python3 configure.py --version GFZE01 >/dev/null
out=$(ninja 2>&1) || { printf '%s\n' "$out" | tail -20 >&2; echo "build failed; merge left uncommitted" >&2; exit 1; }
printf '%s\n' "$out" | grep -q '16 files OK' || { echo "build did not end with 16 files OK; merge left uncommitted" >&2; exit 1; }
lint=$(uv run tools/fzgx.py lint 2>&1) || { printf '%s\n' "$lint" | tail -10 >&2; echo "lint failed; merge left uncommitted" >&2; exit 1; }
git commit -q --no-edit
echo "merged as $(git rev-parse --short HEAD): GFZE01 16 files OK, lint 0"

diffs=(.fzgx/sync/*.upstream.diff)
if [ -e "${diffs[0]}" ]; then
  echo "upstream changed fork steering files; port their new rules (docs/AGENT_REFERENCE.md or CLAUDE.md):"
  for d in "${diffs[@]}"; do echo "  $d ($(grep -c '^+[^+]' "$d") added lines)"; done
fi
