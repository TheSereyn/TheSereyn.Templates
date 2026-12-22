# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.6.1] - 2026-12-22

### Added
- **TheSereyn.Templates.Desktop**, a new template for Windows and Linux desktop apps with an Electron, React and TypeScript interface and business logic in .NET. It stacks `universal`, `dotnet`, `ui` and a new `desktop` layer, which adds agent guidance and coding standards for both halves, npm permissions and a `/setup` step for the app ID, target platforms and package formats. It ships no Electron or .NET projects and pins no Electron version. `verify-devcontainers.sh` has a `desktop` target
- **`electron-dotnet` skill** in the Desktop template: creates the Electron and .NET projects with the current create commands, turns the renderer sandbox back on, and connects the halves with JSON-RPC over stdin and stdout. The `desktop` target of `verify-devcontainers.sh` creates a throwaway app the same way, builds it and opens its window
- **React rules for the `css-design-system` skill** in the Desktop template: CSS Modules, where styles live in the Electron app, a theme that follows the operating system with a user override, and what the content security policy allows
- **`electron-security` skill** in the Desktop template: the renderer, preload, IPC, .NET process, credential storage and release build, with locked-down window code and a review checklist in the `security-review-core` finding format. The Desktop template also adds the Electron sources to `security-sources`
- **`desktop-packaging` skill** in the Desktop template: bundles a self-contained .NET host with electron-builder, and builds a Windows installer, an AppImage and a Flatpak bundle with a small set of permissions. Covers Windows signing, updates and an example CI workflow that keeps signing secrets out of pull request builds

### Changed
- **A new `ui` layer holds the browser tooling** that templates with a web-based interface share: the pinned Playwright tools, their dev container step, the Dependabot template and the browser automation guidance. Blazor stacks it between `web` and `blazor`, and its projects get the same files as before
- **The `css-design-system` skill works for any UI framework.** The shared guidance moved to the `ui` layer, and the Blazor rules are now in `blazor.md` beside it

### Fixed
- **The .NET templates no longer ignore `build/` and `packages/` folders**, where Electron projects keep icons and npm workspaces keep packages. TypeScript and JavaScript files use two-space indentation

## [0.6.0] - 2026-12-21

### Breaking — Claude-first templates
The templates now target Claude Code instead of Squad and GitHub Copilot. Projects already created from a template are not affected.
- **Removed:** Squad (`.squad/`, agents and workflows), Spec Kit (Python, uv, `specify`), the Copilot instructions, prompts and MCP config, and StyleCop. Naming and spacing rules moved into `.editorconfig` as build warnings
- **Skills** live in `.claude/skills/`. Reworked for the new setup, plus new `release-gate`, `http-api` and `setup` skills
- **`AGENTS.md`** replaces `copilot-instructions.md`, with an `AGENTS.append.md` section from each layer
- **`.mcp.json`** configures the Microsoft Learn and NuGet MCP servers, and `.claude/settings.json` sets permissions and a first-run hook
- **Claude Code in the dev container**, with its config kept in a named volume
- **`/setup`** fills in the project name, profile and README on first run
- **The workspace itself** gets the same setup: Claude Code in its dev container, the repository rules in `AGENTS.md`, `.claude/settings.json` deny rules for pushing to `main`, tagging and running workflows, and the Microsoft Learn MCP server in `.mcp.json`

### Added
- **TheSereyn.Templates.Universal**, a new language-neutral template built from the universal layer alone: a small `devcontainers/base:noble` dev container, and a `/setup` step that adds dev container features for your languages (Python, Node, Go, Java, Rust, .NET) or switches to the full universal image. `verify-devcontainers.sh` has a `universal` target, and every target now fails on `gh` older than 2.94 or a plugin in `enabledPlugins` that did not install
- `verify-devcontainers.sh` — builds and starts the workspace and template dev containers, then checks the SDK, throwaway `dotnet new` builds and vulnerable packages inside them. Runs locally on Docker or Podman, and on pull requests that touch the dev containers or templates
- **Dependabot tracks every dev container, SDK and tool manifest** in this repository, including the template sources in `layers/`. The .NET images and `global.json` move in one pull request, and new .NET majors are ignored
- `.github/dependabot.yml.template` in every template — rename it to `dependabot.yml` in a new project to turn on weekly updates

