_dotfiles_plugin_roots=(/usr/share/zsh/plugins /usr/share)
_dotfiles_nvm_script=/usr/share/nvm/nvm.sh
export PNPM_HOME=${PNPM_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/pnpm}
[[ -d /usr/local/go/bin ]] && path+=(/usr/local/go/bin)
[[ -n ${JAVA_HOME:-} && -d $JAVA_HOME/bin ]] && path=("$JAVA_HOME/bin" "${path[@]}")

if (( $+commands[xclip] )); then
  alias xcopy='xclip -selection clipboard -rmlastnl'
fi
