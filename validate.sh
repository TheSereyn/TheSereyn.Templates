#!/usr/bin/env bash
# Match the implicit Bash shell used by the GitHub Actions workflow.
set -e

bash compose.sh

# Validate template outputs.
mapfile -t ENTRIES < <(jq -r '.[] | "\(.overlay):\(.repo | split("/") | last)"' templates.json)
FAILED=0
for entry in "${ENTRIES[@]}"; do
  IFS=':' read -r overlay repo_name <<< "$entry"
  DIR="output/$repo_name"
  echo "--- Validating $repo_name (overlay: $overlay) ---"
  test -d "$DIR" || { echo "::error::$DIR directory not found"; FAILED=1; continue; }
  test -f "$DIR/README.md" || { echo "::error::$DIR/README.md not found"; FAILED=1; continue; }
  FILE_COUNT=$(find "$DIR" -type f | wc -l)
  [ "$FILE_COUNT" -ge 5 ] || { echo "::error::Only $FILE_COUNT files found in $DIR (expected >= 5)"; FAILED=1; continue; }
  for json in $(find "$DIR" -name "*.json" 2>/dev/null); do
    jq -es 'length == 1' "$json" >/dev/null \
      || { echo "::error::Invalid JSON: $json"; FAILED=1; }
  done
  echo "$repo_name: OK ($FILE_COUNT files)"
done
[ "$FAILED" -eq 0 ] || exit 1

# Check devcontainer.json drift between base and overlays.
BASE="base/.devcontainer/devcontainer.json"
DRIFTED=0
for overlay_dir in overlays/*/; do
  OVERLAY="${overlay_dir}.devcontainer/devcontainer.json"
  [ -f "$OVERLAY" ] || continue
  OVERLAY_NAME="$(basename "$overlay_dir")"
  # Compare structural keys that MUST stay in sync
  for key in '.build' '.features' '.remoteUser' '.containerUser' '.containerEnv' '.mounts' '.runArgs' '.postCreateCommand'; do
    BASE_VAL=$(jq -r "$key // empty" "$BASE")
    OVERLAY_VAL=$(jq -r "$key // empty" "$OVERLAY")
    if [ "$BASE_VAL" != "$OVERLAY_VAL" ]; then
      echo "::warning::devcontainer.json drift: $key differs between base and $OVERLAY_NAME overlay"
      echo "  base:    $BASE_VAL"
      echo "  overlay: $OVERLAY_VAL"
      DRIFTED=1
    fi
  done
  # Check that overlay has all base features
  BASE_FEATURES=$(jq -r '.features | keys[]' "$BASE" | sort)
  OVERLAY_FEATURES=$(jq -r '.features | keys[]' "$OVERLAY" | sort)
  MISSING=$(comm -23 <(echo "$BASE_FEATURES") <(echo "$OVERLAY_FEATURES"))
  if [ -n "$MISSING" ]; then
    echo "::warning::devcontainer.json drift: $OVERLAY_NAME overlay is missing base features: $MISSING"
    DRIFTED=1
  fi
done
if [ "$DRIFTED" -eq 1 ]; then
  echo "::warning::Devcontainer drift detected — review and reconcile overlay files"
else
  echo "Devcontainer drift check: OK (all overlays in sync with base)"
fi

# Skills that more than one overlay ships must stay identical.
SKILL_DRIFT=0
for skill in $(find overlays/*/.claude/skills -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null | sort | uniq -d); do
  first=""
  for dir in overlays/*/.claude/skills/"$skill"; do
    [ -d "$dir" ] || continue
    if [ -z "$first" ]; then first="$dir"; continue; fi
    if ! diff -rq "$first" "$dir" >/dev/null; then
      echo "::warning::skill drift: $dir differs from $first"
      SKILL_DRIFT=1
    fi
  done
done
if [ "$SKILL_DRIFT" -eq 0 ]; then
  echo "Shared overlay skills check: OK"
fi
