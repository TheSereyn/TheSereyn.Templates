# Installing a plugin at project scope (claude-plugins-official) from a dev container

Researched 2026-12-21 against the code.claude.com docs and the Claude Code CHANGELOG. Claude Code version on this machine: `2.1.353 (Claude Code)`, which is also the newest changelog entry.

## Summary

- **`enabledPlugins` in `.claude/settings.json` does not install anything.** It turns the plugin on for everyone in the repo, but each clone still has to run `claude plugin install <name>@<marketplace> --scope project`. Until that runs, `/plugin` shows an "isn't installed here" error. The trust dialog doesn't install it either. `claude-plugins-official` needs no `extraKnownMarketplaces` entry.
- **`claude plugin install … --scope project` is a plain shell command, and it can run from a script.** The docs don't mention sign-in or folder trust for it, and the experiment confirmed neither is needed: no TTY, no credentials, a fresh config dir, exit 0. A TTY or `--yes` is only needed when the plugin's marketplace entry runs a command or uses a `headersHelper`, and the experiment showed mattpocock-skills needs neither.
- **The official marketplace auto-updates by default.** You can control this per marketplace (`autoUpdate` on its `extraKnownMarketplaces` entry, or the `/plugin` toggle). `DISABLE_AUTOUPDATER`, `DISABLE_UPDATES` or `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` turn it off everywhere, and `FORCE_AUTOUPDATE_PLUGINS=1` turns it back on.
- **There is a newer route for baking plugins into an image:** `CLAUDE_CODE_PLUGIN_SEED_DIR`. You build a read-only plugins directory into the image, and the plugins are still enabled through `enabledPlugins`. Managed settings (`/etc/claude-code/managed-settings.json`) can also force-install plugins. The dev container feature has no plugin options in the docs.

## 1. What `enabledPlugins` in project `.claude/settings.json` does by itself

**Documented behaviour**

