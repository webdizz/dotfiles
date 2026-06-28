
# Kiro CLI pre block. Keep at the top of this file.
[[ -f "${HOME}/Library/Application Support/kiro-cli/shell/bash_profile.pre.bash" ]] && builtin source "${HOME}/Library/Application Support/kiro-cli/shell/bash_profile.pre.bash"

PATH=$HOME/dev/tools/mvn/bin:$PATH
PATH=$PATH:$HOME/dev/tools/oracle/client
PATH=$PATH:$HOME/dev/tools/bin
PATH=$PATH:$HOME/dev/tools/sbt/bin
PATH=$PATH:$HOME/dev/tools/opends/bin
PATH=$PATH:$HOME/dev/tools/mongodb/bin
PATH=$PATH:$HOME/dev/tools/gradle/bin
PATH=$PATH:$HOME/dev/tools/scala/bin
PATH=$PATH:$HOME/dev/tools/pmd/bin
PATH=$PATH:$HOME/dev/tools/maestro-cli/bin
PATH=$PATH:$HOME/dev/tools/android_sdk/tools
PATH=$PATH:$HOME/dev/tools/android_sdk/platform-tools
PATH=$PATH:$HOME/dev/appservers/ATG/home/bin
PATH=$PATH:/opt/subversion/bin
PATH=$PATH:/Applications/Utils/kdiff3.app/Contents/MacOS
PATH=$PATH:/usr/local/mysql/bin
PATH=/usr/local/git/bin:$PATH
PATH=$PATH:/Applications/Vagrant/bin

export PATH

export ATG_DIR=$HOME/dev/appservers/ATG
export ATG_HOME=$HOME/dev/appservers/ATG
export DYNAMO_HOME=$ATG_DIR/home
export JBOSS_HOME=$HOME/dev/appservers/jboss-eap-5.1/jboss-as

alias ll='ls -laG'
alias ctail='grc tail'
alias aq='aquamacs'
alias e='emacsclient -t'
alias ec='emacsclient -c'

export DYLD_LIBRARY_PATH=$DYLD_LIBRARY_PATH:$HOME/dev/tools/oracle/client

export CLICOLOR=1
export LSCOLORS=ExFxCxDxBxegedabagacad
# Tell grep to highlight matches
export GREP_OPTIONS='--color=auto'

export SB_ENABLED=true

#source $HOME/dev/tools/bin/git-completion.bash
#source /opt/boxen/env.sh

#source $HOME/.grcat
#source "`brew --prefix`/etc/grc.bashrc"


#THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
export SDKMAN_DIR="/Users/webdizz/.sdkman"
[[ -s "/Users/webdizz/.sdkman/bin/sdkman-init.sh" ]] && source "/Users/webdizz/.sdkman/bin/sdkman-init.sh"

# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
__conda_setup="$('/opt/homebrew/Caskroom/miniconda/base/bin/conda' 'shell.bash' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "/opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh" ]; then
        . "/opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh"
    else
        export PATH="/opt/homebrew/Caskroom/miniconda/base/bin:$PATH"
    fi
fi
unset __conda_setup
# <<< conda initialize <<<


complete -C /opt/homebrew/bin/terramate terramate


# Kiro CLI post block. Keep at the bottom of this file.
[[ -f "${HOME}/Library/Application Support/kiro-cli/shell/bash_profile.post.bash" ]] && builtin source "${HOME}/Library/Application Support/kiro-cli/shell/bash_profile.post.bash"
