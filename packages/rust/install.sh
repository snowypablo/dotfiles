#!/bin/sh

RUST_TOOLCHAIN=1.96.0
CBINDGEN_VERSION=0.29.2
TREE_SITTER_CLI_VERSION=0.26.11

install_rust() {
  feature_enabled rust || return 0

  ui_step "Installing Rust $RUST_TOOLCHAIN through rustup"
  if ! has rustup; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --default-toolchain "$RUST_TOOLCHAIN"
    PATH="$HOME/.cargo/bin:$PATH"
  fi

  rustup toolchain install "$RUST_TOOLCHAIN"
  rustup default "$RUST_TOOLCHAIN"

  # Use the pinned toolchain even when the current directory selects another one.
  for rust_tool in \
    "cbindgen@$CBINDGEN_VERSION" \
    "tree-sitter-cli@$TREE_SITTER_CLI_VERSION"; do
    ui_step "Installing Rust tool $rust_tool"
    rust_tool_name=${rust_tool%@*}
    rust_tool_version=${rust_tool#*@}
    rustup run "$RUST_TOOLCHAIN" cargo install --locked \
      "$rust_tool_name" --version "$rust_tool_version"
  done
}

record_rust_brew_conflicts() {
  for rust_formula in rust rustup; do
    record_brew_owner_conflict "$rust_formula" 'Rustup'
  done
  record_brew_owner_conflict cbindgen 'the Rustup component'
}
