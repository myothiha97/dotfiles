#!/usr/bin/env bash
# Terminal popup (prefix + u, see the binding in .tmux.conf): a floating shell
# that belongs to one window, for claude, codex or any other tool. Hiding the
# popup keeps everything in it running, and each window has its own.
#
# A popup cannot be hidden on its own (closing it kills its command), and every
# key pressed in a popup goes to its command, so tmux keys would never work in
# it. So the shell lives in a hidden popup-<window number> session, and the
# popup runs a tmux client attached to it. The session's status bar is off, so
# the popup looks like a plain terminal, while prefix keys still reach tmux:
# prefix + u (or prefix + d) detaches the client and the popup closes. The
# session starts in the directory of the pane where the popup was first opened.
# When its window closes, the window-unlinked hook in .tmux.conf kills it.
#
# prefix + i (the workmux dashboard) also runs through here, for two cases:
# - From inside the popup, the dashboard would open nested in it. So the key
#   sets @popup_then on the popup session and hides the popup; once the popup
#   has closed, `open` sees @popup_then and opens the dashboard on the terminal.
# - A dashboard jump to an agent in a popup switches the terminal into that
#   popup's hidden session, which looks like a bare screen with no status bar.
#   So once the dashboard closes, `dashboard` moves the terminal to the popup's
#   window and shows the popup there instead.
# Both wait for the earlier popup to close (a tmux display-popup command
# returns only then), since a client shows one popup at a time.
#
# Usage: popup.sh open <client-tty> <window-id> <dir>   show the popup
#        popup.sh attach <client-tty> <window-id>       run by the popup itself
#        popup.sh dashboard <client-tty> <dir>          prefix + i
# <dir> may be a pane id (%12): the key bindings pass that, never a path, since
# a path inside their shell command breaks on a quote in a folder name.
# POPUP_DASHBOARD replaces the dashboard command (test-popup.sh uses a stand-in).
#
# Any failure shows "popup.sh: <command> failed" on the terminal's client, so a
# tmux change that breaks a step is visible instead of a popup that just closes.
set -euo pipefail

client=${2:-}
fail() {
  tmux display-message ${client:+-c "$client"} \
    "popup.sh: '$2' failed (line $1)" 2>/dev/null || true
}
trap 'fail "$LINENO" "$BASH_COMMAND"' ERR

# A folder, or the current folder of a pane given by id; $HOME if it is gone.
resolve_dir() {
  local dir=$1
  case "$dir" in
    %[0-9]*) dir=$(tmux display-message -p -t "$dir" '#{pane_current_path}') ;;
  esac
  if [ -n "$dir" ] && [ -d "$dir" ]; then echo "$dir"; else echo "$HOME"; fi
}

# Window ids look like @12; anything else means the caller passed bad input.
check_window() {
  case "$1" in
    @[0-9]*) ;;
    *) fail "$LINENO" "bad window id '$1'"; exit 1 ;;
  esac
}

case "${1:-}" in
  open)
    [ -n "$client" ] || { fail "$LINENO" "missing client tty"; exit 1; }
    window=${3:-}
    check_window "$window"
    dir=$(resolve_dir "${4:-}")
    tmux display-popup -c "$client" -E -w 90% -h 90% -b rounded -d "$dir" \
      -T " Agent " "$0 attach $client $window"
    # The popup has closed. prefix + i inside it asked for the dashboard.
    session="popup-${window#@}"
    next=$(tmux show-options -qv -t "=$session:" @popup_then 2>/dev/null || true)
    if [ "$next" = dashboard ]; then
      tmux set -u -t "=$session:" @popup_then
      exec "$0" dashboard "$client" \
        "$(tmux display-message -p -t "=$session:" '#{pane_current_path}')"
    fi
    ;;
  dashboard)
    [ -n "$client" ] || { fail "$LINENO" "missing client tty"; exit 1; }
    dir=$(resolve_dir "${3:-}")
    # The dashboard's own exit code (q, Ctrl+C) is not a popup.sh failure.
    tmux display-popup -c "$client" -E -w 90% -h 85% -d "$dir" -T " agents " \
      "${POPUP_DASHBOARD:-$HOME/.dotfiles/workmux/dashboard.sh}" || true
    # The dashboard has closed. Did its jump put the terminal in a popup?
    session=$(tmux list-clients -f "#{==:#{client_tty},$client}" \
      -F '#{session_name}' | head -1)
    case "$session" in popup-*) ;; *) exit 0 ;; esac
    window=$(tmux show-options -qv -t "=$session:" @popup_origin)
    check_window "$window"
    dir=$(tmux display-message -p -t "=$session:" '#{pane_current_path}')
    tmux switch-client -c "$client" -t "$window"
    exec "$0" open "$client" "$window" "$dir"
    ;;
  attach)
    outer=${client:?missing client tty}
    window=${3:-}
    check_window "$window"
    session="popup-${window#@}"
    # Its own call: a target in the same command list as new-session cannot
    # find the new session yet.
    if ! tmux has-session -t "=$session" 2>/dev/null; then
      tmux new-session -d -s "$session" -c "$PWD"
    fi
    # @popup_origin ties the session to its window for the cleanup hook. The
    # other two say which client is the popup's and which terminal it sits in,
    # so yazi-session.sh (prefix + o) can close the popup and act on the
    # terminal.
    # detach-on-destroy on (the default, set here as tmux-claude-hatch does) so
    # the popup closes when its shell exits, whatever the global setting.
    tmux set -t "=$session:" status off \; \
      set -t "=$session:" detach-on-destroy on \; \
      set -t "=$session:" @popup_origin "$window" \; \
      set -t "=$session:" @popup_client "$(tty)" \; \
      set -t "=$session:" @popup_outer "$outer"
    # The server's socket comes from $TMUX ("socket,pid,session"). TMUX is
    # unset for the attach so the inner client may nest; -S keeps it on this
    # server.
    exec env -u TMUX tmux -S "${TMUX%%,*}" attach-session -t "=$session"
    ;;
  *)
    echo "popup.sh: unknown action: ${1:-}" >&2
    exit 1
    ;;
esac
