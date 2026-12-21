#!/usr/bin/env bash
# post-create-shared.sh — Common dev container setup logic
# Sourced by post-create.sh in both base and overlay templates.
# Idempotent: safe to re-run on container rebuild.
set -euo pipefail

# ── Pinned versions ───────────────────────────────────────────────────
# Tool versions live in manifests next to this script, where Dependabot can
# read them. Only the microsoftdocs/mcp commit is updated here by hand.
DEVCONTAINER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NUGET_MCP_VERSION="$(jq -er '.tools["nuget.mcp.server"].version' "$DEVCONTAINER_DIR/.config/dotnet-tools.json")"
MSDOCS_COMMIT="933e0c5044b938cbeb23709e1cb125c8d93395c0"
# ──────────────────────────────────────────────────────────────────────

BASHRC_MARKER="# TheSereyn devcontainer managed block"
COPILOT_DIR="/home/vscode/.copilot"

echo "--> Verifying tool versions"
dotnet --info
node --version
gh --version
az --version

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

# ── Microsoft Docs MCP skills (pinned to commit SHA) ─────────────────
echo "--> Installing microsoftdocs/mcp skills (pinned ${MSDOCS_COMMIT:0:12})"
MSDOCS_RAW="https://raw.githubusercontent.com/microsoftdocs/mcp/${MSDOCS_COMMIT}"
SKILLS_DIR="$COPILOT_DIR/skills"
for skill in microsoft-docs microsoft-code-reference microsoft-skill-creator; do
  mkdir -p "$SKILLS_DIR/$skill"
  if ! curl -sfL "$MSDOCS_RAW/skills/$skill/SKILL.md" -o "$SKILLS_DIR/$skill/SKILL.md"; then
    echo "Error: failed to download $skill skill from microsoftdocs/mcp@${MSDOCS_COMMIT:0:12}" >&2
    exit 1
  fi
done
mkdir -p "$SKILLS_DIR/microsoft-skill-creator/references"
if ! curl -sfL "$MSDOCS_RAW/skills/microsoft-skill-creator/references/skill-templates.md" \
  -o "$SKILLS_DIR/microsoft-skill-creator/references/skill-templates.md"; then
  echo "Error: failed to download skill-templates.md from microsoftdocs/mcp@${MSDOCS_COMMIT:0:12}" >&2
  exit 1
fi

# ── User-level Copilot MCP config ────────────────────────────────────
echo "--> Seeding user-level Copilot MCP config"
COPILOT_MCP="$COPILOT_DIR/mcp.json"
if [ ! -f "$COPILOT_MCP" ]; then
  mkdir -p "$COPILOT_DIR"
  cat > "$COPILOT_MCP" << 'MCP_EOF'
{
  "mcpServers": {
    "microsoft-learn": {
      "type": "http",
      "url": "https://learn.microsoft.com/api/mcp"
    }
  }
}
MCP_EOF
fi
