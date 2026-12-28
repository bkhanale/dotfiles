# AGENTS.md — facts for AI agents working in this dotfiles repo

Scope: this repo only. chezmoi never copies this file elsewhere. Per-project
agent rules belong in that project's own `CLAUDE.md`/`AGENTS.md`.

## chezmoi

- chezmoi-managed. Source lives in `home/`; `.chezmoiroot` = `home`, so
  `home/dot_config/` → `~/.config/`.
- Never edit `~/.zshrc` (or any target) directly — edit the source under `home/`.
- Naming: `dot_foo`→`~/.foo`, `private_foo`→mode 0600, `executable_foo`→mode 0755,
  `foo.tmpl`→Go-template-rendered, `run_`→every apply, `run_once_`→once ever
  (keyed on script hash), `run_onchange_`→when script content changes.
- Verify after edits: `chezmoi apply` then `chezmoi diff` (must be clean).

### Templates

- Guard OS with `{{ if eq .chezmoi.os "darwin" }}` / `"linux"`. Both Arch and
  Debian are `"linux"`; split with `{{ if eq .chezmoi.osRelease.id "debian" }}`.
- User data: `.name`, `.email`, `.gpgKey`. Built-ins: `.chezmoi.os`,
  `.chezmoi.arch`, `.chezmoi.hostname`, `.chezmoi.homeDir`.
- **Pitfall:** `promptStringOnce` fails silently when `chezmoi init` runs from a
  bash script — prompts leave `chezmoi.toml` empty, then apply dies with
  `map has no entry for key "name"`. Fix (see `install.sh`): pre-write the
  `[data]` block via bash `read`, then `chezmoi init --apply` renders the full
  template and `promptStringOnce` returns the pre-written values.

## Shell on macOS: zsh, no framework

- Do not add oh-my-zsh/Prezto/any framework, powerline, or pure prompt. Prompt is
  Starship. Do not hard-code `~/` — use `$XDG_CONFIG_HOME`/`$XDG_DATA_HOME`/
  `$XDG_CACHE_HOME`/`$XDG_STATE_HOME`.
- `ZDOTDIR` is set in `~/.zshenv` (`home/dot_zshenv.tmpl`) → zsh loads config from
  `~/.config/zsh/`. Because `ZDOTDIR` is set *after* zsh already read `~/.zshenv`,
  `$ZDOTDIR/.zshenv` (`home/dot_config/zsh/dot_zshenv`) is never sourced — it is
  documentation only.
- `dot_zshrc` is thin: runs `compinit`, sources `conf.d/*.zsh` alphabetically,
  loads plugins, inits Starship, then sources per-machine overrides last.
- New zsh module: add `conf.d/mymodule.zsh`, one concern per file. Numeric prefix
  (`10_`) only when order matters. No conditional sourcing inside `conf.d/` — put
  the logic in the file.

- **Fast start: `zsh -ic exit` under 40 ms (about 18 ms).** Start no process in it. Use
  `_cached NAME COMMAND ARG...` (in `dot_zshrc`) for a tool that prints shell code: it
  runs the tool again only after an update of the tool (other path or change time), so a
  tool update needs no `chezmoi apply`. Do not use the modification time: packages set
  it to the time of the build. zsh compiles `conf.d/*.zsh` to `*.zsh.zwc` by itself.
- The Sentry CLI adds a line with `compinit` to `~/.zshenv` if its text is not there.
  `dot_zshenv.tmpl` has that text as a comment. Keep it.

### Per-machine overrides (never committed)

- `~/.config/zsh/secrets.zsh` — tokens/keys/passwords. `~/.config/zsh/local.zsh`
  — non-secret per-machine config (PATH, work aliases, env overrides).
- Both are gitignored AND in `home/.chezmoiignore`; both sourced at end of
  `dot_zshrc` (secrets first). `*.example` templates are committed.
- Two types of secrets. (1) Exported at shell start: plain `export` lines in
  `secrets.zsh`, written by hand. (2) On demand: Bitwarden Secrets Manager via
  `bws run -- <cmd>` or `bws secret get <id>`. No network call at shell start;
  do not add a startup fetch or cache. `BWS_ACCESS_TOKEN` (machine account) is a
  type-1 secret; `BWS_SERVER_URL` (non-US region) and `BWS_PROJECT_ID` go in
  `local.zsh`. `conf.d/bws.zsh` has pass-like helpers: `bws-ls`, `bws-show KEY`,
  `bws-insert KEY`, `bws-edit KEY`. Keys are UPPER_SNAKE_CASE.
