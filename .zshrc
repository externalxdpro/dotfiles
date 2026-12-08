# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Plugin manager setup
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit"
if [ ! -d "$ZINIT_HOME" ]; then
    mkdir -p "$(dirname $ZINIT_HOME)"
    git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi
source "${ZINIT_HOME}/zinit.zsh"

# Set path
path=($HOME/.local/bin $HOME/Applications $HOME/.config/emacs/bin $HOME/.cargo/bin $HOME/.ghcup/bin $path)
export PATH

# Skips p10k process-tree ssh detection
typeset -gx P9K_SSH=0

# Plugins
zinit ice depth=1
zinit light romkatv/powerlevel10k

zvm_after_init_commands+=('eval "$(fzf --zsh)"' '_fix_bindings')

zinit light jeffreytse/zsh-vi-mode

ZINIT[COMPINIT_OPTS]=-C
zinit wait lucid for \
    blockf zsh-users/zsh-completions \
    atinit"zicompinit; zicdreplay" Aloxaf/fzf-tab \
    atload"_zsh_autosuggest_start; _fix_bindings" zsh-users/zsh-autosuggestions \
    zsh-users/zsh-syntax-highlighting

# Fix oh-my-zsh snippets
_fix-omz-plugin() {
    [[ -f ./._zinit/teleid ]] || return 1
    local teleid="$(<./._zinit/teleid)"
    local pluginid
    for pluginid (${teleid#OMZ::plugins/} ${teleid#OMZP::}) {
        [[ $pluginid != $teleid ]] && break
    }
    (($?)) && return 1
    print "Fixing $teleid..."
    git clone --quiet --no-checkout --depth=1 --filter=tree:0 https://github.com/ohmyzsh/ohmyzsh
    cd ./ohmyzsh
    git sparse-checkout set --no-cone /plugins/$pluginid
    git checkout --quiet
    cd ..
    local file
    for file (./ohmyzsh/plugins/$pluginid/*~(.gitignore|*.plugin.zsh)(D)) {
        print "Copying ${file:t}..."
        cp -R $file ./${file:t}
    }
    rm -rf ./ohmyzsh
}

# Snippets
zinit wait lucid atpull"%atclone" atclone"_fix-omz-plugin" for \
    OMZP::{command-not-found,emacs,git,ssh,sudo}

# Prompt
[[ ! -f ~/.config/powerlevel10k/p10k.zsh ]] || source ~/.config/powerlevel10k/p10k.zsh

# Backup prompt
# eval "$(oh-my-posh init zsh --config $HOME/.config/oh-my-posh/default.toml)"

# Treat special characters as word separators
WORDCHARS=''

# Keybindings
autoload -Uz add-zsh-hook
_fix_bindings() {
  bindkey -M viins '^[OA' history-search-backward
  bindkey -M viins '^[OB' history-search-forward
  bindkey -M viins '^N' autosuggest-accept
  bindkey -M viins '^H' backward-kill-word
  bindkey -M viins '[1;5D' backward-word
  bindkey -M viins '[1;5C' forward-word
}
add-zsh-hook precmd _fix_bindings

# History
HISTSIZE=5000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

# Show hidden files in completions
setopt globdots

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
zstyle ':fzf-tab:*' fzf-flags --color=fg:1,fg+:2 --bind=tab:accept
zstyle ':fzf-tab:*' switch-group '<' '>'

# Aliases
alias mkdir='mkdir -pv'

alias ls='eza -al --color=always --group-directories-first'
alias la='eza -a --color=always --group-directories-first'
alias ll='eza -l --color=always --group-directories-first'
alias lt='eza -aT --color=always --group-directories-first'
alias l.='eza -a | egrep "^\."'

alias pacin='paru -S --skipreview --needed'        # Install software using paru
alias pacrm='paru -Runs'                           # Remove software and dependancies using paru
alias pacup='paru -Syyu'                           # Update all pkgs using paru
alias unlock='sudo rm /var/lib/pacman/db.lck'      # remove pacman lock
alias cleanup='sudo pacman -Runs (pacman -Qtdq)'   # remove orphaned packages

alias dnfin='sudo dnf install'                     # Install software using dnf
alias dnfrm='sudo dnf remove'                      # Remove software and dependancies using dnf
alias dnfup='sudo dnf update'                      # Update all pkgs using dnf

alias nixed='xdg-open ~/.config/nixos/configuration.nix'                           # Edit NixOS config file
alias nixup='sudo nixos-rebuild switch --flake ~/.config/nixos --impure'           # Update all pkgs
alias nixgc='sudo nix-collect-garbage -d'                                          # Clean old packages

alias grep='grep --color=auto'
alias egrep='egrep --color=auto'
alias fgrep='fgrep --color=auto'

alias mv='mv -i'
alias rm='rm -i'
alias ln='ln -i'

alias cp="rsync -ah --progress"
alias df='df -h'                          # human-readable sizes
alias free='free -m'                      # show sizes in MB

alias psa="ps auxf"
alias psgrep="ps aux | grep -v grep | grep -i -e VSZ -e"
alias psmem='ps auxf | sort -nr -k 4'
alias pscpu='ps auxf | sort -nr -k 3'
