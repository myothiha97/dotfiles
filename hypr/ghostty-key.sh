#!/bin/bash
# Cmd+W and Cmd+F in Ghostty (see mac-keys.lua). Neovim gets the key when it is
# in front: there W accepts a word of a Copilot suggestion and F highlights the
# word under the cursor. Anywhere else W closes the window and F makes it full
# screen, or normal again.
# Cmd+3, 4 and 5 take a screenshot, except right after the tmux prefix, when tmux
# gets the key to switch session.
# Usage: ghostty-key.sh <w|f> <window address> <window title>
#        ghostty-key.sh <3|4|5> <window address> <screenshot command>

key=$1
title=$3
window="window = 'address:$2'"
export TMUX_TMPDIR="$HOME/.local/state/tmux" # as in zshrc

neovim_in_front() {
  # In tmux: the client whose terminal has focus. Outside it: the command that
  # Ghostty shows as the window title.
  tmux list-clients -F '#{client_flags} #{pane_current_command}' 2>/dev/null |
    /usr/bin/grep -qE '(^|,)focused[^ ]* nvim$' && return
  [[ $title =~ ^(nvim|vim|vi|v|n)($|\ ) ]]
}

after_prefix() {
  tmux list-clients -F '#{client_flags} #{client_key_table}' 2>/dev/null |
    /usr/bin/grep -qE '(^|,)focused[^ ]* prefix$'
}

send_key() {
  hyprctl dispatch "hl.dsp.send_key_state({ mods = 'SUPER', key = '$key', state = 'down', $window })"
  sleep 0.05
  hyprctl dispatch "hl.dsp.send_key_state({ mods = 'SUPER', key = '$key', state = 'up', $window })"
}

if [[ $key == [345] ]]; then
  if after_prefix; then send_key; else exec bash -c "$3"; fi
elif neovim_in_front; then
  send_key
elif [[ $key == f ]]; then
  hyprctl dispatch "hl.dsp.window.fullscreen({ mode = 'fullscreen', $window })"
else
  # Leave tmux first: the session keeps running, and Ghostty then has no running
  # program to ask about. It still asks for anything else, such as an agent.
  tmux list-clients -F '#{client_flags} #{client_name}' 2>/dev/null |
    while read -r flags client; do
      [[ ,$flags, == *,focused,* ]] && tmux detach-client -t "$client" && sleep 0.15
    done
  hyprctl dispatch "hl.dsp.window.close({ $window })"
fi