- **It enables the plugin but doesn't download it.** "Project scope: … The entry goes in `.claude/settings.json`, which you commit. Committing that entry turns the plugin on for your collaborators but doesn't download it to their machines. Each collaborator also runs `claude plugin install <name>@<marketplace> --scope project` once per clone." (https://code.claude.com/docs/en/discover-plugins, *Choose an install scope*)
- **It doesn't load until installed.** "By default, a plugin enabled only in your project's `.claude/settings.json` doesn't load at session start until you install it on your machine." The `/plugin` **Errors** tab shows a line ending in `isn't installed here`. (https://code.claude.com/docs/en/plugins/loading, *Enabled in project settings but not installed*)
- **External sources are never fetched because of project settings.** "Claude Code fetches a plugin with an external source only when one of these sources sets the plugin to `true`: Your user settings; A `.claude/settings.local.json` that git doesn't track; The `--settings` flag; Managed settings." The project `.claude/settings.json` is **not** on that list. (same page and section)
- **The guidance line tells the user what to run.** The error reads: `Run claude plugin install <name>@<marketplace> --scope project to install it for this project`. "A repository's settings can enable a plugin for everyone who opens it, but they don't install it." (https://code.claude.com/docs/en/plugins/troubleshooting, *Plugin is on in project settings but isn't installed here*)
- **Per-repository requirement, stated again:** "Setting `enabledPlugins` in the repository doesn't install the plugin. Once the marketplace is registered, ask each contributor to run `claude plugin install <name>@<marketplace> --scope project`." (https://code.claude.com/docs/en/plugins/org, *Require plugins per repository*)
- **The changelog confirms the current behaviour:**
  - 2.1.349: "Changed interactive sessions to stop loading uninstalled plugins from a project's `enabledPlugins` when its `extraKnownMarketplaces` are set up. Install them, or run `/reload-plugins`."
  - 2.1.349: "Changed startup to stop downloading a plugin from your own `enabledPlugins` when only the project declares its marketplace…; run `claude plugin install`."
  - Source: https://github.com/anthropics/claude-code/blob/main/CHANGELOG.md

**Trust prompt?**

- **Only `extraKnownMarketplaces` waits for trust.** It applies only after the folder is trusted. `enabledPlugins` itself is read at session start:

  | Surface | Repository `.claude/settings.json` |
  | :- | :- |
  | Terminal, interactive | "`extraKnownMarketplaces` applied after trust; `enabledPlugins` applied at session start" |
  | `-p` and CI | "`extraKnownMarketplaces` in trusted folders only; `enabledPlugins` applied" |

  (https://code.claude.com/docs/en/plugins/org, *When each surface applies the plugin keys*)
- **Untrusted folders ignore the marketplace entries silently.** "The `extraKnownMarketplaces` entries apply only in a folder the contributor has trusted, and in an untrusted folder Claude Code ignores them without a message." For `-p` runs they apply only if trust was accepted interactively or `hasTrustDialogAccepted` is set in `~/.claude.json`. (same page, *Require plugins per repository*)
- **The permissions page agrees.** Its *What runs before you trust a folder* table lists `extraKnownMarketplaces` entries from the repository as "Not used" until trusted. (https://code.claude.com/docs/en/permissions, *What runs before you trust a folder*)
- **Project plugins load only after the trust check.** "A project-scope plugin … loads only after the same trust check that applies to project allow rules in `.claude/settings.json`. Trusting a parent folder or running with `-p` isn't enough." (https://code.claude.com/docs/en/plugins/loading, *Trust check and component limits for repository plugins*)
  - **Implication:** an installed project plugin still loads only after the user accepts the trust dialog for that folder.
  - The trust dialog does **not** offer to install the plugin. The troubleshooting page says nothing about any install prompt on trust.

**Does it need `extraKnownMarketplaces`? Is claude-plugins-official known by default?**

- **No `extraKnownMarketplaces` entry is needed for the official marketplace.** "Anthropic's official marketplace `claude-plugins-official` needs no `extraKnownMarketplaces` entry when `enabledPlugins` sets one of its plugins to `true`. That `name@claude-plugins-official` entry declares the marketplace by itself, wherever these keys apply." (https://code.claude.com/docs/en/plugins/org, *Require a marketplace and its plugins*)
- **It is registered automatically, but only in an interactive terminal session.** "Claude Code adds Anthropic's official marketplace for you the first time you start an interactive terminal session." (https://code.claude.com/docs/en/discover-plugins, *Install a plugin*, Terminal tab)
- **A `-p` run never registers it.** "The official marketplace registers itself only in an interactive terminal session… A `-p` run or a terminal attached to a cloud session never registers it." (https://code.claude.com/docs/en/plugins/org, *Allow the official marketplace and your own*)
- **Auto-registration can be disabled.** `CLAUDE_CODE_DISABLE_OFFICIAL_MARKETPLACE_AUTOINSTALL=1` turns it off. (https://code.claude.com/docs/en/env-vars)
- **The docs tell setup scripts to add the marketplace first.** "On a machine where no one has opened an interactive Claude Code session yet, the official marketplace isn't registered, so a script that installs from it runs `claude plugin marketplace add anthropics/claude-plugins-official` before the install." (https://code.claude.com/docs/en/discover-plugins, *Install from your shell*)
  - However, 2.1.345 in the changelog says: "Fixed `claude plugin install` failing for official plugins on a computer where you had never opened Claude Code."
  - The experiment below showed 2.1.353 adds the marketplace on its own during `claude plugin install …@claude-plugins-official`.

## 2. Running `claude plugin install <plugin>@claude-plugins-official --scope project` from a script

**Documented behaviour**

- **It is meant for scripts.** "Run `claude plugin install` in your shell to install a plugin without starting a Claude Code session, for example from a setup script." (https://code.claude.com/docs/en/discover-plugins, *Install from your shell*)
- **A prompt appears only for `command`-source or `headersHelper` plugins.** "Most plugins install without a prompt. For a plugin whose marketplace entry runs a command to install it or sets a `headersHelper` for its download, Claude Code first prints the command and asks `Run this command now? [y/N]`."
  - Without a TTY: "stdin or stdout isn't a TTY, and you pass neither `-y` nor `--accept-command`: the install is refused … exit code is `1`." This applies only to those prompting plugins.
  - `-y` "is ignored when the command runs inside a Claude Code session, such as from the Bash tool or a hook".
  - Source: https://code.claude.com/docs/en/plugins/cli-reference, *plugin install*
- **Exit codes:** `0` on success and `1` on failure. An already-installed plugin prints `Plugin "…" is already installed (scope: project)` with exit `0`. `--json` prints a machine-readable result on the last line of stdout. (same page, *claude plugin commands*, *plugin install*)
- **Sign-in:** none of the install, cli-reference or troubleshooting pages names Claude sign-in as a requirement for `claude plugin install`.
  - The troubleshooting page deals only with git credentials for cloning private marketplaces. (https://code.claude.com/docs/en/plugins/troubleshooting)
  - Claude sign-in matters only for **synced** claude.ai plugins (`@synced`), which are a separate mechanism. (https://code.claude.com/docs/en/plugins/loading, *Sign-in requirements for terminal sync*)
- **Trusted folder:** no doc puts a trust requirement on `claude plugin install`. Trust governs `extraKnownMarketplaces` and whether a project plugin **loads** in a session (section 1). It does not govern the install command.
- **Network:** GitHub `owner/repo` sources check SSH first and fall back to HTTPS. Set `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1` to skip the SSH check in containers. The clone timeout defaults to 120 s (`CLAUDE_CODE_PLUGIN_GIT_TIMEOUT_MS`). (https://code.claude.com/docs/en/discover-plugins, *Add a private marketplace*; https://code.claude.com/docs/en/env-vars)

**What `--scope project` writes**

- **Settings file:** `enabledPlugins` in `<cwd project>/.claude/settings.json`. "`--scope` takes `user`, `project`, or `local`, and names the settings file the command writes to." (https://code.claude.com/docs/en/plugins/cli-reference, *claude plugin commands*; https://code.claude.com/docs/en/discover-plugins, *Choose an install scope*)
- **Plugin files and records:** under the plugins root, which is `~/.claude/plugins`, or `$CLAUDE_CONFIG_DIR/plugins` when that variable is set. `CLAUDE_CODE_PLUGIN_CACHE_DIR` overrides it.
  - `known_marketplaces.json` (per user)
  - `installed_plugins.json` (with `scope`, `installPath`, `version`)
  - `marketplaces/<name>/` (the marketplace clone or snapshot)
  - `cache/<marketplace>/<plugin>/<version>/` (the plugin files)
  - `data/<plugin-id>/` (persistent data)
  - Source: https://code.claude.com/docs/en/plugins/loading, *Check which stage a plugin reached* and *Find plugins on disk*
- **`CLAUDE_CONFIG_DIR` moves everything.** "All settings, session history, and plugins are stored under this path." (https://code.claude.com/docs/en/env-vars, `CLAUDE_CONFIG_DIR`)
- **Node dependencies:** when the cached plugin has `package.json` and a lockfile, Claude Code runs `npm ci --ignore-scripts` into the cached copy at install time. The timeout is 60 s, and the package manager must be on PATH. (https://code.claude.com/docs/en/plugins/loading, *Node.js package dependencies*)
- **Loading:** start a new session or run `/reload-plugins`. 2.1.337: "an open session can now load [plugins installed by `claude plugin install` in another terminal or by a SessionStart hook] without `/reload-plugins`." (https://code.claude.com/docs/en/discover-plugins; CHANGELOG)

## 3. Auto-update for the official marketplace

- **Default:** "On by default: `claude-plugins-official` and the other official marketplace names except `knowledge-work-plugins` and `first-party-plugins`… Off by default: most other marketplaces." (https://code.claude.com/docs/en/discover-plugins, *Keep plugins updated*)
- **When it runs:** "In an interactive session, after you send your first message, Claude Code waits a random delay of up to ten minutes. It then refreshes every marketplace with auto-update on and updates the plugins installed from them on disk." New versions load after `/reload-plugins` or at the next start. (https://code.claude.com/docs/en/plugins/loading, *When auto-update runs*)
- **How it is decided:** the first of these that applies wins:
  1. `autoUpdate` on the marketplace's `extraKnownMarketplaces` entry in a settings file
  2. `autoUpdate` in `known_marketplaces.json` (written by the `/plugin` → Marketplaces toggle)
  3. The default
  
  (same page, *Which marketplaces and plugins auto-update*)
- **Environment variables:** "If you set … `DISABLE_UPDATES=1`, `DISABLE_AUTOUPDATER=1`, or `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1`, auto-update is off for every marketplace and the auto-update toggle is hidden, unless you also set `FORCE_AUTOUPDATE_PLUGINS=1`." (same section; variables described at https://code.claude.com/docs/en/env-vars)
- **Fleet-wide policy:** put `DISABLE_AUTOUPDATER` in the managed `env` block, and add `FORCE_AUTOUPDATE_PLUGINS` to keep plugin updates while stopping CLI updates. A managed `extraKnownMarketplaces` entry with `autoUpdate` set locks the user's toggle. (https://code.claude.com/docs/en/plugins/org, *Set update policy*)
- **Manual update:** `claude plugin update <plugin>@<marketplace>`. Running `claude plugin marketplace update` with no name refreshes catalogs only. (https://code.claude.com/docs/en/discover-plugins, *Update plugins now*)
- **Relevance to this repo:** the template's dev container docs example sets `DISABLE_AUTOUPDATER=1` in `containerEnv` to stop CLI updates (https://code.claude.com/docs/en/devcontainer, *Enforce organization policy*). If a template does that, plugin auto-update stops too, unless `FORCE_AUTOUPDATE_PLUGINS=1` is also set.

## 4. Newer ways to seed plugins into containers

- **`CLAUDE_CODE_PLUGIN_SEED_DIR` (documented, current):**
  - **What it is:** "Path to one or more read-only plugin seed directories… Use this to bundle a pre-populated plugins directory into a container image. Claude Code registers marketplaces from these directories at startup and uses pre-cached plugins without re-cloning." (https://code.claude.com/docs/en/env-vars)
  - **How it works:** build the seed at image build time with `CLAUDE_CODE_PLUGIN_CACHE_DIR=/opt/claude-seed claude plugin marketplace add …` and `… claude plugin install …`. Then set `CLAUDE_CODE_PLUGIN_SEED_DIR=/opt/claude-seed` at runtime. (https://code.claude.com/docs/en/plugins/org, *Seed containers and CI*)
  - **Rules:** the seed's plugins "aren't enabled on their own. Set `enabledPlugins` … in managed settings or in the repository's `.claude/settings.json`." Seeds are read-only and auto-update is forced off for them. (same section)
  - **No install step needed:** "In a seed directory: you have nothing to run." (https://code.claude.com/docs/en/plugins/loading, *Enabled in project settings but not installed*)
  - **Changelog:** multiple seed dirs added; 2.1.325 fixed a seed-dir `WorktreeCreate` hook bug.
- **Managed settings:** `/etc/claude-code/managed-settings.json` (or `managed-settings.d/`) with `extraKnownMarketplaces` + `enabledPlugins`. "Claude Code registers the marketplace and installs the … plugins at the start of the user's next session", and users can't disable them.
  - The devcontainer docs show copying that file in from the Dockerfile, while noting anyone with repo write access can change it.
  - Sources: https://code.claude.com/docs/en/plugins/org, *Require a marketplace and its plugins*; https://code.claude.com/docs/en/devcontainer, *Enforce organization policy*
- **Plugins in your user settings, or an untracked `settings.local.json`, are fetched automatically.** Writing `enabledPlugins` to `$CLAUDE_CONFIG_DIR/settings.json` (user scope) gets the plugin downloaded at session start. Project scope doesn't (section 1). (https://code.claude.com/docs/en/plugins/loading, *Enabled in project settings but not installed*; CHANGELOG 2.1.347)
- **Dev container feature:** the devcontainer page documents no plugin-related feature options. The feature "installs the latest Claude Code" and the Claude Code VS Code extension. (https://code.claude.com/docs/en/devcontainer, *Add Claude Code to your dev container*)
- **Synced claude.ai plugins** reach a terminal session after sign-in, but they are per-account, not per-repo. (https://code.claude.com/docs/en/plugins/loading, *Plugins synced from claude.ai*)

## Experiment (OBSERVED, not documentation)

**Setup**

- Claude Code `2.1.353`. Every command ran under `env -i` with only these variables:
  - `HOME=<throwaway>`
  - `PATH=<node bin>:/usr/local/bin:/usr/bin:/bin`
  - `CLAUDE_CONFIG_DIR=<mktemp dir in scratchpad>`
  - `TERM=dumb`
- That means no `CLAUDECODE` variable, no API key, OAuth token or credentials file, and stdin `</dev/null`.
- The working directory was a fresh throwaway project dir (not trusted, no `.claude.json` project entry).
- The real config (`/home/vscode/.claude`: `plugins/*`, `settings.json`) had matching SHA-256 sums before and after: "REAL CONFIG UNCHANGED". The isolated dir received its own `.claude.json` and `plugins/`, so `CLAUDE_CONFIG_DIR` was honoured.

**Run 1: fresh config, empty project**

```
$ claude plugin marketplace list
Configured marketplaces:
  ❯ anthropic-plugin-directory
    Source: Built in (Anthropic Directory)
[exit 0]

$ claude plugin install mattpocock-skills@claude-plugins-official --scope project
Adding marketplace "claude-plugins-official"…
Installing plugin "mattpocock-skills@claude-plugins-official"...✔ Successfully installed plugin: mattpocock-skills@claude-plugins-official (scope: project)
[exit 0]

$ claude plugin marketplace list
  ❯ anthropic-plugin-directory   Source: Built in (Anthropic Directory)
  ❯ claude-plugins-official      Source: GitHub (anthropics/claude-plugins-official)

$ claude plugin list
  ❯ mattpocock-skills@claude-plugins-official
    Version: 1.3.1
    Scope: project
    Status: ✔ enabled
```

**Files written in run 1**

- `<proj>/.claude/settings.json`: `{"enabledPlugins": {"mattpocock-skills@claude-plugins-official": true}}`
- `$CLAUDE_CONFIG_DIR/plugins/known_marketplaces.json`: `claude-plugins-official`, source `github anthropics/claude-plugins-official`, with no `autoUpdate` key (so the default applies, which is on).
- `$CLAUDE_CONFIG_DIR/plugins/installed_plugins.json`: `scope: "project"`, `version: "1.3.1"`, `gitCommitSha`, `projectPath: <proj>`, and `installPath: $CLAUDE_CONFIG_DIR/plugins/cache/claude-plugins-official/mattpocock-skills/1.3.1`.
- `$CLAUDE_CONFIG_DIR/plugins/marketplaces/claude-plugins-official/`: contains a `.gcs-sha` file and no `.git`. This suggests the official marketplace arrived as a downloaded snapshot rather than a git clone (inference).
- No `$CLAUDE_CONFIG_DIR/settings.json` was created. The implicit official-marketplace add was **not** declared in user settings.
- `.claude.json` gained `officialMarketplaceAutoInstallAttempted` / `officialMarketplaceAutoInstalled`, and no `projects` trust entry.
- The plugin ships `package.json` + `package-lock.json`. npm logs under the throwaway HOME show `npm ci --ignore-scripts …` running into the cache copy, as documented. **This needs npm on PATH and registry access.**

**Run 2: idempotency (same config and project)**

```
Installing plugin "mattpocock-skills@claude-plugins-official"...✔ Plugin "mattpocock-skills@claude-plugins-official" is already installed (scope: project)
[exit 0]
```

**Run 3: fresh config, project already committing `enabledPlugins` (the dev container case), git repo, `--json`**

```
{"command":"install","outcome":"ok","plugin":"mattpocock-skills@claude-plugins-official","pluginId":"mattpocock-skills@claude-plugins-official","scope":"project","message":"Successfully installed plugin: mattpocock-skills@claude-plugins-official (scope: project)"}
[exit 0]
```

- The existing `.claude/settings.json` was byte-identical afterwards, so there is no spurious diff in the repo.
- `claude plugin list --json` showed `"scope":"project","enabled":true,"projectEnabled":true`.

**Not tested:** whether the plugin's skills appear in a real session. That needs sign-in, and the docs say a project plugin loads only after the workspace trust dialog is accepted.

## Implications for a dev container `post-create.sh`

1. **Run the install directly in `post-create.sh`.** It works before sign-in and without folder trust (observed on 2.1.353):
   ```bash
   claude plugin marketplace add anthropics/claude-plugins-official >/dev/null 2>&1 || true   # belt-and-braces for older CLIs; docs recommend it
   claude plugin install mattpocock-skills@claude-plugins-official --scope project || echo "WARN: plugin install failed; run /setup or the command manually"
   ```
   - Run it from the workspace root so `--scope project` targets the repo's `.claude/settings.json`. The install record's `projectPath` is the cwd.
   - Don't let a failure (offline, GitHub rate limit) break container creation.
2. **Where it lands in this repo's container:** `base/.devcontainer/devcontainer.json` sets `CLAUDE_CONFIG_DIR=/home/vscode/.claude` on a per-container volume (`claude-code-config-${devcontainerId}`). The cache and records therefore persist across rebuilds, and a re-run is a no-op (exit 0, "already installed").
3. **Commit `enabledPlugins` to the template's `.claude/settings.json`.** The install then leaves the file unchanged. It's needed anyway, because project settings never cause an auto-download.
4. **First interactive launch:** the user still has to accept the folder trust dialog before the project plugin loads (https://code.claude.com/docs/en/plugins/loading, *Trust check…*). That's normal first-run UX, not an install step.
5. **Prerequisites:** npm must be on PATH (the plugin has a lockfile, and the feature installs Node). Network access to GitHub and the npm registry is needed. Consider `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1` when the container has no GitHub SSH key.
6. **Auto-update stays on by default for claude-plugins-official.** If a template adds `DISABLE_AUTOUPDATER=1`, also add `FORCE_AUTOUPDATE_PLUGINS=1` to keep plugin updates. Or pin by setting `autoUpdate: false` in an `extraKnownMarketplaces` entry.
7. **Fallbacks:**
   - (a) A `/setup` skill step that runs the same command.
   - (b) A SessionStart hook that runs it idempotently. 2.1.337 says plugins installed by a SessionStart hook load in the open session without `/reload-plugins`.
   - (c) A larger change: a `CLAUDE_CODE_PLUGIN_SEED_DIR` seed baked in the Dockerfile. This is fully offline at runtime, but auto-update is forced off and it adds a build-time step.

## Sources

- https://code.claude.com/docs/en/discover-plugins: *Choose an install scope*; *Install from your shell*; *Install a plugin* (Terminal tab); *Add a private marketplace*; *Keep plugins updated*; *Update plugins now*
- https://code.claude.com/docs/en/plugins/loading: *Check which stage a plugin reached*; *Plugins and marketplaces that aren't on disk at session start*; *Trust check and component limits for repository plugins*; *Enabled in project settings but not installed*; *Find plugins on disk*; *Node.js package dependencies*; *When auto-update runs*; *Sign-in requirements for terminal sync*
- https://code.claude.com/docs/en/plugins/org: *Require a marketplace and its plugins*; *Require plugins per repository*; *When each surface applies the plugin keys*; *Seed containers and CI*; *Allow the official marketplace and your own*; *Set update policy*; *Control matrix*
- https://code.claude.com/docs/en/plugins/cli-reference: *claude plugin commands*; *plugin install*; *plugin marketplace add*
- https://code.claude.com/docs/en/plugins/troubleshooting: *Plugin is on in project settings but isn't installed here*; *Plugin "<name>" not cached at <path>*; *Marketplace "claude-plugins-official" not found*
- https://code.claude.com/docs/en/permissions: *Project allow rules and workspace trust*; *What runs before you trust a folder*
- https://code.claude.com/docs/en/settings: *Settings files and who they affect*; *A committed key doesn't reach teammates*
- https://code.claude.com/docs/en/env-vars: `CLAUDE_CODE_PLUGIN_SEED_DIR`, `CLAUDE_CODE_PLUGIN_CACHE_DIR`, `CLAUDE_CODE_DISABLE_OFFICIAL_MARKETPLACE_AUTOINSTALL`, `CLAUDE_CODE_SYNC_PLUGIN_INSTALL`, `FORCE_AUTOUPDATE_PLUGINS`, `DISABLE_AUTOUPDATER`, `DISABLE_UPDATES`, `CLAUDE_CODE_PLUGIN_GIT_TIMEOUT_MS`, `CLAUDE_CODE_PLUGIN_PREFER_HTTPS`, `CLAUDE_CONFIG_DIR`
- https://code.claude.com/docs/en/devcontainer: *Add Claude Code to your dev container*; *Persist authentication and settings across rebuilds*; *Enforce organization policy*
- https://github.com/anthropics/claude-code/blob/main/CHANGELOG.md: entries 2.1.349 (two plugin changes), 2.1.347, 2.1.345, 2.1.339, 2.1.337, 2.1.331, 2.1.325, plus the `CLAUDE_CODE_PLUGIN_SEED_DIR` multi-dir entry
