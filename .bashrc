#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1="\[\e[38;5;75m\]\u@\h \[\e[38;5;113m\]\w \[\e[38;5;189m\]\$ \[\e[0m\]"
alias cdwm="nvim ~/dwm/config.h"
alias mnix="sudo nixos-rebuild switch --flake ~/nixos#mastermj"
alias mnix2="sudo nixos-rebuild switch --flake ~/nixos#mastermj2"

# dotfiles bare repo
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'

# user scripts
export PATH="$HOME/.local/bin:$PATH"
