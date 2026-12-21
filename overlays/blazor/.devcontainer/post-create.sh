#!/usr/bin/env bash
set -euo pipefail

echo "==> Dev container setup starting (Blazor)..."

# Shared setup (common across all templates)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/post-create-shared.sh"

# ── Blazor-specific pinned versions (read from package.json) ─────────
PACKAGE_JSON="$SCRIPT_DIR/package.json"
PLAYWRIGHT_CLI_VERSION="$(jq -er '.dependencies["@playwright/cli"]' "$PACKAGE_JSON")"
PLAYWRIGHT_VERSION="$(jq -er '.dependencies.playwright' "$PACKAGE_JSON")"

# ── Playwright (Blazor-specific) ─────────────────────────────────────
echo "--> Installing Playwright ${PLAYWRIGHT_VERSION} and CLI ${PLAYWRIGHT_CLI_VERSION}"
npm install -g \
  "@playwright/cli@${PLAYWRIGHT_CLI_VERSION}" \
  "playwright@${PLAYWRIGHT_VERSION}"
# Writes the Playwright CLI skill into .claude/skills/ in the project
playwright-cli install --skills

echo "--> Installing Playwright browser binaries (this may take 5-10 minutes)"
playwright install --with-deps

echo "==> Dev container setup complete."
echo ""
echo "Next steps:"
echo "  - Run 'claude' and sign in (the sign-in survives rebuilds)"
echo "  - Approve the project MCP servers (Microsoft Learn, NuGet) when Claude Code asks"
echo "  - Run /setup in Claude Code to configure the project"
echo "  - Playwright browser binaries installed and ready"
