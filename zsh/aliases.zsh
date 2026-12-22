# Aliases
# Sourced by ~/.zshrc

# eza — modern ls replacement
alias ls='eza --group-directories-first --icons=auto'
alias la='eza -a --group-directories-first --icons=auto'
alias ll='eza -l --group-directories-first --icons=auto --git --header'
alias lla='eza -la --group-directories-first --icons=auto --git --header'
alias lt='eza --tree --level=2 --icons=auto'
alias ltl='eza --tree --level=2 --icons=auto -l --git --header'
alias l.='eza -a --icons=auto | grep "^\\."'

# Pi coding agent aliases
alias pi-u='PI_CODING_AGENT_DIR=~/.pi/profiles/unipi pi'
alias pi-sp='PI_CODING_AGENT_DIR=~/.pi/profiles/superpowers pi'
alias pi-sdlcf='PI_CODING_AGENT_DIR=~/.pi/profiles/sdlc-factory pi'
