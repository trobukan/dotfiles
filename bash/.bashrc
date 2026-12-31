[[ $- == *i* ]] || return

shopt -s histappend checkwinsize globstar

HISTCONTROL=ignoreboth
HISTSIZE=10000
HISTFILESIZE=20000

bind '"\e[A": history-search-backward'
bind '"\e[B": history-search-forward'

bind 'set completion-ignore-case on'
bind 'set show-all-if-ambiguous on'
bind 'set colored-stats on'
bind 'set colored-completion-prefix on'

export EDITOR=nvim
export VISUAL="$EDITOR"
export SUDO_EDITOR="$EDITOR"

for dir in "$HOME"/{.cargo/bin,go/bin,.local/bin}; do
  [[ -d $dir && :$PATH: != *":$dir:"* ]] && PATH="$PATH:$dir"
done
unset dir
export PATH

alias ls='ls --color=auto'
alias vim='nvim'
alias vi='nvim'
alias niri-session='dbus-run-session niri --session'

command -v starship >/dev/null && eval "$(starship init bash)"
command -v zoxide >/dev/null && eval "$(zoxide init --cmd cd bash)"
command -v fzf >/dev/null && eval "$(fzf --bash)"

_hist_stamp=
_sync_history() {
  local status=$? stamp previous_stamp=$_hist_stamp
  # Reload after appending only when another shell changed the history file.
  if [[ -n ${HISTFILE:-} ]]; then
    stamp=$(stat -c '%d:%i:%s:%y' -- "$HISTFILE" 2>/dev/null || :)
    if history -a; then
      _hist_stamp=$(stat -c '%d:%i:%s:%y' -- "$HISTFILE" 2>/dev/null || :)
      if [[ -n $stamp && $stamp != "$previous_stamp" && -r $HISTFILE ]]; then
        history -c
        history -r
      fi
    fi
  fi
  return "$status"
}
if [[ ${PROMPT_COMMAND[*]-} != *"_sync_history"* ]]; then
  PROMPT_COMMAND+=(_sync_history)
fi

if [[ -r ~/.bashrc.local ]]; then
  # shellcheck source=/dev/null
  source ~/.bashrc.local
fi
