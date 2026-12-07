#!/bin/sh
set -eu

REPO_ROOT=${REPO_ROOT:-$(pwd)}

log() {
  printf '[dotfiles] %s\n' "$*"
}

fail() {
  printf '[dotfiles] error: %s\n' "$*" >&2
  exit 1
}

has() {
  command -v "$1" >/dev/null 2>&1
}

detect_os() {
  case "$(uname -s)" in
    Darwin)
      printf 'macos\n'
      ;;
    Linux)
      printf 'linux\n'
      ;;
    *)
      fail "unsupported operating system: $(uname -s)"
      ;;
  esac
}

detect_distro() {
  case "$(detect_os)" in
    macos)
      printf 'macos\n'
      ;;
    linux)
      if [ -f /etc/os-release ] && grep -qi '^ID=ubuntu$' /etc/os-release; then
        printf 'ubuntu\n'
        return 0
      fi
      fail "linux distro is not supported yet; Ubuntu is the only supported Linux target"
      ;;
    *)
      fail "unsupported operating system: $(uname -s)"
      ;;
  esac
}

init_platform_context() {
  DOTFILES_REPO_ROOT=${DOTFILES_REPO_ROOT:-$REPO_ROOT}
  DOTFILES_OS=${DOTFILES_OS:-$(detect_os)}
  DOTFILES_DISTRO=${DOTFILES_DISTRO:-$(detect_distro)}
  DOTFILES_ARCH=${DOTFILES_ARCH:-$(uname -m)}

  case "$DOTFILES_DISTRO" in
    macos)
      DOTFILES_PKG_MANAGER=${DOTFILES_PKG_MANAGER:-brew}
      ;;
    ubuntu)
      DOTFILES_PKG_MANAGER=${DOTFILES_PKG_MANAGER:-apt}
      ;;
    *)
      fail "unsupported distro: $DOTFILES_DISTRO"
      ;;
  esac

  if brew_bin=$(find_brew 2>/dev/null); then
    DOTFILES_BREW_BIN=${DOTFILES_BREW_BIN:-$brew_bin}
    export DOTFILES_BREW_BIN

    if brew_prefix=$(detect_brew_prefix 2>/dev/null); then
      DOTFILES_BREW_PREFIX=${DOTFILES_BREW_PREFIX:-$brew_prefix}
      export DOTFILES_BREW_PREFIX
    fi
  fi

  export DOTFILES_REPO_ROOT
  export DOTFILES_OS
  export DOTFILES_DISTRO
  export DOTFILES_ARCH
  export DOTFILES_PKG_MANAGER
}

require_sudo() {
  init_platform_context

  if [ "$(id -u)" -eq 0 ]; then
    return 0
  fi

  if ! has sudo; then
    fail "sudo is required for this step"
  fi

  sudo -v
}

macos_app_installed() {
  [ -d "/Applications/$1.app" ] || [ -d "$HOME/Applications/$1.app" ]
}

user_cli_installed() {
  [ -x "$HOME/.local/bin/$1" ] && return 0

  cli_path=$(command -v "$1") || return 1

  # App bundles can expose their internal CLI to the current shell.
  case "$cli_path" in
    *.app/Contents/*) return 1 ;;
    *) [ -x "$cli_path" ] ;;
  esac
}
