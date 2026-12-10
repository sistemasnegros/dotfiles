# Homebrew puede no estar todavía en PATH al abrir Kitty desde Finder.
_dotfiles_brew=${commands[brew]:-}
if [[ -z $_dotfiles_brew ]]; then
  for _dotfiles_candidate in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x $_dotfiles_candidate ]]; then
      _dotfiles_brew=$_dotfiles_candidate
      break
    fi
  done
fi
_dotfiles_plugin_roots=(/usr/local/share)
if [[ -n $_dotfiles_brew ]]; then
  _dotfiles_prefix=${HOMEBREW_PREFIX:-$($_dotfiles_brew --prefix)}
  if [[ -d $_dotfiles_prefix/bin ]]; then
    path=("$_dotfiles_prefix/bin" "$_dotfiles_prefix/sbin" "${path[@]}")
    _dotfiles_plugin_roots=("$_dotfiles_prefix/share" "${_dotfiles_plugin_roots[@]}")
    _dotfiles_nvm_script="$_dotfiles_prefix/opt/nvm/nvm.sh"
    _dotfiles_p10k_theme="$_dotfiles_prefix/share/powerlevel10k/powerlevel10k.zsh-theme"
  fi
fi
unset _dotfiles_brew _dotfiles_candidate _dotfiles_prefix

export PNPM_HOME=${PNPM_HOME:-$HOME/Library/pnpm}
if [[ -z ${JAVA_HOME:-} && -x /usr/libexec/java_home ]]; then
  _dotfiles_java=$(/usr/libexec/java_home 2>/dev/null) && export JAVA_HOME=$_dotfiles_java
  unset _dotfiles_java
fi
[[ -n ${JAVA_HOME:-} && -d $JAVA_HOME/bin ]] && path=("$JAVA_HOME/bin" "${path[@]}")

alias xcopy='pbcopy'