- Never commit real secrets. A new tracked config that needs an env var:
  document it in `secrets.zsh.example` (secret) or `local.zsh.example` (not).
  Do not bake a default into `conf.d/*`.

## Shell on Linux: bash

- macOS has zsh, Linux has bash. The OS decides, in `home/.chezmoiignore`. A file for one
  shell only goes in its block there.
- The old zsh files stay on a machine that had zsh. chezmoi does not manage them there.
- t3os and tool installers also write `~/.bashrc` and `~/.bash_profile`. The `modify_`
  scripts keep every line that is there. Do not replace these files.
- **Non-interactive shells load only PATH** (lines at the top of `~/.bashrc`), and
  `secrets.zsh` only with the kind `agent`. On other machines only an interactive shell
  loads `secrets.zsh`, so agents do not get the tokens. Keep this difference.
  Add nothing before the "not interactive" guard. `~/.bash_profile`
  and `environment.d/50-login-shell.conf` make `bash -lc` fast. Do not set
  `BASH_ENV`: t3os uses it. A bare `bash -c` with no environment reads no file.
- Interactive: `dot_config/bash/interactive.bash.tmpl`. It includes `exports.zsh`,
  `aliases.zsh`, `functions.zsh` and `bws.zsh` from `conf.d/`, so these four must be
  valid in bash and zsh.
- Start no process in it. Output of `tool init` comes from `_cached`, which runs the tool
  again when its program is another file. `tools.bash.tmpl` has only colors and lesspipe.
- `_direnv` starts direnv only below a folder with an `.envrc`. `nvm` loads when you call it.
- Not used, for speed: ble.sh (+108 ms), atuin, `mise activate` and `direnv hook` (work at
  each prompt). Limits: `bash -c` 5 ms, `bash -ic` 15 ms, first prompt 50 ms, next
  prompt 20 ms.
- `~/.config/bash/local.bash` (not tracked) is the bash version of `local.zsh`.
  The secrets file is `~/.config/zsh/secrets.zsh` for both shells.
- `bw-get`, `bw-signin` (= `bw-unlock`) and `bw-lock` are bash scripts in
  `dot_local/bin`, only where the Bitwarden CLI is installed.

## Machine kind `agent`

- `kind = "agent"` in the chezmoi `[data]` means: t3os supplies a part of the setup. It
  does not select the shell. `chezmoi init` keeps the value and asks no question.
- It leaves out: Node and ccstatusline from mise and npm, agent-browser, and the Codex,
  Antigravity, GnuPG, Ghostty and ccstatusline config. It merges the Claude settings into
  the file of t3os and loads `secrets.zsh` in all shells, also with a Claude hook. It sets
  the umask of chezmoi.
- Proof that a change does not touch another type of machine: compare `chezmoi archive` of
  main and of the branch.
- Do not run `install.sh` on an agent machine.

## Platform differences

Package sources: macOS `Brewfile`, Arch `packages.arch.txt`, Debian/Ubuntu
`packages.debian.txt`. `install.sh` routes Linux by `/etc/os-release`:
`ID`/`ID_LIKE` = arch → arch branch, = debian/ubuntu → debian branch.

| Concern | macOS | Arch | Debian/Ubuntu |
|---|---|---|---|
| pinentry | pinentry-mac | pinentry-curses | pinentry-curses |
| chezmoi | brew | pacman | upstream installer → `~/.local/bin`, then mise |
| starship/zoxide/zellij/fzf/eza/bat/fd/ripgrep/delta/lazygit/direnv/jq/shellcheck | brew | pacman | mise (see below) |
| neovim | brew | pacman | mise (need ≥0.11 for `vim.lsp.config`) |
| gh / nodejs | brew (gh only) | pacman | vendor apt repos: GitHub CLI, NodeSource LTS (bundles npm; never list Debian `npm`) |
| Node | mise (brew) | pacman | mise. `/usr/bin/node` (NodeSource) is only for services |
| native build deps | Xcode CLT | base-devel | build-essential |
| ghostty | brew cask | pacman | not packaged (install manually only if local terminal wanted) |
| cmux | brew cask (macOS-only) | — | — |
| bws (Bitwarden Secrets Manager CLI) | official installer (`bws.bitwarden.com/install`) | same | mise |

