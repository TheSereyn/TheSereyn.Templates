#!/usr/bin/env bash
# Tests for the layer rules in compose.sh and the output checks in validate.sh.
# Each test builds fixture layers in a throwaway workspace, so the real layers/
# and output/ are never touched.
#
# Usage:
#   bash tests/compose.test.sh           Run every test
#   bash tests/compose.test.sh append    Run the tests whose name contains "append"
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FILTER="${1:-}"
PASSED=0
FAILED=0
WS=""

# ── Fixture helpers ──────────────────────────────────────────────────────────

# write <path> <content>: create a file in the workspace, with its folders.
write() {
  mkdir -p "$(dirname "$WS/$1")"
  printf '%s' "$2" > "$WS/$1"
}

# templates <json>: write templates.json.
templates() { printf '%s' "$1" > "$WS/templates.json"; }

# One template, "demo", published as Org/Demo, built from the given layers.
demo_template() {
  local layers
  layers="$(printf '"%s",' "$@")"
  templates "[{\"name\":\"demo\",\"repo\":\"Org/Demo\",\"layers\":[${layers%,}]}]"
}

compose() { (cd "$WS" && bash compose.sh "$@") >"$WS/compose.log" 2>&1; }
validate() { (cd "$WS" && bash validate.sh "$@") >"$WS/validate.log" 2>&1; }

OUT="output/Demo"

# ── Assertions ───────────────────────────────────────────────────────────────

fail() { echo "    $1"; return 1; }

assert_file() {
  local path="$WS/$1" expected="$2" actual
  [[ -f "$path" ]] || fail "missing file: $1"
  actual="$(cat "$path"; printf x)"
  actual="${actual%x}"
  [[ "$actual" == "$expected" ]] \
    || fail "$1: expected $(printf '%q' "$expected"), got $(printf '%q' "$actual")"
}

assert_missing() { [[ ! -e "$WS/$1" ]] || fail "should not exist: $1"; }

assert_json() {
  local path="$WS/$1" expected="$2"
  [[ -f "$path" ]] || fail "missing file: $1"
  [[ "$(jq -cS . "$path")" == "$(jq -cS . <<< "$expected")" ]] \
    || fail "$1: expected $(jq -cS . <<< "$expected"), got $(jq -cS . "$path")"
}

assert_log() {
  grep -qF -- "$2" "$WS/$1.log" || { cat "$WS/$1.log"; fail "$1.log does not mention: $2"; }
}

# ── Tests ────────────────────────────────────────────────────────────────────

test_layers_add_files_and_later_layers_replace_them() {
  write layers/one/keep.txt "one"
  write layers/one/replaced.txt "one"
  write layers/two/replaced.txt "two"
  write layers/two/sub/added.txt "two"
  demo_template one two
  compose || { cat "$WS/compose.log"; fail "compose failed"; }
  assert_file "$OUT/keep.txt" "one"
  assert_file "$OUT/replaced.txt" "two"
  assert_file "$OUT/sub/added.txt" "two"
}

test_dotfiles_and_file_modes_are_kept() {
  write layers/one/.config/settings.json '{}'
  write layers/one/run.sh "echo hi"
  chmod +x "$WS/layers/one/run.sh"
  demo_template one
  compose || fail "compose failed"
  assert_file "$OUT/.config/settings.json" '{}'
  [[ -x "$WS/$OUT/run.sh" ]] || fail "run.sh lost its executable bit"
}

test_append_stacks_in_layer_order() {
  write layers/one/AGENTS.md $'# One\n'
  write layers/two/AGENTS.append.md $'## Two\n'
  write layers/three/AGENTS.append.md $'## Three\n'
  demo_template one two three
  compose || fail "compose failed"
  assert_file "$OUT/AGENTS.md" $'# One\n\n\n## Two\n\n\n## Three\n'
  assert_missing "$OUT/AGENTS.append.md"
}

test_append_without_a_target_becomes_the_file() {
  write layers/one/keep.txt "one"
  write layers/two/docs/NOTES.append.md "notes"
  demo_template one two
  compose || fail "compose failed"
  assert_file "$OUT/docs/NOTES.md" "notes"
  assert_missing "$OUT/docs/NOTES.append.md"
}

