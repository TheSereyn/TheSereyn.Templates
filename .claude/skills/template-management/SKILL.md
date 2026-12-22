---
name: "template-management"
description: "How to manage TheSereyn.Templates: layers, the compose rules, adding new templates, and publishing to downstream repos"
---

# Template Management

## Layers

Each template is an ordered list of layers in `templates.json`:

```json
{ "name": "blazor", "repo": "TheSereyn/TheSereyn.Templates.Blazor", "layers": ["universal", "dotnet", "web", "ui", "blazor"] }
```

`universal` is the bottom layer of every template: it holds `AGENTS.md`,
`CODING_STANDARDS.md`, the dev container, `/setup` and the settings that
the other layers append to, merge into or add to. The Universal template is
`universal` alone.

Each layer is a folder, `layers/<layer>/`, that holds only what it adds. A
layer used by several templates is written once, so nothing is copied
between templates.

### Rules, applied per layer from left to right

1. **Add or replace** — a file at a new path is added; a file at a path a
   lower layer already filled replaces it.
2. **Append** — `NAME.append.md` is appended to `NAME.md`, after a blank
   line. Appends stack: with layers `universal, dotnet, web, ui, blazor`,
   `AGENTS.md` is universal's, then the dotnet, web, ui and blazor appends. With no `NAME.md` below it,
   the file becomes `NAME.md`.
3. **JSON merge** — `NAME.merge.json` is deep-merged into `NAME.json` with
   jq. Objects merge key by key, arrays are joined (an item already in the
   lower array is not added again, and the lower array is kept as it is),
   and any other value replaces the one below. `NAME.json` must exist in
   the same or a lower layer. Use it for `devcontainer.json` (extensions,
   ports, features) and `.claude/settings.json` (permissions, plugins).
   Dependabot reads only `devcontainer.json`, so it does not update a
   feature pinned in a merge file. Prefer adding features in the layer that
   owns `devcontainer.json`, or check them by hand.

Within one layer, plain files are copied before appends and merges run.

### Where a file belongs

| Used by | Location |
|---------|----------|
| Every template | `layers/universal/` |
| Every template on the same stack | the lowest shared layer (for example `layers/dotnet/`) |
| Some templates (for example the web ones, or those with a browser-based UI) | a shared layer they all list (for example `layers/web/` or `layers/ui/`) |
| One template | its own leaf layer (`layers/<template>/`) |
| Extra lines for a Markdown file a lower layer owns | `NAME.append.md` in the higher layer |
| Extra keys or array items for a JSON file a lower layer owns | `NAME.merge.json` in the higher layer |

Keep a skill in exactly one layer. `validate.sh` warns when two layers ship
the same skill.

### Extension points

Some files are built from pieces that layers add, using the add rule alone:

- **`/setup` steps** — `.claude/skills/setup/SKILL.md` (universal) runs every file in `.claude/skills/setup/steps/` in name order. A layer adds a step by adding a file there, numbered to fall in the right place (for example `layers/dotnet/.claude/skills/setup/steps/30-dotnet.md`). The universal steps are `10-identity`, `20-stack`, `25-languages` (only when no language layer set up the container), `40-compliance`, `50-github`, `80-readme` and `90-check-and-commit`.
- **CSS framework rules** — the `css-design-system` skill (ui) holds the shared CSS guidance. A layer for one UI framework adds its rules as a file named after the framework in the same folder (for example `blazor.md`).
- **Dev container setup** — `.devcontainer/post-create.sh` (universal) runs the shared setup, installs the plugins in `enabledPlugins`, then runs each `.devcontainer/post-create.d/*.sh` in name order (for example `20-dotnet.sh`, `50-playwright.sh`).
- **Plugins** — a layer enables a plugin by adding it to `enabledPlugins` in `.claude/settings.merge.json`. `post-create.sh` installs it.

## Compose Process

`compose.sh` performs these steps for each template:

1. Clean the output directory (`output/TheSereyn.Templates.<Name>/`), preserving `.git/` if it exists
2. For each layer in order, copy its files in, then apply its `*.append.md` and `*.merge.json` files
3. Optionally stamp a version footer on `README.md` if `$TAG` is set

### Running Locally

```bash
bash compose.sh                      # every template
bash compose.sh --only blazor        # one template
bash validate.sh                     # compose and check the output
bash tests/compose.test.sh           # tests for compose.sh and validate.sh
bash scripts/compare-output.sh       # output files changed against origin/dev
```

`validate.sh` fails when a template has no README, an output JSON file is
invalid, an `*.append.md` or `*.merge.json` file is left in the output, or
a merge file has no target below it.

## Adding a New Template

1. Create `layers/<name>/` with the template's own files (at least a README)
2. Add the template to `templates.json`: its name, downstream repo and layers. `compose.sh`, `validate.sh` and the publish workflow matrix all read this file.
3. Create the target GitHub repo (`TheSereyn/TheSereyn.Templates.<Name>`) with the template flag enabled
4. Run `bash validate.sh` locally and verify the output

## Publishing

Publishing is automated via GitHub Actions, and only the maintainer starts
it. Agents never tag or run the workflow.

1. Merge `dev` → `main` via PR
2. Tag `main` with a version
3. The `compose-and-publish` workflow triggers, composes each template, and pushes to the downstream repos
4. Each downstream repo is tagged with the same version

### Secrets Required

- `TEMPLATE_PUSH_TOKEN` — A fine-grained PAT (or GitHub App token) with `contents: write` on the downstream template repos

## Template Repo Setup

Each downstream repo must:

- Exist on GitHub under `TheSereyn/`
- Have the "Template repository" checkbox enabled in Settings
- Be listed in `templates.json`