Debian also compiles `terminfo/ghostty.terminfo` into `~/.terminfo` for SSH
sessions with `TERM=xterm-ghostty`.

## mise (Debian/Ubuntu only)

- `home/dot_config/mise/conf.d/dotfiles.toml.tmpl` is the list for all machines.
  `~/.config/mise/config.toml` is not tracked: `mise use -g` writes to it, it holds the
  tools of one machine only, and it wins.
- No 24-hour wait, newest stable releases, no asdf or vfox plugins (they are third-party
  code). Keep the checks of checksums and signatures on.
- **An unknown setting is fatal for an old mise, also for `node`.** So
  `run_onchange_before_update-mise.sh.tmpl` updates mise before the config arrives.
- `mise-links` puts the global tools in `~/.local/bin`, which all shells and agents have
  on PATH. No `mise activate`: it costs 7 ms at each prompt, and agents do not get it.
- `node`, `npm` and `npx` are links to mise (shims, +8 ms), so they follow
  `.node-version` and `.nvmrc`. A missing version is installed at the first use. For one
  version in all repositories, put `idiomatic_version_file_enable_tools = []` in
  `config.toml`: then `mise-links` links Node directly.
- nvm loads only when you call `nvm`. Its versions stay in `~/.nvm`.
- `yq` stays the apt package. The `yq` of mise is a different program.

## mise (macOS)

- mise supplies only Node, and Homebrew supplies the other tools. The default is the newest
  Node. `.nvmrc` and `.node-version` select the version of a project.
- `run_onchange_after_install-mise-node.sh.tmpl` links `node`, `npm` and `npx` in
  `~/.local/bin` to mise. Do not put the shims folder first: it also has shims for Python,
  Ruby and Java if mise has them.
- `~/.local/bin` must come before Homebrew, whose Node is a dependency of other formulas.
  `brew shellenv` (`exports.zsh`) and path_helper (`.zprofile`) change that order.
- `corepack` in `~/.local` supplies pnpm and yarn, because Node 25 and later do not have it.
- Node before version 16 has no Apple Silicon build. It needs Rosetta and an x64 build.

## SSH

- `dot_config/ssh/private_reuse.conf` keeps the GitHub connection open for 60 seconds. It is off
  until `~/.ssh/config` (not tracked) includes it. Never include it on a machine with
  more than one key for the same host and user.

## AI coding agents (Claude Code + OpenCode + Codex + Antigravity CLI)

- Tracked configs: `dot_claude/settings.json.tmpl` (+`keybindings.json`),
  `dot_config/ccstatusline/settings.json`, `dot_config/opencode/{opencode.json.tmpl,tui.json}`,
  `dot_codex/private_{config.toml.tmpl,plan.config.toml,review.config.toml}`,
  `dot_gemini/antigravity-cli/private_settings.json.tmpl`.
- One source of truth: `CLAUDE.md` and `GEMINI.md` are thin `@AGENTS.md` imports.
  OpenCode lists `AGENTS.md`/`CLAUDE.md` in `instructions`; Codex and Antigravity
  CLI auto-load `AGENTS.md`.
- **Not tracked (intentional):** the `claude`/`opencode`/`codex`/`agy` binaries
  (self-updating installers) and all runtime state under `~/.claude`/`~/.codex`/
  `~/.gemini/antigravity-cli` (sessions, conversations, projects, history,
  caches, `auth.json`, tokens). API keys live in `secrets.zsh`; Codex login in
  `~/.codex/auth.json`.
- **Local-only, never commit:** Claude and Antigravity hooks/skills/plugins/marketplaces
  (gitignored: `home/dot_claude/{hooks,skills}/`, `home/dot_gemini/antigravity-cli/{hooks,skills}/`)
  and MCP server definitions for any agent. Skills/rules are managed in a separate repo.
- Schemas (validate against, don't guess keys — some silently reject unknown
  fields): Claude `json.schemastore.org/claude-code-settings.json`; OpenCode
  `opencode.ai/config.json` (models are `provider/model`); Codex
  `developers.openai.com/codex/config-schema.json`; Antigravity CLI
  `antigravity.google/docs/cli/settings/` (reference: `antigravity.google/docs/cli/reference/`).
