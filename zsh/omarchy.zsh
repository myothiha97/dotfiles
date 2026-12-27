# Omarchy's command-line defaults that fit next to this zshrc (Linux only).
# Picked from /usr/share/omarchy/default/bash. Left out on purpose: its prompt,
# its other key bindings, and names already used here.

# macOS sets these in /etc/zshrc and Arch does not: without them no history is
# saved, and Home, End and Delete do nothing.
HISTFILE="$HOME/.zsh_history" HISTSIZE=10000 SAVEHIST=10000
zmodload zsh/terminfo
[[ -n $terminfo[khome] ]] && bindkey "$terminfo[khome]" beginning-of-line
[[ -n $terminfo[kend] ]] && bindkey "$terminfo[kend]" end-of-line
[[ -n $terminfo[kdch1] ]] && bindkey "$terminfo[kdch1]" delete-char
[[ -n $terminfo[kcuu1] ]] && bindkey "$terminfo[kcuu1]" up-line-or-search
[[ -n $terminfo[kcud1] ]] && bindkey "$terminfo[kcud1]" down-line-or-search

# Agents run commands through these aliases too, and expect the plain tools.
[[ -n $CLAUDECODE ]] && return

# Files: long list with icons, all files, trees
if (( $+commands[eza] )); then
  alias ls='eza -lh --group-directories-first --icons=auto'
  alias lsa='ls -a'
  alias lt='eza --tree --level=2 --long --icons --git'
  alias lta='lt -a'
fi

# Find a file with a preview (ff), or find it and open it in the editor (eff)
if (( $+commands[fzf] && $+commands[bat] )); then
  alias ff="fzf --preview 'bat --theme=ansi --style=numbers --color=always -- {}'"
  # "./" keeps a file named like "+cmd" or "-c" from being read as an option.
  eff() {
    local file; file=$(ff) && [[ -n $file ]] || return
    [[ $file == /* ]] || file="./$file"
    ${EDITOR:-nvim} "$file" "$@"
  }
  # Coloured man pages
  export MANROFFOPT='-c' MANPAGER="sh -c 'col -bx | bat --theme=ansi -l man -p'"
fi

# Ctrl+R searches the command history. The empty values keep fzf's other two keys
# (Ctrl+T, Alt+C) off. Without a terminal (zsh -ic in a script) it only warns.
if (( $+commands[fzf] )) && [[ -t 0 && -r /usr/share/fzf/key-bindings.zsh ]]; then
  FZF_CTRL_T_COMMAND= FZF_ALT_C_COMMAND=
  source /usr/share/fzf/key-bindings.zsh
fi

# Open a file, folder or link in its default app, like macOS `open`
open() { xdg-open "$@" &>/dev/null &! }

alias ..='cd ..' ...='cd ../..' ....='cd ../../..'
alias d='docker'
alias t='tmux attach || tmux new -s Work'
alias gcm='git commit -m' gcam='git commit -a -m' gcad='git commit -a --amend'
n() { if (( $# )); then nvim "$@"; else nvim .; fi }

# `z name` jumps to a folder visited before. Plain `cd` is unchanged.
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"
