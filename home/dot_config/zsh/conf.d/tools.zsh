# conf.d/tools.zsh: initialise CLI tools. _cached is in .zshrc: it starts the tool
# only after an update of the tool.

# ── zoxide (smart cd replacement) ─────────────────────────────────────────────
_cached zoxide zoxide init zsh --cmd cd

# ── fzf keybindings and completions ──────────────────────────────────────────
# Only for a terminal: without one, its script prints errors.
[[ -t 0 ]] && _cached fzf fzf --zsh

# ── gh and kubectl completion ────────────────────────────────────────────────
_cached gh gh completion -s zsh
_cached kubectl kubectl completion zsh

# ── direnv (per-directory env vars) ──────────────────────────────────────────
# `direnv hook zsh` starts direnv at each prompt. This hook starts it only below a
# folder with an .envrc, and one time after such a folder to remove the variables.
if (( $+commands[direnv] )); then
  _direnv_hook() {
    local dir="$PWD"
    if [[ -z "$DIRENV_DIR" ]]; then
      until [[ -e "$dir/.envrc" ]]; do
        [[ "$dir" == / ]] && return
        dir="${dir:h}"
      done
    fi
    trap -- '' SIGINT
    eval "$(direnv export zsh)"
    trap - SIGINT
  }
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd _direnv_hook
  add-zsh-hook chpwd _direnv_hook
fi

# ── nvm (Node version manager) ────────────────────────────────────────────────
# nvm.sh needs 250 ms. mise supplies Node where it is installed, so nvm loads only
# when you call it.
export NVM_DIR="$HOME/.nvm"
if [[ -n "$HOMEBREW_PREFIX" && -s "$HOMEBREW_PREFIX/opt/nvm/nvm.sh" ]]; then
  _nvm_sh="$HOMEBREW_PREFIX/opt/nvm/nvm.sh"
else
  _nvm_sh="$NVM_DIR/nvm.sh"
fi
if [[ -s "$_nvm_sh" ]]; then
  if (( $+commands[mise] )); then
    nvm() {
      unset -f nvm
      source "$_nvm_sh" --no-use
      nvm "$@"
    }
  else
    source "$_nvm_sh"
    unset _nvm_sh
  fi
else
  unset _nvm_sh
fi
