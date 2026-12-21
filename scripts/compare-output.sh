#!/usr/bin/env bash
# Compares the composed output of this checkout with the output of another git
# ref, so a review sees exactly which template files a change adds, removes or
# changes. It never touches output/ for the other ref: that one is composed in a
# temporary folder.
#
# Usage:
#   bash scripts/compare-output.sh                 Compare with origin/dev
#   bash scripts/compare-output.sh main            Compare with another ref
#   bash scripts/compare-output.sh main --diff     Also print each file's diff
#
# Per template, each line is A (added), D (removed) or M (changed). A JSON file
# whose content is the same apart from formatting or key order is marked so.
set -euo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REF="origin/dev"
SHOW_DIFF=false
for arg in "$@"; do
  case "$arg" in
    --diff) SHOW_DIFF=true ;;
    *) REF="$arg" ;;
  esac
done

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

mkdir "$TMP/old"
git -C "$ROOT" archive "$REF" | tar -x -C "$TMP/old"
(cd "$TMP/old" && bash compose.sh >/dev/null)
(cd "$ROOT" && bash compose.sh >/dev/null)

OLD="$TMP/old/output"
NEW="$ROOT/output"

list_files() { [[ -d "$1" ]] && (cd "$1" && find . -type f -not -path './.git/*' | sed 's|^\./||' | sort); }

mapfile -t REPOS < <( { ls "$OLD"; ls "$NEW"; } | sort -u)
for repo in "${REPOS[@]}"; do
  changes=()
  while IFS= read -r line; do
    status="${line%% *}"
    file="${line#* }"
    note=""
    if [[ "$status" == "M" && "$file" == *.json ]] \
      && [[ "$(jq -cS . "$OLD/$repo/$file" 2>/dev/null)" == "$(jq -cS . "$NEW/$repo/$file" 2>/dev/null)" ]]; then
      note=" (same JSON: formatting or key order only)"
    fi
    changes+=("$status $file$note")
  done < <(
    join -a1 -a2 -e '-' -o '0,1.2,2.2' -t $'\t' \
      <(list_files "$OLD/$repo" | sed 's/$/\tx/') \
      <(list_files "$NEW/$repo" | sed 's/$/\tx/') |
    while IFS=$'\t' read -r file in_old in_new; do
      if [[ "$in_old" == - ]]; then echo "A $file"
      elif [[ "$in_new" == - ]]; then echo "D $file"
      elif ! cmp -s "$OLD/$repo/$file" "$NEW/$repo/$file"; then echo "M $file"
      fi
    done
  )

  if [[ "${#changes[@]}" -eq 0 ]]; then
    echo "$repo: unchanged"
    continue
  fi
  echo "$repo: ${#changes[@]} changed"
  printf '  %s\n' "${changes[@]}"
  if [[ "$SHOW_DIFF" == "true" ]]; then
    diff -ruN "$OLD/$repo" "$NEW/$repo" -x .git | sed 's/^/    /' || true
  fi
done
