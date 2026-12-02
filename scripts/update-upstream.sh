#!/bin/sh
# Pulls the latest from every source repo, rebuilds the published copies, runs the
# security check, and opens (or refreshes) a pull request. Nothing reaches main
# until a person merges that pull request. Needs a clean checkout, gh and GH_TOKEN.
set -eu
cd "$(dirname "$0")/.."
branch=upstream-update

git submodule update --init --depth 1
before=$(git submodule status | awk '{print $2, substr($1, 1, 40)}')
git submodule update --remote --depth 1
sh scripts/build-plugin.sh
git add -A
if git diff --cached --quiet; then echo "every source is already current"; exit 0; fi

body=$(mktemp)
flagged=0
python3 scripts/scan-update.py > "$body" || flagged=1
{
  echo
  echo "## Sources updated"
  echo
  echo "$before" | while read -r path old; do
    new=$(git -C "$path" rev-parse HEAD)
    [ "$old" = "$new" ] && continue
    url=$(git config -f .gitmodules "submodule.$path.url"); url=${url%.git}
    echo "- \`$path\`: [what changed]($url/compare/$old...$new)"
  done
  echo
  echo "Sources that aren't copied into \`plugins/\` only move their pointer here; use the links above to review them."
} >> "$body"

git switch -q -C "$branch"
git -c user.name="github-actions[bot]" -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
  commit -q -m "Update upstream skills"
git push -q --force origin "$branch"

# show the result in the pull request's checks, not just its description
# (a pull request opened by the workflow's own token starts no pull_request workflows, so post it directly)
state=success; desc="No known-bad patterns found"
[ "$flagged" -eq 1 ] && { state=failure; desc="Flagged lines need review, see the description"; }
gh api -X POST "repos/{owner}/{repo}/statuses/$(git rev-parse HEAD)" \
  -f state="$state" -f context="security check" -f description="$desc" > /dev/null

title="Update upstream skills"
[ "$flagged" -eq 1 ] && title="NEEDS REVIEW: update upstream skills"
if gh pr view "$branch" --json state -q .state 2>/dev/null | grep -q OPEN; then
  gh pr edit "$branch" --title "$title" --body-file "$body"
  # draft means flagged: keep that in step with the latest report
  if [ "$flagged" -eq 1 ]; then gh pr ready "$branch" --undo || true; else gh pr ready "$branch" || true; fi
else
  gh pr create --head "$branch" --base main --title "$title" --body-file "$body" $([ "$flagged" -eq 1 ] && echo --draft)
fi
