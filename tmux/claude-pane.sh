#!/usr/bin/env bash
# Open, hide and show Claude as a full-height pane on the right edge of a
# window, 35% of the window wide (Cmd+Ctrl+L, see the C-M-l binding in
# .tmux.conf). Claude is the pane's own process, so the pane closes when Claude
# exits.
#
# Hide moves the pane into its own detached session, claude-pane-<pane number>,
# so Claude keeps running while it is out of sight. The claude- prefix keeps
# that session out of the session pickers (list-sessions.sh) and lets the
# tmux-claude-hatch picker (prefix + i) find it. The session is sized like the
# pane, so Claude sees no resize while hidden. Show moves the pane back, and the
# empty session closes on its own.
#
# When the pane leaves the window (Claude exits, kill-pane, hide, or the pane is
# moved), the layout saved here is restored, so the other panes get their old
# sizes back. If panes were added or removed meanwhile, the saved layout no
# longer fits and tmux keeps its default resize.
#
# The restore is a global window-layout-changed hook with the window id, pane id
# and layout written into it. A hook on the window itself is not reliable: when
# the closed pane was the window's active pane and the client is viewing another
# window, tmux runs the hook in the viewed window, so it never finds a window
# hook. The hook is a pure format check (no shell), does nothing while the pane
# is still in its window, and removes itself once it has run.
#
# The layout is only restored while the window has the same number of panes as
# before Claude opened. Otherwise it no longer fits, select-layout would fail
# halfway, and tmux keeps its default resize instead.
#
# The window may have changed size since the layout was saved (for example the
# terminal was resized). select-layout applies a smaller layout as is, leaving
# the panes small inside a bigger window, so the restore first resizes the
# window to the saved size, applies the layout, then unsets the window-size
# option that resize-window forces to manual. tmux then fits the window back to
# the client and scales the panes the same way as a normal terminal resize.
#
# Usage: claude-pane.sh open <window-id> <start-dir>
#        claude-pane.sh hide <window-id> <claude-pane-id>
#        claude-pane.sh show <window-id> <hidden-pane-id> <start-dir>
#
# hide and show read once, then send all their changes as one tmux command
# list: two tmux calls per press, and no half-done state is drawn in between.

set -euo pipefail

action=${1:?missing action}
window=${2:?missing window id}

layout_fmt='#{window_layout} #{window_width} #{window_height} #{window_panes}'

# Sets $hook and $hook_cmd: the restore hook for Claude's pane $1, holding the
# layout read into $layout, $width, $height and $panes before the pane came in.
restore_hook() {
  local pane=$1
  # One hook entry per window. The 1000 offset keeps clear of index 0, which a
  # plain `set-hook -g window-layout-changed ...` would use.
  hook="window-layout-changed[$((1000 + ${window#@}))]"
  local in_window="#{m:*1*,#{S:#{W:#{?#{==:#{window_id},$window},#{P:#{==:#{pane_id},$pane}},}}}}"
  local window_exists="#{m:*1*,#{S:#{W:#{==:#{window_id},$window}}}}"
  local layout_fits="#{m:*1*,#{S:#{W:#{&&:#{==:#{window_id},$window},#{==:#{window_panes},$panes}}}}}"
  hook_cmd="if -F '$in_window' '' { set-hook -ug $hook ; if -F '$window_exists' { set-option -uw -t $window @claude_pane } ; if -F '$layout_fits' { resize-window -t $window -x $width -y $height ; select-layout -t $window '$layout' ; set-option -uw -t $window window-size } }"
}

open_claude() {
  local start_dir=$1 pane
  read -r layout width height panes < <(tmux display-message -p -t "$window" "$layout_fmt")
  pane=$(tmux split-window -t "$window" -fh -l 35% -c "$start_dir" -P -F '#{pane_id}' \
    claude --model claude-sonnet-5-5 --effort medium)
  restore_hook "$pane"
  # @claude_pane lets the key binding see that this window has its Claude pane.
  tmux set-option -w -t "$window" @claude_pane "$pane" \; set-hook -g "$hook" "$hook_cmd"

  # Claude may already have exited (for example it failed to start) before the
  # hook was set. Its layout change is then missed, so drop the hook now rather
  # than let it restore an old layout on some later change.
  if ! tmux list-panes -t "$window" -F '#{pane_id}' 2>/dev/null | grep -qxF "$pane"; then
    tmux set-hook -ug "$hook"
    tmux set-option -uw -t "$window" @claude_pane 2>/dev/null || true
  fi
}

case $action in
open)
  open_claude "${3:-$HOME}"
  ;;
hide)
  pane=${3:?missing pane id}
  read -r width height panes < <(tmux display-message -p -t "$pane" \
    '#{pane_width} #{pane_height} #{window_panes}')
  if [ "$panes" -le 1 ]; then
    tmux display-message "Claude is the only pane in this window, not hiding it"
    exit 0
  fi
  # @claude_hidden is set before the move, since the restore hook unsets
  # @claude_pane when the pane leaves. A session cannot start empty, so it
  # starts with a placeholder window (the lowest index, ^), closed once Claude's
  # pane has moved in. break-pane gives the new window the old window's size, so
  # it is resized back to the pane's. resize-window forces window-size to
  # manual, which would keep it that small in a popup (prefix + i), so the
  # option is unset again: with no client attached the size stays, and a client
  # that attaches gets the window fitted to it. @claude_origin lets the hatch
  # picker and bell forwarding find the window the pane came from. Focus goes
  # where the restore hook puts it, as when Claude exits: the pane that was
  # active when Claude came in, or tmux's own pick if panes were added or
  # closed since.
  session="claude-pane-${pane#%}"
  tmux set-option -w -t "$window" @claude_hidden "$pane" \; \
    new-session -d -s "$session" cat \; \
    break-pane -d -s "$pane" -t "$session:" \; \
    kill-window -t "$session:^" \; \
    resize-window -t "$pane" -x "$width" -y "$height" \; \
    set-option -uw -t "$pane" window-size \; \
    set-option -t "$session" @claude_origin "$window"
  ;;
show)
  pane=${3:?missing pane id}
  # alive: set while the hidden pane still exists in any session. It is a
  # list-panes filter, not part of the display-message format, which passes
  # through strftime and would mangle the % of the pane id.
  alive=
  { read -r layout width height panes; read -r alive || true; } < <(tmux \
    display-message -p -t "$window" "$layout_fmt" \; \
    list-panes -a -f "#{==:#{pane_id},$pane}" -F alive)
  if [ -z "$alive" ]; then
    # Claude exited while hidden. Open a new one instead.
    tmux set-option -uw -t "$window" @claude_hidden
    open_claude "${4:-$HOME}"
    exit 0
  fi
  restore_hook "$pane"
  tmux set-option -uw -t "$window" @claude_hidden \; \
    join-pane -fh -l 35% -s "$pane" -t "$window" \; \
    set-option -w -t "$window" @claude_pane "$pane" \; \
    set-hook -g "$hook" "$hook_cmd"
  ;;
*)
  echo "claude-pane.sh: unknown action: $action" >&2
  exit 1
  ;;
esac
