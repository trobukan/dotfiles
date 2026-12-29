[[ $- == *i* ]] || return

shopt -s histappend checkwinsize globstar

export HISTCONTROL=ignoreboth
export HISTSIZE=10000
export HISTFILESIZE=20000

export EDITOR=nvim
export SUDO_EDITOR=nvim

for dir in "$HOME"/{.cargo/bin,go/bin,.local/bin}; do
  [[ -d $dir && :$PATH: != *":$dir:"* ]] && PATH="$PATH:$dir"
done
for dir in "$HOME"/{.blood,.opencode,.kilo}/bin; do
  [[ -d $dir && :$PATH: != *":$dir:"* ]] && PATH="$dir:$PATH"
done
unset dir
export PATH

alias ls='ls --color=auto'
alias vim='nvim'
alias vi='nvim'
alias niri-session='dbus-run-session niri --session'

command -v starship >/dev/null && eval "$(starship init bash)"
command -v zoxide >/dev/null && eval "$(zoxide init --cmd cd bash)"

if [[ -r ~/.bashrc.local ]]; then
  source ~/.bashrc.local
fi