- **Runtime keys (Codex & Antigravity):** both programs write to their own config
  (`projects.*.trust_level`, `hooks.state`, `tui.*`, `trustedWorkspaces`). The templates
  put the tracked settings on top of the file that is there, so an apply keeps these
  keys. Edit settings in `home/.chezmoitemplates/{codex-config.toml,antigravity-settings.json}`.
  A key that you delete there stays on the machines: delete it there by hand.
- Claude settings = tracked base + local overlay. Edit settings in
  `home/.chezmoitemplates/claude-settings.json`. `permissions.allow/deny` and
  `autoMode` live only in `~/.config/claude/settings.local.json` (never
  committed; template `settings.local.json.example`). `dot_claude/settings.json.tmpl`
  deep-merges the overlay on apply (overlay wins, lists replace). Claude Code
  has no user-level `settings.local.json`, hence the chezmoi merge.
- **Write-back pitfall (Claude):** "always allow" clicks and `/config` write to
  `~/.claude/settings.json`. If `chezmoi diff` shows them, copy permission
  rules into the overlay and other keys into the base, then apply.
- Auto mode drops blanket allow rules (`Bash`, `Bash(*)`, interpreters, `Agent`).
  Per-command rules (`Bash(gh *)`) survive. `mcp__*` is not a valid allow rule;
  list each server (`mcp__<server>`).
- ccstatusline: configured in Claude Code statusline; renderer uses the global
  `ccstatusline` executable (npm-installed separately). Antigravity CLI uses its
  own built-in native statusline.


## Ghostty

- `~/.config/ghostty/config` from `config.tmpl`. Format is `key = value`, not TOML.
- **Verify keys — website docs are incomplete.** Authoritative:
  `ghostty +show-config --default --docs` (every key), `+list-keybinds --default`,
  `+show-config` (validate). If a key isn't in `--default --docs`, it doesn't exist.
  Non-existent keys people assume: `audible-bell` (use `bell-features`),
  `dynamic-title` (comes via `shell-integration-features = title`).
