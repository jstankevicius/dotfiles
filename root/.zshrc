# Enable vim bindings
bindkey -v
export KEYTIMEOUT=1 # Removes the delay when switching modes

# History settings
HISTFILE=~/.zsh_history
HISTSIZE=5000
SAVEHIST=5000
setopt APPEND_HISTORY
setopt SHARE_HISTORY      # Share history between terminal windows
setopt HIST_IGNORE_DUPS   # Don't record a command if it's a duplicate

# Smart completions
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select # Use arrow keys to navigate completions
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}' # Case-insensitive completion

# [user@host:current_dir] %
PROMPT='[%n@%m:%~] %# '

# aliases
alias ll='ls -alh'
alias g='git'
alias ..='cd ..'
alias e='vim'
