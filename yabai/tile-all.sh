#!/bin/sh

# Put every window on the current desktop into the grid, whatever was floating.
# The grid is rebuilt from scratch: the focused window goes first, and each next
# one splits the largest window left, so four windows make a 2x2 grid. Bound in
# skhd to Cmd+Ctrl+A.

YABAI=/opt/homebrew/bin/yabai
JQ=/usr/bin/jq

[ "$("$YABAI" -m query --spaces --space | "$JQ" -r '.type')" = bsp ] ||
  "$YABAI" -m space --layout bsp

# Minimized and hidden windows, dialogs, fixed-size windows and popups (the same
# titles as the popup rule in yabairc) are left alone.
ids=$("$YABAI" -m query --windows --space | "$JQ" -r '
  map(select(.subrole == "AXStandardWindow" and ."can-resize"
    and (."is-minimized" or ."is-hidden" or ."is-native-fullscreen" | not)
    and (.title | test("(^| )(Info|Settings|Preferences|Connect to Server)$|^Picture.in.[Pp]icture$") | not)))
  | sort_by((."has-focus" | not), .frame.x, .frame.y) | .[].id')
[ -n "$ids" ] || exit 0

for id in $ids; do
  [ "$("$YABAI" -m query --windows --window "$id" | "$JQ" -r '."is-floating"')" = true ] ||
    "$YABAI" -m window "$id" --toggle float
done

for id in $ids; do
  # Largest tiled window and the side to split it on; empty for the first one.
  split=$("$YABAI" -m query --windows --space | "$JQ" -r '
    map(select(.subrole == "AXStandardWindow" and (."is-floating" | not)
      and (."is-minimized" or ."is-hidden" | not)))
    | max_by(.frame.w * .frame.h) // empty
    | "\(.id) \(if .frame.w >= .frame.h then "east" else "south" end)"')
  # shellcheck disable=SC2086 # split on purpose into id and direction
  [ -z "$split" ] || { set -- $split; "$YABAI" -m window "$1" --insert "$2"; }
  "$YABAI" -m window "$id" --toggle float
done
