# mattpocock-skills today (checked 2026-12-21)

## Summary answer

- The plugin ships **27 skills** (20 engineering, 7 productivity). Every name the proposal uses exists under that exact name: `grill-with-docs`, `grill-me`, `grilling`, `domain-modeling`, `to-spec`, `to-tickets`, `implement`, `implement-spec`, `tdd`, `code-review`, `pr`, `triage`, `wayfinder`, `research`, `prototype`, `retro`, `diagnosing-bugs`, `codebase-design`, `improve-codebase-architecture`, `handoff`. The setup skill is still called `setup-matt-pocock-skills`. The glossary file is `GLOSSARY.md` (the old name was `CONTEXT.md`). ADRs go in `docs/adr/NNNN-slug.md`.
- **Version.** Upstream's latest release is **1.3.2** (released 2026-10-29). Upstream HEAD has 54 changesets that are not released yet. The official marketplace does **not** track HEAD: it pins mattpocock/skills at commit `49dd158` (2026-10-09), and the `plugin.json` at that commit says **1.3.1**. So `mattpocock-skills@claude-plugins-official` installs 1.3.1 today, not the 1.3.2 the proposal says.
- The proposal's mapping still holds. The fixes are about details: the version and update model, creating the GitHub labels, the `code-review` name clash with Claude Code's built-in skill, and the lazy creation of `GLOSSARY.md` and `docs/adr/`.
- The copy installed in this dev environment is older still: **1.2.3**. It uses `CONTEXT.md`, ships `resolving-merge-conflicts`, and has `implement-spec`, `pr` and `retro` only as in-progress skills that the plugin does not load.

## Version and source commit

