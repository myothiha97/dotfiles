#!/usr/bin/env bash
# Toggle between the current pane and the "yazi" window of the "yazi-files"
# session (prefix + o).
#
# From anywhere else: remember the current pane, then switch to yazi-files:yazi,
# creating the session or window in the current directory if it is missing.
# From yazi-files:yazi: switch back to the remembered pane, or to the last
# session if that pane is gone.
#
# From inside the prefix + u popup (popup.sh): close the popup and show yazi in
# the terminal under it instead. A popup does not pass image escape sequences
# through to Ghostty, so yazi there would show a stale image for every preview.
# Going back reopens the popup, if its session still exists.
#
# yazi is typed into a shell rather than run as the window command, so quitting
# it leaves a usable prompt behind instead of closing the window.
#
# Usage: yazi-session.sh <client-tty> <session> <window> <pane> <start-dir>

set -euo pipefail

client=${1:?missing client tty}
current_session=${2:?missing session name}
current_window=${3:?missing window name}
current_pane=${4:?missing pane id}
start_dir=${5:-$HOME}

session="yazi-files"
window="yazi"
target="=$session:$window"

if [ "$current_session" = "$session" ] && [ "$current_window" = "$window" ]; then
  back=$(tmux show-options -gqv @yazi-return)
  popup=$(tmux show-options -gqv @yazi-return-popup)
  # Clear it on every return, so a later trip from a normal pane never reopens it.
  tmux set-option -gu @yazi-return-popup

  # display-message succeeds even for a closed pane, printing an empty format,
  # so compare the id it prints to tell whether the pane still exists.
  if [ -n "$back" ] &&
    [ "$(tmux display-message -p -t "$back" '#{pane_id}' 2>/dev/null)" = "$back" ]; then
    tmux select-window -t "$back"
    tmux select-pane -t "$back"
    tmux switch-client -c "$client" -t "$back"
  else
    tmux switch-client -c "$client" -l 2>/dev/null ||
      tmux display-message -c "$client" "No session to go back to"
  fi

  if [ -n "$popup" ] && tmux has-session -t "=$popup" 2>/dev/null; then
    exec "$(dirname "$0")/popup.sh" open "$client" \
      "$(tmux show-options -qv -t "=$popup:" @popup_origin)" "$start_dir"
  fi
  exit 0
fi

# The popup's own client, in the popup's session: act on the terminal under it.
popup_outer=
if [ "${current_session#popup-}" != "$current_session" ] &&
  [ "$(tmux show-options -qv -t "=$current_session:" @popup_client)" = "$client" ]; then
  popup_outer=$(tmux show-options -qv -t "=$current_session:" @popup_outer)
fi

if [ -n "$popup_outer" ]; then
  # Return to the pane under the popup, then reopen the popup from there. The
  # filter sits in a variable: bash 3.2 brace-expands it inside "$(... "...")".
  outer_filter="#{==:#{client_tty},$popup_outer}"
  tmux set-option -g @yazi-return \
    "$(tmux list-clients -f "$outer_filter" -F '#{pane_id}')"
  tmux set-option -g @yazi-return-popup "$current_session"
else
  tmux set-option -g @yazi-return "$current_pane"
  tmux set-option -gu @yazi-return-popup
fi

# Naming the window with -n turns off automatic-rename, so the name sticks.
if ! tmux has-session -t "=$session" 2>/dev/null; then
  tmux new-session -d -s "$session" -n "$window" -c "$start_dir"
  tmux send-keys -t "$target" yazi Enter
elif ! tmux list-windows -t "=$session" -F '#{window_name}' | grep -qxF "$window"; then
  tmux new-window -d -t "=$session:" -n "$window" -c "$start_dir"
  tmux send-keys -t "$target" yazi Enter
else
  # The window exists but yazi was quit: restart it if a shell is waiting.
  case "$(tmux display-message -p -t "$target" '#{pane_current_command}')" in
    zsh|bash|sh|fish) tmux send-keys -t "$target" yazi Enter ;;
  esac
fi

if [ -n "$popup_outer" ]; then
  # Detach the popup's client, as prefix + u does, so the popup closes and its
  # session keeps running.
  tmux detach-client -t "$client"
  client=$popup_outer
fi

tmux switch-client -c "$client" -t "$target"
