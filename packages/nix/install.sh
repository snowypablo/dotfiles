#!/bin/sh

NIX_INTEL_MAC_VERSION=2.35.6

find_nix() {
  command -v nix && return 0

  for nix_candidate in /nix/var/nix/profiles/default/bin/nix "$HOME/.nix-profile/bin/nix"; do
    if [ -x "$nix_candidate" ]; then
      printf '%s\n' "$nix_candidate"
      return 0
    fi
  done
  return 1
}

install_nix() {
  feature_enabled nix || return 0

  if find_nix >/dev/null; then
    ui_success 'Nix is already installed'
    return 0
  fi

  nix_url=https://nixos.org/nix/install

  # The pinned Intel release still ships an x86_64 macOS installer.
  if [ "$DOTFILES_OS/$DOTFILES_ARCH" = macos/x86_64 ]; then
    nix_url=https://releases.nixos.org/nix/nix-$NIX_INTEL_MAC_VERSION/install
  fi

  ui_step 'Installing Nix'
  nix_installer=$(curl --fail --location --silent --show-error "$nix_url") ||
    fail 'Could not download the Nix installer'
  sh -c "$nix_installer" nix-install \
    --daemon --yes --nix-extra-conf-file "$DOTFILES_REPO_ROOT/packages/nix/nix.conf"
}

install_nix_shell_tools() {
  feature_enabled nix || return 0

  nix_profile=${XDG_DATA_HOME:-$HOME/.local/share}/dotfiles/nix-profile

  set --
  if ! has nix-your-shell &&
    [ ! -x "$HOME/.nix-profile/bin/nix-your-shell" ] &&
    [ ! -x "$nix_profile/bin/nix-your-shell" ]; then
    set -- "$@" 'nixpkgs#nix-your-shell'
  fi
  if feature_enabled terminalTools &&
    [ ! -r "$HOME/.nix-profile/share/nix-direnv/direnvrc" ] &&
    [ ! -r "$nix_profile/share/nix-direnv/direnvrc" ]; then
    set -- "$@" 'nixpkgs#nix-direnv'
  fi
  [ "$#" -gt 0 ] || return 0

  nix_bin=$(find_nix) || fail 'Nix is unavailable after installation'
  ui_step 'Installing Nix shell integrations'
  mkdir -p "$(dirname "$nix_profile")"

  # Keep these packages out of the user's existing Nix profile.
  "$nix_bin" --extra-experimental-features 'nix-command flakes' \
    profile install --profile "$nix_profile" "$@"
}
