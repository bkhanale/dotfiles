# dotfiles

Cross-platform dotfiles managed with [chezmoi](https://www.chezmoi.io/). Supports **macOS** (Homebrew), **Arch Linux** (pacman/yay), and **Debian / Ubuntu** (apt).

## Stack

| Concern | Tool |
|---|---|
| Dotfile manager | chezmoi |
| Shell | Zsh (XDG-clean, no oh-my-zsh); bash on [agent machines](#agent-machines) |
| Prompt | Starship (Tokyo Night Night) |
| Terminal | Ghostty |
| Multiplexer | Zellij |
| Editor | Neovim (lazy.nvim, minimal) |
| AI coding agents | Claude Code + OpenCode + Codex + Antigravity CLI (configs tracked, CLIs self-installed) |
| Colour theme | Tokyo Night Night |
| Font | FiraCode Nerd Font Mono |

---

## Quick Start

Replace `your-github-user` with the owner of your fork.

### Fresh macOS machine

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
brew install chezmoi
chezmoi init --apply your-github-user/dotfiles
```

### Fresh Arch Linux machine

```sh
sudo pacman -Syu --noconfirm git base-devel
# install yay (AUR helper)
git clone https://aur.archlinux.org/yay.git /tmp/yay && cd /tmp/yay && makepkg -si --noconfirm
# install chezmoi
yay -S --noconfirm chezmoi
chezmoi init --apply your-github-user/dotfiles
```

### Fresh Debian / Ubuntu machine

```sh
sudo apt-get update && sudo apt-get install -y curl git
# install chezmoi into ~/.local/bin
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"
chezmoi init --apply your-github-user/dotfiles
```

Or, the all-in-one bootstrap (installs apt packages and mise, then applies the dotfiles):

```sh
git clone https://github.com/your-github-user/dotfiles "$HOME/.local/share/dotfiles"
bash "$HOME/.local/share/dotfiles/install.sh"
```

For headless / SSH bootstrap (no tty), pre-seed the chezmoi data via env vars:

```sh
ssh host 'git clone https://github.com/your-github-user/dotfiles "$HOME/.local/share/dotfiles" && \
  CHEZMOI_NAME="Your Name" \
  CHEZMOI_EMAIL="you@example.com" \
  CHEZMOI_GPG_KEY="" \
  CHSH_TO_ZSH=1 \
  bash "$HOME/.local/share/dotfiles/install.sh"'
```

This asks no question. `CHSH_TO_ZSH=1` makes zsh the login shell and needs sudo without
a password. Leave it out to keep the login shell. An empty `CHEZMOI_GPG_KEY` means
commits without a signature.

After the apply, Git uses SSH for GitHub addresses, so the next step is an SSH key that
GitHub knows. The complete list of steps for a new VM is in the README of the
orchestrator repo, "Set up a machine".

> Ghostty is not packaged for Debian. For a local terminal, install it from
> [ghostty.org](https://ghostty.org/docs/install/binary).

### Already have chezmoi

```sh
chezmoi init --apply your-github-user/dotfiles
```

### Onto a machine with existing dotfiles

`install.sh` is non-destructive. Running it on a machine with an existing
`~/.zshrc`, `~/.zshenv`, etc. will:

- back each one up to `<file>.pre-chezmoi.bak` before chezmoi overwrites it
- copy `~/.zsh_history` into `$XDG_STATE_HOME/zsh/history` (the original is
  left in place — delete it whenever you're confident)
- leave version managers (nvm, pyenv, jenv, rvm), oh-my-zsh, and any other
  unrelated tooling completely alone — clean those up yourself when ready

```sh
git clone https://github.com/your-github-user/dotfiles "$HOME/.local/share/dotfiles"
bash "$HOME/.local/share/dotfiles/install.sh"
```

---

## Prerequisites

- A Nerd Font installed and selected in your terminal (FiraCode Nerd Font Mono recommended). `install.sh` installs it on macOS, Arch, and Debian with a display. A machine that you use over SSH does not need it
- A GPG key if you want signed commits (optional; leave blank when prompted)

---

## Repo Structure

```
dotfiles/
├── Brewfile                 # macOS package manifest (brew bundle)
├── packages.arch.txt        # Arch Linux package list (yay)
├── packages.debian.txt      # Debian / Ubuntu package list (apt)
├── terminfo/ghostty.terminfo # xterm-ghostty terminfo source — compiled by install.sh
├── install.sh               # one-command bootstrap (macOS / Arch / Debian)
├── home/                    # maps to ~/ via chezmoi
│   ├── .chezmoi.toml.tmpl   # chezmoi config — prompts for name/email/GPG key once
│   ├── dot_zshenv.tmpl      # sets ZDOTDIR, XDG vars
│   ├── modify_dot_bashrc    # agent machines: sources the bash setup, keeps all other lines
│   ├── dot_local/bin/       # agent machines: bw-get, bw-signin, bw-lock
│   ├── dot_config/
│   │   ├── bash/            # agent machines: interactive bash
│   │   ├── zsh/
│   │   │   ├── dot_zshenv         # placeholder; zsh reads ~/.zshenv, not $ZDOTDIR/.zshenv
│   │   │   ├── dot_zshrc          # thin bootstrap; sources conf.d/* + secrets.zsh + local.zsh
│   │   │   ├── secrets.zsh.example
│   │   │   ├── local.zsh.example
│   │   │   └── conf.d/            # modular config files sourced alphabetically
│   │   ├── starship.toml
│   │   ├── ghostty/
│   │   ├── zellij/
│   │   ├── nvim/
│   │   ├── git/
│   │   ├── opencode/        # OpenCode config (opencode.json, cli.json)
│   │   └── ccstatusline/    # Claude Code status-line config
│   ├── dot_claude/          # Claude Code base settings and keybindings
│   ├── dot_codex/           # Codex config + plan/review profiles → ~/.codex/
│   ├── dot_gemini/          # Antigravity CLI base settings → ~/.gemini/
│   └── dot_gnupg/
├── AGENTS.md                # shared project instructions (Codex and Antigravity read directly)
├── CLAUDE.md                # thin @AGENTS.md import for Claude Code
└── GEMINI.md                # thin @AGENTS.md import for Antigravity CLI
```

---

## Agentic Dev (Claude Code + OpenCode + Codex + Antigravity CLI)

All CLIs receive the same repo-root guidance: Codex and Antigravity CLI read
`AGENTS.md`, Claude Code reads the thin `CLAUDE.md` import, `GEMINI.md` provides
the equivalent thin import for Antigravity, and OpenCode declares `AGENTS.md` in
its instructions list.

| Tool | Source | Target |
|---|---|---|
| Claude Code | `home/dot_claude/settings.json` | `~/.claude/settings.json` |
| Claude keybindings | `home/dot_claude/keybindings.json` | `~/.claude/keybindings.json` |
| Claude statusline | `home/dot_config/ccstatusline/settings.json` | `~/.config/ccstatusline/settings.json` |
| OpenCode (config) | `home/dot_config/opencode/opencode.json` | `~/.config/opencode/opencode.json` |
| OpenCode (CLI) | `home/dot_config/opencode/cli.json` | `~/.config/opencode/cli.json` |
| Codex | `home/.chezmoitemplates/codex-config.toml` | `~/.codex/config.toml` |
| Codex profiles | `home/dot_codex/private_{plan,review}.config.toml` | `~/.codex/{plan,review}.config.toml` |
| Antigravity CLI | `home/.chezmoitemplates/antigravity-settings.json` | `~/.gemini/antigravity-cli/settings.json` |

### What this repo does NOT manage

- The `claude`, `opencode`, `codex`, and `agy` binaries themselves — all ship
  installers with built-in auto-update. PATH for Claude Code, OpenCode, and
  Antigravity CLI is set in `dot_zshenv` / `conf.d/exports.zsh`.
- Session state, credentials, plugin caches, history, and project/session data
  under `~/.claude/`, `~/.codex/`, and `~/.gemini/antigravity-cli/` — runtime data, never committed.
- User- or service-specific Claude / Antigravity hooks, skills, plugins, and marketplaces.
- MCP server definitions for any agent. Configure integrations locally
  on each machine instead of committing endpoints or credentials.
- Per-project `CLAUDE.md` / `GEMINI.md` / `AGENTS.md` — those live in each project repo.

To install the CLIs on a fresh machine:

```sh
# Claude Code (macOS / Linux)
curl -fsSL https://claude.ai/install.sh | bash

# OpenCode (macOS / Linux)
curl -fsSL https://opencode.ai/v2/install | bash

# Codex (macOS / Linux)
curl -fsSL https://chatgpt.com/codex/install.sh | sh

# Antigravity CLI (macOS / Linux)
curl -fsSL https://antigravity.google/install.sh | bash

# Status-line renderer (Claude Code & Antigravity CLI)
npm install -g --prefix ~/.local ccstatusline
```

---

## Per-Machine Overrides

Two files live at `~/.config/zsh/` for things that vary between machines.
Both are **gitignored** AND listed in `home/.chezmoiignore`, so `chezmoi apply`
will never overwrite them — edit them freely on each machine.

| File | For |
|---|---|
| `secrets.zsh` | Tokens, API keys, passwords (e.g. `GITHUB_TOKEN`, `OPENAI_API_KEY`) |
| `local.zsh`   | Non-secret per-machine config (PATH additions, work-only aliases, env overrides) |

Both are sourced from `dot_zshrc` after `conf.d/*`, so anything you set wins
over the tracked defaults. Get started by copying the examples:

```sh
cp ~/.config/zsh/secrets.zsh.example ~/.config/zsh/secrets.zsh
cp ~/.config/zsh/local.zsh.example   ~/.config/zsh/local.zsh
chmod 600 ~/.config/zsh/secrets.zsh
$EDITOR ~/.config/zsh/secrets.zsh ~/.config/zsh/local.zsh
```

Secrets are of two types. Put secrets that every shell needs as plain `export`
lines in `secrets.zsh`. Get all other secrets on demand from
[Bitwarden Secrets Manager](https://bitwarden.com/products/secrets-manager/)
with the `bws` CLI (from mise or `install.sh`). Only `BWS_ACCESS_TOKEN` must be
in `secrets.zsh`; then use `bws run -- <cmd>` to give a command its secrets.
No secret is fetched at shell start. For day-to-day use, `conf.d/bws.zsh` has
`pass`-like helpers: `bws-ls`, `bws-show KEY`, `bws-insert KEY` and
`bws-edit KEY`. Set `BWS_PROJECT_ID` in `local.zsh` for `bws-insert`.

The example files are intentionally generic — there is no canonical list of
expected variables. Add whatever your workflow needs.

---

## Updating Dotfiles

```sh
# on source machine — edit files, then push
chezmoi cd
# make changes…
git add -A && git commit -m "feat: ..." && git push

# on any machine — pull and apply
chezmoi update
```

Or edit-in-place and let chezmoi sync back to the source:

```sh
chezmoi edit ~/.config/zsh/conf.d/aliases.zsh
chezmoi apply
```

---

## Adding a New Machine

1. Install the platform package manager — Homebrew (macOS), `git` + `yay` (Arch), or `apt` (Debian / Ubuntu) — then run the quick-start commands above (or `bash install.sh` from a clone).
2. Copy the per-machine override examples (`secrets.zsh.example` → `secrets.zsh`, `local.zsh.example` → `local.zsh`) and fill in whatever you need.
3. Import your GPG key: `gpg --import private-key.asc`

---

## Agent Machines

A machine that runs AI agents (a PC with t3os) uses bash in place of zsh. Agents
start hundreds of shells, so a shell without a terminal loads only PATH and
`secrets.zsh`. An interactive shell has the same prompt, aliases and functions as
zsh, with fzf (Ctrl-R, Ctrl-T, Alt-C), zoxide and completion at the first Tab.

t3os installs the packages, so do not run `install.sh`. Install mise, set the kind, then
apply. The apply installs the tools of the mise config:

```sh
curl -fsSL https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"
mkdir -p ~/.config/chezmoi
cat > ~/.config/chezmoi/chezmoi.toml <<'EOF'
[data]
  name    = "Your Name"
  email   = "you@example.com"
  gpgKey  = ""
  kind    = "agent"
EOF
mise exec chezmoi@latest -- chezmoi init --source ~/path/to/dotfiles
mise exec chezmoi@latest -- chezmoi diff
mise exec chezmoi@latest -- chezmoi apply
```

- A machine with no `kind` is a regular zsh machine.
- `~/.bashrc`, `~/.bash_profile` and `~/.claude/settings.json` keep the lines and
  keys that t3os and other installers write. The Codex config is not managed.
- Put settings of one machine in `~/.config/bash/local.bash`.

---

## Post-Install Checklist

- [ ] `chezmoi diff` is clean (no pending changes)
- [ ] Ghostty opens, Zellij starts, Starship prompt renders
- [ ] `gpg --list-secret-keys` shows your signing key
- [ ] `git commit` produces a signed commit
- [ ] `time zsh -i -c exit` < 40 ms

---

## Troubleshooting

### GPG: `Attempt to write a readonly SQL database`

chezmoi apply can set wrong permissions on `~/.gnupg/`. Fix:

```sh
chmod 700 ~/.gnupg
find ~/.gnupg -type d -exec chmod 700 {} \;
find ~/.gnupg -type f -exec chmod 600 {} \;
gpgconf --kill all
```

### GPG: `Inappropriate ioctl for device` during git commit

Ensure `GPG_TTY=$TTY` is exported. It is set in `conf.d/exports.zsh` — open a fresh shell.

### chezmoi: `map has no entry for key "name"`

The data file is missing. Run:

```sh
mkdir -p ~/.config/chezmoi
cat > ~/.config/chezmoi/chezmoi.toml <<'EOF'
[data]
  name    = "Your Name"
  email   = "you@example.com"
  gpgKey  = "YOUR_KEY_ID"
EOF
chezmoi apply
```
