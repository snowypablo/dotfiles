#!/bin/sh

install_ubuntu_codex_cli() {
  install_ubuntu_cli codex 'Codex CLI' https://chatgpt.com/codex/install.sh sh
}

install_ubuntu_chatgpt_desktop() (
  ubuntu_arch=$1
  ubuntu_release=$2

  ubuntu_deb_installed chatgpt && return 0

  case "$ubuntu_release" in
    24.04|26.04) ;;
    *)
      ui_warn 'The ChatGPT Desktop preview supports Ubuntu 24.04 and 26.04.'
      return 0
      ;;
  esac

  require_sudo
  ui_step 'Installing the ChatGPT Desktop preview'
  chatgpt_work=$(mktemp -d)
  trap 'rm -rf "$chatgpt_work"' 0

  # APT's sandbox user needs permission to read the downloaded package.
  chmod 0755 "$chatgpt_work"
  chatgpt_deb="$chatgpt_work/chatgpt_$ubuntu_arch.deb"
  curl --fail --location --silent --show-error \
    "https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_$ubuntu_arch.deb" -o "$chatgpt_deb"
  chmod 0644 "$chatgpt_deb"
  [ "$(dpkg-deb -f "$chatgpt_deb" Package)" = chatgpt ] ||
    fail 'Unexpected ChatGPT Desktop package name'
  [ "$(dpkg-deb -f "$chatgpt_deb" Architecture)" = "$ubuntu_arch" ] ||
    fail 'Unexpected ChatGPT Desktop package architecture'

  sudo apt-get install -y "$chatgpt_deb"
)