test_append_and_replace_in_one_layer_replace_first() {
  write layers/one/AGENTS.md "one"
  write layers/two/AGENTS.md "two"
  write layers/two/AGENTS.append.md "more"
  demo_template one two
  compose || fail "compose failed"
  assert_file "$OUT/AGENTS.md" $'two\n\nmore'
}

test_merge_json_deep_merges_and_joins_arrays_without_duplicates() {
  write layers/one/.devcontainer/devcontainer.json '{
    "name": "demo",
    "features": { "a": {}, "b": { "version": "1" } },
    "customizations": { "vscode": { "extensions": ["x", "y"] } },
    "forwardPorts": [5000, 5001]
  }'
  write layers/two/.devcontainer/devcontainer.merge.json '{
    "features": { "b": { "version": "2" }, "c": {} },
    "customizations": { "vscode": { "extensions": ["y", "z"] } },
    "forwardPorts": [5001, 5173]
  }'
  demo_template one two
  compose || { cat "$WS/compose.log"; fail "compose failed"; }
  assert_json "$OUT/.devcontainer/devcontainer.json" '{
    "name": "demo",
    "features": { "a": {}, "b": { "version": "2" }, "c": {} },
    "customizations": { "vscode": { "extensions": ["x", "y", "z"] } },
    "forwardPorts": [5000, 5001, 5173]
  }'
  assert_missing "$OUT/.devcontainer/devcontainer.merge.json"
}

test_merge_json_keeps_the_target_key_order() {
  write layers/one/a.json '{"first": 1, "second": {"x": 1}, "third": 3}'
  write layers/two/a.merge.json '{"fourth": 4, "second": {"y": 2}}'
  demo_template one two
  compose || fail "compose failed"
  [[ "$(jq -c . "$WS/$OUT/a.json")" == '{"first":1,"second":{"x":1,"y":2},"third":3,"fourth":4}' ]] \
    || fail "key order changed: $(jq -c . "$WS/$OUT/a.json")"
}

test_merge_json_stacks_across_layers() {
  write layers/one/a.json '{"list": [1]}'
  write layers/two/a.merge.json '{"list": [2]}'
  write layers/three/a.merge.json '{"list": [1, 3]}'
  demo_template one two three
  compose || fail "compose failed"
  assert_json "$OUT/a.json" '{"list": [1, 2, 3]}'
}

test_merge_json_keeps_repeats_already_in_the_lower_array() {
  write layers/one/a.json '{"runArgs": ["--cap-add", "SYS_PTRACE", "--cap-add", "NET_ADMIN"]}'
  write layers/two/a.merge.json '{"runArgs": ["--init", "--init", "NET_ADMIN"]}'
  demo_template one two
  compose || fail "compose failed"
  [[ "$(jq -c .runArgs "$WS/$OUT/a.json")" == '["--cap-add","SYS_PTRACE","--cap-add","NET_ADMIN","--init"]' ]] \
    || fail "runArgs: $(jq -c .runArgs "$WS/$OUT/a.json")"
}

test_merge_json_without_a_target_fails() {
  write layers/one/keep.txt "one"
  write layers/two/a.merge.json '{"x": 1}'
  demo_template one two
  if compose; then fail "compose should fail"; fi
  assert_log compose "a.merge.json"
}

test_unknown_layer_fails() {
  write layers/one/keep.txt "one"
  demo_template one missing
  if compose; then fail "compose should fail"; fi
  assert_log compose "missing"
}

test_only_composes_the_named_template() {
  write layers/one/keep.txt "one"
  templates '[{"name":"a","repo":"Org/A","layers":["one"]},{"name":"b","repo":"Org/B","layers":["one"]}]'
  compose --only b || fail "compose failed"
  assert_missing "output/A"
  assert_file "output/B/keep.txt" "one"
}

test_only_with_an_unknown_template_fails() {
  write layers/one/keep.txt "one"
  demo_template one
  if compose --only nosuch; then fail "compose should fail"; fi
  assert_log compose "nosuch"
}

