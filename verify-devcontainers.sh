#!/usr/bin/env bash
# shellcheck disable=SC2016 # snippets in single quotes expand inside the container
set -euo pipefail

# TheSereyn.Templates — Dev Container Verification
# Builds and starts the real dev containers with the Dev Container CLI, then
# runs checks inside them. CI runs the same script (see pr-validate.yml).
#
# Targets:
#   workspace    This repository's own .devcontainer/
#   minimalapi   Composed MinimalApi output (CLI uses the same dev container)
#   blazor       Composed Blazor output
#   desktop      Composed Desktop output
#   universal    Composed Universal output (base image, no language)
#
# These fail the run: container build or post-create, SDK version, tool versions
# that differ from the manifests in .devcontainer/, a missing Claude Code CLI,
# throwaway `dotnet new` + build, vulnerable packages, a throwaway Electron app that
# does not build or open a window (desktop only), plugins from enabledPlugins
# that post-create.sh did not install, gh older than 2.94, and validate.sh in the
# workspace.
# These only warn: outdated packages, `dotnet sdk check`.
#
# Usage:
#   ./verify-devcontainers.sh                        Verify every target
#   ./verify-devcontainers.sh --only blazor          Verify one target
#   ./verify-devcontainers.sh --docker-path podman   Use Podman instead of Docker
#
# Run it on the container host, not inside a dev container.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ALL_TARGETS=(workspace minimalapi blazor desktop universal)
TARGETS=("${ALL_TARGETS[@]}")
DOCKER_PATH="docker"

usage_error() {
  echo "Error: $1" >&2
  echo "Usage: $0 [--only workspace|minimalapi|blazor|desktop|universal] [--docker-path <path>]" >&2
  exit 2
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --only)
      [[ " ${ALL_TARGETS[*]} " == *" ${2:-} "* ]] || usage_error "unknown target '${2:-}'"
      TARGETS=("$2"); shift 2 ;;
    --docker-path)
      [[ -n "${2:-}" ]] || usage_error "--docker-path needs a value"
      DOCKER_PATH="$2"; shift 2 ;;
    *) usage_error "unknown argument '$1'" ;;
  esac
done

for tool in jq tar devcontainer "$DOCKER_PATH"; do
  if ! command -v "$tool" &>/dev/null; then
    echo "Error: $tool is required but not found on PATH. See README.md." >&2
    exit 1
  fi
done

# Copies live outside the checkout. Otherwise the CLI would mount the whole
# repository instead of the folder a template user gets.
WORK_DIR="$(mktemp -d "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/verify-devcontainers.XXXXXX")"
CONTAINER_IDS=()

cleanup() {
  local id
  for id in "${CONTAINER_IDS[@]}"; do
    "$DOCKER_PATH" rm -f "$id" >/dev/null || true
  done
  rm -rf "$WORK_DIR" || true
}
trap cleanup EXIT

TARGET=""
FAILURES=()

fail() { echo "::error::$TARGET: $1"; FAILURES+=("$TARGET: $1"); }
warn() { echo "::warning::$TARGET: $1"; }

# Run a bash snippet in the current target's container. Extra arguments become
# $1, $2, ... in the snippet. Stdin is closed so that nothing waits for input.
in_container() {
  local script="$1"; shift
  devcontainer exec --docker-path "$DOCKER_PATH" --workspace-folder "$WORK_DIR/$TARGET" \
    bash -c "$script" bash "$@" </dev/null
}

prepare_target() {
  local dest="$WORK_DIR/$TARGET"
  mkdir "$dest"
  if [[ "$TARGET" == "workspace" ]]; then
    tar -C "$SCRIPT_DIR" --exclude=./.git --exclude=./output -cf - . | tar -C "$dest" -xf -
  else
    local repo
    repo="$(jq -er --arg name "$TARGET" \
      '.[] | select(.name == $name) | .repo | split("/") | last' "$SCRIPT_DIR/templates.json")"
    # A .git here would come from a local clone of the downstream repository.
    tar -C "$SCRIPT_DIR/output/$repo" --exclude=./.git -cf - . | tar -C "$dest" -xf -
  fi
}

