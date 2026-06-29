
# Kiro CLI pre block. Keep at the top of this file.
[[ -f "${HOME}/Library/Application Support/kiro-cli/shell/zshrc.pre.zsh" ]] && builtin source "${HOME}/Library/Application Support/kiro-cli/shell/zshrc.pre.zsh"

#
# Executes commands at the start of an interactive session.
#

# Source Prezto.
if [[ -s "${ZDOTDIR:-$HOME}/.zprezto/init.zsh" ]]; then
  source "${ZDOTDIR:-$HOME}/.zprezto/init.zsh"
fi

# Customize to your needs...
compctl -g '~/.teamocil/*(:t:r)' teamocil


if [ -d '/usr/local/opt/mysql-client/bin' ]; then export PATH="/usr/local/opt/mysql-client/bin:$PATH"; fi



test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"

export PATH="/opt/homebrew/bin:$PATH"

export PATH="${HOME}/dev/.epam-cloud-maestro-cli/bin:$PATH"
export PATH="${HOME}/.local/bin:$PATH"



export GOPATH=$HOME/go

export PATH="/opt/homebrew/opt/mysql-client/bin:$PATH:$GOPATH/bin"

source "$(brew --prefix)/share/google-cloud-sdk/path.zsh.inc"
source "$(brew --prefix)/share/google-cloud-sdk/completion.zsh.inc"
source "$(brew --prefix)/share/zsh/site-functions"

autoload -U +X bashcompinit && bashcompinit
complete -o nospace -C /opt/homebrew/bin/terramate terramate
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"

# PMI
[[ -f "$HOME/.secrets.zsh" ]] && source "$HOME/.secrets.zsh"
# The next line updates PATH for the Google Cloud SDK.
if [ -f '/opt/homebrew/share/google-cloud-sdk/path.zsh.inc' ]; then . '/opt/homebrew/share/google-cloud-sdk/path.zsh.inc'; fi

# The next line enables shell command completion for gcloud.
if [ -f '/opt/homebrew/share/google-cloud-sdk/completion.zsh.inc' ]; then . '/opt/homebrew/share/google-cloud-sdk/completion.zsh.inc'; fi

# Added by Antigravity
export PATH="/Users/webdizz/.antigravity/antigravity/bin:$PATH"
export PATH="/opt/homebrew/sbin:$PATH"

[[ "$TERM_PROGRAM" == "kiro" ]] && . "$(kiro --locate-shell-integration-path zsh)"


# Ghostty shell integration (explicitly sourced because Prezto can remove auto-injected hooks)
if [[ -n $GHOSTTY_RESOURCES_DIR ]]; then
  source "$GHOSTTY_RESOURCES_DIR"/shell-integration/zsh/ghostty-integration
fi

# Kiro CLI post block. Keep at the bottom of this file.
[[ -f "${HOME}/Library/Application Support/kiro-cli/shell/zshrc.post.zsh" ]] && builtin source "${HOME}/Library/Application Support/kiro-cli/shell/zshrc.post.zsh"

# Modern CLI tools
source <(fzf --zsh)
eval "$(zoxide init zsh)"
eval "$(atuin init zsh)"
export MANPAGER="sh -c 'col -bx | bat -l man -p'"

# Added by @codemieai/code
export PATH="/Users/webdizz/.local/share/mise/installs/node/24.15.0/bin:$PATH"

# mise — single version manager for node, java, python, terraform
eval "$(mise activate zsh)"
