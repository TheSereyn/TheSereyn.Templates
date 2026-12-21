# {{PROJECT_NAME}}

{{DESCRIPTION}}

**Template: TheSereyn.Templates.Universal.** A language-neutral starting point for any stack, set up for Claude Code.

> **This README comes from the template.** Running `/setup` in Claude Code rewrites it as your project's own README.

## Getting started

1. Click **Use this template** on GitHub, clone your new repository and open it in VS Code with the Dev Containers extension (Docker or Podman).
2. **Reopen in Container.** The container is a small Ubuntu image with Node, the GitHub CLI, Claude Code and Matt Pocock's skills plugin.
3. In the container terminal, run `claude` and sign in, then run `gh auth login` if the GitHub CLI is not signed in.
4. In Claude Code, run **`/setup`**. It names the project, asks which licence to use (there is no default), asks for your languages and adds their dev container features (Python, Node, Go, Java, Rust, .NET) or switches to the full universal image, records your build and test commands and compliance frameworks, rewrites this README and checks the environment. Rebuild the container afterwards. Until `/setup` has run, Claude Code reminds you at the start of each session.

### Manual setup (without Claude Code)

1. Replace the placeholder tokens `{{PROJECT_NAME}}` and `{{DESCRIPTION}}` in every file.
2. Add a `LICENSE` file. The template ships none, so nothing is licensed until you choose.
3. Add the [dev container features](https://containers.dev/features) for your languages to `.devcontainer/devcontainer.json`, and rebuild the container.
4. Write your build and test commands into the **Build and test** section of `AGENTS.md`.
5. Rename `.github/dependabot.yml.template` to `.github/dependabot.yml`.

## What's included

- `AGENTS.md` and `CODING_STANDARDS.md`: vertical slices, test-first, deep modules, security basics and ask-first rules, for any language.
- Matt Pocock's skills for the workflow: grill-with-docs, to-spec, to-tickets, implement, tdd and code review, with `docs/agents/` set up for GitHub Issues.
- Claude Code skills in `.claude/skills/`: `/setup`, the release gate, a language-neutral security review (OWASP, CI/CD and SSDF, a findings register) and compliance (GDPR, HIPAA, ISO 27001, PCI DSS, SOC 2).
- Dependabot configuration for the dev container and GitHub Actions.