start_container() {
  local dest="$WORK_DIR/$TARGET" result status=0 id
  local args=(--docker-path "$DOCKER_PATH" --workspace-folder "$dest")
  # Where a lockfile is committed, it must match devcontainer.json.
  [[ ! -f "$dest/.devcontainer/devcontainer-lock.json" ]] || args+=(--frozen-lockfile)

  result="$(devcontainer up "${args[@]}" </dev/null)" || status=$?
  # A failed post-create still leaves a container behind to clean up.
  id="$(jq -r '.containerId // empty' <<< "$result" 2>/dev/null || true)"
  [[ -z "$id" ]] || CONTAINER_IDS+=("$id")
  if [[ "$status" -ne 0 ]]; then
    echo "$result"
    fail "devcontainer up failed (image build or post-create)"
    return 1
  fi
}

# The SDK in use must be the one the Dockerfile copies in. `dotnet --version`
# itself fails when that SDK cannot satisfy the global.json pin.
check_sdk() {
  local expected actual
  expected="$(sed -nE 's|^FROM [^ ]*/dotnet/sdk:([0-9]+\.[0-9]+\.[0-9]+).*|\1|p' "$WORK_DIR/$TARGET/.devcontainer/Dockerfile")"
  if ! actual="$(in_container 'dotnet --version')"; then
    fail "SDK $expected does not satisfy global.json"
    return
  fi
  echo "SDK: expected $expected, resolved $actual"
  if [[ -z "$expected" || "$actual" != "$expected" ]]; then
    fail "SDK $actual does not match $expected in the Dockerfile"
  fi
}

# Print "name version" for each tool pinned in the .devcontainer/ manifests.
pinned_tools() {
  local dir="$WORK_DIR/$TARGET/.devcontainer"
  jq -er '.tools | to_entries[] | "\(.key) \(.value.version)"' "$dir/.config/dotnet-tools.json" || return
  [[ ! -f "$dir/package.json" ]] \
    || jq -er '.dependencies | to_entries[] | "\(.key) \(.value)"' "$dir/package.json"
}

# The installed tools must be the versions the manifests pin.
check_tools() {
  local pinned installed missing
  if ! pinned="$(pinned_tools)"; then
    fail "could not read the pinned tool versions"
    return
  fi
  if ! installed="$(in_container '
    set -eo pipefail
    dotnet tool list -g | awk "NR > 2 { print \$1, \$2 }"
    npm list -g --depth=0 --json | jq -r ".dependencies // {} | to_entries[] | \"\(.key) \(.value.version)\""')"; then
    echo "$installed"
    fail "could not list the installed tools"
    return
  fi
  echo "Pinned tools:"
  echo "$pinned"
  missing="$(comm -23 <(sort <<< "$pinned") <(sort <<< "$installed"))"
  if [[ -n "$missing" ]]; then
    echo "Installed tools:"
    echo "$installed"
    fail "pinned tools not installed at that version: $(paste -sd ';' <<< "$missing")"
  fi
}

# The Claude Code dev container feature must have installed a working CLI.
check_claude() {
  local version
  if ! version="$(in_container 'claude --version')"; then
    fail "claude --version does not run"
    return
  fi
  echo "Claude Code: $version"
}

# The workflow skills use the sub-issue and blocking flags of gh 2.94 or later.
check_gh() {
  local version
  if ! version="$(in_container 'gh --version' | sed -nE 's/^gh version ([0-9]+\.[0-9]+).*/\1/p')" || [[ -z "$version" ]]; then
    fail "gh --version does not run"
    return
  fi
  echo "GitHub CLI: $version"
  if [[ "$(printf '%s\n' 2.94 "$version" | sort -V | head -1)" != 2.94 ]]; then
    fail "gh $version is older than 2.94"
  fi
}

# post-create.sh must have installed every plugin in enabledPlugins.
check_plugins() {
  local settings="$WORK_DIR/$TARGET/.claude/settings.json" list plugin
  if ! list="$(in_container 'claude plugin list')"; then
    fail "claude plugin list does not run"
    return
  fi
  echo "$list"
  while IFS= read -r plugin; do
    grep -qF "${plugin%@*}" <<< "$list" || fail "plugin $plugin is not installed"
  done < <(jq -r '.enabledPlugins // {} | to_entries[] | select(.value == true) | .key' "$settings")
}

check_sdk_updates() {
  local report
  if ! report="$(in_container 'dotnet sdk check')"; then
    warn "dotnet sdk check did not run"
    return
  fi
  echo "$report"
  if grep -qiE 'is available|out of support' <<< "$report"; then
    warn "dotnet sdk check reports a newer or unsupported version"
  fi
}

# Print "id version detail" for each package in a `dotnet list package` report.
packages_where() {
  jq -r "[.projects[].frameworks[]? | (.topLevelPackages // []) + (.transitivePackages // []) | .[]]
    | unique_by(.id, .resolvedVersion) | .[] | $1"
}

