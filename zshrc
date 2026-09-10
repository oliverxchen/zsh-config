# OPENSPEC:START
# OpenSpec shell completions configuration
fpath=("$HOME/.oh-my-zsh/custom/completions" $fpath)
autoload -Uz compinit
compinit
# OPENSPEC:END

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -n "$CURSOR_AGENT" ]]; then
  # Skip Powerlevel10k instant prompt for better compatibility with Cursor Agent
  POWERLEVEL9K_DISABLE_CONFIGURATION_WIZARD=true
  # Disable instant prompt completely
  unset POWERLEVEL9K_INSTANT_PROMPT
elif [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Keep PATH entries unique and add optional local tool directories only when
# they exist. This works on both macOS and Linux.
typeset -U path PATH
path_prepend() {
  [[ -d "$1" ]] && path=("$1" "${path[@]}")
}

path_prepend "$HOME/src/flutter/bin"
path_prepend "$HOME/.local/bin"
path_prepend "$HOME/.local/share/npm/bin"
path_prepend "$HOME/.local/share/go-1.27.1/bin"
path_prepend "$HOME/.local/share/node-v24.20.0/bin"
path_prepend "$HOME/go/bin"
path_prepend "$HOME/.cargo/bin"

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
if [[ -n "$CURSOR_AGENT" ]]; then
  # Use a simple theme for better compatibility with Cursor Agent
  ZSH_THEME="minimal"
else
  ZSH_THEME="powerlevel10k/powerlevel10k"
fi

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
  k
  zsh-autosuggestions
  zsh-completions
  zsh-history-substring-search
  zsh-syntax-highlighting
)

source "$ZSH/oh-my-zsh.sh"

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
alias zshconfig="vim ~/.zshrc"
alias ohmyzsh="vim ~/.oh-my-zsh"

# CDPATH
setopt auto_cd
cdpath=(. "$HOME" "$HOME/src")

# Hook direnv into zsh
if (( $+commands[direnv] )); then
  eval "$(direnv hook zsh)"
fi

autoload -Uz compinit
zstyle ':completion:*' menu select
fpath+=("$HOME/.zfunc")

# This speeds up pasting w/ autosuggest
# https://github.com/zsh-users/zsh-autosuggestions/issues/238
pasteinit() {
  OLD_SELF_INSERT=${${(s.:.)widgets[self-insert]}[2,3]}
  zle -N self-insert url-quote-magic # I wonder if you'd need `.url-quote-magic`?
}

pastefinish() {
  zle -N self-insert $OLD_SELF_INSERT
}
zstyle :bracketed-paste-magic paste-init pasteinit
zstyle :bracketed-paste-magic paste-finish pastefinish

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
# disable Powerlevel10k when Cursor Agent runs
if [[ -n "$CURSOR_AGENT" ]]; then
  # Skip theme initialization for better compatibility
else
  [[ -r ~/.p10k.zsh ]] && source ~/.p10k.zsh
fi

# To enable GPG signing with git
export GPG_TTY="${GPG_TTY:-$(tty 2>/dev/null || true)}"

# Google Cloud SDK is installed system-wide on the VPS and may be installed
# under $HOME on macOS.
gcloud_sdk_dir="${GCLOUD_SDK_DIR:-$HOME/google-cloud-sdk}"
if [[ -r "$gcloud_sdk_dir/path.zsh.inc" ]]; then
  source "$gcloud_sdk_dir/path.zsh.inc"
fi
if [[ -r "$gcloud_sdk_dir/completion.zsh.inc" ]]; then
  source "$gcloud_sdk_dir/completion.zsh.inc"
fi

# Rustup writes a shell snippet here when it is installed. Fall back to its
# conventional binary directory if the snippet is not present.
if [[ -r "$HOME/.cargo/env" ]]; then
  source "$HOME/.cargo/env"
else
  path_prepend "$HOME/.cargo/bin"
fi

# SDKMAN and Java are optional local tools.
export SDKMAN_DIR="$HOME/.sdkman"
if [[ -r "$SDKMAN_DIR/bin/sdkman-init.sh" ]]; then
  source "$SDKMAN_DIR/bin/sdkman-init.sh"
fi
if [[ -d "$SDKMAN_DIR/candidates/java/current" ]]; then
  export JAVA_HOME="$SDKMAN_DIR/candidates/java/current"
  path_prepend "$JAVA_HOME/bin"
fi
# Terraform completion is optional. Use the installed command on either OS.
if (( $+commands[terraform] )); then
  autoload -U +X bashcompinit && bashcompinit
  complete -o nospace -C "$(command -v terraform)" terraform
fi
if [[ -d /opt/homebrew/opt/node@24/bin ]]; then
  path_prepend /opt/homebrew/opt/node@24/bin
fi

# pnpm uses different conventional data directories on macOS and Linux.
if [[ -z ${PNPM_HOME:-} ]]; then
  if [[ "$OSTYPE" == darwin* ]]; then
    PNPM_HOME="$HOME/Library/pnpm"
  else
    PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"
  fi
fi
export PNPM_HOME
path_prepend "$PNPM_HOME"

# >>> nvim-config additions >>>
export EDITOR=nvim
export VISUAL=nvim
export GIT_EDITOR=nvim
alias vim=nvim
alias vi=nvim
# <<< nvim-config additions <<<
