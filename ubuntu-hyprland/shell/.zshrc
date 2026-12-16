export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="agnoster"

plugins=(
    git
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
