#!/bin/sh

# Make the focused window wider or narrower. The right edge moves, or the left
# one when the window is at the right side of the screen. The side is worked out
# here, because after a resize yabai's rounding can make it move the wrong edge
# of a window at the right side, which undid every second step.
#
# yabai also ignores the minimum width apps have (Chrome's is about 626) and lets
# windows overlap, so a step that leaves them overlapping is undone. Bound in
# skhd to Cmd+Ctrl+= and Cmd+Ctrl+-.
#
# Usage: resize.sh grow | resize.sh shrink

YABAI=/opt/homebrew/bin/yabai
JQ=/usr/bin/jq

case $1 in
  grow) step=60 ;;
  shrink) step=-60 ;;
  *) exit 2 ;;
esac

window=$("$YABAI" -m query --windows --window) || exit 0
id=$(printf '%s' "$window" | "$JQ" -r '.id')
right=$(printf '%s' "$window" | "$JQ" '.frame | .x + .w | floor')
screen=$("$YABAI" -m query --displays --display | "$JQ" '.frame | .x + .w | floor')

resize() {
  if [ "$right" -gt $((screen - 40)) ]; then
    "$YABAI" -m window "$id" --resize "left:$((-$1)):0" 2>/dev/null
  else
    "$YABAI" -m window "$id" --resize "right:$1:0" 2>/dev/null
  fi
}

# Total area where tiled windows cover each other.
# shellcheck disable=SC2016 # $f, $i, $a... are jq variables, not shell
overlap() {
  "$YABAI" -m query --windows --space | "$JQ" '
    [.[] | select(.subrole == "AXStandardWindow" and (."is-floating" | not)
      and (."is-minimized" or ."is-hidden" | not)) | .frame] as $f
    | [range($f | length) as $i | range($i + 1; $f | length) as $j
      | $f[$i] as $a | $f[$j] as $b
      | (([$a.x + $a.w, $b.x + $b.w] | min) - ([$a.x, $b.x] | max)) as $w
      | (([$a.y + $a.h, $b.y + $b.h] | min) - ([$a.y, $b.y] | max)) as $h
      | select($w > 1 and $h > 1) | $w * $h] | add // 0 | floor'
}

before=$(overlap)
resize "$step" || exit 0

# Apps resize at their own speed, so windows can overlap for a moment. Only an
# overlap that stays means a window reached its minimum width.
for _ in 1 2 3 4 5 6; do
  sleep 0.1
  [ "$(overlap)" -gt "$before" ] || exit 0
done
resize "$((-step))"
