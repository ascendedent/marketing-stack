#!/bin/sh
# Builds plugins/marketing-stack: the skills as real files, for installers that
# can't follow links into submodules (claude.ai). Run in a clean checkout with
# submodules present; the result is pushed to the private repo only.
set -eu
cd "$(dirname "$0")/.."
out=plugins/marketing-stack
rm -rf "$out"
mkdir -p "$out/.claude-plugin"
cp -rL .claude/skills "$out/skills" # -L copies link targets; fails on a dangling link
printf '{\n  "name": "marketing-stack",\n  "description": "A full marketing team as skills."\n}\n' > "$out/.claude-plugin/plugin.json"
m=.claude-plugin/marketplace.json
jq '.plugins[0] |= (del(.skills) | .source = "./plugins/marketing-stack")' "$m" > "$m.tmp" && mv "$m.tmp" "$m"

# self-check: every skill arrived with its SKILL.md
want=$(ls .claude/skills | wc -l)
got=$(ls "$out"/skills/*/SKILL.md | wc -l)
[ "$want" -eq "$got" ] || { echo "built $got of $want skills" >&2; exit 1; }
echo "built $got skills in $out"
