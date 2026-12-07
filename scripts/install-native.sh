#!/bin/sh

pinned_checkout() {
  pinned_dir=$1
  pinned_url=$2
  pinned_commit=$3
  pinned_name=$4

  if [ -e "$pinned_dir" ] && [ ! -d "$pinned_dir/.git" ]; then
    record_conflict "$pinned_name exists at $pinned_dir but is not a Git checkout." "Move it aside, then re-run install.sh"
    return 0
  fi

  # A pinned checkout may already contain edits that the user wants to keep.
  if [ -d "$pinned_dir/.git" ] && [ -n "$(git -C "$pinned_dir" status --porcelain)" ]; then
    record_conflict "$pinned_name at $pinned_dir has uncommitted changes and was left untouched." "Commit, stash, or remove the changes, then re-run install.sh"
    return 0
  fi

  if [ ! -d "$pinned_dir/.git" ]; then
    ui_step "Cloning $pinned_name"
    mkdir -p "$(dirname "$pinned_dir")"
    git clone "$pinned_url" "$pinned_dir"
  fi

  ui_step "Pinning $pinned_name at $pinned_commit"
  git -C "$pinned_dir" fetch --quiet origin
  git -C "$pinned_dir" checkout --quiet --detach "$pinned_commit"
}

install_ubuntu_cli() {
  user_cli_installed "$1" && return 0

  ui_step "Installing $2"
  cli_installer=$(curl --fail --location --silent --show-error "$3") ||
    fail "Could not download the $2 installer"

  # The Codex installer can skip editing the shell profile when its directory is on PATH.
  PATH="$HOME/.local/bin:$PATH" "$4" -c "$cli_installer"
}

install_ubuntu_ai_tools() {
  [ "$DOTFILES_DISTRO" = ubuntu ] || return 0
  feature_enabled claude || feature_enabled codex || return 0

  ubuntu_arch=$(dpkg --print-architecture)
  case "$ubuntu_arch" in
    amd64|arm64) ;;
    *) fail "Claude and Codex require Ubuntu on amd64 or arm64, found $ubuntu_arch" ;;
  esac
  ubuntu_release=$(awk -F= '$1 == "VERSION_ID" { gsub(/"/, "", $2); print $2; exit }' /etc/os-release)

  if feature_enabled claude; then
    install_ubuntu_claude_cli
  fi
  if feature_enabled codex; then
    install_ubuntu_codex_cli
  fi

  # Install both selected CLIs before attempting the less widely supported desktop apps.
  if feature_enabled claude; then
    install_ubuntu_claude_desktop "$ubuntu_release"
  fi
  if feature_enabled codex; then
    install_ubuntu_chatgpt_desktop "$ubuntu_arch" "$ubuntu_release"
  fi
}

install_native_tools() {
  ui_section 'Native installers and pinned tools'

  install_nix
  install_nix_shell_tools
  install_linux_zed
  install_linux_bitwarden
  install_rust
  install_uv
  install_nvm_node
  install_zinit
  install_tpm
  install_foundry
}
