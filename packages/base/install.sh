#!/bin/sh

ubuntu_base_needed() {
  # Native installers share these download and archive tools.
  for native_component in nix uv node rust zed zinit tmux foundry claude codex; do
    if feature_enabled "$native_component"; then
      return 0
    fi
  done

  return 1
}
