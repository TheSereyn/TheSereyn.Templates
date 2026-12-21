#!/usr/bin/env bash
# post-create-shared.sh — Common dev container setup logic
# Sourced by post-create.sh in both base and overlay templates.
# Idempotent: safe to re-run on container rebuild.
set -euo pipefail

# ── Pinned versions ───────────────────────────────────────────────────
# Tool versions live in manifests next to this script, where Dependabot can
# read them.
DEVCONTAINER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NUGET_MCP_VERSION="$(jq -er '.tools["nuget.mcp.server"].version' "$DEVCONTAINER_DIR/.config/dotnet-tools.json")"
# ──────────────────────────────────────────────────────────────────────

BASHRC_MARKER="# TheSereyn devcontainer managed block"

echo "--> Verifying tool versions"
dotnet --info
node --version
gh --version
az --version
claude --version

# ── Shell integration (idempotent via marker) ─────────────────────────
echo "--> Configuring shell integration"
if ! grep -qF "$BASHRC_MARKER" /home/vscode/.bashrc 2>/dev/null; then
  cat >> /home/vscode/.bashrc << 'BASHRC'
# TheSereyn devcontainer managed block
# Ensure ~/.local/bin is on PATH (user-installed tools)
export PATH="$HOME/.local/bin:$PATH"
# End TheSereyn managed block
BASHRC
  echo "  .bashrc: managed block added"
else
  echo "  .bashrc: managed block already present, skipping"
fi

# ── NuGet MCP server ─────────────────────────────────────────────────
echo "--> Installing NuGet MCP server (pinned v${NUGET_MCP_VERSION})"
# Installs the tool when it is missing, and otherwise moves it to the pinned version
dotnet tool update -g nuget.mcp.server --version "$NUGET_MCP_VERSION" --allow-downgrade
