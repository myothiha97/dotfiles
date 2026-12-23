#!/bin/sh

# Toggle the focused window between filling the desktop and its place. A tiled
# window zooms inside the layout. A floating one, or any window on a desktop
# without tiling, uses toggle-fill.sh, because yabai's zoom ignores those.
# Bound in skhd to Cmd+Ctrl+F.

YABAI=/opt/homebrew/bin/yabai
JQ=/usr/bin/jq

floating=$("$YABAI" -m query --windows --window | "$JQ" -r '."is-floating"') || exit 0
layout=$("$YABAI" -m query --spaces --window | "$JQ" -r '.[0].type') || exit 0

if [ "$layout" = bsp ] && [ "$floating" = false ]; then
  exec "$YABAI" -m window --toggle zoom-fullscreen
fi

exec /bin/sh "$HOME/.dotfiles/yabai/toggle-fill.sh"
