# TheSereyn.Templates

Composition workspace for project templates: a language-neutral Universal template and four .NET templates. Composes ordered layers of shared files into GitHub template repositories ready for AI-assisted development.

## Downstream Templates

| Template | Description | Repo |
|----------|-------------|------|
| **TheSereyn.Templates.MinimalApi** | Back-end only: Minimal API + Worker + shared contracts | [TheSereyn/TheSereyn.Templates.MinimalApi](https://github.com/TheSereyn/TheSereyn.Templates.MinimalApi) |
| **TheSereyn.Templates.Blazor** | Full-stack: extends MinimalApi with Blazor skills and multi-frontend patterns | [TheSereyn/TheSereyn.Templates.Blazor](https://github.com/TheSereyn/TheSereyn.Templates.Blazor) |
| **TheSereyn.Templates.CLI** | Command-line tools: System.CommandLine + Spectre.Console | [TheSereyn/TheSereyn.Templates.CLI](https://github.com/TheSereyn/TheSereyn.Templates.CLI) |
| **TheSereyn.Templates.Desktop** | Windows and Linux desktop apps: Electron + React interface, business logic in .NET | [TheSereyn/TheSereyn.Templates.Desktop](https://github.com/TheSereyn/TheSereyn.Templates.Desktop) |
| **TheSereyn.Templates.Universal** | Any stack: a small base-image dev container, and `/setup` adds your languages | [TheSereyn/TheSereyn.Templates.Universal](https://github.com/TheSereyn/TheSereyn.Templates.Universal) |

## What's Included

Every template:

- **Dev container** — Node 26, Claude Code and the GitHub CLI on a digest-pinned image
- **Agent instructions** — `AGENTS.md` and `CODING_STANDARDS.md`, with a section per layer
- **Workflow** — [Matt Pocock's skills](https://github.com/mattpocock/skills) plugin (`mattpocock-skills` from Anthropic's official marketplace), installed at project scope by the dev container, with pre-filled `docs/agents/` files
- **Claude Code skills** (`.claude/skills/`) — `/setup`, a release gate, a language-neutral security review and compliance (GDPR, HIPAA, ISO 27001, PCI DSS, SOC 2)
- **No licence** — `/setup` asks which one to use

The .NET templates add:

- **.NET 11 SDK** in the dev container
- **MCP servers** — Microsoft Learn, NuGet (`.mcp.json`)
- **Code quality** — Roslyn analyzers, `.editorconfig`, nullable reference types, TUnit
- **Skills** — TUnit, code analyzers, the .NET security skills, and per-template skills (HTTP API and web security, Blazor and CSS, CLI, desktop)

## Workspace Structure

```
TheSereyn.Templates/
├── layers/         # One folder per layer; each template stacks several
│   ├── universal/  # Language-neutral: AGENTS.md, CODING_STANDARDS.md, dev container
│   ├── dotnet/     # .NET: SDK Dockerfile, build files, .NET skills
│   ├── web/        # Web API section and web skills: MinimalApi and Blazor
│   ├── ui/         # Browser tooling (Playwright) and CSS guidance: Blazor and Desktop
│   ├── minimalapi/
│   ├── blazor/
│   ├── desktop/
│   └── cli/        # Leaf layers: one per .NET template (Universal is universal alone)
├── templates.json  # Templates, their layers and downstream repos
├── compose.sh      # Applies each template's layers → output/<template>/
├── validate.sh     # Composes and checks every template
├── tests/          # Tests for compose.sh and validate.sh
├── scripts/        # compare-output.sh: output changes against another ref
├── verify-devcontainers.sh  # Builds and checks the dev containers
└── output/         # .gitignored — composed template repos (build artifacts)
```

### Layer Rules

Each template lists its layers in `templates.json`, applied left to right:

- **New path** — file is **added**
- **Same path as a lower layer** — file **replaces** the lower version
- **`NAME.append.md`** — content is **appended** to `NAME.md`, stacking across layers (for example `layers/cli/AGENTS.append.md`)
- **`NAME.merge.json`** — **deep-merged** into `NAME.json` with jq (for example `layers/blazor/.devcontainer/devcontainer.merge.json`)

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
ls output/TheSereyn.Templates.Desktop/
ls output/TheSereyn.Templates.Universal/

# Validate the composed templates
bash validate.sh
```

### Workspace Dev Container

Open the repository in VS Code with the Dev Containers extension. The container has the .NET 11 SDK, Node 26 and the GitHub CLI. `.devcontainer/Dockerfile` copies the SDK from the official .NET SDK image into the dev container image, and pins both by digest.

After changing the features in `.devcontainer/devcontainer.json`, regenerate the lockfile with `devcontainer upgrade --workspace-folder .` and commit it. Verification fails when the lockfile is out of date.

### Verifying the Dev Containers

`verify-devcontainers.sh` starts the workspace, MinimalApi, Blazor, Desktop and Universal dev containers, then checks inside the template containers that the installed tools match their manifests, builds throwaway `dotnet new` projects and checks their packages for known vulnerabilities. Pull requests that touch the dev containers or templates run the same script.

Run it on the container host, not inside the dev container. It needs `jq`, Docker or Podman, and the Dev Container CLI (Node 22.12 or later):

```bash
npm install -g @devcontainers/cli@0.93.0

bash verify-devcontainers.sh                        # every target, on Docker
bash verify-devcontainers.sh --docker-path podman   # on Podman
bash verify-devcontainers.sh --only minimalapi      # one target
```

## License

[MIT](LICENSE)