# Create a throwaway project in the template root, so that it picks up the
# template's own props, package versions and analyzer rules.
check_project() {
  local template="$1" project="verify/$1" report findings
  echo "--- dotnet new $template ---"

  # `dotnet new` writes package versions into the project, which Central Package
  # Management rejects. VersionOverride keeps the versions the SDK chose.
  # The sample weather data uses Random, which breaks CA5394. That is a security
  # rule, so only these throwaway projects allow it, not the templates.
  if ! in_container '
    set -e
    dotnet new "$1" --name Verify --output "$2" --no-restore
    sed -i -E "/<PackageReference /s/ Version=/ VersionOverride=/" "$2"/*.csproj
    sed -i "s|</Project>|<PropertyGroup><WarningsNotAsErrors>\$(WarningsNotAsErrors);CA5394</WarningsNotAsErrors></PropertyGroup></Project>|" "$2"/*.csproj
    dotnet build "$2" --nologo' "$template" "$project"; then
    fail "dotnet new $template does not build"
    return
  fi

  # Exits 0 even when it finds vulnerable packages, so read the report.
  if ! report="$(in_container 'dotnet list "$1" package --vulnerable --include-transitive --format json' "$project")" \
    || ! findings="$(packages_where 'select(.vulnerabilities) | "\(.id) \(.resolvedVersion) \([.vulnerabilities[] | "\(.severity) \(.advisoryurl)"] | join(", "))"' <<< "$report")"; then
    echo "${report:-}"
    fail "$template: vulnerable package check did not run"
  elif [[ -n "$findings" ]]; then
    echo "$findings"
    fail "$template: vulnerable packages found"
  else
    echo "Vulnerable packages: none"
  fi

  if ! report="$(in_container 'dotnet list "$1" package --outdated --format json' "$project")" \
    || ! findings="$(packages_where 'select(.latestVersion) | "\(.id) \(.resolvedVersion) -> \(.latestVersion)"' <<< "$report")"; then
    warn "$template: outdated package check did not run"
  elif [[ -n "$findings" ]]; then
    echo "$findings"
    warn "$template: outdated packages: $(paste -sd ';' <<< "$findings")"
  fi
}

# Create a throwaway app with the command that the electron-dotnet skill gives,
# build it, and wait for its window on the virtual display. It runs from
# verify/, because the create command does not make parent folders.
check_electron_app() {
  echo "--- npm create @quick-start/electron ---"
  if ! in_container '
    set -e
    mkdir -p verify && cd verify
    npm create --yes @quick-start/electron@latest desktop -- --template react-ts --skip
    cd desktop
    npm install --no-audit --no-fund
    npm run build'; then
    fail "the throwaway Electron app does not build"
    return
  fi

  # The container runtime blocks the namespaces that Chromium's sandbox needs.
  if ! in_container '
    set -e
    cd verify/desktop
    cat > check-window.cjs <<"JS"
const { app } = require("electron")
app.on("browser-window-created", (_, window) => {
  window.webContents.once("did-finish-load", () => {
    console.log("Window opened: " + window.getTitle())
    app.exit(0)
  })
})
JS
    ELECTRON_DISABLE_SANDBOX=1 timeout --kill-after=10 60 xvfb-run -a npx electron -r ./check-window.cjs .'; then
    fail "the throwaway Electron app does not open a window"
  fi
}

verify_target() {
  echo ""
  echo "=== Verifying $TARGET ==="
  prepare_target
  start_container || return 0
  # The Universal container has no .NET, and no tool manifests.
  if [[ "$TARGET" != "universal" ]]; then
    check_sdk
    check_sdk_updates
  fi
  # The workspace container has no tool manifests.
  [[ "$TARGET" == "workspace" || "$TARGET" == "universal" ]] || check_tools
  check_claude
  check_gh
  [[ "$TARGET" == "workspace" ]] || check_plugins
  case "$TARGET" in
    workspace) in_container 'bash validate.sh' || fail "validate.sh fails in the container" ;;
    minimalapi) check_project webapi; check_project console ;;
    blazor) check_project blazor ;;
    desktop) check_project console; check_electron_app ;;
  esac
}

bash "$SCRIPT_DIR/compose.sh"

for TARGET in "${TARGETS[@]}"; do
  verify_target
done

echo ""
if [[ "${#FAILURES[@]}" -gt 0 ]]; then
  echo "Dev container verification FAILED:"
  printf '  %s\n' "${FAILURES[@]}"
  exit 1
fi
echo "Dev container verification: OK (${TARGETS[*]})"
