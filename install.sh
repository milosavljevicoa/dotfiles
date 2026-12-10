#!/usr/bin/env bash
#
# Dotfiles installer.
#
# Symlinks tracked config files into ~/.config, so the live apps read from
# this repo. Only individual config files are managed — each ~/.config/<app>
# directory stays a real directory where the app keeps its own runtime state
# (sockets, logs, sessions, installed plugins).
#
# Safe to re-run. On first run it imports any existing real config files into
# the repo; afterwards it just ensures the symlinks are correct.

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"

# Relative paths, identical under the repo and under ~/.config.
FILES=(
  "herdr/config.toml"
  "herdr-app/settings.json"
  "herdr-app/keys.json"
  "ghostty/config.ghostty"
  "tmux/tmux.conf"
  "starship.toml"
)

link() {
  local rel="$1"
  local repo="$DOTFILES/$rel"
  local target="$CONFIG/$rel"

  mkdir -p "$(dirname "$repo")" "$(dirname "$target")"

  # Already correctly linked — nothing to do.
  if [ -L "$target" ] && [ "$(readlink "$target")" = "$repo" ]; then
    echo "ok       $rel"
    return
  fi

  if [ -L "$target" ]; then
    # Wrong symlink — replace it.
    rm "$target"
  elif [ -e "$target" ]; then
    if [ -e "$repo" ]; then
      # Both exist: keep the repo copy, back up the live one.
      mv "$target" "$target.bak.$(date +%Y%m%d%H%M%S)"
      echo "backup   $rel  (kept repo version)"
    else
      # First run: import the live file into the repo.
      mv "$target" "$repo"
      echo "import   $rel  -> repo"
    fi
  fi

  if [ ! -e "$repo" ]; then
    echo "skip     $rel  (missing in repo and in \$CONFIG)" >&2
    return
  fi

  ln -s "$repo" "$target"
  echo "link     $rel"
}

echo "dotfiles: $DOTFILES"
echo "config:   $CONFIG"
echo
for f in "${FILES[@]}"; do
  link "$f"
done
echo
echo "Done. nvim is managed separately: github.com/milosavljevicoa/nvim"
