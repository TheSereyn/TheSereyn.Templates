#!/usr/bin/env bash
set -euo pipefail

echo "==> Dev container setup starting (Blazor)..."

# Shared setup (common across all templates)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/post-create-shared.sh"

# ── Blazor-specific pinned versions (read from package.json) ─────────
PACKAGE_JSON="$SCRIPT_DIR/package.json"
PLAYWRIGHT_CLI_VERSION="$(jq -er '.dependencies["@playwright/cli"]' "$PACKAGE_JSON")"
PLAYWRIGHT_MCP_VERSION="$(jq -er '.dependencies["@playwright/mcp"]' "$PACKAGE_JSON")"
PLAYWRIGHT_VERSION="$(jq -er '.dependencies.playwright' "$PACKAGE_JSON")"

# ── Playwright (Blazor-specific) ─────────────────────────────────────
echo "--> Adding Playwright MCP to user-level Copilot config"
python3 - "$PLAYWRIGHT_MCP_VERSION" << 'PYEOF'
import json, sys
path = "/home/vscode/.copilot/mcp.json"
version = sys.argv[1]
try:
    with open(path) as f:
        config = json.load(f)
    config.setdefault("mcpServers", {})["playwright"] = {
        "command": "npx",
        "args": ["-y", f"@playwright/mcp@{version}"]
    }
    with open(path, "w") as f:
        json.dump(config, f, indent=2)
    print(f"Playwright MCP @{version} added to user-level config")
except Exception as e:
    print(f"Error: could not update mcp.json: {e}", file=sys.stderr)
    sys.exit(1)
PYEOF

echo "--> Installing Playwright ${PLAYWRIGHT_VERSION}, CLI ${PLAYWRIGHT_CLI_VERSION} and MCP ${PLAYWRIGHT_MCP_VERSION}"
npm install -g \
  "@playwright/cli@${PLAYWRIGHT_CLI_VERSION}" \
  "@playwright/mcp@${PLAYWRIGHT_MCP_VERSION}" \
  "playwright@${PLAYWRIGHT_VERSION}"
playwright-cli install --skills

echo "--> Installing Playwright browser binaries (this may take 5-10 minutes)"
npx -y "@playwright/mcp@${PLAYWRIGHT_MCP_VERSION}" --help &>/dev/null || true
playwright install --with-deps

echo "==> Dev container setup complete."
echo ""
echo "Next steps:"
echo "  - Run the environment check in Copilot Chat: @workspace /environment-check"
echo "  - Then run project setup: @workspace /project-setup"
echo "  - Playwright browser binaries installed and ready"
