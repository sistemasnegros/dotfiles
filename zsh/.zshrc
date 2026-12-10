# Powerlevel10k: mantener el instant prompt cerca del inicio.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# :A resuelve el symlink si ~/.zshrc apunta al repo.
_dotfiles_zsh_dir=${${(%):-%N}:A:h}
typeset -U path
[[ -d $HOME/.local/bin ]] && path=("$HOME/.local/bin" "${path[@]}")

case $OSTYPE in
  darwin*) source "$_dotfiles_zsh_dir/darwin.zsh" ;;
  linux*) source "$_dotfiles_zsh_dir/linux.zsh" ;;
esac

export ZSH=${ZSH:-$HOME/.oh-my-zsh}
HISTFILE=${HISTFILE:-${ZDOTDIR:-$HOME}/.zsh_history}
if [[ -r $ZSH/oh-my-zsh.sh ]]; then
  zstyle ':omz:update' mode disabled
  ZSH_THEME=''
  plugins=(git z colored-man-pages sudo)
  (( $+commands[docker] )) && plugins+=(docker)
  (( $+commands[fzf] )) && plugins+=(fzf)
  source "$ZSH/oh-my-zsh.sh"
else
  HISTSIZE=${HISTSIZE:-10000}
  SAVEHIST=${SAVEHIST:-10000}
  if (( $+commands[fzf] )); then
    if [[ -r $HOME/.fzf.zsh ]]; then
      source "$HOME/.fzf.zsh"
    else
      source <(fzf --zsh 2>/dev/null)
    fi
  fi
fi

# Instalaciones en el usuario, con alternativas por plataforma.
export NVM_DIR=${NVM_DIR:-$HOME/.nvm}
for _dotfiles_file in "$NVM_DIR/nvm.sh" "${_dotfiles_nvm_script:-}"; do
  if [[ -s $_dotfiles_file ]]; then
    source "$_dotfiles_file"
    [[ -s ${_dotfiles_file:h}/bash_completion ]] && source "${_dotfiles_file:h}/bash_completion"
    break
  fi
done

export BUN_INSTALL=${BUN_INSTALL:-$HOME/.bun}
[[ -d $BUN_INSTALL/bin ]] && path=("$BUN_INSTALL/bin" "${path[@]}")
[[ -s $BUN_INSTALL/_bun ]] && source "$BUN_INSTALL/_bun"
[[ -d $PNPM_HOME ]] && path=("$PNPM_HOME" "${path[@]}")
[[ -d ${GOPATH:-$HOME/go}/bin ]] && path+=("${GOPATH:-$HOME/go}/bin")

if (( $+commands[nvim] )); then
  alias vim='nvim' vi='nvim'
fi
if (( $+commands[kitty] )); then
  alias sshk='kitty +kitten ssh' icat='kitty +kitten icat'
  alias kittyConfig='nvim "${KITTY_CONFIG_DIRECTORY:-${XDG_CONFIG_HOME:-$HOME/.config}/kitty}/kitty.conf"'
fi
alias ssh='TERM=xterm-256color ssh'
if (( $+commands[lsd] )); then
  alias ls='lsd' lsn='command ls'
fi
if (( $+commands[bat] )); then
  alias cat='bat --paging=never' catn='command cat' batd='bat -P -l ruby'
fi
(( $+commands[docker] )) && alias dockerclear='docker image prune'

for _dotfiles_file in "${ZSH_CUSTOM:-$ZSH/custom}/themes/powerlevel10k/powerlevel10k.zsh-theme" \
    "$HOME/powerlevel10k/powerlevel10k.zsh-theme" "${_dotfiles_p10k_theme:-}"; do
  if [[ -r $_dotfiles_file ]]; then
    source "$_dotfiles_file"
    source "$_dotfiles_zsh_dir/.p10k.zsh"
    break
  fi
done

# Extensiones de Zsh: instalación de usuario o paquetes del sistema.
_dotfiles_zsh_plugin() {
  local plugin=$1 script=$2 base
  for base in "${ZSH_CUSTOM:-$ZSH/custom}/plugins" "${_dotfiles_plugin_roots[@]}"; do
    REPLY="$base/$plugin/$script"
    [[ -r $REPLY ]] && return 0
  done
  return 1
}
_dotfiles_zsh_plugin zsh-you-should-use you-should-use.plugin.zsh && source "$REPLY"
_dotfiles_zsh_plugin zsh-history-substring-search zsh-history-substring-search.zsh && source "$REPLY"
if _dotfiles_zsh_plugin zsh-autosuggestions zsh-autosuggestions.zsh; then
  source "$REPLY"
  bindkey '^B' autosuggest-toggle
  bindkey '^A' autosuggest-accept
  ZSH_AUTOSUGGEST_ACCEPT_WIDGETS=("${(@)ZSH_AUTOSUGGEST_ACCEPT_WIDGETS:#forward-char}")
fi

# Ajustes privados de la máquina, nunca dentro del repo.
_dotfiles_local=${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/zsh.local.zsh
[[ -r $_dotfiles_local ]] && source "$_dotfiles_local"

export SDKMAN_DIR=${SDKMAN_DIR:-$HOME/.sdkman}
[[ -s $SDKMAN_DIR/bin/sdkman-init.sh ]] && source "$SDKMAN_DIR/bin/sdkman-init.sh"

# Cargar después de que los demás plugins definan sus widgets de ZLE.
_dotfiles_zsh_plugin zsh-syntax-highlighting zsh-syntax-highlighting.zsh && source "$REPLY"
unfunction _dotfiles_zsh_plugin
unset _dotfiles_zsh_dir _dotfiles_file _dotfiles_local _dotfiles_nvm_script _dotfiles_p10k_theme _dotfiles_plugin_roots
