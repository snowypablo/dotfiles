#!/bin/sh

REQUIRED_ANSWER_KEYS='terminalTools zinit tmux zed nix rust uv node containerTools foundry wasm orbstack ghostty claude codex bitwarden setDefaultShell'
FEATURE_KEYS="$REQUIRED_ANSWER_KEYS rectangle"

feature_set() {
  eval "FEATURE_$1=$2"
}

feature_get() {
  eval "printf '%s\\n' \"\${FEATURE_$1}\""
}

feature_enabled() {
  [ "$(feature_get "$1")" = true ]
}

set_feature_defaults() {
  feature_set terminalTools true
  feature_set zinit true
  feature_set tmux true
  feature_set zed true
  feature_set nix true
  feature_set rust true
  feature_set uv true
  feature_set node false
  feature_set containerTools true
  feature_set foundry false
  feature_set wasm false
  feature_set orbstack true
  feature_set ghostty true
  feature_set rectangle false

  # Keep AI tools and Bitwarden opt-in on Ubuntu for headless machines.
  if [ "$DOTFILES_OS" = macos ]; then
    feature_set claude true
    feature_set codex true
    feature_set bitwarden true
    feature_set rectangle true
  else
    feature_set claude false
    feature_set codex false
    feature_set bitwarden false
  fi

  feature_set setDefaultShell true
}

load_answers_file() {
  answers_file=$1
  [ -f "$answers_file" ] || fail "answers file not found: $answers_file"
  ANSWER_KEYS_LOADED=

  # Existing answers files keep their app selections unless they opt in.
  feature_set rectangle false

  while IFS='=' read -r answer_key answer_value; do
    case "$answer_key" in
      ''|'#'*) continue ;;
    esac

    # Validate the key before feature_set uses it in a shell variable name.
    case " $FEATURE_KEYS " in
      *" $answer_key "*) ;;
      *) fail "unknown feature in answers file: $answer_key" ;;
    esac

    case "$answer_value" in
      true|false)
        feature_set "$answer_key" "$answer_value"
        ANSWER_KEYS_LOADED="$ANSWER_KEYS_LOADED $answer_key"
        ;;
      *) fail "invalid value for $answer_key: expected true or false" ;;
    esac
  done < "$answers_file"

  for required_key in $REQUIRED_ANSWER_KEYS; do
    case " $ANSWER_KEYS_LOADED " in
      *" $required_key "*) ;;
      *) fail "answers file is missing required feature: $required_key" ;;
    esac
  done
}

ask_feature() {
  ask_key=$1
  ask_label=$2
  ask_default=$3
  ask_result=$(ui_prompt_yes_no "$ask_label" "$ask_default")

  case "$ask_result" in
    y) feature_set "$ask_key" true ;;
    n) feature_set "$ask_key" false ;;
    *) fail "invalid answer for $ask_key" ;;
  esac
}

collect_preferences() {
  ui_section 'Shell and terminal'
  ask_feature terminalTools 'Install terminal utilities?' y
  ask_feature zinit 'Install Zinit and community shell plugins?' y
  ask_feature tmux 'Install tmux, TPM, and Nord?' y

  ui_section 'Desktop apps'
  ask_feature zed 'Install Zed?' y
  if feature_enabled bitwarden; then
    ask_feature bitwarden 'Install Bitwarden Desktop?' y
  else
    ask_feature bitwarden 'Install Bitwarden Desktop through Snap?' n
  fi

  ui_section 'AI coding tools'
  if [ "$DOTFILES_OS" = macos ]; then
    ask_feature claude 'Install Claude Desktop and Claude Code CLI?' y
    ask_feature codex 'Install ChatGPT Desktop and Codex CLI?' y
  else
    ask_feature claude 'Install Claude Code CLI and the desktop app on supported Ubuntu releases?' n
    ask_feature codex 'Install Codex CLI and ChatGPT Desktop on supported Ubuntu releases?' n
  fi

  ui_section 'Development tooling'
  ask_feature nix 'Install Nix and its shell integrations?' y
  ask_feature rust "Install Rust $RUST_TOOLCHAIN?" y
  ask_feature uv 'Install uv?' y
  ask_feature node "Install Node $NODE_VERSION through NVM?" n
  ask_feature containerTools 'Install container development tools?' y
  ask_feature foundry 'Install Foundry?' n
  ask_feature wasm 'Install WebAssembly tools?' n

  if [ "$DOTFILES_OS" = macos ]; then
    ui_section 'macOS applications'
    ask_feature orbstack 'Install OrbStack as the container engine?' y
    ask_feature ghostty 'Install Ghostty and JetBrainsMono Nerd Font?' y
    ask_feature rectangle 'Install Rectangle?' y
  else
    feature_set orbstack false
    feature_set ghostty false
    feature_set rectangle false
  fi

  ui_section 'System configuration'
  ask_feature setDefaultShell 'Set Zsh as the login shell?' y
}

resolve_preferences() {
  if [ "$DOTFILES_OS" != macos ]; then
    feature_set orbstack false
    feature_set ghostty false
    feature_set rectangle false
  fi
}

feature_summary() {
  for summary_key in $FEATURE_KEYS; do
    if feature_enabled "$summary_key"; then
      printf '%s\n' "$summary_key"
    fi
  done
}
