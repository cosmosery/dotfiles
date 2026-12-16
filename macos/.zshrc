typeset -U path PATH

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="agnoster"

plugins=(
    git
    fzf-tab
    zsh-syntax-highlighting
    zsh-autosuggestions
)

source "$ZSH/oh-my-zsh.sh"

# User-local CLIs (ensured for non-login interactive shells)
export PATH="$HOME/.opencode/bin:$HOME/.local/bin:$PATH"

# fzf
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# Conda (only if installed; avoids dead PATH & duplicate compinit)
if [ -d "/opt/anaconda3" ]; then
    __conda_setup="$('/opt/anaconda3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
    if [ $? -eq 0 ]; then
        eval "$__conda_setup"
    elif [ -f "/opt/anaconda3/etc/profile.d/conda.sh" ]; then
        . "/opt/anaconda3/etc/profile.d/conda.sh"
    else
        export PATH="/opt/anaconda3/bin:$PATH"
    fi
    unset __conda_setup
fi

# Aliases
alias tablet="scrcpy --tcpip=100.68.173.115:5555"
alias tsw="sudo ifconfig awdl0 down"

# Functions
function spacevideo {
    open -n -a VLC --args \
        "https://d111bsx9oooqoh.cloudfront.net/playlist.m3u8"

    (
        nasa_url=$(streamlink --stream-url \
            "https://www.youtube.com/watch?v=ROboUHfPUrU" best) || exit
        open -n -a VLC --args "$nasa_url"
    ) </dev/null >/tmp/spacevideo.log 2>&1 &
}

# >>> power-cli-tools >>>
# eza / bat / nvim / lazydocker / safe trash aliases
if command -v eza >/dev/null 2>&1; then
    alias ls="eza --icons --group-directories-first"
    alias ll="eza -la --icons --git --group-directories-first"
    alias lt="eza --tree --level=2 --icons --group-directories-first"
    function chpwd() {
        [[ -o interactive ]] && eza --icons --group-directories-first
    }
fi
command -v bat >/dev/null 2>&1 && alias bcat="bat --paging=never"
command -v nvim >/dev/null 2>&1 && alias vim="nvim"
command -v lazydocker >/dev/null 2>&1 && alias ld="lazydocker"
command -v trash >/dev/null 2>&1 && alias del="trash"

# fzf-tab previews
zstyle ":fzf-tab:complete:cd:*" fzf-preview "eza -1 --color=always \$realpath"
zstyle ":fzf-tab:complete:__zoxide_z:*" fzf-preview "eza -1 --color=always \$realpath"
zstyle ":completion:*" menu no

# zoxide (smart cd: z <query>)
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"

# direnv (auto-load/unload project .envrc)
command -v direnv >/dev/null 2>&1 && eval "$(direnv hook zsh)"

# Atuin (encrypted cross-machine history; placed after fzf to own Ctrl+R)
command -v atuin >/dev/null 2>&1 && eval "$(atuin init zsh)"

# Yazi wrapper: press q to exit into the browsed directory, Q to stay
function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d "" cwd < "$tmp"
    [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
}

# sesh (tmux + zoxide fuzzy session picker)
function t() {
    local session
    session=$(sesh list --icons | fzf --height 50% --reverse --no-sort --ansi --border-label " sesh " --prompt "⚡  ")
    [ -n "$session" ] && sesh connect "$session"
}
# <<< power-cli-tools <<<
