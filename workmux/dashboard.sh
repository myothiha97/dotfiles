#!/usr/bin/env bash
# prefix + i runs this in its popup. It opens the patched dashboard
# (workmux-jumpkeys, built by build-jumpkeys.sh: l / Ctrl+l jump like Enter)
# only when it is the same version as Homebrew's workmux, so both read the same
# state format. After a `brew upgrade` it falls back to the plain dashboard and
# says how to rebuild. The version check costs about 10 ms per open.
patched="$HOME/.local/bin/workmux-jumpkeys"

if [ -x "$patched" ]; then
  if [ "$("$patched" --version)" = "$(workmux --version)" ]; then
    exec "$patched" dashboard
  fi
  tmux display-message "workmux was upgraded: run ~/.dotfiles/workmux/build-jumpkeys.sh to get l / C-l back"
fi
exec workmux dashboard
