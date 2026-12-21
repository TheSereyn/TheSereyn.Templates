# {{PROJECT_NAME}}

{{DESCRIPTION}}

**Template: TheSereyn.Templates.Blazor.** Full-stack .NET with Minimal APIs, Blazor UI, Worker Services and shared contracts.

> **This README comes from the template.** Running `/setup` in Claude Code rewrites it as your project's own README.

## Getting Started

### Prerequisites

- [Docker Desktop](https://www.docker.com/) or [Podman Desktop](https://podman.io/)
- [VS Code](https://code.visualstudio.com/) with the [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)
- A Claude account for [Claude Code](https://code.claude.com/docs)

### First-Time Setup

1. Click **"Use this template"** on GitHub, clone your new repository and open it in VS Code.
2. When prompted, click **"Reopen in Container"**. The container installs the .NET SDK, Claude Code, the GitHub CLI and the MCP tools, plus Playwright and its browsers.
3. In the container terminal, run `claude` and sign in. The sign-in is kept in a volume, so it survives container rebuilds.
4. Approve the project's MCP servers (Microsoft Learn and NuGet) when Claude Code asks.
5. Run `gh auth login` if the GitHub CLI is not signed in yet.
6. In Claude Code, run **`/setup`**. It asks for the project name, namespace, description, author and licence; fills them in; rewrites this README; turns on Dependabot; records your stack and compliance frameworks in `AGENTS.md`; checks the environment; and can plan your first slice.

Until `/setup` has run, Claude Code reminds you about it at the start of each session.

### Manual Setup (without Claude Code)

The dev container is a complete .NET environment without Claude Code. To set the project up by hand:

1. Replace the placeholder tokens in every file: `{{PROJECT_NAME}}` (project name), `{{NAMESPACE}}` (root namespace, for example `Acme.Orders`), `{{DESCRIPTION}}` (one line), and in `LICENSE` `{{YEAR}}` and `{{AUTHOR}}`.
2. Create the solution: `dotnet new sln -n <ProjectName>`.
3. Rename `.github/dependabot.yml.template` to `.github/dependabot.yml` and commit it, so Dependabot keeps your packages and dev container up to date.
4. Read `AGENTS.md` for the development approach and standards, and `.claude/skills/` for the detailed guidance.

## What's Included

| Component | Description |
|-----------|-------------|
| **Dev Container** | .NET 11, Node 26, Claude Code, GitHub CLI, Azure CLI, Playwright CLI |
| **Agent instructions** | `AGENTS.md`: vertical slices, TDD, SOLID, loose Clean Architecture, code quality, security and ask-first rules |
| **Workflow** | [Matt Pocock's skills](https://github.com/mattpocock/skills) plugin, installed by the dev container: grill-with-docs, to-spec, to-tickets, implement, TDD, code review |
| **Skills** (`.claude/skills/`) | `/setup`, TUnit, code analyzers, release gate, security review (modular), compliance (GDPR, HIPAA, ISO 27001, PCI DSS, SOC 2), HTTP API, Blazor architecture, CSS design system, web and Blazor security |
| **MCP Servers** (`.mcp.json`) | Microsoft Learn, NuGet |
| **Code Quality** | Roslyn analyzers (`latest-all`), `.editorconfig` style and naming rules, nullable reference types, warnings as errors |
| **Testing** | TUnit on Microsoft Testing Platform |
| **Dependencies** | Central package management, Dependabot configuration |
| **Browser Automation** | [Playwright CLI](https://playwright.dev/docs/getting-started-cli) with its Claude Code skill, for checking UI changes in a real browser |

Optional: install the [Microsoft Docs plugin](https://github.com/microsoftdocs/mcp) for Claude Code for extra .NET and Azure documentation skills.

## Development

```bash
dotnet build    # warnings are errors
dotnet test     # TUnit on Microsoft Testing Platform
dotnet run --project src/<Project>.Api
dotnet run --project src/<Project>.Web
```

Work in vertical slices: shape the idea with `/grill-with-docs`, turn it into a spec and tickets with `/to-spec` and `/to-tickets`, then build each ticket test-first with `/implement`. See How we work in `AGENTS.md`.

## Architecture

Loose Clean Architecture, sized to the project (see `AGENTS.md`). A typical layout once the project has substance:

```
src/
├── <Project>.Api/          # Minimal API endpoints (REPR), composition root
├── <Project>.Web/          # Blazor Web App; render mode chosen per feature
├── <Project>.Components/   # Razor Class Library for reusable UI
├── <Project>.Orders/       # A feature: business rules and use cases, no infrastructure
├── <Project>.Persistence/  # Database access behind interfaces the features own
└── <Project>.Contracts/    # Records shared by the API and WebAssembly clients
tests/
```

The render mode (static SSR, Server, WebAssembly or Auto) is decided per feature (the `blazor-architecture` skill). Styles use design tokens, CUBE CSS and CSS isolation (the `css-design-system` skill).

## License

The licence is chosen when you run `/setup`. Until then, `LICENSE` holds the MIT licence with placeholders.
