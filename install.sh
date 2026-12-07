#!/bin/sh
set -eu

repo_url=https://github.com/snowypablo/dotfiles.git
release=v1.0.5
source_dir=${DOTFILES_BOOTSTRAP_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/chezmoi}

log() {
  printf '[bootstrap] %s\n' "$*"
}

fail() {
  printf '[bootstrap] %s\n' "$*" >&2
  exit 1
}

command_line_tools_ready() {
  /usr/bin/xcode-select -p >/dev/null 2>&1 &&
    /usr/bin/xcrun --find git >/dev/null 2>&1
}

ensure_command_line_tools() {
  command_line_tools_ready && return 0

  log 'Approve Apple Command Line Tools in the macOS dialog.'
  /usr/bin/xcode-select --install || command_line_tools_ready ||
    fail 'Could not start the Command Line Tools installer.'

  # The installer opens a system dialog and returns before Git is ready.
  attempts=0
  until command_line_tools_ready; do
    [ "$attempts" -lt 180 ] || fail 'Command Line Tools are still pending. Rerun this command when they finish.'
    sleep 10
    attempts=$((attempts + 1))
  done
}

prepare_source() {
  if [ -e "$source_dir" ] || [ -L "$source_dir" ]; then
    [ -d "$source_dir/.git" ] || [ -f "$source_dir/.git" ] ||
      fail "The destination already exists and is not a Git checkout: $source_dir"

    # Reuse a checkout only if it already points to this release.
    origin=$(git -C "$source_dir" remote get-url origin 2>/dev/null) ||
      fail "The existing checkout has no origin: $source_dir"
    [ "$origin" = "$repo_url" ] ||
      fail "The existing checkout belongs to a different repository: $source_dir"

    checkout=$(git -C "$source_dir" rev-parse HEAD)
    checkout_release=$(git -C "$source_dir" rev-parse --verify "refs/tags/$release^{commit}" 2>/dev/null) ||
      fail "The existing checkout has a different release. Run its install.sh or choose a new destination."
    [ "$checkout" = "$checkout_release" ] ||
      fail "The existing checkout has a different release. Run its install.sh or choose a new destination."

    log "Using $release in $source_dir"
    return 0
  fi

  mkdir -p "$(dirname "$source_dir")"
  log "Cloning $release over HTTPS"

  # The public clone can run before the user has configured GitHub credentials.
  GIT_TERMINAL_PROMPT=0 git \
    -c credential.helper= -c protocol.ssh.allow=never \
    clone --depth 1 --branch "$release" -- "$repo_url" "$source_dir"
}

main() {
  case "$0" in
    install.sh|*/install.sh)
      checkout_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
      if [ -f "$checkout_dir/scripts/install-checkout.sh" ]; then
        exec /bin/sh "$checkout_dir/scripts/install-checkout.sh" "$@"
      fi
      ;;
  esac

  case "${1:-}" in
    --help|-h)
      printf '%s\n' 'Usage: /bin/sh install.sh [--answers FILE --yes]'
      return 0
      ;;
  esac

  [ "$(uname -s)" = Darwin ] || fail 'This one-command bootstrap is for macOS.'

  if [ "$#" -eq 0 ] && { [ ! -t 0 ] || [ ! -t 1 ]; }; then
    fail 'Run the bootstrap from Terminal to answer the installation prompts.'
  fi

  ensure_command_line_tools
  prepare_source
  exec /bin/sh "$source_dir/scripts/install-checkout.sh" "$@"
}

# Keep setup at the end so a truncated download cannot start the installer.
if [ ! -t 0 ] && [ -t 1 ]; then
  main "$@" </dev/tty
else
  main "$@"
fi
