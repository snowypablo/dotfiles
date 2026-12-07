#!/bin/sh

bitwarden_installed() {
  case "$DOTFILES_OS" in
    macos) macos_app_installed Bitwarden ;;
    linux)
      has bitwarden || {
        has flatpak && flatpak info com.bitwarden.desktop >/dev/null 2>&1
      }
      ;;
  esac
}

bitwarden_needs_ubuntu_manifest() {
  # A usable installation or an existing Snap command makes snapd redundant.
  ! bitwarden_installed && ! has snap
}

install_linux_bitwarden() {
  [ "$DOTFILES_OS" = linux ] && feature_enabled bitwarden || return 0

  if ! snap list bitwarden >/dev/null 2>&1; then
    if bitwarden_installed; then
      ui_success 'Bitwarden Desktop is already installed'
      return 0
    fi

    require_sudo
    ui_step 'Installing Bitwarden Desktop from Snap'
    # Snap must initialize before it can install packages on a fresh system.
    snap wait system seed.loaded
    sudo snap install bitwarden
  fi

  # A dash in the slot column means the password manager plug is disconnected.
  if ! snap connections bitwarden | awk '
    $2 == "bitwarden:password-manager-service" && $3 != "-" { connected = 1 }
    END { exit !connected }
  '; then
    require_sudo
    ui_step 'Connecting Bitwarden Desktop to secure storage'
    sudo snap connect bitwarden:password-manager-service
  fi
}
