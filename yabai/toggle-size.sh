#!/bin/sh

# Cycle the focused Ghostty window through small, medium and filling its
# display (small -> medium -> fill -> small), centered. Any other size goes to
# small. Bound in skhd to Cmd+Shift+Y for Ghostty only. Ghostty has no
# "resize to N x M" action, so yabai does the resize.
#
# Sizes are yabai window frames in points, title bar included. A new window
# opens at medium, so the first press fills the display:
#   small  892x652  = 104x24 now (111x26 at font-size 14, the default until
#                     2026-12-01)
#   medium 1300x990 = 152x38 at font-size 14.2, the ghostty/config default
# Update medium when window-width/height or the font size changes.

YABAI=/opt/homebrew/bin/yabai
JQ=/usr/bin/jq

SMALL_W=892 SMALL_H=652
MEDIUM_W=1300 MEDIUM_H=990

window=$("$YABAI" -m query --windows --window) || exit 0
display=$("$YABAI" -m query --displays --window) || exit 0
width=$(printf '%s' "$window" | "$JQ" -r '.frame.w | round')

# True when the width is within 2 pt of $1 (rounding).
near() { [ $((width - $1)) -ge -2 ] && [ $((width - $1)) -le 2 ]; }

# Medium: fill the display (same grid as yabai/toggle-fill.sh).
if near "$MEDIUM_W"; then
  "$YABAI" -m window --grid 1:1:0:0:1:1
  exit 0
fi

# Small: grow to medium. Any other size, filled included: shrink to small.
if near "$SMALL_W"; then
  w=$MEDIUM_W h=$MEDIUM_H grow=true
else
  w=$SMALL_W h=$SMALL_H grow=false
fi

# Top-left corner that centers the new size, in yabai's global coordinates.
# shellcheck disable=SC2016 # $d is a jq variable, not shell
pos=$("$JQ" -n -r --argjson d "$display" --argjson w "$w" --argjson h "$h" '
  "\(($d.frame.x + ($d.frame.w - $w) / 2) | floor):\(($d.frame.y + ($d.frame.h - $h) / 2) | floor)"')

# macOS cuts a window off at the screen edge, so move first when growing and
# resize first when shrinking.
if [ "$grow" = true ]; then
  "$YABAI" -m window --move "abs:$pos"
  "$YABAI" -m window --resize "abs:$w:$h"
else
  "$YABAI" -m window --resize "abs:$w:$h"
  "$YABAI" -m window --move "abs:$pos"
fi
