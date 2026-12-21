#!/usr/bin/env bash
set -euo pipefail

# TheSereyn.Templates — Compose Script
# Builds each template from its ordered list of layers:
#   layers/<layer>/ ... → output/TheSereyn.Templates.<Name>/
#
# Composition is authoritative: the output/ directory is the single source of
# truth for each downstream template repo. Never edit output/ directly — always
# change layers/ and re-run this script.
#
# Template registry: templates.json at the repo root lists each template's name,
# downstream repo and layers. This script, validate.sh and the CI workflow matrix
# all read that file.
#
# Layers are applied left to right. For each layer:
#   1. Add or replace: every file is copied to the same path in the output,
#      replacing a file a lower layer put there.
#   2. Append: NAME.append.md is appended to NAME.md (after a blank line), so
#      appends stack from layer to layer. With no NAME.md it becomes NAME.md.
#   3. JSON merge: NAME.merge.json is deep-merged into NAME.json. Objects merge
#      key by key, arrays are joined (an item already there is not added again),
#      and any other value replaces the one below it. NAME.json must come from this or a lower layer.
#
# Usage:
#   ./compose.sh                   Compose all templates
#   ./compose.sh --only blazor     Compose only the blazor template
#   ./compose.sh --dry-run         Show what would be composed without writing

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAYERS_DIR="$SCRIPT_DIR/layers"
OUTPUT_DIR="$SCRIPT_DIR/output"

# Pre-flight: jq is required to parse templates.json and merge JSON
if ! command -v jq &>/dev/null; then
  echo "Error: jq is required but not found on PATH. Install it and retry." >&2
  exit 1
fi

# Template definitions from templates.json (single source of truth)
TEMPLATES_JSON="$SCRIPT_DIR/templates.json"
if [[ ! -f "$TEMPLATES_JSON" ]]; then
  echo "Error: templates.json not found at $TEMPLATES_JSON" >&2
  exit 1
fi
# One line per template: name, repo name, then its layers, separated by spaces
mapfile -t TEMPLATES < <(jq -r '.[] | [.name, (.repo | split("/") | last)] + .layers | join(" ")' "$TEMPLATES_JSON")

# Optional version tag (set by CI or manually)
TAG="${TAG:-}"

# Parse arguments
ONLY_TEMPLATE=""
DRY_RUN=false
while [[ $# -gt 0 ]]; do
  case "$1" in
    --only) ONLY_TEMPLATE="$2"; shift 2 ;;
    --dry-run) DRY_RUN=true; shift ;;
    *) shift ;;
  esac
done

# Deep merge used for NAME.merge.json: $base * $add, except that arrays are
# joined instead of replaced: each item of the higher array is appended unless
# it is already there. The lower array is kept exactly, repeats included, so
# arrays such as runArgs ("--cap-add", X, "--cap-add", Y) survive. Write a flag and
# its value as one item ("--cap-add=X") in a higher layer, so neither is dropped.
# shellcheck disable=SC2016 # jq program, not shell
JQ_MERGE='
  def merge($a; $b):
    if ($a | type) == "object" and ($b | type) == "object" then
      reduce ($b | keys_unsorted[]) as $k ($a; .[$k] = merge($a[$k]; $b[$k]))
    elif ($a | type) == "array" and ($b | type) == "array" then
      reduce $b[] as $x ($a; if any(.[]; . == $x) then . else . + [$x] end)
    else $b end;
  merge($base; $add)'

# Apply one layer's append and merge files, which step 1 copied into $target.
apply_special_files() {
  local target="$1" layer="$2" file rel dest

  # Step 2: NAME.append.md → NAME.md
  while IFS= read -r -d '' file; do
    rel="${file#"$target/"}"
    dest="$target/${rel%.append.md}.md"
    if [[ -f "$dest" ]]; then
      printf '\n\n' >> "$dest"
      cat "$file" >> "$dest"
      rm "$file"
      echo "  Appended: $layer/$rel"
    else
      mv "$file" "$dest"
      echo "  Renamed (no target): $layer/$rel"
    fi
  done < <(find "$target" -name '*.append.md' -print0 | sort -z)

  # Step 3: NAME.merge.json → NAME.json
  while IFS= read -r -d '' file; do
    rel="${file#"$target/"}"
    dest="$target/${rel%.merge.json}.json"
    if [[ ! -f "$dest" ]]; then
      echo "Error: $layer/$rel has no ${rel%.merge.json}.json in a lower layer to merge into" >&2
      return 1
    fi
    jq -n --indent 2 --slurpfile base "$dest" --slurpfile add "$file" \
      '$base[0] as $base | $add[0] as $add | '"$JQ_MERGE" > "$dest.tmp"
    mv "$dest.tmp" "$dest"
    rm "$file"
    echo "  Merged: $layer/$rel"
  done < <(find "$target" -name '*.merge.json' -print0 | sort -z)
}

compose_template() {
  local name="$1" repo_name="$2"
  shift 2
  local layers=("$@")
  local target="$OUTPUT_DIR/$repo_name" layer

  echo "=== Composing $repo_name (layers: ${layers[*]}) ==="

  for layer in "${layers[@]}"; do
    if [[ ! -d "$LAYERS_DIR/$layer" ]]; then
      echo "Error: template '$name' uses layer '$layer', but layers/$layer does not exist" >&2
      return 1
    fi
  done

  if [[ "$DRY_RUN" == "true" ]]; then
    echo "  [DRY RUN] Would write to: $target"
    for layer in "${layers[@]}"; do
      local all special
      all=$(find "$LAYERS_DIR/$layer" -type f | wc -l | tr -d ' ')
      special=$(find "$LAYERS_DIR/$layer" -type f \( -name '*.append.md' -o -name '*.merge.json' \) | wc -l | tr -d ' ')
      echo "  [DRY RUN] layers/$layer: $all files ($special append or merge)"
    done
    echo ""
    return
  fi

  # Clean target, preserving .git/ if it exists
  if [[ -d "$target" ]]; then
    find "$target" -mindepth 1 -maxdepth 1 ! -name '.git' -exec rm -rf {} +
  else
    mkdir -p "$target"
  fi

  for layer in "${layers[@]}"; do
    # Step 1: add or replace (append and merge files land too, and step 2 and 3
    # consume them before the next layer)
    cp -a "$LAYERS_DIR/$layer/." "$target/"
    apply_special_files "$target" "$layer"
  done

  # Stamp version footer if TAG is set
  if [[ -n "$TAG" && -f "$target/README.md" ]]; then
    printf '\n---\n\n*Composed from [TheSereyn.Templates](https://github.com/TheSereyn/TheSereyn.Templates) @ %s*\n' "$TAG" >> "$target/README.md"
  fi

  echo "  Done → $target"
  echo ""
}

# Main
echo "TheSereyn.Templates — Compose"
echo ""

MATCHED=0
for entry in "${TEMPLATES[@]}"; do
  read -r -a fields <<< "$entry"
  name="${fields[0]}"
  repo_name="${fields[1]}"
  # Skip if --only is set and doesn't match this template
  if [[ -n "$ONLY_TEMPLATE" && "$name" != "$ONLY_TEMPLATE" && "$repo_name" != "$ONLY_TEMPLATE" ]]; then
    continue
  fi
  compose_template "${fields[@]}"
  MATCHED=$((MATCHED + 1))
done

if [[ "$MATCHED" -eq 0 ]]; then
  echo "Error: no template in templates.json matches '${ONLY_TEMPLATE}'" >&2
  exit 1
fi

echo "All templates composed successfully."
