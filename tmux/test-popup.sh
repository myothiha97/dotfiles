#!/usr/bin/env bash
# Regression test for the prefix + u popup (popup.sh), its prefix + o flow
# (yazi-session.sh) and its prefix + i flow (the workmux dashboard). Run it after a tmux upgrade or a change to either script:
#
#   ~/.dotfiles/tmux/test-popup.sh
#
# It never touches the live tmux server. It starts an isolated server with this
# repo's .tmux.conf, plus an outer server whose pane is a real client of it, so
# popups render and keys go through a real terminal path like Ghostty's. yazi is
# a stand-in script, and so is the dashboard, so nothing real is launched. Prints PASS/FAIL per check
# and exits 1 if any check failed.
set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
# pwd -P: on macOS /var is a link to /private/var, which tmux reports.
work="$(cd "$(mktemp -d)" && pwd -P)"
inner="popup-test-$$"
outer="popup-test-outer-$$"
T=(tmux -L "$inner")
O=(tmux -L "$outer")
failed=0

# shellcheck disable=SC2329 # called by the EXIT trap
cleanup() {
  "${O[@]}" kill-server 2>/dev/null
  "${T[@]}" kill-server 2>/dev/null
  # kill-server leaves the socket files behind.
  rm -f "${TMUX_TMPDIR:-/tmp}/tmux-$(id -u)/$inner" "${TMUX_TMPDIR:-/tmp}/tmux-$(id -u)/$outer"
  rm -rf "$work"
}
trap cleanup EXIT

check() { # check <name> <expected> <actual>
  if [ "$2" = "$3" ]; then
    echo "PASS  $1"
  else
    echo "FAIL  $1 (expected '$2', got '$3')"
    failed=1
  fi
}

mkdir -p "$work/bin" "$work/dir one" "$work/dir two" "$work/it's three"
printf '#!/bin/sh\necho FAKE-YAZI; exec cat\n' >"$work/bin/yazi"
chmod +x "$work/bin/yazi"
# The dashboard stand-in: an empty line closes it, a pane id jumps there the
# way workmux does (switch-client -t <pane>).
# shellcheck disable=SC2016 # expanded by the stand-in, not here
printf '#!/bin/sh\necho FAKE-DASHBOARD; read t; [ -z "$t" ] || tmux switch-client -t "$t"\n' >"$work/bin/dashboard"
chmod +x "$work/bin/dashboard"

# A plain sh as every pane's shell keeps the user's zshrc out of the test.
env PATH="$work/bin:$PATH" POPUP_DASHBOARD="$work/bin/dashboard" "${T[@]}" -f "$here/.tmux.conf" \
  new -d -s work -n one -c "$work/dir one" -x 120 -y 40
"${T[@]}" set -g default-command "env PATH='$work/bin':\$PATH PS1='$ ' /bin/sh"
"${T[@]}" respawn-pane -k -t work:one
"${T[@]}" new-window -d -t work: -n two -c "$work/dir two"
"${O[@]}" -f /dev/null new -d -s o -x 120 -y 40 \
  "env -u TMUX tmux -L $inner attach -t work:one"
sleep 1

key() { "${O[@]}" send-keys -t o C-Space; "${O[@]}" send-keys -t o "$1"; sleep 1.2; }
type_line() { "${O[@]}" send-keys -t o "$1" Enter; sleep 0.6; }
screen_has() { "${O[@]}" capture-pane -pt o | grep -c "$1"; }
fmt() { "${T[@]}" display -p -t "$1" "$2" 2>/dev/null; }
outer_session() { "${T[@]}" list-clients -f '#{!:#{m:popup-*,#{session_name}}}' -F '#{session_name}:#{window_name}' | head -1; }
win1=$(fmt work:one '#{window_id}'); pop1="popup-${win1#@}"
win2=$(fmt work:two '#{window_id}'); pop2="popup-${win2#@}"

key u
check "u opens the window's popup session" 1 "$(fmt "=$pop1:" '#{session_attached}')"
check "popup session has no status bar" off "$(fmt "=$pop1:" '#{status}')"
check "popup session belongs to its window" "$win1" "$(fmt "=$pop1:" '#{@popup_origin}')"
check "popup starts in the pane's directory" "$work/dir one" "$(fmt "=$pop1:" '#{pane_current_path}')"
# shellcheck disable=SC2016 # expanded by the popup's shell, not here
type_line 'echo MARK-$((40+2))'
check "typing goes to the popup" 1 "$(screen_has MARK-42)"

