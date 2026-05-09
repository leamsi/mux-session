# Mux Session Manager

A unified session state manager for `screen` and `tmux`, based on the original `sessions_bashrc`.

## Features

- **CWD Persistence**: Automatically restores the last working directory for each window/pane.
- **Title Persistence**: Saves and restores window titles.
- **Isolated History**: Each window/pane gets its own shell history file.
- **Per-window Config**: Source a custom `sessionrc` for specific windows.
- **Unified Support**: Works seamlessly in both `screen` and `tmux`.

## Installation

1. Copy `mux-session.bash` to a stable location (e.g., `~/bin/mux-session.bash` or keep it in this directory).
2. Add the following line to your `~/.bashrc`:

   ```bash
   [ -f /path/to/mux-session.bash ] && . /path/to/mux-session.bash
   ```

## Usage

### Titles
Use the `title` command (or `mux_set_title`) to set the window name. It will be remembered across restarts.
```bash
title "Project-X"
```

### Persistence
State is saved automatically when the shell exits or receives an interrupt signal.

- **Storage**: State is stored in `~/.mux-sessions/<id>/`.
- **Custom Overrides**: If you want specific environment variables or aliases for a specific window, create a `sessionrc` file in the window's state directory:
  ```bash
  echo "export PROJECT_MODE=dev" > ~/.mux-sessions/1/sessionrc
  ```

## Requirements
- Bash
- `tmux` or `screen`
- Standard Unix utilities (`mkdir`, `cat`, etc.)
