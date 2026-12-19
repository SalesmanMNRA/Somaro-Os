# SoMaro OS - zsh
[[ $- != *i* ]] && return
export EDITOR=nvim
export VISUAL=nvim
export HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt autocd extendedhistory sharehistory hist_ignore_dups hist_ignore_space interactive_comments prompt_subst
bindkey -e
autoload -Uz compinit && compinit -u
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

alias ls='ls --color=auto'
alias ll='ls -lah'
alias la='ls -A'
alias v='nvim'
alias ff='fastfetch'
alias update='somaro-update'
alias gs='git status'

if command -v starship >/dev/null 2>&1; then
    eval "$(starship init zsh)"
fi
