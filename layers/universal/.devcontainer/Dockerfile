# A small Ubuntu base. Languages come from dev container features, which /setup
# chooses, or from a stack layer that replaces this Dockerfile.
FROM mcr.microsoft.com/devcontainers/base:noble@sha256:88171bb581e19bbb45db77a16a3a5475e2f9ddce025b044c2e5a69a6a1e24fa1
# The Claude Code config volume mounts here. Creating the folder first gives the
# new volume vscode's ownership instead of root's.
RUN mkdir -p /home/vscode/.claude && chown vscode:vscode /home/vscode/.claude
