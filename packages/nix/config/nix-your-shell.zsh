if (( ! $+commands[nix-your-shell] )); then
  for nix_shell_bin in \
    "$HOME/.nix-profile/bin" \
    "${XDG_DATA_HOME:-$HOME/.local/share}/dotfiles/nix-profile/bin"; do
    if [[ -x "$nix_shell_bin/nix-your-shell" ]]; then
      path=("$nix_shell_bin" "${path[@]}")
      break
    fi
  done
  unset nix_shell_bin
fi

if (( $+commands[nix] && $+commands[nix-your-shell] )); then
  source <(nix-your-shell zsh)
fi
