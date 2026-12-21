# Working in this repository

This repository composes .NET templates.

- `base/` contains source shared by every template.
- `overlays/<template>/` adds or replaces files for one template. A
  `*.append.md` file is appended to the matching base file instead.
- `templates.json` lists the templates and their downstream repos.
- `output/` is a build artifact. Never edit it.

Template agent instructions are `base/AGENTS.md` plus each overlay's
`AGENTS.append.md`. Skills live in `.claude/skills/` in `base/` and in
each overlay. See `.claude/skills/template-management` for the details and
[CONTRIBUTING.md](CONTRIBUTING.md) for prerequisites and conventions.

## Rules

- After any change to `base/`, `overlays/`, `compose.sh` or
  `templates.json`, run `bash compose.sh`, check the output of every
  affected template, then run `bash validate.sh`.
- The downstream template repos are generated outputs. Never change them
  directly. Fix them here, and the fix ships with the next release.
- Branch from `dev` and open pull requests into `dev`. Never push to `main`.
- Never create or push a version tag, and never run the publish workflow.
  A tag on `main` publishes to every downstream repo. Releases happen only
  when the maintainer asks for one.
- Use conventional commit messages (`feat:`, `fix:`, `chore:`, `docs:`).
- Add no agent attribution to commits, pull requests or issues: no
  Co-Authored-By trailers, footers or session links. The repos are public.
- Use `AGENTS.md` for agent instructions. Never add a `CLAUDE.md`.
- Check the current Claude Code docs before adding a Claude Code
  convention (skills, agents, settings, hooks, MCP). They change often.
