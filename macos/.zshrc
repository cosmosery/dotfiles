typeset -U path PATH

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="agnoster"

plugins=(
    git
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
# <<< power-cli-tools <<<