test_recompose_removes_stale_files_but_keeps_git() {
  write layers/one/keep.txt "one"
  demo_template one
  compose || fail "compose failed"
  write "$OUT/stale.txt" "old"
  write "$OUT/.git/HEAD" "ref"
  compose || fail "compose failed"
  assert_missing "$OUT/stale.txt"
  assert_file "$OUT/.git/HEAD" "ref"
}

test_tag_stamps_the_readme() {
  write layers/one/README.md $'# Demo\n'
  demo_template one
  (cd "$WS" && TAG=v9.9.9 bash compose.sh) >"$WS/compose.log" 2>&1 || fail "compose failed"
  grep -qF '@ v9.9.9' "$WS/$OUT/README.md" || fail "README.md has no version footer"
}

# A valid template for the validate.sh tests: README.md and at least 5 files.
valid_layers() {
  write layers/one/README.md "# Demo"
  for n in 1 2 3 4; do write "layers/one/file$n.txt" "$n"; done
}

test_validate_passes_for_a_valid_template() {
  valid_layers
  demo_template one
  validate || { cat "$WS/validate.log"; fail "validate failed"; }
}

test_validate_fails_on_append_or_merge_files_left_in_output() {
  valid_layers
  demo_template one
  compose || fail "compose failed"
  write "$OUT/AGENTS.append.md" "left"
  write "$OUT/sub/x.merge.json" '{}'
  if validate --no-compose; then fail "validate should fail"; fi
  assert_log validate "AGENTS.append.md"
  assert_log validate "sub/x.merge.json"
}

test_validate_fails_when_a_merge_file_has_no_target_below_it() {
  valid_layers
  write layers/two/a.merge.json '{"x": 1}'
  demo_template one
  compose || fail "compose failed"
  # Checked from the layers, so it fails even on output composed before.
  demo_template one two
  if validate --no-compose; then fail "validate should fail"; fi
  assert_log validate "a.merge.json"
}

test_validate_annotates_a_merge_file_with_no_target_before_composing() {
  valid_layers
  write layers/two/a.merge.json '{"x": 1}'
  demo_template one two
  if validate; then fail "validate should fail"; fi
  assert_log validate "::error::layers/two/a.merge.json"
}

test_validate_fails_on_invalid_json() {
  valid_layers
  write layers/one/bad.json '{'
  demo_template one
  if validate; then fail "validate should fail"; fi
  assert_log validate "bad.json"
}

test_validate_warns_when_two_layers_ship_the_same_skill() {
  valid_layers
  write layers/one/.claude/skills/demo/SKILL.md "one"
  write layers/two/.claude/skills/demo/SKILL.md "two"
  demo_template one two
  validate || { cat "$WS/validate.log"; fail "validate failed"; }
  assert_log validate "::warning::skill demo is in more than one layer"
}

test_validate_allows_a_layer_to_add_files_to_another_layers_skill() {
  valid_layers
  write layers/one/.claude/skills/setup/SKILL.md "core"
  write layers/two/.claude/skills/setup/steps/30-two.md "step"
  demo_template one two
  validate || { cat "$WS/validate.log"; fail "validate failed"; }
  if grep -q "::warning::skill" "$WS/validate.log"; then fail "unexpected skill warning"; fi
  assert_file "$OUT/.claude/skills/setup/steps/30-two.md" "step"
}

# ── Runner ───────────────────────────────────────────────────────────────────

run() {
  local name="$1"
  [[ -z "$FILTER" || "$name" == *"$FILTER"* ]] || return 0
  WS="$(mktemp -d)"
  cp "$ROOT/compose.sh" "$ROOT/validate.sh" "$WS/"
  mkdir -p "$WS/layers"
  # Not inside an `if`, which would turn set -e off for the test.
  local status
  (set -e; "$name")
  status=$?
  if [[ "$status" -eq 0 ]]; then
    echo "ok   $name"
    PASSED=$((PASSED + 1))
  else
    echo "FAIL $name"
    FAILED=$((FAILED + 1))
  fi
  rm -rf "$WS"
}

while read -r name; do
  run "$name"
done < <(declare -F | awk '{ print $3 }' | grep '^test_')

echo ""
echo "$PASSED passed, $FAILED failed"
[[ "$FAILED" -eq 0 ]]
