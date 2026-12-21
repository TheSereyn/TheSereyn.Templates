# {{PROJECT_NAME}}

{{DESCRIPTION}}

> **Note:** This README is a starting point provided by the project template. Running `@workspace /project-setup` in Copilot Chat will collect your project details and rewrite this file as your project's own README. A manual setup section is provided below for environments where Copilot is unavailable.

## Getting Started

### Prerequisites

This project uses a **Dev Container** for a consistent development environment. You need:

- [Docker Desktop](https://www.docker.com/) or [Podman Desktop](https://podman.io/)
- [VS Code](https://code.visualstudio.com/) with the [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)

### First-Time Setup

1. Complete the **[pre-container setup](.github/prompts/pre-container-setup.prompt.md)** — install prerequisites on your local machine
2. Click **"Use this template"** on GitHub, clone your new repository, and open it in VS Code
3. When prompted, click **"Reopen in Container"** (or run `Dev Containers: Reopen in Container` from the command palette)
4. Once the container is ready, run the **environment check** then **project setup**:
   - Open Copilot Chat
   - Type: `@workspace /environment-check` — verify the environment is healthy
   - Type: `@workspace /project-setup` — configure your project identity, security baseline, license, and compliance
5. Rename `.github/dependabot.yml.template` to `.github/dependabot.yml` and commit it, so that Dependabot keeps your dependencies and dev container up to date

### Manual Setup (Without Copilot)

If GitHub Copilot is unavailable, the Dev Container still provides a complete .NET development environment. To set up the project manually:

1. Replace all placeholder tokens in project files:
   - `{{PROJECT_NAME}}` → your project name
   - `{{NAMESPACE}}` → your root namespace (e.g., `Acme.MyProject`)
   - `{{DESCRIPTION}}` → a one-line project description
   - In `LICENSE`: `{{YEAR}}` → current year, `{{AUTHOR}}` → author or organisation name
2. Create your solution and project files:
   ```bash
   dotnet new sln -n {{PROJECT_NAME}}
   ```
3. Configure StyleCop by reviewing `stylecop.json` and `.editorconfig`
4. Review `.copilot/skills/` for documented conventions and patterns
5. Rename `.github/dependabot.yml.template` to `.github/dependabot.yml` and commit it, so that Dependabot keeps your dependencies and dev container up to date

### What's Included

| Component | Description |
|-----------|-------------|
| **Dev Container** | .NET 11, Node 26, GitHub CLI, Azure CLI |
| **MCP Servers** | Microsoft Learn, GitHub |
| **Container Runtime Setup** | Optional Docker/Podman detection and container-in-container guidance |
| **Skills** | TUnit testing, project conventions, security (modular skill tree), code analyzers |
| **Prompts** | Environment check, project setup, compliance setup, pre-container setup, requirements interview, security and compliance review |
| **Code Quality** | StyleCop Analyzers, Roslyn Analyzers, .editorconfig, nullable reference types |

### Development Workflow

Use the `requirements-gathering` skill to capture requirements, then implement in small vertical slices.

For early-stage discovery, run `/requirements-interview` first (optional).

```bash
# Build the solution
dotnet build

# Run tests
dotnet test
```

## License

License is configured during first-time setup.
