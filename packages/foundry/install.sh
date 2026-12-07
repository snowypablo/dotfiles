#!/bin/sh

# Pin Foundry so foundryup uses the same release on every machine.
FOUNDRY_VERSION=v1.4.4

install_foundry() {
  feature_enabled foundry || return 0

  foundryup_bin=${XDG_BIN_HOME:-$HOME/.foundry/bin}/foundryup
  if [ ! -x "$foundryup_bin" ]; then
    ui_step 'Installing the Foundry updater'
    curl --fail --location --silent --show-error https://foundry.paradigm.xyz | sh
  fi

  ui_step "Installing Foundry $FOUNDRY_VERSION"
  "$foundryup_bin" --install "$FOUNDRY_VERSION"
}

record_foundry_brew_conflicts() {
  record_brew_owner_conflict foundry 'the native Foundry component'
}
