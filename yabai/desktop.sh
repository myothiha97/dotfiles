#!/bin/sh

# Go to desktop N of the focused display, or send the focused window there and
# follow it. Bound in skhd to Left Option+N and Left Option+Shift+N.
#
# Usage: desktop.sh go N | desktop.sh send N
#
# The desktop change goes through InstantSpaceSwitcher, because yabai cannot
# switch spaces on macOS 27 with SIP on (see focus-app.sh).

YABAI=/opt/homebrew/bin/yabai
JQ=/usr/bin/jq
ISS=/Applications/InstantSpaceSwitcher.app/Contents/MacOS/ISSCli

action=$1
n=$2

# yabai numbers spaces across all displays, InstantSpaceSwitcher per display.
# shellcheck disable=SC2016 # $n is a jq variable, not shell
space=$("$YABAI" -m query --spaces --display |
  "$JQ" -r --argjson n "$n" '.[$n - 1].index // empty')
[ -n "$space" ] || exit 0

case $action in
  go) exec "$ISS" index "$n" ;;
  send)
    id=$("$YABAI" -m query --windows --window | "$JQ" -r '.id') || exit 0
    "$YABAI" -m window "$id" --space "$space" || exit 1
    "$ISS" index "$n"
    "$YABAI" -m window --focus "$id"
    ;;
  *) exit 2 ;;
esac
