# Working in this repository

This repository composes .NET templates.

- `base/` contains shared template source.
- `overlays/` contains template-specific additions and overrides.
- `output/` contains generated templates. Never edit it.
- `templates.json` lists the templates and their downstream repos.

Template agent instructions are `base/AGENTS.md` plus each overlay's
`AGENTS.append.md`. Skills live in `.claude/skills/` in `base/` and in
each overlay. The templates use `AGENTS.md` only, with no `CLAUDE.md`.

Edit the source in `base/` or `overlays/`. Run `bash validate.sh` from the
repository root after making changes. See [CONTRIBUTING.md](CONTRIBUTING.md)
for prerequisites and development conventions.
