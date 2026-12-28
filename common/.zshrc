# Starship
eval "$(starship init zsh)"

# Zinit
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
[ ! -d "$ZINIT_HOME" ] && mkdir -p "$(dirname "$ZINIT_HOME")"
[ ! -d "$ZINIT_HOME/.git" ] && git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
source "${ZINIT_HOME}/zinit.zsh"

# Completions (antes do compinit)
zinit light zsh-users/zsh-completions
autoload -U compinit && compinit
zinit cdreplay -q

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# History
HISTSIZE=5000
HISTFILE=~/.zsh_history

SAVEHIST=$HISTSIZE
HISTDUP=erase

setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

# Keybindings
bindkey -e
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward

# Aliases
alias up='dms system update'
alias upr='sudo dnf update --refresh'
alias upa='app-manager --update-all'
alias upf='flatpak update'

alias ls='eza -F auto --group-directories-first -s ext'
alias la='eza -F auto -a --group-directories-first -s ext'
alias lt='eza -T -L 2 -F auto -a --group-directories-first -s ext'
alias ll='eza -l -F auto --group-directories-first -s ext -b --total-size --no-user --no-time'
alias lla='eza -l -F auto -a --group-directories-first -s ext -h -b --total-size --time-style long-iso --git --no-user'

alias cat='bat'
alias grep='rg'
alias yless="jless --yaml"

alias ff='fastfetch'
alias ffw='fastfetch -w'
alias ffa='fastfetch -c all.jsonc'
alias ffm='fastfetch -c ~/.config/fastfetch/media.jsonc'
alias ffpk='fastfetch -c ~/.config/fastfetch/pokemon.jsonc'
alias of='onefetch'

alias -s c='$EDITOR'
alias -s cpp='$EDITOR'
alias -s cs='$EDITOR'
alias -s java='$EDITOR'
alias -s py='$EDITOR'
alias -s rs='$EDITOR'
alias -s lua='$EDITOR'
alias -s js='$EDITOR'
alias -s ts='$EDITOR'
alias -s tsx='$EDITOR'

alias -s kdl='$EDITOR'
alias -s toml='$EDITOR'

alias -s json='jless'
alias -s jsonc='jless'
alias -s yaml='jless --yaml'

alias -s txt='bat'
alias -s md='bat'

alias -s jpg='loupe'
alias -s png='loupe'
alias -s gif='loupe'

alias -s mp3='vlc'
alias -s wav='vlc'

alias -s mp4='vlc'
alias -s mkv='vlc'

# Shell integrations
eval "$(zoxide init --cmd cd zsh)"

# Starship transient prompt
autoload -Uz add-zle-hook-widget
_starship_transient_prompt() {
  local saved_prompt="$PROMPT"
  local saved_rprompt="$RPROMPT"
  PROMPT='%(?.%F{magenta}λ%f .%F{red}λ%f )'
  RPROMPT=''
  zle .reset-prompt
  zle -R
  PROMPT="$saved_prompt"
  RPROMPT="$saved_rprompt"
}
add-zle-hook-widget zle-line-finish _starship_transient_prompt

# Yazi
function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  command yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

# Python venv
autoload -Uz add-zsh-hook
_auto_venv() {
  local dir="$PWD"
  local found=""

  while [[ "$dir" != "/" ]]; do
    if [[ -f "$dir/.venv/bin/activate" ]]; then
      found="$dir/.venv"
      break
    elif [[ -f "$dir/venv/bin/activate" ]]; then
      found="$dir/venv"
      break
    fi
    dir="${dir:h}"
  done

  if [[ -n "$found" ]]; then
    if [[ "$VIRTUAL_ENV" != "$found" ]]; then
      source "$found/bin/activate"
    fi
  elif [[ -n "$VIRTUAL_ENV" ]]; then
    deactivate
  fi
}
add-zsh-hook chpwd _auto_venv
_auto_venv

# Environment
export EDITOR="hx"
export VISUAL="hx"
export DMS_PRIVESC="sudo"

# PATH
typeset -U path
path=(
  "$HOME/.local/bin"
  "$HOME/.local/scripts"
  "$HOME/.cargo/bin"
  $path
)

# GodotHub / GOLEM
[[ -d "$HOME/.local/share/Ryko.GodotHub/bin" ]] && path=("$HOME/.local/share/Ryko.GodotHub/bin" $path)

# Spicetify CLI
[[ -d "$HOME/.spicetify" ]] && path=("$HOME/.spicetify" $path)

# itch.io butler
if [[ -r "$HOME/.config/itch/broth/butler/.chosen-version" ]]; then
  _butler_dir="$HOME/.config/itch/broth/butler/versions/$(<"$HOME/.config/itch/broth/butler/.chosen-version")"
  [[ -d "$_butler_dir" ]] && path=("$_butler_dir" $path)
  unset _butler_dir
fi

# Plugins finais (após compinit, bindkeys e widgets ZLE)
zinit light zsh-users/zsh-autosuggestions
zinit light zsh-users/zsh-syntax-highlighting

# fastfetch
if [[ -o interactive && -t 1 ]] && command -v fastfetch &>/dev/null; then
  fastfetch
  _clear_initial_fastfetch() {
    add-zsh-hook -d preexec _clear_initial_fastfetch
    unset -f _clear_initial_fastfetch
    printf '\033[H\033[2J\033[3J'
    print -Pn '%F{magenta}λ%f '
    print -r -- "$1"
  }
  add-zsh-hook preexec _clear_initial_fastfetch
fi
