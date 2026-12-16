export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="agnoster"

plugins=(
    git
    fzf-tab
    zsh-syntax-highlighting
    zsh-autosuggestions
)

source $ZSH/oh-my-zsh.sh

# fzf integration
if command -v fzf >/dev/null 2>&1; then
    source <(fzf --zsh) 2>/dev/null || true
fi

export EDITOR="nvim"
export PATH="$HOME/.local/bin:$HOME/.opencode/bin:$HOME/.cargo/bin:$PATH"

. "$HOME/.local/bin/env"


# Added by Antigravity CLI installer
export PATH="/home/freerpcos/.local/bin:$PATH"

# >>> atuin-sync >>>
export PATH="$HOME/.local/bin:$PATH"
command -v atuin >/dev/null 2>&1 && eval "$(atuin init zsh)"
# <<< atuin-sync <<<

# >>> power-cli-tools >>>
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
command -v gio >/dev/null 2>&1 && alias del="gio trash"

zstyle ":fzf-tab:complete:cd:*" fzf-preview "eza -1 --color=always \$realpath"
zstyle ":fzf-tab:complete:__zoxide_z:*" fzf-preview "eza -1 --color=always \$realpath"
zstyle ":completion:*" menu no

command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"
command -v direnv >/dev/null 2>&1 && eval "$(direnv hook zsh)"

function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d "" cwd < "$tmp"
    [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
}

function t() {
    local session
    session=$(sesh list --icons | fzf --height 50% --reverse --no-sort --ansi --border-label " sesh " --prompt "⚡  ")
    [ -n "$session" ] && sesh connect "$session"
}
# <<< power-cli-tools <<<