- Startup-only (reload won't apply; need full quit): `macos-titlebar-style`,
  `macos-option-as-alt`, font selection, `shell-integration` mode, `command`.
- macOS native tabs (`Cmd+T`) need `macos-titlebar-style` = native/transparent/tabs;
  `hidden`/`window-decoration = none` silently disables tabs.
- Keybind syntax: raw bytes `keybind = shift+enter=text:\x1b\r`; action
  `keybind = super+grave_accent=toggle_quick_terminal`. Don't rebind macOS defaults.

## cmux (macOS-only, 14+)

- Ghostty-based terminal, installed as auto-updating brew cask; runs alongside
  Ghostty (not a replacement). Excluded off darwin via `home/.chezmoiignore` guard.
- **Reads the same `~/.config/ghostty/config`** — never duplicate terminal
  settings (font, colors, keybinds) into `cmux.json`.
- `dot_config/cmux/cmux.json` is JSONC, cmux-only settings with no Ghostty
  equivalent. Kept deliberately thin.
- Don't guess keys: the auto-created `~/.config/cmux/cmux.json` template is the
  version-matched key list; schema at
  `raw.githubusercontent.com/manaflow-ai/cmux/main/web/data/cmux.schema.json`.
  Validate `cmux config doctor`; reload both configs `cmux reload-config`. Back up
  before hand-editing. cmux `shortcuts` are app-actions only — raw-byte terminal
  binds stay in Ghostty config.

## Rex (multiplexer)

- `dot_config/rex/init.lua` (Lua 5.1), deployed on macOS and Linux. The Rex
  **server** reads it, so it must be on the server's machine. Override path with
  `REX_CONFIG` (server environment).
- Holds only key bindings, key modes, custom actions and hosts. Theme/font are
  app settings. Default client shortcuts are kept on purpose; the file is a scaffold.
- No `rex.host` entries in tracked files (hostnames). Add hosts in the app.
- No file watch: validate `rex config check`, apply `rex config reload`, inspect
  `rex keymap`. Action names come from the client: `rex -C <label> actions`.
- Not in Brewfile: no cask exists, and brew formula `rex` is a different tool.
- Docs: `superlogical.com/rex/docs.md` (append `.md` to any docs page).

## Tinycast (macOS-only)

- Launcher app, brew cask (auto-updating). Settings live in the defaults domain
  `com.abueammar.tinycast`, not in a file.
- `home/run_onchange_after_tinycast-defaults.sh.tmpl` writes the tracked keys
  with `defaults write` (darwin guard renders it empty elsewhere). Do not track
  the plist: it holds runtime state (window frames, status items, DB IDs).
- Capture an in-app change: `defaults read com.abueammar.tinycast`, copy the
  value into the script. Restart Tinycast after apply.
- Not tracked: snippets (`~/Library/Application Support/com.abueammar.tinycast/
  Snippets/*.md`, they contain org URLs) and quicklinks (SQLite).

## Brewfile

- Do NOT add `tap "homebrew/bundle"` (deprecated; `brew bundle` is built in).
- Casks go at the bottom after all `brew` lines. Verify with `brew bundle`.

## GPG

- **Perms pitfall:** after chezmoi touches `~/.gnupg`, keyboxd may go read-only
  (`Attempt to write a readonly SQL database`). Fix (install.sh does this):
  `chmod 700 ~/.gnupg`; dirs 700, files 600; `gpgconf --kill all`.
- Signing: `git commit` `Inappropriate ioctl for device` → ensure `GPG_TTY=$TTY`
  (exported in `conf.d/exports.zsh`; in bash only if `gpgKey` is set). pinentry missing → `gpgconf --kill gpg-agent`.
- Key model: one GPG key per device; private keys never leave their device.
  `gpgKey` is the git signing key.
- Secrets manager is Bitwarden Secrets Manager (`bws`), not `pass`. See
  "Per-machine overrides" for the two types of secrets.

## install.sh

Single bootstrap for all OSes. Non-destructive — backs up (`.pre-chezmoi.bak`,
`cp -p`), never deletes. Idempotent/re-runnable; each step short-circuits.
Tools install at their latest version with the tool's own recommended
method. Never pin a version. Runs `chezmoi init --apply --force` (init renders full `chezmoi.toml`; force
avoids TTY prompts). Deliberately does NOT remove version managers/oh-my-zsh/etc.
or extract secrets from old configs. Don't add a removal step — back up, don't delete.

**Bash land-mines (all fixed; keep them fixed):**
- Bare `return` after `[[ ]] || ...` propagates exit 1 under `set -e` → write
  `return 0` when early-exit is the success path.
- `read -r` on closed stdin returns 1 → `set -e` aborts silently. Guard `[[ -t 0 ]]`
  or accept env vars (`CHEZMOI_NAME`/`CHEZMOI_EMAIL`/`CHEZMOI_GPG_KEY`).
- `chezmoi init --apply` without `--force` in non-tty mode prompts and fails.
- Give each `curl` that is not necessary on all machines a time limit, or skip it. A font
  download with no limit stopped the setup of a server.

**No question without a flag.** `CHEZMOI_NAME`, `CHEZMOI_EMAIL` and `CHEZMOI_GPG_KEY` make
a run with no terminal complete. Test a change of the setup in an
empty `debian:13` container with a sudo user, two times in a row. It needs about 2 minutes.

## Neovim

`home/dot_config/nvim/`, entry `init.lua`, plugins via lazy.nvim (bootstrapped in
`lua/plugins.lua`). No plugin-manager install scripts outside `plugins.lua`.

## Conventions

- Git commits: use Conventional Commits only; do NOT add `Co-Authored-By`
  trailers.
- Shell scripts: `shellcheck`-clean. A local pre-commit hook (`.githooks/pre-commit`,
  enable with `git config core.hooksPath .githooks`) lints staged `*.sh`.
- Portability: no personal names, usernames, private hostnames, org names, or
  service endpoints in tracked files — those go in `local.zsh`. Use placeholders
  (`your-github-user`, `example.com`, `my-project`) in examples.

## agent-browser

- `home/run_onchange_after_install-agent-browser.sh` installs the latest
  `agent-browser` npm package into `~/.local` (no sudo, independent of nvm),
  then its Chrome for Testing. It runs again only when the script changes.
  To upgrade: `npm install -g --prefix ~/.local agent-browser@latest`.
- Linux: it adds `--with-deps` (apt system libraries) only when `sudo -n`
  works. Otherwise run `agent-browser install --with-deps` once by hand.
- The rules repo (`rules/common/browser.md`) and the skills repo
  (`bk-agent-browser`) tell agents when and how to use it.
