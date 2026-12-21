# TheSereyn.Templates

Composition workspace for .NET project templates. Composes shared base files + per-template overlays into GitHub template repositories ready for AI-assisted development.

## Downstream Templates

| Template | Description | Repo |
|----------|-------------|------|
| **TheSereyn.Templates.MinimalApi** | Back-end only: Minimal API + Worker + shared contracts | [TheSereyn/TheSereyn.Templates.MinimalApi](https://github.com/TheSereyn/TheSereyn.Templates.MinimalApi) |
| **TheSereyn.Templates.Blazor** | Full-stack: extends MinimalApi with Blazor skills and multi-frontend patterns | [TheSereyn/TheSereyn.Templates.Blazor](https://github.com/TheSereyn/TheSereyn.Templates.Blazor) |
| **TheSereyn.Templates.CLI** | Command-line tools: System.CommandLine + Spectre.Console | [TheSereyn/TheSereyn.Templates.CLI](https://github.com/TheSereyn/TheSereyn.Templates.CLI) |

## What's Included in Each Template

- **DevContainer** — .NET 11, Node 26, Claude Code, GitHub CLI, Azure CLI
- **MCP Servers** — Microsoft Learn, NuGet (`.mcp.json`)
- **Agent instructions** — `AGENTS.md`, with a per-template section
- **Claude Code skills** (`.claude/skills/`) — `/setup`, requirements gathering, slice planning, TDD, TUnit testing, code analyzers, a release gate, security review and compliance, and per-template skills (HTTP API, Blazor, CSS, CLI)
- **Code Quality** — Roslyn Analyzers, .editorconfig, nullable reference types

## Workspace Structure

```
TheSereyn.Templates/
├── base/           # Shared files for ALL templates
├── overlays/       # Per-template additions and overrides
│   ├── minimalapi/
│   ├── blazor/
│   └── cli/
├── templates.json  # Template list and downstream repos
├── compose.sh      # Merges base + overlay → output/<template>/
├── validate.sh     # Composes and checks every template
├── verify-devcontainers.sh  # Builds and checks the dev containers
└── output/         # .gitignored — composed template repos (build artifacts)
```

### Overlay Semantics

- **Same path as base** — file **replaces** the base version
- **New path** — file is **added**
- **`*.append.md`** — content is **appended** to the matching base file (for example `overlays/cli/AGENTS.append.md`)

## Branching and Publishing

```
dev → PR → main → tag (v*) → compose-and-publish workflow
```

1. Work on `dev` branch
2. Open PR to `main`, review, merge
3. Tag `main` with a version (e.g. `v1.0.0`)
4. Tag push triggers GitHub Actions workflow that composes templates and pushes to downstream repos

## Local Development

```bash
# Compose all templates locally
./compose.sh

# Inspect output
ls output/TheSereyn.Templates.MinimalApi/
ls output/TheSereyn.Templates.Blazor/
ls output/TheSereyn.Templates.CLI/

# Validate the composed templates
bash validate.sh
```

### Workspace Dev Container

Open the repository in VS Code with the Dev Containers extension. The container has the .NET 11 SDK, Node 26 and the GitHub CLI. `.devcontainer/Dockerfile` copies the SDK from the official .NET SDK image into the dev container image, and pins both by digest.

After changing the features in `.devcontainer/devcontainer.json`, regenerate the lockfile with `devcontainer upgrade --workspace-folder .` and commit it. Verification fails when the lockfile is out of date.

### Verifying the Dev Containers

`verify-devcontainers.sh` starts the workspace, MinimalApi and Blazor dev containers, then checks inside the template containers that the installed tools match their manifests, builds throwaway `dotnet new` projects and checks their packages for known vulnerabilities. Pull requests that touch the dev containers or templates run the same script.

Run it on the container host, not inside the dev container. It needs `jq`, Docker or Podman, and the Dev Container CLI (Node 22.12 or later):

```bash
npm install -g @devcontainers/cli@0.93.0

bash verify-devcontainers.sh                        # every target, on Docker
bash verify-devcontainers.sh --docker-path podman   # on Podman
bash verify-devcontainers.sh --only minimalapi      # one target
```

## License

[MIT](LICENSE)
