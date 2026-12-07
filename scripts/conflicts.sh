#!/bin/sh

DOTFILES_CONFLICTS=${DOTFILES_CONFLICTS:-}
DOTFILES_CONFLICT_SCAN_COMPLETE=false
DOTFILES_BREW_FORMULAE=

record_conflict() {
  conflict_message=$1
  conflict_command=${2:-}
  DOTFILES_CONFLICTS="${DOTFILES_CONFLICTS}${conflict_message}|${conflict_command}
"
}

print_conflicts() {
  if [ -z "$DOTFILES_CONFLICTS" ]; then
    if [ "${INSTALL_CANCELLED:-false}" != true ]; then
      ui_success 'No unmanaged installation conflicts detected.'
    fi
    return 0
  fi

  ui_summary 'Warnings and manual cleanup'
  printf '%s' "$DOTFILES_CONFLICTS" | while IFS='|' read -r conflict_message conflict_command; do
    [ -n "$conflict_message" ] || continue
    ui_warn "$conflict_message"
    if [ -n "$conflict_command" ]; then
      ui_info "Suggested command: $conflict_command"
    fi
  done
}

brew_formula_installed() {
  printf '%s\n' "$DOTFILES_BREW_FORMULAE" | grep -Fqx "$1"
}

record_brew_owner_conflict() {
  brew_package=$1
  new_owner=$2
  if brew_formula_installed "$brew_package"; then
    record_conflict "Homebrew $brew_package is installed; $new_owner now owns it." "brew uninstall $brew_package"
  fi
}

detect_conflicts() {
  if has brew; then
    DOTFILES_BREW_FORMULAE=$(brew list --formula 2>/dev/null || true)

    record_node_brew_conflicts
    record_rust_brew_conflicts
    record_zinit_brew_conflicts
    record_foundry_brew_conflicts
    record_tmux_brew_conflicts
  fi

  # shellcheck disable=SC2034 # Read by the installer's exit trap.
  DOTFILES_CONFLICT_SCAN_COMPLETE=true
}
