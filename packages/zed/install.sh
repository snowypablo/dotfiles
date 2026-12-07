#!/bin/sh

install_linux_zed() {
  [ "$DOTFILES_OS" = linux ] && feature_enabled zed || return 0

  if has zed || [ -x "$HOME/.local/bin/zed" ]; then
    ui_success 'Zed is already installed'
    return 0
  fi

  ui_step 'Installing Zed'
  zed_installer=$(curl --fail --location --silent --show-error https://zed.dev/install.sh) ||
    fail 'Could not download the Zed installer'
  ZED_CHANNEL=stable sh -c "$zed_installer"
}
