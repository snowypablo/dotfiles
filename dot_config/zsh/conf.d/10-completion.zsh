# Completion behavior shared by the built-in and Zinit completion paths.
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' menu no
case "$OSTYPE" in
  darwin*) preview_command='ls -G $realpath' ;;
  *) preview_command='ls --color=auto $realpath' ;;
esac
zstyle ':fzf-tab:complete:cd:*' fzf-preview "$preview_command"
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview "$preview_command"
unset preview_command
