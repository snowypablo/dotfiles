#!/bin/sh

UV_VERSION=0.12.1

install_uv() {
  feature_enabled uv || return 0

  uv_bin_dir=${UV_UNMANAGED_INSTALL:-$HOME/.local/bin}
  if has uv || [ -x "$uv_bin_dir/uv" ]; then
    ui_success 'uv is already installed'
    return 0
  fi

  ui_step "Installing uv $UV_VERSION"
  uv_installer=$(
    curl --fail --location --silent --show-error "https://astral.sh/uv/$UV_VERSION/install.sh"
  ) || fail 'Could not download the uv installer'
  UV_UNMANAGED_INSTALL="$uv_bin_dir" sh -c "$uv_installer"
}
