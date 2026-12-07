#!/bin/sh

install_ubuntu_claude_cli() {
  install_ubuntu_cli claude 'Claude Code CLI' https://claude.ai/install.sh bash
}

install_ubuntu_claude_desktop() (
  ubuntu_release=$1

  ubuntu_deb_installed claude-desktop && return 0

  if ! dpkg --compare-versions "$ubuntu_release" ge 22.04; then
    ui_warn 'Claude Desktop requires Ubuntu 22.04 or later.'
    return 0
  fi

  require_sudo
  if ! has gpg; then
    ui_step 'Installing GnuPG for the Claude Desktop signing key'
    sudo apt-get install -y gnupg
  fi

  ui_step 'Installing Claude Desktop from the signed Anthropic apt repository'
  claude_work=$(mktemp -d)
  trap 'rm -rf "$claude_work"' 0

  curl --fail --location --silent --show-error \
    https://downloads.claude.ai/claude-desktop/key.asc -o "$claude_work/key.asc"

  # Check the primary key fingerprint against Anthropic's documented value.
  claude_key_info=$(
    gpg --batch --no-options --homedir "$claude_work" --with-colons --show-keys "$claude_work/key.asc"
  )
  claude_fingerprint=$(printf '%s\n' "$claude_key_info" | awk -F: '
    $1 == "pub" { primary = 1 }
    $1 == "fpr" && primary { print $10; primary = 0 }
  ')
  [ "$claude_fingerprint" = 31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE ] ||
    fail 'Unexpected Claude Desktop apt signing key'

  sudo install -m 0644 "$claude_work/key.asc" /usr/share/keyrings/claude-desktop-archive-keyring.asc
  printf '%s\n' 'deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/claude-desktop-archive-keyring.asc] https://downloads.claude.ai/claude-desktop/apt/stable stable main' |
    sudo tee /etc/apt/sources.list.d/claude-desktop.list >/dev/null
  sudo apt-get update
  sudo apt-get install -y claude-desktop
)
