# SoMaro OS - bash (sourced by /etc/profile for login shells)
[[ $- != *i* ]] && return
export EDITOR=nvim
export HISTSIZE=50000
export HISTFILESIZE=50000
shopt -s histappend checkwinsize
alias ls='ls --color=auto'
alias ll='ls -lah'
alias v='nvim'
alias ff='fastfetch'

if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
else
    PS1='\[\e[38;2;225;29;46m\]\u@\h\[\e[0m\] \[\e[38;2;255;214;10m\]\w\[\e[0m\] \[\e[38;2;225;29;46m\]\$\[\e[0m\] '
fi