### Changed
- **Templates are composed from ordered layers** — `base/` and `overlays/` became `layers/<name>/`, and each template lists its layers in `templates.json`. Appends now stack from layer to layer, and a new `NAME.merge.json` rule deep-merges JSON, which replaces Blazor's full copy of `devcontainer.json`. `validate.sh` fails on unapplied append or merge files and on merge files with no target, `tests/compose.test.sh` tests the rules, and `scripts/compare-output.sh` lists the output changes against another ref
- **A `web` layer shared by MinimalApi and Blazor** holds the Web API section of `AGENTS.md` and the `http-api`, `aspnetcore-api-security`, `browser-security-headers` and `dotnet-authn-authz` skills. The CLI template no longer ships the three web security skills
- **A `universal` layer under every template** holds the language-neutral `AGENTS.md`, a small `mcr.microsoft.com/devcontainers/base:noble` dev container, the compliance and `security-register` skills, the setup hook and the shared Claude Code settings. The .NET layer appends its own `AGENTS.md` section, replaces the Dockerfile and merges its features, extensions, ports and permissions
- **`CODING_STANDARDS.md`** in every template holds the code-quality rules: language-neutral principles that choose patterns on a sliding scale, then a section from each layer (.NET, Web API, Blazor, CLI). `AGENTS.md` is shorter and links to it
- **Dev container setup runs in steps:** `post-create.sh` runs the shared setup, then each layer's script in `.devcontainer/post-create.d/` in name order. `post-create-shared.sh` is gone
- **Matt Pocock's skills are the shared workflow.** Every template enables `mattpocock-skills@claude-plugins-official` in `.claude/settings.json`, and `post-create.sh` installs each enabled plugin at project scope. The official marketplace pins mattpocock/skills at `49dd158` (v1.3.1), and updates arrive when Anthropic moves that pin. `docs/agents/issue-tracker.md`, `domain.md` and `triage-labels.md` come pre-filled for GitHub, and `AGENTS.md` carries the matching `## Agent skills` block. `GLOSSARY.md` and `docs/adr/` are created on first use. How we work is now grill-with-docs, to-spec, to-tickets, implement, pr and retro. `/setup` creates the triage and `wayfinder:*` labels, and `release-gate` runs `mattpocock-skills:code-review` from the last release tag
- **`security-review-core`, `owasp-secure-code-review` and `ci-cd-ssdf-security` are language-neutral** and live in the universal layer. Their .NET examples moved into a new `dotnet-security-review` skill in the .NET layer
- **`/setup` is composed from step files.** A short `SKILL.md` runs the files in `.claude/skills/setup/steps/` in name order, and layers contribute their own (the .NET layer adds `30-dotnet.md` for the namespace, solution and SDK checks). Steps keep a setup report that the last one prints
- **No default licence.** Templates ship no `LICENSE`. `/setup` asks for one with nothing preselected: MIT, Apache-2.0, proprietary, or any licence GitHub knows (`gh api licenses/<key>`)
- **Minimal READMEs** for each template, which `/setup` rewrites as the project's own
- **Workspace dev container moved to .NET 11** — `11.0-resolute` (Ubuntu 26.04) pinned by digest in a Dockerfile, with Node 26 LTS on the `node:2` feature
- **Templates moved to .NET 11** — `net11.0`, SDK 11.0.101 or later, and the same digest-pinned `11.0-resolute` (Ubuntu 26.04) image as the workspace, with Node 26 LTS
- **The .NET SDK is copied from the official `dotnet/sdk` image** into the workspace and template dev containers, so security releases do not wait for the dev container image
- **Dev container tool versions moved into manifests** — `.devcontainer/.config/dotnet-tools.json` and, for Blazor, `.devcontainer/package.json`. Rebuilding the container moves installed tools to the pinned versions
- Dev container tools updated: NuGet MCP server 1.4.23, Playwright 1.66.1 and Playwright CLI 0.1.27
- An unreachable vulnerability feed (NU1900) no longer fails a build. Vulnerable packages still do
- `verify-devcontainers.sh` also fails when an installed tool differs from its manifest
- `.editorconfig` in every template — nine style and design rules that the SDK's starter `Program.cs` breaks are now suggestions in `Program.cs`. CA5394 (insecure `Random`) stays an error, so the sample weather code still has to be removed

