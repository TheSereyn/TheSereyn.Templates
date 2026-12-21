#!/usr/bin/env bash
# Composes every template and checks the output.
#
# Usage:
#   bash validate.sh               Compose, then check
#   bash validate.sh --no-compose  Check output/ as it is

# Match the implicit Bash shell used by the GitHub Actions workflow.
set -e

FAILED=0

# Every merge file needs a target in its own layer or one below it, in every
# template that uses the layer.
while IFS=$'\t' read -r name layers; do
  read -r -a stack <<< "$layers"
  for i in "${!stack[@]}"; do
    layer_dir="layers/${stack[$i]}"
    [ -d "$layer_dir" ] || continue
    while IFS= read -r -d '' merge; do
      rel="${merge#"$layer_dir/"}"
      target="${rel%.merge.json}.json"
      found=0
      for ((j = 0; j <= i; j++)); do
        [ -f "layers/${stack[$j]}/$target" ] && { found=1; break; }
      done
      if [ "$found" -eq 0 ]; then
        echo "::error::$layer_dir/$rel: no $target below it in template $name"
        FAILED=1
      fi
    done < <(find "$layer_dir" -name '*.merge.json' -print0)
  done
done < <(jq -r '.[] | [.name, (.layers | join(" "))] | @tsv' templates.json)

# Stop before composing, which would fail on the same files with a plainer error.
[ "$FAILED" -eq 0 ] || exit 1

if [[ "${1:-}" != "--no-compose" ]]; then
  bash compose.sh
fi

# Validate template outputs.
mapfile -t ENTRIES < <(jq -r '.[] | "\(.name):\(.repo | split("/") | last)"' templates.json)
for entry in "${ENTRIES[@]}"; do
  IFS=':' read -r name repo_name <<< "$entry"
  DIR="output/$repo_name"
  echo "--- Validating $repo_name (template: $name) ---"
  test -d "$DIR" || { echo "::error::$DIR directory not found"; FAILED=1; continue; }
  test -f "$DIR/README.md" || { echo "::error::$DIR/README.md not found"; FAILED=1; continue; }
  FILE_COUNT=$(find "$DIR" -type f -not -path "$DIR/.git/*" | wc -l)
  [ "$FILE_COUNT" -ge 5 ] || { echo "::error::Only $FILE_COUNT files found in $DIR (expected >= 5)"; FAILED=1; continue; }
  # Append and merge files are consumed by compose.sh; one left over is a bug.
  LEFTOVER=$(find "$DIR" -not -path "$DIR/.git/*" \( -name '*.append.md' -o -name '*.merge.json' \) | sort)
  if [ -n "$LEFTOVER" ]; then
    while IFS= read -r file; do
      echo "::error::$file was not applied by compose.sh"
    done <<< "$LEFTOVER"
    FAILED=1
  fi
  while IFS= read -r -d '' json; do
    jq -es 'length == 1' "$json" >/dev/null 2>&1 \
      || { echo "::error::Invalid JSON: $json"; FAILED=1; }
  done < <(find "$DIR" -name "*.json" -not -path "$DIR/.git/*" -print0)
  echo "$repo_name: checked ($FILE_COUNT files)"
done
[ "$FAILED" -eq 0 ] || exit 1

# A skill (a folder with SKILL.md) in more than one layer is replaced by the
# higher one in a template that stacks both. That is rarely intended, so warn.
# A layer may still add other files to a lower layer's skill, such as a step
# file in setup/steps/.
SKILL_CLASH=0
for skill in $(find layers/*/.claude/skills -mindepth 2 -maxdepth 2 -name SKILL.md -printf '%h\n' 2>/dev/null | xargs -rn1 basename | sort | uniq -d); do
  echo "::warning::skill $skill is in more than one layer: $(find layers/*/.claude/skills -mindepth 2 -maxdepth 2 -path "*/$skill/SKILL.md" | paste -sd ' ')"
  SKILL_CLASH=1
done
if [ "$SKILL_CLASH" -eq 0 ]; then
  echo "Layer skills check: OK (each skill is in one layer)"
fi

echo "Validation: OK"
