#!/bin/sh

# Zinit and its plugins are checked out at fixed revisions.
ZINIT_COMMIT=ed04c9cafe544a4f9d07eb8cc272ce3f4642c180
PURE_COMMIT=cc0759a0de620f191510e2e2f9748194a605b54d
FAST_SYNTAX_HIGHLIGHTING_COMMIT=3d574ccf48804b10dca52625df13da5edae7f553
ZSH_AUTOSUGGESTIONS_COMMIT=85919cd1ffa7d2d5412f6d3fe437ebdbeeec4fc5
ZSH_COMPLETIONS_COMMIT=24e22843b96588773bed3c139db94701ca605c32
FZF_TAB_COMMIT=24105b15714bfec37989ed5c5b6e60f572253019

install_zinit() {
  feature_enabled zinit || return 0

  zinit_dir=${XDG_DATA_HOME:-$HOME/.local/share}/zinit
  zinit_plugins_dir=$zinit_dir/plugins

  for zinit_plugin in \
    "sindresorhus/pure|$PURE_COMMIT" \
    "zdharma-continuum/fast-syntax-highlighting|$FAST_SYNTAX_HIGHLIGHTING_COMMIT" \
    "zsh-users/zsh-autosuggestions|$ZSH_AUTOSUGGESTIONS_COMMIT" \
    "zsh-users/zsh-completions|$ZSH_COMPLETIONS_COMMIT" \
    "Aloxaf/fzf-tab|$FZF_TAB_COMMIT"; do
    zinit_plugin_name=${zinit_plugin%%|*}
    zinit_plugin_commit=${zinit_plugin#*|}
    zinit_plugin_path=${zinit_plugin_name%/*}---${zinit_plugin_name#*/}
    zinit_plugin_url=https://github.com/$zinit_plugin_name.git
    zinit_plugin_target=$zinit_plugins_dir/$zinit_plugin_path
    legacy_plugin=$zinit_dir/zinit.git/plugins/$zinit_plugin_path

    # Older installs placed these checkouts inside Zinit's own Git repo.
    if [ ! -e "$zinit_plugin_target" ] && [ ! -L "$zinit_plugin_target" ] &&
      [ -d "$legacy_plugin/.git" ] && [ ! -L "$legacy_plugin" ] &&
      [ "$(git -C "$legacy_plugin" remote get-url origin 2>/dev/null || true)" = "$zinit_plugin_url" ] &&
      legacy_status=$(git -C "$legacy_plugin" status --porcelain) && [ -z "$legacy_status" ]; then
      mkdir -p "$zinit_plugins_dir"
      mv "$legacy_plugin" "$zinit_plugins_dir/"
    fi

    pinned_checkout "$zinit_plugin_target" "$zinit_plugin_url" "$zinit_plugin_commit" "$zinit_plugin_name"
  done

  rmdir "$zinit_dir/zinit.git/plugins" 2>/dev/null || true
  pinned_checkout "$zinit_dir/zinit.git" https://github.com/zdharma-continuum/zinit.git "$ZINIT_COMMIT" Zinit
}

record_zinit_brew_conflicts() {
  for zinit_formula in pure zsh-syntax-highlighting; do
    record_brew_owner_conflict "$zinit_formula" 'the pinned Zinit component'
  done
}
