# dotfiles

Cross-platform dotfiles managed with [chezmoi](https://www.chezmoi.io/). Supports **macOS** (Homebrew), **Arch Linux** (pacman/yay), and **Debian / Ubuntu** (apt).

## Stack

| Concern | Tool |
|---|---|
| Dotfile manager | chezmoi |
| Shell | Zsh on macOS (XDG-clean, no oh-my-zsh), [bash on Linux](#bash-on-linux) |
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
  bash "$HOME/.local/share/dotfiles/install.sh"'
```

This asks no question. An empty `CHEZMOI_GPG_KEY` means commits without a signature. The
login shell must be bash. If it is another shell, `install.sh` prints the command for it.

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
- on macOS, copy `~/.zsh_history` into `$XDG_STATE_HOME/zsh/history` (the original is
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
│   ├── modify_dot_bashrc    # Linux: sources the bash setup, keeps all other lines
│   ├── dot_local/bin/       # mise-links, bw-get, bw-signin, bw-lock
│   ├── dot_config/
│   │   ├── bash/            # Linux: interactive bash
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

# Status-line renderer (Claude Code & Antigravity CLI). On macOS, chezmoi apply installs it.
npm install -g --prefix ~/.local ccstatusline
```

---

## Per-Machine Overrides

These files hold the things that vary between machines. They are **gitignored** AND
listed in `home/.chezmoiignore`, so `chezmoi apply` never overwrites them.

| File | For |
|---|---|
| `~/.config/zsh/secrets.zsh` | Tokens, API keys, passwords, for both shells. Plain `export` lines only |
| `~/.config/zsh/local.zsh` (macOS), `~/.config/bash/local.bash` (Linux) | Other config of this machine (PATH additions, work-only aliases, env overrides) |

The local file comes last, so it wins over the tracked defaults. Get started with the
example:

```sh
cp ~/.config/zsh/secrets.zsh.example ~/.config/zsh/secrets.zsh
chmod 600 ~/.config/zsh/secrets.zsh
$EDITOR ~/.config/zsh/secrets.zsh
```

Secrets are of two types. Put secrets that your shells need as plain `export`
lines in `secrets.zsh`. Get all other secrets on demand from
[Bitwarden Secrets Manager](https://bitwarden.com/products/secrets-manager/)
with the `bws` CLI (from mise or `install.sh`). Only `BWS_ACCESS_TOKEN` must be
in `secrets.zsh`; then use `bws run -- <cmd>` to give a command its secrets.
No secret is fetched at shell start. For day-to-day use, `conf.d/bws.zsh` has
`pass`-like helpers: `bws-ls`, `bws-show KEY`, `bws-insert KEY` and
`bws-edit KEY`. Set `BWS_PROJECT_ID` in the local file for `bws-insert`.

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
2. Make the [per-machine files](#per-machine-overrides) and fill in whatever you need.
3. Import your GPG key: `gpg --import private-key.asc`

---

## Bash on Linux

Agents start hundreds of shells, so a shell that is not interactive loads only PATH. An
interactive shell also loads `secrets.zsh`. It has the same prompt, aliases and functions as
zsh on macOS, with fzf (Ctrl-R, Ctrl-T, Alt-C), zoxide, direnv, nvm and completion at the
first Tab. It has no autosuggestions, no syntax highlighting and no spelling correction.

## Agent Machines

On a PC with t3os, t3os supplies a part of the setup, such as Node and the Codex config.
The kind `agent` leaves that part out. It also loads `secrets.zsh` in all shells, so agents
get the tokens.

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

- `~/.bashrc`, `~/.bash_profile` and `~/.claude/settings.json` keep the lines and
  keys that t3os and other installers write. The Codex config is not managed.

---

## Post-Install Checklist

- [ ] `chezmoi diff` is clean (no pending changes)
- [ ] Ghostty opens, Zellij starts, Starship prompt renders
- [ ] `gpg --list-secret-keys` shows your signing key
- [ ] `git commit` produces a signed commit
- [ ] `time bash -i -c exit` < 15 ms (Linux), `time zsh -i -c exit` < 40 ms (macOS)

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
