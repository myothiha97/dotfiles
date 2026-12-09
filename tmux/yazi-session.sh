#!/usr/bin/env bash
# Toggle between the current pane and the "yazi" window of the "yazi-files"
# session (prefix + o).
#
# From anywhere else: remember the current pane, then switch to yazi-files:yazi,
# creating the session or window in the current directory if it is missing.
# From yazi-files:yazi: switch back to the remembered pane, or to the last
# session if that pane is gone.
#
# From inside a tmux-claude-hatch popup: close the popup and show yazi in the
# outer client instead. A popup does not pass image escape sequences through to
# Ghostty, so yazi there shows a stale image for every preview. Going back
# reopens the popup on the same Claude session, if it is still running.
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

hatch_prefix=$(tmux show-options -gqv @claude_session_prefix)
hatch_prefix=${hatch_prefix:-claude-}
hatch_launch="${TMUX_PLUGIN_MANAGER_PATH:-$HOME/.tmux/plugins/}tmux-claude-hatch/scripts/launch.sh"

# A format value for one client, by tty.
client_format() {
  tmux list-clients -f "#{==:#{client_tty},$1}" -F "$2"
}

# A popup's client is started by the tmux server (through a shell at most),
# while a terminal's client is not. tmux has no format for "client in popup".
is_popup_client() {
  local pid=$1 server _
  server=$(tmux display-message -p '#{pid}')
  for _ in 1 2 3; do
    pid=$(ps -o ppid= -p "$pid" 2>/dev/null | tr -d ' ') || return 1
    if [ -z "$pid" ] || [ "$pid" -le 1 ]; then return 1; fi
    if [ "$pid" = "$server" ]; then return 0; fi
  done
  return 1
}

# The most recently used client that is not inside a popup.
outer_client() {
  local pid tty
  while read -r _ pid tty; do
    if ! is_popup_client "$pid"; then
      echo "$tty"
      return
    fi
  done < <(tmux list-clients -F '#{client_activity} #{client_pid} #{client_tty}' | sort -rn)
}

if [ "$current_session" = "$session" ] && [ "$current_window" = "$window" ]; then
  back=$(tmux show-options -gqv @yazi-return)
  hatch=$(tmux show-options -gqv @yazi-return-hatch)
  # Clear it on every return, so a later trip from a normal pane never reopens it.
  tmux set-option -gu @yazi-return-hatch

  if [ -n "$back" ] && tmux display-message -p -t "$back" '' >/dev/null 2>&1; then
    tmux select-window -t "$back"
    tmux select-pane -t "$back"
    tmux switch-client -c "$client" -t "$back"
  else
    back=
    tmux switch-client -c "$client" -l 2>/dev/null ||
      tmux display-message -c "$client" "No session to go back to"
  fi

  # Reopen the popup only if Claude is still running: launch.sh would start a
  # new Claude session for a session that is gone.
  if [ -n "$hatch" ] && tmux has-session -t "=$hatch" 2>/dev/null; then
    if [ -x "$hatch_launch" ]; then
      origin=
      [ -n "$back" ] && origin=$(tmux display-message -p -t "$back" '#{window_id}')
      exec "$hatch_launch" "$(tmux display-message -p -t "=$hatch:" '#{session_path}')" "$origin"
    fi
    tmux display-message -c "$client" "yazi: hatch launch.sh not found, use prefix + u"
  fi
  exit 0
fi

# Overwrite the popup marker on every trip, set again below only from a popup.
tmux set-option -gu @yazi-return-hatch

popup_outer=
if [ "${current_session#"$hatch_prefix"}" != "$current_session" ] &&
  is_popup_client "$(client_format "$client" '#{client_pid}')"; then
  popup_outer=$(outer_client)
fi

if [ -n "$popup_outer" ]; then
  # Return to the pane under the popup, then reopen the popup from there.
  tmux set-option -g @yazi-return "$(client_format "$popup_outer" '#{pane_id}')"
  tmux set-option -g @yazi-return-hatch "$current_session"
else
  tmux set-option -g @yazi-return "$current_pane"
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
  # Detach the popup's client, as prefix + d does, so the popup closes and the
  # Claude session keeps running. display-popup -C would kill it instead, and
  # the plugin's prefix + u run-shell would then show "returned 129".
  tmux detach-client -t "$client"
  client=$popup_outer
fi

tmux switch-client -c "$client" -t "$target"
