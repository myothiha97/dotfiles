#!/bin/bash
# Keep Ghostty at the font-size in ghostty/config on Linux. GTK multiplies it by
# the system text scale, which Omarchy's text size setting changes, so this
# writes font-size divided by that scale to a file that linux.conf includes.
# Runs as the user service ghostty-font-size.service and waits for changes.

schema=org.gnome.desktop.interface
key=text-scaling-factor
output="${XDG_STATE_HOME:-$HOME/.local/state}/ghostty/font-size.conf"

update() {
  local size scale line
  size=$(sed -nE 's/^font-size *= *([0-9.]+).*/\1/p' "$HOME/.dotfiles/ghostty/config" | tail -n 1)
  scale=$(gsettings get "$schema" "$key")
  [[ -n $size && -n $scale ]] || return
  line=$(LC_ALL=C awk -v size="$size" -v scale="$scale" 'BEGIN { if (scale > 0) printf "font-size = %.4f", size / scale }')
  [[ -n $line && $line != "$(cat "$output" 2>/dev/null)" ]] || return
  printf '%s\n' "$line" >"$output"
  pkill -USR2 -x ghostty # reload the config
}

mkdir -p "$(dirname "$output")"
update
gsettings monitor "$schema" "$key" | while read -r _; do update; done
