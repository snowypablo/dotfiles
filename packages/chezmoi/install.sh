#!/bin/sh

ensure_chezmoi() {
  init_platform_context

  if has chezmoi; then
    log "chezmoi already installed"
    return 0
  fi

  case "$DOTFILES_DISTRO" in
    macos)
      log "installing chezmoi with its official installer"
      has curl || fail 'curl is required to install chezmoi on macOS'

      chezmoi_installer=$(curl --proto '=https' -fsSL https://get.chezmoi.io) ||
        fail 'could not download the chezmoi installer'
      sh -c "$chezmoi_installer" chezmoi-install -b "$HOME/.local/bin"
      PATH="$HOME/.local/bin:$PATH"
      export PATH
      ;;
    ubuntu)
      log "installing chezmoi with apt"
      require_sudo
      sudo apt-get update
      install_ubuntu_manifest "$(package_manifest chezmoi)"
      ;;
  esac
}

apply_dotfiles() {
  init_platform_context
  log "applying dotfiles with chezmoi"
  chezmoi apply --source "$DOTFILES_REPO_ROOT"
}