key u
check "u inside the popup hides it" 0 "$(fmt "=$pop1:" '#{session_attached}')"
check "hidden popup keeps running" 1 "$("${T[@]}" has-session -t "=$pop1" && echo 1)"
key u
check "u reopens the same shell" 1 "$(screen_has MARK-42)"

key o
check "o from the popup shows yazi in the terminal" yazi-files:yazi "$(outer_session)"
check "o from the popup closes the popup" 0 "$(fmt "=$pop1:" '#{session_attached}')"
key o
check "o from yazi returns to the window" work:one "$(outer_session)"
check "o from yazi reopens the popup" 1 "$(fmt "=$pop1:" '#{session_attached}')"

key d
check "d inside the popup hides it" 0 "$(fmt "=$pop1:" '#{session_attached}')"
key o
key o
check "o round trip from a pane opens no popup" 0 "$(fmt "=$pop1:" '#{session_attached}')"
check "o round trip from a pane returns to it" work:one "$(outer_session)"

"${T[@]}" select-window -t work:two; sleep 0.3
key u
check "another window gets its own popup" 1 "$(fmt "=$pop2:" '#{session_attached}')"
key u

key i
check "i opens the dashboard" 1 "$(screen_has FAKE-DASHBOARD)"
"${O[@]}" send-keys -t o Enter; sleep 0.8
check "closing the dashboard stays in the window" work:two "$(outer_session)"
key i
type_line "$(fmt "=$pop1:" '#{pane_id}')"; sleep 0.8
check "a dashboard jump to a popup agent goes to its window" work:one "$(outer_session)"
check "a dashboard jump to a popup agent shows the popup" 1 "$(fmt "=$pop1:" '#{session_attached}')"
check "the popup shows that agent's shell" 1 "$(screen_has MARK-42)"
key i
check "i inside the popup hides the popup" 0 "$(fmt "=$pop1:" '#{session_attached}')"
check "i inside the popup opens the dashboard on the terminal" 1 "$(screen_has FAKE-DASHBOARD)"
"${O[@]}" send-keys -t o Enter; sleep 0.8
check "the dashboard request is used once" "" "$(fmt "=$pop1:" '#{@popup_then}')"
check "closing that dashboard leaves the popup hidden" 0 "$(fmt "=$pop1:" '#{session_attached}')"
"${T[@]}" select-window -t work:two; sleep 0.3

# workmux's dashboard kill (x) is kill-pane on the agent's pane.
"${T[@]}" kill-pane -t "=$pop1:"; sleep 0.5
check "killing the popup's pane ends its session" 0 "$("${T[@]}" has-session -t "=$pop1" 2>/dev/null && echo 1 || echo 0)"
"${T[@]}" select-window -t work:one; sleep 0.3
key u
check "after a kill, u opens a fresh shell" 0 "$(screen_has MARK-42)"
type_line exit; sleep 0.5
check "exiting the shell closes the popup" 0 "$("${T[@]}" has-session -t "=$pop1" 2>/dev/null && echo 1 || echo 0)"

# A quote in the folder name must not break the key (it is passed as a pane id).
"${T[@]}" new-window -t work: -n three -c "$work/it's three"; sleep 0.5
win3=$(fmt work:three '#{window_id}'); pop3="popup-${win3#@}"
key u
check "a quote in the folder name still opens the popup" "$work/it's three" "$(fmt "=$pop3:" '#{pane_current_path}')"
check "popup sessions keep detach-on-destroy on" on "$(fmt "=$pop3:" '#{detach-on-destroy}')"
key u
"${T[@]}" kill-window -t work:three; "${T[@]}" select-window -t work:two; sleep 0.5

"${T[@]}" kill-window -t work:two; sleep 0.5
check "closing a window kills its popup" 0 "$("${T[@]}" has-session -t "=$pop2" 2>/dev/null && echo 1 || echo 0)"

key u; key u
listed=$(TMUX="$(fmt work: '#{socket_path}'),0,0" "$here/list-sessions.sh" | grep -c '^popup-')
check "session pickers hide popup sessions" 0 "$listed"

# A terminal client inside a popup session (as after a dashboard jump): u must
# take it back, never detach the terminal.
"${T[@]}" switch-client -t "=$pop1:"; sleep 0.5
key u
check "u in a popup session from the terminal goes back" work:one "$(outer_session)"

TMUX="$(fmt work: '#{socket_path}'),0,0" "$here/popup.sh" open /dev/null bad-id 2>/dev/null
check "bad input shows a popup.sh message" 1 "$("${T[@]}" show-messages | grep -c "popup.sh: 'bad window id")"

exit "$failed"
