---
name: setup
description: "First-run setup for a project created from this template: names it, chooses a licence, rewrites the README, turns on Dependabot, records the stack and compliance frameworks, checks the environment and offers to plan the first slice."
disable-model-invocation: true
---

# Setup

Configure this repository as the user's own project. Work through the steps in order; each ends on a check. Ask questions in one batch per step, offer the defaults shown, and change nothing outside the repository.

## 1. Check the starting point

Find the template's placeholder tokens (`{{PROJECT_NAME}}`, `{{NAMESPACE}}`, `{{DESCRIPTION}}`, `{{YEAR}}`, `{{AUTHOR}}`):

```bash
grep -rlE '\{\{(PROJECT_NAME|NAMESPACE|DESCRIPTION|YEAR|AUTHOR)\}\}' . --exclude-dir=.git --exclude-dir=setup
```

If none remain, setup has already run: say so, and offer to re-run only step 5 (stack and compliance) or step 7 (environment check). Otherwise run `git status` and, if there are uncommitted changes, ask whether to continue.

Done when you have the list of files to change and a clean or user-approved working tree.

## 2. Collect the project details

Ask for:

- **Project name**, for example `Acme.Orders` (letters, digits and dots; used for the solution and project names).
- **Root namespace**, default: the project name.
- **One-line description.**
- **Author or organisation** for the copyright line, default: `git config user.name`.
- **Year**, default: the current year.
- **Licence:** MIT (default), Apache-2.0, or proprietary (all rights reserved).

Done when every value is confirmed by the user.

## 3. Fill in the placeholders and the licence

1. Replace each token with its value in every file from step 1. Leave `.claude/skills/setup/` and `.claude/hooks/` alone: they must keep working for the next project.
2. Licence:
   - **MIT:** `LICENSE` already holds MIT; the year and author are now filled.
   - **Apache-2.0:** replace `LICENSE` with the text from `gh api licenses/apache-2.0 --jq .body`, filling its copyright line with the year and author.
   - **Proprietary:** replace `LICENSE` with `Copyright (c) <year> <author>. All rights reserved.`
3. If there is no solution file at the root yet, create one: `dotnet new sln -n <project name>`.

Done when the grep from step 1 finds no tokens outside `.claude/skills/setup/` and `.claude/hooks/`.

## 4. Rewrite the README

Rewrite `README.md` as the project's own README, not the template's:

- Title and description; a short overview of what the project does and for whom (ask for two or three sentences if the description is not enough).
- **Getting started:** the dev container, `claude` sign-in, `dotnet build` and `dotnet test`, and how to run the app.
- **Architecture:** keep the template's architecture section, rewritten as "This project…" with the real project name in place of `<Project>`.
- **License:** `See [LICENSE](LICENSE).`
- Remove the template banner, the "comes from the template" note, the first-time setup steps, the manual setup section and the "What's Included" table.

Done when `README.md` mentions neither the template nor `/setup`.

## 5. Record the stack and compliance

1. Confirm the stack: C# on .NET 11 in this dev container, plus anything the user already knows they will use (database, cloud, identity provider, front-end choices). Leave unknowns out rather than guessing.
2. Ask which compliance frameworks apply: GDPR, HIPAA, ISO 27001, PCI DSS, SOC 2, or none. All five compliance skills stay in the repository either way.
3. Update the **Project profile** section of `AGENTS.md`: replace the "not recorded yet" lines with the stack and with the frameworks, each with its skill (`compliance-gdpr`, `compliance-hipaa`, `compliance-iso27001`, `compliance-pcidss`, `compliance-soc2`), or "None".

Done when the Project profile section contains no "not recorded yet".

## 6. Turn on Dependabot

```bash
git mv .github/dependabot.yml.template .github/dependabot.yml
```

Done when `.github/dependabot.yml` exists and the template file is gone.

## 7. Check the environment

Run each check and report it as a table (check, result, fix):

| Check | Command | Passes when |
|-------|---------|-------------|
| .NET SDK | `dotnet --version` | It succeeds (the SDK satisfies `global.json`) |
| Build | `dotnet build` | No errors. A solution with no projects yet only warns "Unable to find a project to restore"; that is expected |
| GitHub CLI | `gh auth status` | Signed in; otherwise the fix is `gh auth login` |
| Claude Code sign-in | `echo "$CLAUDE_CONFIG_DIR"` | It prints `/home/vscode/.claude`, the volume that keeps the sign-in across rebuilds |
| MCP servers | `claude mcp list` | `microsoft-learn` and `nuget` are connected; if pending, the fix is to approve them with `/mcp` |

Done when every check has a result. A failing check is reported with its fix; it does not stop setup.

## 8. Commit

Show `git status`, then offer to commit everything as `chore: set up the project from the template`. Commit only if the user agrees; never push.

## 9. Plan the first slice

Offer to plan the first piece of work: the `requirements-gathering` interview if the idea is still vague, then `slice-planning` to turn it into a first slice on GitHub. If the user declines, finish with a summary of what setup changed and the results of step 7.
