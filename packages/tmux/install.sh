#!/bin/sh

# Both plugins are checked out at fixed revisions.
TPM_COMMIT=e261deb1b47614eed3400089ce7197dc68acc4eb
NORD_TMUX_COMMIT=f7b6da07ab55fe32ee5f7d62da56d8e5ac691a92

install_tpm() {
  feature_enabled tmux || return 0

  tmux_plugins_dir=${XDG_DATA_HOME:-$HOME/.local/share}/tmux/plugins
  pinned_checkout "$tmux_plugins_dir/tpm" https://github.com/tmux-plugins/tpm.git "$TPM_COMMIT" TPM
  pinned_checkout "$tmux_plugins_dir/nord-tmux" https://github.com/arcticicestudio/nord-tmux.git "$NORD_TMUX_COMMIT" Nord
}

record_tmux_brew_conflicts() {
  record_brew_owner_conflict tpm 'the pinned tmux component'
}
