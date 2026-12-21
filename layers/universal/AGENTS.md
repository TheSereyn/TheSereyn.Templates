# {{PROJECT_NAME}}

{{DESCRIPTION}}

## Project profile

`/setup` fills this section; update it when the stack or obligations change.

- **Stack:** not recorded yet.
- **Compliance frameworks:** not recorded yet. Apply only the compliance skills for frameworks listed here.

## How we work

Work in **vertical slices**. Each slice, small or large, ends in a feature you can run and use: a minimum viable product at the feature level, not production polish. A large slice is a GitHub milestone with several issues; a small one is a single issue. Keep each unit of work small and complete. Use the `slice-planning` skill to cut an idea into slices.

Design with **SOLID** and a **loose Clean Architecture**:

- Business rules sit at the centre and depend on nothing outward. Infrastructure (databases, HTTP clients, messaging, the file system) depends inward, through interfaces the core owns.
- Entry points (endpoints, UI, commands) compose the application and hold no business logic.
- Name modules and folders after the product and its features, not after the layers.
- Size the structure to the project: folders in one module are fine while it is small; split into separate modules or packages once it has real substance.

Build with **TDD**: red, green, refactor. Write the failing test first, make it pass with the simplest code, then clean up. Test failure cases as well as success (a regex that rejects what it should, an endpoint that returns 400 on bad input). Cover behaviour that matters, not every line. When requirements change, review the existing tests against them and delete or rewrite the ones that no longer fit. Follow the `tdd` skill.

Keep **momentum**. Tests must pass before a commit, but a bug that is not quick to fix and does not block the current slice gets recorded as a GitHub issue (with what you saw and how to reproduce it), and work moves on. Deeper security and code review happens at the **release gate** (the `release-gate` skill) before a release, not on every commit.

### Git flow

- One feature branch per slice or issue, branched from the default integration branch. Open a pull request for review; the owner reviews and merges.
- Commit small and often: a commit per red, green or refactor step is normal.
- Conventional commit messages: `feat:`, `fix:`, `test:`, `refactor:`, `docs:`, `chore:`. Reference the issue in the PR (`Closes #12`).

## Coding standards

[CODING_STANDARDS.md](CODING_STANDARDS.md) holds the code-quality rules: the language-neutral principles first, then a section for each part of the stack. Read it before writing code. Reviews check changes against it.

## Build and test

Use the stack's own build and test commands. A change is done when the project builds and its tests pass with no warnings. The stack sections below list their commands; `/setup` records any others here.

## Dependencies

- Add a dependency only when the task needs it and the platform has no equivalent.
- Prefer MIT or Apache 2.0 licences and well-maintained packages with a clear publisher.
- Pin versions through the stack's lockfile or central version file.
- A new dependency is an ask-first decision.

## Security

- Validate every external input at the boundary; check ownership before acting on a client-supplied identifier.
- Parameterise SQL and shell arguments; encode output for its context (HTML, URL, JSON).
- Secrets come from a local secret store in development and from a secret store or environment variables in production. Nothing secret goes in source, config files or logs.
- Log opaque identifiers, never PII, tokens or full request and response bodies.
- Think through STRIDE threats when designing anything that crosses a trust boundary.
- For a security review, start from `security-review-core`. Track findings with `security-register`: an exploitable finding goes in a private security advisory, never a public issue.

## Ask first

Stop and ask before coding when any of these is unclear or about to change:

- The scope of the slice and what "done" means.
- Architecture boundaries: new modules, module splits, where a responsibility lives.
- Security-sensitive behaviour: authentication, authorisation, secrets, personal or regulated data.
- A new dependency, a change to the build or analyzer settings, or a change to CI.
- Deployment target, environments, or non-functional targets (latency, throughput, cost).
- Anything that would depart from this file.

## Skills

Skills live in `.claude/skills/`. Reach for them by name:

- **Planning:** `requirements-gathering` (discovery interview for a vague idea), `slice-planning` (idea to vertical slices and issues).
- **Building:** `tdd`.
- **Releasing:** `release-gate` (open bugs, deep security and code review, fix-or-ship decision).
- **Security** (entry point `security-review-core`): `owasp-secure-code-review`, `ci-cd-ssdf-security`, `security-register`.
- **Compliance** (only for the frameworks in [Project profile](#project-profile)): `compliance-gdpr`, `compliance-hipaa`, `compliance-iso27001`, `compliance-pcidss`, `compliance-soc2`.
