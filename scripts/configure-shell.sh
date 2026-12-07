#!/bin/sh

detect_account_shell() {
  user_name=$(id -un)

  case "$DOTFILES_OS" in
    macos)
      if has dscl; then
        dscl . -read "/Users/$user_name" UserShell 2>/dev/null | awk '{print $2}'
        return 0
      fi
      ;;
    linux)
      if has getent; then
        getent passwd "$user_name" | awk -F: '{print $7}'
        return 0
      fi
      ;;
  esac

  awk -F: -v user="$user_name" '$1 == user { print $7; exit }' /etc/passwd
}

configure_default_shell() {
  feature_enabled setDefaultShell || return 0

  zsh_path=$(command -v zsh || true)
  current_shell=$(detect_account_shell)

  if [ -z "$zsh_path" ]; then
    ui_warn 'Zsh is not installed; skipping login-shell update.'
    return 0
  fi

  if [ "$current_shell" = "$zsh_path" ]; then
    ui_success 'Zsh is already the login shell.'
    return 0
  fi

  # chsh requires the exact Zsh path to appear in /etc/shells.
  if ! grep -qx "$zsh_path" /etc/shells; then
    ui_warn "$zsh_path is not listed in /etc/shells; skipping login-shell update."
    return 0
  fi

  ui_step "Setting the login shell to $zsh_path"
  chsh -s "$zsh_path"
}
