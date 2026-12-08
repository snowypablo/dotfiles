#!/bin/sh

package_manifest() {
  case "$1" in
    terminalTools) package_group=terminal-tools ;;
    containerTools) package_group=container-tools ;;
    *) package_group=$1 ;;
  esac

  printf '%s/packages/%s/%s.txt\n' "$DOTFILES_REPO_ROOT" "$package_group" "$DOTFILES_DISTRO"
}

selected_package_components() {
  if [ "$DOTFILES_DISTRO" = ubuntu ] && ubuntu_base_needed; then
    printf '%s\n' base
  fi

  for package_component in terminalTools tmux zed containerTools wasm ghostty claude codex orbstack rectangle bitwarden; do
    feature_enabled "$package_component" || continue
    [ -s "$(package_manifest "$package_component")" ] || continue

    case "$package_component" in
      containerTools)
        container_tools_needs_manifest || continue
        ;;
      bitwarden)
        if [ "$DOTFILES_DISTRO" = ubuntu ]; then
          bitwarden_needs_ubuntu_manifest || continue
        fi
        ;;
    esac

    printf '%s\n' "$package_component"
  done
}

macos_package_installed() {
  case "$1" in
    app) macos_app_installed "$2" ;;
    cli) user_cli_installed "$2" ;;
    '') return 1 ;;
    *) fail "invalid macOS installed check: $1" ;;
  esac
}

selected_macos_packages() {
  for package_component in $(selected_package_components); do
    package_file=$(package_manifest "$package_component")

    # A cask can declare an app or CLI to check before Homebrew installs it.
    while IFS=' ' read -r package_kind package_name installed_kind installed_name; do
      case "$package_kind" in
        ''|'#'*) continue ;;
        formula)
          printf '%s %s\n' "$package_kind" "$package_name"
          ;;
        cask)
          macos_package_installed "$installed_kind" "$installed_name" && continue
          printf '%s %s\n' "$package_kind" "$package_name"
          ;;
        *)
          fail "invalid package entry in $package_file: $package_kind $package_name"
          ;;
      esac
    done < "$package_file"
  done
  return 0
}

install_macos_packages() {
  macos_packages=$(selected_macos_packages)
  [ -n "$macos_packages" ] || return 0

  ensure_homebrew
  load_brew_env

  # Keep the package list separate from input used by Homebrew and cask installers.
  while IFS=' ' read -r package_kind package_name <&3; do
    ui_step "Installing $package_name"
    case "$package_kind" in
      formula) "$DOTFILES_BREW_BIN" install "$package_name" ;;
      cask) "$DOTFILES_BREW_BIN" install --cask "$package_name" ;;
    esac 3<&-
  done 3<<EOF
$macos_packages
EOF
}

ubuntu_deb_installed() {
  [ "$(dpkg-query -W -f='${Status}' "$1" 2>/dev/null || true)" = 'install ok installed' ]
}

install_ubuntu_manifest() {
  while IFS= read -r package_name; do
    case "$package_name" in
      ''|'#'*) continue ;;
    esac

    ui_step "Installing $package_name"
    sudo apt-get install -y "$package_name"
  done < "$1"
}

install_ubuntu_packages() {
  ubuntu_packages=$(selected_package_components)
  [ -n "$ubuntu_packages" ] || return 0

  require_sudo
  ui_step 'Updating the Ubuntu package index'
  sudo apt-get update

  for package_component in $ubuntu_packages; do
    install_ubuntu_manifest "$(package_manifest "$package_component")"
  done
}

install_system_packages() {
  ui_section 'System packages'

  case "$DOTFILES_DISTRO" in
    macos) install_macos_packages ;;
    ubuntu) install_ubuntu_packages ;;
    *) fail "unsupported platform: $DOTFILES_DISTRO" ;;
  esac
}