| What | Value | Source |
|---|---|---|
| Upstream HEAD | `6634aff3416b6cd9cc6ac825ab68349096ff35eb`, 2026-12-19, "GitLab template: glab mr note create (#1629)" | `gh api repos/mattpocock/skills/commits/HEAD` |
| Version declared at HEAD | `1.3.2` in both `plugin.json` and `marketplace.json` | https://github.com/mattpocock/skills/blob/6634aff3416b6cd9cc6ac825ab68349096ff35eb/.claude-plugin/plugin.json, https://github.com/mattpocock/skills/blob/6634aff3416b6cd9cc6ac825ab68349096ff35eb/.claude-plugin/marketplace.json |
| Release commit for 1.3.2 | `d1478fc` "chore: version skills (#1161)", 2026-10-29 | `gh api 'repos/mattpocock/skills/commits?path=.claude-plugin/plugin.json&sha=6634aff…'` |
| Unreleased work at HEAD | 54 files in `.changeset/` (for example #1228, #1530, #1532, #1550, #1598, #1605, #1608, #1616, #1629) | tree at `6634aff`; https://github.com/mattpocock/skills/blob/6634aff3416b6cd9cc6ac825ab68349096ff35eb/CHANGELOG.md |
| Official marketplace entry | `"source": {"source":"url","url":"https://github.com/mattpocock/skills.git","sha":"49dd158d1076134a641b33efb035946536778336"}`, category `development` | https://github.com/anthropics/claude-plugins-official/blob/c9308d8f85c0dd11919e9c9620743e5246980241/.claude-plugin/marketplace.json; the local clone `/home/vscode/.claude/plugins/marketplaces/claude-plugins-official/.claude-plugin/marketplace.json` has the same entry |
| Version at the pinned SHA | `1.3.1`, with the same 27-skill list as HEAD. HEAD is 75 commits ahead of it and 0 behind. | https://github.com/mattpocock/skills/blob/49dd158d1076134a641b33efb035946536778336/.claude-plugin/plugin.json; `gh api repos/mattpocock/skills/compare/49dd158…6634aff` |
| Installed locally | `1.2.3`, 25 skills | `/home/vscode/.claude/plugins/synced/6aa81efb-ba60-4694-abb3-dc97522e51d9_e10257d3-7a22-4bb1-9ad3-b25df01f4134/58da2c13-5ed4-4485-9625-fb87b369e6b4/.claude-plugin/plugin.json` |

## Skill list (HEAD `6634aff`; the list is the same at the pinned `49dd158`)

The plugin ships exactly the skills listed in the `skills` array of `plugin.json`, which is the "promoted" set in `engineering/` and `productivity/` (https://github.com/mattpocock/skills/blob/6634aff3416b6cd9cc6ac825ab68349096ff35eb/AGENTS.md, line 9).

"User" means `disable-model-invocation: true`: only a human can start the skill with `/name`, and it does not appear in the model's skill list. "Model" means the agent can also start it. Each description comes from that skill's `SKILL.md` frontmatter at `skills/<bucket>/<name>/SKILL.md`.

| Skill | Folder | Invocation | Purpose |
|---|---|---|---|
| ask-matt | engineering | User | Router: tells you which skill or flow fits your situation |
| setup-matt-pocock-skills | engineering | User | Configures the repo: issue tracker, triage labels, domain-doc layout. Run it once before the other engineering skills. |
| grill-with-docs | engineering | User | Relentless interview that also writes ADRs and the glossary. It calls `grilling` and `domain-modeling`. |
| to-spec | engineering | User | Turns the conversation into a spec and publishes it to the tracker with the `ready-for-agent` label. No interview. |
| to-tickets | engineering | User | Splits a spec into tracer-bullet tickets with blocking edges. Each ticket is a sub-issue labelled `ready-for-agent`. |
| implement | engineering | User | Implements one ticket or spec: drives `tdd`, commits, then runs `code-review` on the session's commits |
| implement-spec | engineering | User | Implements a whole spec in parallel: subagents in worktrees, merged onto one integration branch, then `code-review` |
| triage | engineering | User | Moves incoming issues and PRs through the triage roles and writes agent-ready briefs |
| wayfinder | engineering | User | Plans an effort too big for one session as a map of decision tickets on the tracker |
| improve-codebase-architecture | engineering | User | Scans for deepening opportunities, writes an HTML report, then grills you on the one you pick |
| retro | engineering | User | Retrospective on a session. Suggests changes to the environment, such as checks, `CODING_STANDARDS.md` and steering files. |
| tdd | engineering | Model | Test-first, red-green-refactor, at agreed seams. Reads `GLOSSARY.md` and ADRs. |
| code-review | engineering | Model | Two-axis review (Standards and Spec) of the changes since a fixed point, in parallel subagents |
| pr | engineering | Model | Shape of a PR body: summary visual, before/after evidence, merge-danger call |
| diagnosing-bugs | engineering | Model | Diagnosis loop for hard bugs and performance regressions |
| domain-modeling | engineering | Model | Builds the domain model: writes `GLOSSARY.md` and ADRs |
| codebase-design | engineering | Model | Deep-module vocabulary for designing interfaces and seams |
| prototype | engineering | Model | Throwaway prototype that answers one design question |
| research | engineering | Model | Primary-source research saved as a cited Markdown file |
| wizard | engineering | Model | Generates an interactive bash wizard for steps only a human can do |
| grill-me | productivity | User | Same interview as grill-with-docs, but stateless: it writes no docs |
| grilling | productivity | Model | The interview primitive that the grill-* skills, triage, wayfinder and improve-codebase-architecture use |
| handoff | productivity | Model (has an argument hint) | Compacts the conversation into a handoff document |
| teach | productivity | User | Teaches a concept over several sessions |
| to-questionnaire | productivity | User | Turns an open decision into a questionnaire for someone else to fill in |
| wait-what | productivity | User | Re-pitches the last message that did not land |
| writing-for-agents | productivity | Model | How to write skills and AGENTS.md / CLAUDE.md |

**Not shipped** (folders `in-progress/`, `misc/`, `deprecated/`): `ea` (renamed from chief-of-staff), `loop-me`, `claude-handoff`, `perfect-docs`, `setup-ts-deep-modules`, `software-factory`, `writing-beats/fragments/shape`, `git-guardrails-claude-code`, `migrate-to-shoehorn`, `scaffold-exercises`. Upstream has **removed** `resolving-merge-conflicts` (1.3.0) and `setup-pre-commit` (#1602). Source: tree at `6634aff`, plus https://github.com/mattpocock/skills/blob/6634aff3416b6cd9cc6ac825ab68349096ff35eb/CHANGELOG.md (1.3.0 entry for daa01d8).

### Installed (1.2.3) compared with upstream

The installed `plugin.json` (path above) lists 25 skills:

- **Only in the installed copy:** `resolving-merge-conflicts`, which upstream removed in 1.3.0.
- **Missing from the installed copy:** `implement-spec`, `pr`, `retro`. They exist only under `skills/in-progress/`, which the plugin does not load. Upstream promoted them in 1.3.0.
- **Glossary name:** the installed copy uses `CONTEXT.md` / `CONTEXT-MAP.md` (`domain-modeling/CONTEXT-FORMAT.md`, and `setup-matt-pocock-skills/SKILL.md` lines 13, 25, 59 and 61). Upstream renamed these to `GLOSSARY.md` / `GLOSSARY-MAP.md` in 1.3.0 (006a52b).
- **Why the session's skill list looks short:** the session lists only model-invoked skills, so the user-invoked ones (`grill-with-docs`, `to-spec`, `to-tickets`, `implement`, `wayfinder` and others) do not appear there even though they are installed.
- **`loop-me`** is an in-progress skill in both versions and is not shipped.

## What setup writes (HEAD `6634aff`)

Source: https://github.com/mattpocock/skills/blob/6634aff3416b6cd9cc6ac825ab68349096ff35eb/skills/engineering/setup-matt-pocock-skills/SKILL.md and the seed files in the same folder.

- **Invocation.** The skill is user-invoked only (`disable-model-invocation: true`). It is prompt-driven: it explores the repo, presents what it found, confirms each choice, then writes.
- **What it explores.** `git remote -v`; `AGENTS.md` / `CLAUDE.md` and any existing `## Agent skills` section; `GLOSSARY.md` / `GLOSSARY-MAP.md`, plus legacy `CONTEXT.md` / `CONTEXT-MAP.md` (it offers to `git mv` these); `docs/adr/` and `src/*/docs/adr/`; `docs/agents/`; `.scratch/`; whether `triage` is installed; and bounded contexts.
- **Section A, issue tracker.** GitHub is the default when the remote is GitHub. The other choices are GitLab, local markdown under `.scratch/<feature>/`, or other (freeform prose). It writes `docs/agents/issue-tracker.md` from `issue-tracker-github.md`, `issue-tracker-gitlab.md` or `issue-tracker-local.md`. It makes sure the remote can be reached (`gh repo view`). The "PRs as a request surface" flag stays **off**.
- **Section B, triage labels.** This section runs only if `triage` is installed, which it is in the plugin. It asks one question: keep the defaults? The defaults are `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human` and `wontfix`. It writes `docs/agents/triage-labels.md`, a table with the columns "Label in mattpocock/skills | Label in our tracker | Meaning". On GitHub or GitLab it **creates any missing labels** with `gh label create`.
- **Section C, domain docs.** It writes `docs/agents/domain.md` and chooses single-context without asking: one `GLOSSARY.md` plus `docs/adr/` at the repo root. It offers multi-context (a root `GLOSSARY-MAP.md` plus a `GLOSSARY.md` and `docs/adr/` per context) only when it finds several bounded contexts.
- **The instructions block.**
  - Which file: it edits `CLAUDE.md` if that exists, else `AGENTS.md`. If neither exists it asks. It never creates one when the other exists, and it updates an existing `## Agent skills` block in place.
  - What it writes:
    ```markdown
    ## Agent skills

    ### Issue tracker
    [one-line summary]. See `docs/agents/issue-tracker.md`.

    ### Triage labels
    [one-line summary]. See `docs/agents/triage-labels.md`.

    ### Domain docs
    [single-context | multi-context]. See `docs/agents/domain.md`.
    ```
    The Triage labels sub-block appears only when triage is installed. On GitLab it adds a line pointing MR descriptions at the `pr` skill.
- **Setup does not create** `GLOSSARY.md` or `docs/adr/`. `domain.md` tells skills to "proceed silently" when these are missing, and `domain-modeling` creates them lazily: "If no `GLOSSARY.md` exists, create one when the first term is resolved. If no `docs/adr/` exists, create it when the first ADR is needed." Sources: https://github.com/mattpocock/skills/blob/6634aff3416b6cd9cc6ac825ab68349096ff35eb/skills/engineering/setup-matt-pocock-skills/domain.md and https://github.com/mattpocock/skills/blob/6634aff3416b6cd9cc6ac825ab68349096ff35eb/skills/engineering/domain-modeling/SKILL.md
- **GitHub tracker template.** Uses native sub-issues (`gh issue create --parent`, gh 2.94+) and native blocking (`--blocked-by` / `--add-blocked-by`, with `gh api` fallbacks). It must check `gh repo view --json nameWithOwner` before the first `gh issue create`. To close an issue it comments first, then closes. It has a "Wayfinding operations" section: a map issue labelled `wayfinder:map`, children labelled `wayfinder:<research|prototype|grilling|task>`, a frontier query, and claiming by self-assignment. Source: https://github.com/mattpocock/skills/blob/6634aff3416b6cd9cc6ac825ab68349096ff35eb/skills/engineering/setup-matt-pocock-skills/issue-tracker-github.md
- **ADR layout.** `docs/adr/0001-slug.md`, numbered in sequence (scan for the highest number and add 1). The template is a title plus 1 to 3 sentences. Optional sections are Considered Options and Consequences; there is no Status frontmatter at HEAD (it was still listed at `49dd158`). When the code moves on from a decision, write a new ADR and delete the old one. Write an ADR only when the decision is hard to reverse, surprising, and a real trade-off. Source: https://github.com/mattpocock/skills/blob/6634aff3416b6cd9cc6ac825ab68349096ff35eb/skills/engineering/domain-modeling/ADR-FORMAT.md
- **Glossary format.** `# {Context}`, a short description, then `## Language` with entries of the form `**Term**:` definition plus `_Avoid_:` synonyms. No implementation details. Source: https://github.com/mattpocock/skills/blob/6634aff3416b6cd9cc6ac825ab68349096ff35eb/skills/engineering/domain-modeling/GLOSSARY-FORMAT.md
- **Pinned SHA compared with HEAD.**
  - Same at both: the three docs/agents files, the `## Agent skills` block, GLOSSARY naming and label creation.
  - Added after the pin: the legacy `CONTEXT.md` rename offer, the reachable-remote check, the GitHub template's top-level Blocking / Count-open-blockers commands, close-with-comment, the "never file into mattpocock/skills" guard, and the sub-issue frontier query.
  - Source: diff of `setup-matt-pocock-skills/SKILL.md` and `issue-tracker-github.md` between `49dd158` and `6634aff`.

## Mapping check

| Proposal mapping | Verdict | Evidence |
|---|---|---|
| requirements-gathering → grill-with-docs | **Holds.** The router recommends grill-with-docs whenever a repo is present; grill-me is for work with no working directory. | https://github.com/mattpocock/skills/blob/6634aff3416b6cd9cc6ac825ab68349096ff35eb/skills/engineering/ask-matt/SKILL.md, step 1 and "Standalone"; grill-with-docs/SKILL.md ("Call the Skill tool twice, for grilling and domain-modeling") |
| slice-planning → to-spec and to-tickets | **Holds.** Both need the tracker docs ("If not, tell the user to run `/setup-matt-pocock-skills`") and apply `ready-for-agent`. to-tickets makes each ticket a sub-issue of the spec issue. | to-spec/SKILL.md, to-tickets/SKILL.md at `6634aff` |
| tdd → tdd | **Holds.** Same name. It now reads `GLOSSARY.md` and ADRs. | tdd/SKILL.md, line 10 |
| release-gate runs code-review | **Holds, with caveats.** (1) code-review needs a **fixed point**: it asks for one if none is given. (2) It finds the spec from issue references in commits, so commits must say `#123` / `Closes #45`. (3) It always reads `CODING_STANDARDS.md` / `CONTRIBUTING.md`, which supports the proposal's CODING_STANDARDS.md move. (4) **The name clashes** with Claude Code's bundled `/code-review`. Upstream says to use `mattpocock-skills:code-review` or set `disableBundledSkills`. (5) There is a known open bug where its subagents re-invoke `/code-review` and fan out. | code-review/SKILL.md at `6634aff`; https://github.com/mattpocock/skills/blob/6634aff3416b6cd9cc6ac825ab68349096ff35eb/.out-of-scope/harness-name-collisions.md; https://github.com/mattpocock/skills/blob/6634aff3416b6cd9cc6ac825ab68349096ff35eb/docs/engineering/code-review.md, lines 54-61 |
| "How we work" = grill-with-docs, to-spec, to-tickets, implement, pr | **Holds; matches upstream's main flow.** `implement` drives `tdd` and then `code-review` itself, so a separate review step is redundant inside a ticket. Upstream also lists `implement-spec` as the parallel alternative to `implement`, `retro` as the last step, `/clear` between tickets, and keeping grill → to-tickets in one context. `pr` is model-invoked, so it fires when the agent writes a PR. | ask-matt/SKILL.md "The main flow" and "Context hygiene"; implement/SKILL.md |

## Recommended changes to the proposal

1. **Version and update model.** Replace "mattpocock-skills (v1.3.2) in Anthropic's official marketplace" with: the official marketplace pins mattpocock/skills at `49dd158`, which reports **1.3.1**. Upstream's latest release is 1.3.2, and HEAD has unreleased changes. Also correct the Updates paragraph. Updates arrive when Anthropic bumps the pinned `sha` in `claude-plugins-official`, not when Matt commits. That is already a reviewed lag (the pin is about 10 weeks old). The `CONTEXT.md` → `GLOSSARY.md` rename (1.3.0) is already in the pinned version. Keeping auto-update is still reasonable. The sources line ("plugin manifest v1.3.2 … read at its 2026-12-19 commit") should say that the commit read is HEAD, not what the marketplace installs.
2. **Create the triage labels.** Pre-filled `docs/agents/triage-labels.md` does not create the labels. Upstream's setup runs `gh label create` for any missing ones, and `to-spec` / `to-tickets` apply `ready-for-agent`. Our `/setup` (or its check step) should create `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human` and `wontfix`. If wayfinder will be used, it should also create `wayfinder:map`, `wayfinder:research`, `wayfinder:prototype`, `wayfinder:grilling` and `wayfinder:task`, or document that the first use creates them.
3. **GLOSSARY.md and docs/adr/.** Upstream creates both lazily, and `domain.md` says not to create them upfront. Either ship only `docs/agents/domain.md` (single-context) and let `domain-modeling` create `GLOSSARY.md` and `docs/adr/0001-*.md` when needed, or ship a seeded `GLOSSARY.md` in the `GLOSSARY-FORMAT.md` shape. Do not ship an empty `docs/adr/`: git cannot hold an empty directory, and a `.gitkeep` adds nothing. Keep `GLOSSARY.md`; never `CONTEXT.md`.
4. **Use upstream's ADR layout.** `docs/adr/NNNN-slug.md`, title plus 1 to 3 sentences, no Status frontmatter (dropped after the pin), and delete superseded ADRs instead of marking them. Any ADR wording in our AGENTS.md or CODING_STANDARDS.md should defer to this.
5. **`code-review` name clash.** In release-gate and in "How we work", refer to the skill as `mattpocock-skills:code-review`, or decide on `disableBundledSkills`. `implement` calls `code-review` by its bare name, so without one of these it can reach Claude Code's built-in instead. Before adding `disableBundledSkills` to template settings, check the current Claude Code settings docs (repo rule); the evidence here is only upstream's README/docs. The same clash applies to `research` and `prototype`.
6. **Release-gate needs a fixed point.** Have release-gate pass one, for example `git merge-base HEAD main` or the last release tag. Add the subagent guard upstream reports for the fan-out bug: "Do not invoke /code-review or spawn additional agents".
7. **Commits must reference issues.** The commit convention in AGENTS.md should require issue references (`#n` / `Closes #n`), so the Spec axis of code-review can find the spec.
8. **"How we work" flow.** Keep grill-with-docs, to-spec, to-tickets, implement, pr, and add:
   - `implement-spec` as the parallel option;
   - `/clear` between tickets;
   - no compaction between grill-with-docs and to-tickets;
   - `retro` after a build;
   - `triage` only for issues we did not create (never for to-tickets output);
   - `wayfinder` for multi-session efforts, which hands off to `to-spec`.

   Drop a separate "then code-review" step inside a ticket, because implement already runs it.
9. **The pre-filled `## Agent skills` block.** Ship it in `AGENTS.md` in the exact shape setup writes (Issue tracker / Triage labels / Domain docs sub-headings, each pointing at its `docs/agents/*.md` file). A later run of `/setup-matt-pocock-skills` then updates it in place instead of adding a duplicate. Setup edits `CLAUDE.md` when one exists, so the "no CLAUDE.md" rule also keeps setup writing to `AGENTS.md`.
10. **Tracker template features.** The GitHub tracker template relies on native sub-issues and blocking (`gh` 2.94+ flags, with `gh api` fallbacks). Make sure the dev container's `gh` is 2.94 or newer.
11. **Skill table "also available" row.** `handoff` is right. Remove nothing else, and do not mention `resolving-merge-conflicts`: it is gone upstream, although the old 1.2.3 copy installed here still has it.
12. **Refresh this dev environment's installed plugin.** It is 1.2.3, which still uses `CONTEXT.md` and lacks `implement-spec`, `pr` and `retro`. Before using it as a reference, run `claude plugin update mattpocock-skills@claude-plugins-official` or reinstall.

## Sources

- https://github.com/mattpocock/skills/tree/6634aff3416b6cd9cc6ac825ab68349096ff35eb: `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`, `AGENTS.md`, `CHANGELOG.md` (1.3.0, 1.3.1 and 1.3.2 entries), `README.md`, `.out-of-scope/harness-name-collisions.md`, `docs/engineering/code-review.md`, and `skills/engineering/{ask-matt,setup-matt-pocock-skills,domain-modeling,grill-with-docs,to-spec,to-tickets,implement,code-review,tdd,wayfinder,pr}/…`
- https://github.com/mattpocock/skills/tree/49dd158d1076134a641b33efb035946536778336: the marketplace-pinned commit (`plugin.json` v1.3.1, setup, GitHub template, code-review, ADR-FORMAT)
- `gh api repos/mattpocock/skills/compare/49dd158d1076134a641b33efb035946536778336...6634aff3416b6cd9cc6ac825ab68349096ff35eb` (75 ahead, 0 behind)
- `gh api 'repos/mattpocock/skills/commits?path=.claude-plugin/plugin.json'` (the 1.3.2 bump is d1478fc, 2026-10-29)
- https://github.com/anthropics/claude-plugins-official/blob/c9308d8f85c0dd11919e9c9620743e5246980241/.claude-plugin/marketplace.json (`mattpocock-skills` entry)
- `/home/vscode/.claude/plugins/marketplaces/claude-plugins-official/.claude-plugin/marketplace.json` (local clone, same pin)
- `/home/vscode/.claude/plugins/synced/6aa81efb-ba60-4694-abb3-dc97522e51d9_e10257d3-7a22-4bb1-9ad3-b25df01f4134/58da2c13-5ed4-4485-9625-fb87b369e6b4/` (installed 1.2.3: `.claude-plugin/plugin.json`, `CHANGELOG.md`, `skills/`)
- Proposal doc https://claude.ai/artifact/YNZBt94FhMT4k3r9gnS5wa (rev 29), read for its "Matt Pocock's skills" section and skill table
