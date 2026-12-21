# {{PROJECT_NAME}}

{{DESCRIPTION}}

**Template: TheSereyn.Templates.Blazor.** Full-stack .NET with Minimal APIs, Blazor UI, Worker Services and shared contracts.

> **This README comes from the template.** Running `/setup` in Claude Code rewrites it as your project's own README.

## Getting started

1. Click **Use this template** on GitHub, clone your new repository and open it in VS Code with the Dev Containers extension (Docker or Podman).
2. **Reopen in Container.** The container installs the .NET SDK, Claude Code, the GitHub CLI, the MCP tools, Playwright with its browsers, and Matt Pocock's skills plugin.
3. In the container terminal, run `claude` and sign in, then run `gh auth login` if the GitHub CLI is not signed in.
4. In Claude Code, run **`/setup`**. It names the project, asks which licence to use (there is no default), records the stack and compliance frameworks, rewrites this README and checks the environment. Until it has run, Claude Code reminds you at the start of each session.

### Manual setup (without Claude Code)

1. Replace the placeholder tokens in every file: `{{PROJECT_NAME}}`, `{{NAMESPACE}}` (root namespace, for example `Acme.Orders`) and `{{DESCRIPTION}}`.
2. Add a `LICENSE` file. The template ships none, so nothing is licensed until you choose.
3. Create the solution: `dotnet new sln -n <ProjectName>`.
4. Rename `.github/dependabot.yml.template` to `.github/dependabot.yml`.
5. Read `AGENTS.md` and `CODING_STANDARDS.md` for the approach and standards.

## What's included

.NET 11 with analyzers and TUnit, `AGENTS.md` and `CODING_STANDARDS.md`, Claude Code skills in `.claude/skills/` (setup, release gate, security review, compliance, HTTP API, web security, Blazor architecture and CSS design system), Matt Pocock's skills for the workflow, and the Microsoft Learn and NuGet MCP servers.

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
