#!/bin/sh

NVM_VERSION=0.40.4
NODE_VERSION=24.18.0
YARN_VERSION=1.22.22
YAML_LANGUAGE_SERVER_VERSION=1.24.0

install_nvm_node() {
  feature_enabled node || return 0

  nvm_dir=${XDG_DATA_HOME:-$HOME/.local/share}/nvm
  nvm_current=

  if [ -s "$nvm_dir/nvm.sh" ]; then
    # shellcheck disable=SC1091 # This is the current NVM installation.
    . "$nvm_dir/nvm.sh"
    nvm_current=$(nvm --version 2>/dev/null || true)
  fi

  if [ "$nvm_current" != "$NVM_VERSION" ]; then
    ui_step "Installing NVM $NVM_VERSION"

    # Chezmoi configures shell startup, so NVM can skip editing the profile.
    curl --fail --location --silent --show-error \
      "https://raw.githubusercontent.com/nvm-sh/nvm/v$NVM_VERSION/install.sh" | NVM_DIR="$nvm_dir" PROFILE=/dev/null sh
    # shellcheck disable=SC1091 # Installed by the preceding command.
    . "$nvm_dir/nvm.sh"
  fi

  ui_step "Installing Node $NODE_VERSION through NVM"
  nvm install "$NODE_VERSION"
  nvm alias default "$NODE_VERSION"

  ui_step "Activating Yarn $YARN_VERSION through Corepack"
  corepack enable
  corepack prepare "yarn@$YARN_VERSION" --activate

  ui_step "Installing yaml-language-server $YAML_LANGUAGE_SERVER_VERSION"
  npm install --global "yaml-language-server@$YAML_LANGUAGE_SERVER_VERSION"
}

record_node_brew_conflicts() {
  feature_enabled node || return 0

  for node_formula in node node@24; do
    record_brew_owner_conflict "$node_formula" 'NVM'
  done
  record_brew_owner_conflict yaml-language-server 'the pinned Node component'
}
