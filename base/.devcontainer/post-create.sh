#!/usr/bin/env bash
set -euo pipefail

echo "==> Dev container setup starting..."

# Shared setup (common across all templates)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/post-create-shared.sh"

echo "==> Dev container setup complete."
echo ""
echo "Next steps:"
echo "  - Run 'claude' and sign in (the sign-in survives rebuilds)"
echo "  - Approve the project MCP servers (Microsoft Learn, NuGet) when Claude Code asks"
echo "  - Run /setup in Claude Code to configure the project"
