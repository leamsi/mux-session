#!/bin/bash

# mux-session.bash
# A unified session state manager for screen and tmux.
# Derived from ~/.screen/sessions_bashrc

MUX_STATE_DIR="$HOME/.mux-sessions"

if [ -n "$TMUX" ]; then
  MUX_TYPE="tmux"
  # Use TMUX_PANE ID but strip the '%' prefix if present
  MUX_ID="${TMUX_PANE//%/}"
elif [ -n "$WINDOW" ]; then
  MUX_TYPE="screen"
  MUX_ID="$WINDOW"
else
  # Not running in screen or tmux
  return 0 2>/dev/null || exit 0
fi

MUX_WIN_DIR="$MUX_STATE_DIR/$MUX_ID"

function mux_set_title() {
  local title="$1"
  if [ -n "$title" ]; then
    if [ "$MUX_TYPE" == "tmux" ]; then
      tmux rename-window "$title"
    else
      screen -p "$WINDOW" -X title "$title"
    fi
    mkdir -p "$MUX_WIN_DIR"
    echo "$title" > "$MUX_WIN_DIR/title"
  else
    echo "Usage: mux_set_title <title>"
  fi
}

# Alias for compatibility with original script
function title() {
  mux_set_title "$@"
}

function mux_save_state() {
  mkdir -p "$MUX_WIN_DIR"

  # Save Current Working Directory
  local cwd=$(pwd -L)
  if [ "$cwd" != "$HOME" ]; then
    echo "$cwd" > "$MUX_WIN_DIR/path"
  else
    rm -f "$MUX_WIN_DIR/path"
  fi

  # Save Title
  local current_title=""
  if [ "$MUX_TYPE" == "tmux" ]; then
    current_title=$(tmux display-message -t "$TMUX_PANE" -p '#W')
  else
    current_title=$(screen -p "$WINDOW" -Q title 2>/dev/null)
  fi

  if [ -n "$current_title" ]; then
    echo "$current_title" > "$MUX_WIN_DIR/title"
  fi
}

function mux_restore_state() {
  # Restore path
  if [ -r "$MUX_WIN_DIR/path" ]; then
    local saved_path=$(cat "$MUX_WIN_DIR/path")
    if [ -d "$saved_path" ]; then
      cd "$saved_path"
    fi
  fi

  # Per-window history
  export HISTFILE="$MUX_WIN_DIR/history"

  # Restore the window title
  if [ -r "$MUX_WIN_DIR/title" ]; then
    local saved_title=$(cat "$MUX_WIN_DIR/title")
    if [ "$MUX_TYPE" == "tmux" ]; then
      tmux rename-window "$saved_title"
    else
      screen -p "$WINDOW" -X title "$saved_title"
    fi
  fi

  # Custom restore/overrides
  if [ -r "$MUX_WIN_DIR/sessionrc" ]; then
    source "$MUX_WIN_DIR/sessionrc"
  fi
}

# Main initialization
# Slight delay to ensure terminal is ready (matching original script)
if [ -n "$MUX_TYPE" ]; then
  sleep 1
  mux_restore_state
fi

# Traps to save state on exit
trap "mux_save_state" EXIT SIGINT SIGTERM

# Update PS1 to show the window/pane ID
PS1="[$MUX_ID] $PS1"
