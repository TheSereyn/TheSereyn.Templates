#!/usr/bin/env bash
# post-create.sh — dev container setup, run once after the container is created.
# Runs the shared steps, then each script in post-create.d/ in name order, which
# the template's layers contribute (for example the .NET tools or Playwright).
# Idempotent: safe to re-run on container rebuild.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASHRC_MARKER="# TheSereyn devcontainer managed block"

echo "==> Dev container setup starting..."

echo "--> Verifying tool versions"
node --version
gh --version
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

# ── Steps from the template's layers ──────────────────────────────────
for step in "$SCRIPT_DIR"/post-create.d/*.sh; do
  [[ -e "$step" ]] || continue
  echo "--> $(basename "$step")"
  bash "$step"
done

echo "==> Dev container setup complete."
echo ""
echo "Next steps:"
echo "  - Run 'claude' and sign in (the sign-in survives rebuilds)"
echo "  - Approve the project MCP servers when Claude Code asks, if it has any"
echo "  - Run /setup in Claude Code to configure the project"
