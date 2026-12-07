#!/bin/sh

# Colors and prompt alignment apply only to messages from this installer.

UI_COLOR=false
UI_PROMPT_COLUMN=0

ui_init() {
  if [ -t 1 ] && [ "${TERM:-dumb}" != dumb ] && [ -z "${NO_COLOR+x}" ]; then
    UI_COLOR=true
  fi
}

ui_style() {
  if [ "$UI_COLOR" = true ]; then
    printf '\033[%sm' "$1"
  fi
}

ui_reset() {
  if [ "$UI_COLOR" = true ]; then
    printf '\033[0m'
  fi
}

ui_heading() {
  printf '\n'
  ui_style '1;36'
  printf '%s\n' '────────────────────────────────────────'
  printf '  %s\n' "$1"
  printf '%s\n' '────────────────────────────────────────'
  ui_reset
  printf '\n'
}

ui_section() {
  # Prompts in a section share a right edge when the terminal can support it.
  UI_PROMPT_COLUMN=0
  if [ -t 1 ]; then
    ui_columns=$(tput cols 2>/dev/null || printf 0)
    case "$ui_columns" in
      ''|*[!0-9]*) ui_columns=0 ;;
    esac

    if [ "$ui_columns" -ge 64 ] 2>/dev/null; then
      UI_PROMPT_COLUMN=58
    fi
  fi

  ui_heading "$1"
}

ui_step() {
  printf '  → %s\n' "$*"
}

ui_info() {
  printf '    %s\n' "$*"
}

ui_success() {
  ui_style '32'
  printf '  ✓ %s\n' "$*"
  ui_reset
}

ui_warn() {
  ui_style '33'
  printf '  ! %s\n' "$*"
  ui_reset
}

ui_error() {
  ui_style '31'
  printf '  ✗ %s\n' "$*" >&2
  ui_reset
}

ui_summary() {
  ui_heading "$1"
}

ui_prompt_yes_no() {
  ui_prompt_label=$1
  ui_prompt_default=$2

  case "$ui_prompt_default" in
    y) ui_prompt_suffix='[Y/n]' ;;
    n) ui_prompt_suffix='[y/N]' ;;
    *)
      ui_error "invalid prompt default: $ui_prompt_default"
      return 2
      ;;
  esac

  # Send the prompt to stderr so the caller can capture just the answer.
  while :; do
    if [ "$UI_PROMPT_COLUMN" -gt 0 ] 2>/dev/null; then
      ui_prompt_prefix="  $ui_prompt_label"
      ui_prompt_length=${#ui_prompt_prefix}
      ui_prompt_padding=$((UI_PROMPT_COLUMN - ui_prompt_length))
      if [ "$ui_prompt_padding" -gt 1 ] 2>/dev/null; then
        printf '%s%*s%s ' "$ui_prompt_prefix" "$ui_prompt_padding" '' "$ui_prompt_suffix" >&2
      else
        printf '%s %s ' "$ui_prompt_prefix" "$ui_prompt_suffix" >&2
      fi
    else
      printf '  %s %s ' "$ui_prompt_label" "$ui_prompt_suffix" >&2
    fi

    if ! IFS= read -r ui_prompt_answer; then
      ui_error 'could not read an answer from the terminal'
      return 2
    fi

    case "$ui_prompt_answer" in
      '')
        printf '%s\n' "$ui_prompt_default"
        return 0
        ;;
      y|Y|yes|YES|Yes)
        printf 'y\n'
        return 0
        ;;
      n|N|no|NO|No)
        printf 'n\n'
        return 0
        ;;
      *)
        printf '  Please answer yes or no.\n' >&2
        ;;
    esac
  done
}
