# Working in this repository

This repository composes .NET templates.

- `layers/<layer>/` holds the files one layer adds. Each template is an
  ordered list of layers in `templates.json`, applied left to right.
- A file at a new path is added and a file at an existing path replaces
  it. `NAME.append.md` is appended to `NAME.md`, and `NAME.merge.json` is
  deep-merged into `NAME.json`, so both stack from layer to layer.
- `templates.json` lists the templates, their layers and their downstream
  repos.
- `output/` is a build artifact. Never edit it.

Template agent instructions are the lowest layer's `AGENTS.md` plus each
higher layer's `AGENTS.append.md`. Skills live in `.claude/skills/` in each
layer. See `.claude/skills/template-management` for the details and
[CONTRIBUTING.md](CONTRIBUTING.md) for prerequisites and conventions.

## Rules

- After any change to `layers/`, `compose.sh` or `templates.json`, run
  `bash compose.sh`, check the output of every affected template, then run
  `bash validate.sh`. `bash scripts/compare-output.sh` lists every output
  file a change adds, removes or changes against `origin/dev`.
- After a change to `compose.sh` or `validate.sh`, run
  `bash tests/compose.test.sh`.
- The downstream template repos are generated outputs. Never change them
  directly. Fix them here, and the fix ships with the next release.
- Branch from `dev` and open pull requests into `dev`. Never push to `main`.
- Create a version tag, push it or create a GitHub release only when the
  maintainer asks for that release. A tag on `main` publishes to every
  downstream repo. Never run the publish workflow by hand.
- Use conventional commit messages (`feat:`, `fix:`, `chore:`, `docs:`).
- Add no agent attribution to commits, pull requests or issues: no
  Co-Authored-By trailers, footers or session links. The repos are public.
- Use `AGENTS.md` for agent instructions. Never add a `CLAUDE.md`.
- Check the current Claude Code docs before adding a Claude Code
  convention (skills, agents, settings, hooks, MCP). They change often.
