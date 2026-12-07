#!/bin/sh

container_tools_needs_manifest() {
  # OrbStack already provides the Docker CLI on macOS.
  [ "$DOTFILES_OS" != macos ] || ! feature_enabled orbstack
}
