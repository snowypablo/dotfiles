#!/bin/sh

find_brew() {
  # A fresh shell may lack Homebrew on PATH even after it is installed.
  for candidate in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [ -x "$candidate" ]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done

  if has brew; then
    command -v brew
    return 0
  fi

  return 1
}

detect_brew_prefix() {
  brew_bin=$(find_brew) || return 1
  "$brew_bin" --prefix
}

ensure_homebrew() {
  init_platform_context

  if find_brew >/dev/null 2>&1; then
    log "homebrew already installed"
    if brew_bin=$(find_brew 2>/dev/null); then
      DOTFILES_BREW_BIN=$brew_bin
      export DOTFILES_BREW_BIN
    fi
    return 0
  fi

  log "installing homebrew"
  brew_installer=$(
    curl --proto '=https' -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh
  ) || fail 'could not download the Homebrew installer'

  if [ -t 0 ] && [ -t 1 ]; then
    /bin/bash -c "$brew_installer"
  else
    NONINTERACTIVE=1 /bin/bash -c "$brew_installer"
  fi

  if brew_bin=$(find_brew 2>/dev/null); then
    DOTFILES_BREW_BIN=$brew_bin
    export DOTFILES_BREW_BIN
  fi
}

load_brew_env() {
  init_platform_context

  brew_bin=${DOTFILES_BREW_BIN:-}
  if [ -z "$brew_bin" ]; then
    brew_bin=$(find_brew) || fail "homebrew is not installed"
    DOTFILES_BREW_BIN=$brew_bin
    export DOTFILES_BREW_BIN
  fi

  # Homebrew may infer the login shell, but this installer runs in sh.
  brew_environment=$("$brew_bin" shellenv sh) ||
    fail 'could not read the Homebrew shell environment'
  eval "$brew_environment" || fail 'could not load the Homebrew shell environment'

  if brew_prefix=$(detect_brew_prefix 2>/dev/null); then
    DOTFILES_BREW_PREFIX=$brew_prefix
    export DOTFILES_BREW_PREFIX
  fi
}