### Fixed
- `validate.sh` checks JSON with `jq` instead of Python, so it also passes inside the workspace dev container, whose Python has no `json` module

### Removed
- **The Azure CLI feature and the Azure MCP Server extension** from the .NET dev containers. Add them per project when needed
- **The Playwright VS Code extension** from the Blazor dev container. Browser checks use the Playwright CLI and its Claude Code skill
- `requirements-gathering` skill — replaced by the plugin's `grill-with-docs`, `to-spec`, `to-tickets` and `tdd`
- `--userns=keep-id` from the workspace dev container — Docker rejects it, and the Dev Container CLI adds it on Podman

## [0.5.1] - 2026-06-22

### Added
- `devcontainer-runtime-setup` skill — detects Docker or Podman

### Changed
- Simplified the shared dev container bootstrap
- `hire-security-architect` prompt replaced by `security-compliance-review`
- Prompts use `agent` in place of the deprecated `mode`

## [0.5.0] - 2026-04-14

### Added
- **CLI template** — new `TheSereyn.Templates.CLI` for command-line tools (System.CommandLine + Spectre.Console)
  - `cli-development` skill — CLI architecture patterns, argument parsing, Spectre.Console rendering
  - `project-conventions` skill — CLI-specific coding standards and project structure
  - `copilot-instructions.append.md` — CLI-targeted AI guidance
  - `README.md` — CLI template documentation with feature table and quick-start
  - Downstream repo: [TheSereyn/TheSereyn.Templates.CLI](https://github.com/TheSereyn/TheSereyn.Templates.CLI)
- **Blazor copilot-instructions overlay** — Blazor-specific AI guidance appended to base instructions
- **MinimalApi copilot-instructions overlay** — MinimalApi-specific AI guidance appended to base instructions
- `compliance-setup.prompt.md` — dedicated, idempotent compliance configuration prompt (re-runnable at any stage)
- `project-setup.prompt.md` — replaces `first-time-setup`: collects project identity, rewrites README, configures security baseline, license, lean compliance declaration, and Spec Kit handoff

### Changed
- **Base generalized to template-neutral** — web-specific copilot instructions moved from base to MinimalApi/Blazor overlays; base now works for any .NET project type
- **Setup workflow redesigned** — clearer responsibilities and leaner compliance:
  - `first-time-setup` → `project-setup` — project identity, security baseline, license, lean compliance declaration, Spec Kit handoff
  - `verify-setup` → `environment-check` — promoted to first in-container readiness gate
  - Security baseline moved to Step 2 in project-setup; implementation-specific steps deferred until project structure exists
  - Compliance in project-setup reduced to two questions (framework selection + apply/defer)
  - `requirements-interview` demoted from setup prominence; kept as optional discovery tool
- Updated prompt references across all READMEs (base, minimalapi, blazor, cli), copilot-instructions.md, post-create scripts, and pre-container-setup
- Quick-start guidance now shows: `pre-container-setup` → `/environment-check` → `/project-setup`

### Removed
- Docker feature removed from devcontainer — no template code depends on it; restores Podman compatibility
- `first-time-setup.prompt.md` — replaced by `project-setup.prompt.md`

### Fixed
- **Podman compatibility restored** — removed `docker-outside-of-docker` feature that hardcodes host Docker socket mount (fails on Podman hosts)

## [0.4.0] - 2026-04-08

### Added
- **Spec Kit integration** — spec-driven development as the primary planning workflow
  - `specify` CLI installed in devcontainer (pre-installed binary, no `curl | sh`)
  - `spec-driven-development` skill — specifications, plans, and task decomposition patterns
  - Copilot-instructions updated with Spec Kit workflow and development lifecycle
  - READMEs updated with Spec Kit quick-start guidance
- `verify-setup.prompt.md` — lightweight environment health check after container build
- Certificate and key ignore patterns added to `.gitignore` (`*.pfx`, `*.key`, `*.pem`, `*.p12`, `*.cer`)

### Changed
- Squad updated to latest; squad-managed workflows disabled (managed externally)
- GitHub Actions pinned to full commit SHAs for supply-chain security
  - `actions/checkout` bumped from 4.2.2 to 6.0.2
- Post-create scripts made idempotent with marker guards and pre-check validation
- CI pipeline hardened — dynamic template validation from `templates.json`, pre-flight checks, deterministic compose ordering
- MCP server packages corrected and pinned: GitHub (`@modelcontextprotocol/server-github`), NuGet (`nuget.mcp.server`), Playwright (`@playwright/mcp`)
- All tool versions pinned: `squad-cli@0.9.1`, `specify-cli@v0.5.0`, `playwright-cli@0.1.6`
- Azure CLI restored in README What's Included tables
- Skills categorised in copilot-instructions.md (Development Workflow, Code Quality, Security, Compliance)
- All prompts documented in copilot-instructions.md Prompts table
- Overlay READMEs updated with current toolchain, Spec Kit workflow, and pre-container setup reference

### Fixed
- GitHub MCP server: replaced non-existent `@anthropic/github-mcp-server` with `@modelcontextprotocol/server-github`
- NuGet MCP server: corrected package ID and command name
- StyleCop `AdditionalFiles` wiring in `Directory.Build.props` — `stylecop.json` now consumed by subdirectory projects
- CODEOWNERS placeholder rule commented out to prevent GitHub validation errors
- LICENSE template: added `{{YEAR}}` and `{{AUTHOR}}` placeholders to setup instructions
- CONTRIBUTING.md: corrected compose syntax and `templates.json` reference
- Removed fragile todo-tool dependency from requirements-interview prompt

### Removed
- Deprecated `security-review` skill — `security-review-core` is the active entry point
- Stale Azure CLI reference from base README (restored correctly in overlay tables)

## [0.3.3] - 2026-04-04

### Added
- `css-design-system` skill (Blazor overlay) — AI guidance for CSS architecture using Design Tokens + CUBE CSS + Blazor CSS Isolation; covers design token vocabulary, `@layer` ordering, CUBE CSS layout primitives, dark theme pattern, WCAG 2.1 AA accessibility, `prefers-reduced-motion`, and modern CSS features (container queries, `:has()`, logical properties, `oklch()`, `color-mix()`)
- Updated `blazor-architecture` skill — new CSS Architecture section cross-referencing the `css-design-system` skill

## [0.3.2] - 2026-04-04

### Fixed
- `pre-container-setup.prompt.md` — added Step 5 "Set Container Name": instructs users to replace `{{PROJECT_NAME}}` in `.devcontainer/devcontainer.json` on the host machine before opening the container, with explanation of why this must be done pre-build
- `first-time-setup.prompt.md` — removed `.devcontainer/devcontainer.json` from Step 5 placeholder resolution (container name is now a pre-container task, not an in-container one)

## [0.3.1] - 2026-04-04

### Added
- `pre-container-setup.prompt.md` — host-side checklist prompt (run before creating the devcontainer)
- NuGet MCP server (`nuget-mcp` global tool) — configured in project-level `mcp-config.json` for both templates
- Microsoft Docs MCP (`microsoftdocs/mcp`) — HTTP server seeded in user-level Copilot CLI config (`~/.copilot/mcp.json`)
- microsoftdocs/mcp skills auto-installed at container build time (`microsoft-docs`, `microsoft-code-reference`, `microsoft-skill-creator` + references)
- Playwright MCP (`@playwright/mcp`) — configured in project-level and user-level MCP configs (Blazor template)
- Playwright CLI (`@playwright/cli`) installed globally + `playwright-cli install --skills` runs at container build time (Blazor template)
- Playwright browser binaries installed via `npx playwright install --with-deps` (Blazor template)

### Changed
- DevContainer base image updated to `mcr.microsoft.com/devcontainers/dotnet:dev-10.0-noble` (both templates) — supports .NET 10.0.5 dev builds required for NuGet MCP
- `first-time-setup.prompt.md` refactored — in-container steps only; references `pre-container-setup` for host-side steps
- MCP server key renamed `microsoftdocs` (project-level) to match org name; user-level retains `microsoft-learn` (matching plugin convention)

### Fixed
- `post-create.sh` no longer attempts `copilot plugin install` at container lifecycle stage — replaced with direct skill/config file writes
- Playwright MCP package corrected: `@anthropic/playwright-mcp-server` → `@playwright/mcp`

## [0.3.0] - 2026-04-04

### Added
- Security skills tree: 14 modular skills under `.copilot/skills/` including `security-review-core`, `dotnet-authn-authz`, `blazor-wasm-security`, `aspnetcore-api-security`, and more
- `security-compliance-review.prompt.md` — security and compliance review prompt using the repository's security skills
- `global.json` — activates Microsoft Testing Platform (MTP) native mode for TUnit tests
- `CONTRIBUTING.md` — overlay conventions, local testing workflow, release process
- `CHANGELOG.md` — this file
- `LICENSE` — MIT license for downstream template repos
- `CODEOWNERS` — code ownership assignments
- PR validation workflow — validates compose output on every PR
- Dependabot configuration — automated GitHub Actions SHA updates
- Security-focused analyzers: `Microsoft.CodeAnalysis.BannedApiAnalyzers`, `Meziantou.Analyzer`

### Fixed
- MCP package names corrected (`@anthropic/github-mcp-server` → `@modelcontextprotocol/server-github`, `@anthropic/playwright-mcp-server` → `@playwright/mcp`)
- DevContainer Docker compatibility — removed Podman-specific `--userns=keep-id` and socket mount
- `postCreateCommand` extracted to `post-create.sh` — removes `copilot plugin` commands that failed at container lifecycle stage
- StyleCop.Analyzers pinned to specific version (no longer wildcard `1.2.0-beta.*`)
- `AdditionalFiles` reference for `stylecop.json` added to `Directory.Build.props`
- GitHub Actions pinned to full commit SHAs — eliminates mutable tag supply chain risk
- Guard job `origin/main` grep pattern uses exact match to prevent `origin/main-v2` false positives
- `fail-fast: false` added to matrix strategy — template publish jobs are independent
- `compose-and-publish.yml` upgraded: concurrency group, timeouts, pre-flight secret check, push validation
- SOC 2 skill: added PI1, P1, Type I/II, audit evidence guidance
- ISO 27001 skill: rewritten with 2022 Annex A (correct control numbers)
- PCI DSS skill: updated to v4.0.1, added scope reduction and Requirement 7
- GDPR skill: added Article 22, Chapter V, Article 8
- HIPAA skill: expanded Physical Safeguards, detailed de-identification methods
- Security Principles in `copilot-instructions.md` expanded with actionable specifics
- Blazor `blazor-architecture` skill: added InteractiveAuto render mode
- TUnit `global.json` example: `rollForward` changed to `latestFeature`
- Rate limit headers in `rfc-compliance` skill updated to reflect Draft-07 single structured header

## [Earlier versions]

See [GitHub Releases](https://github.com/TheSereyn/TheSereyn.Templates/releases) for earlier release notes.
