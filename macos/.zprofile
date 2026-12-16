typeset -U path PATH manpath MANPATH

# Homebrew (Apple Silicon)
eval "$(/opt/homebrew/bin/brew shellenv)"

# Python 3.12 Framework (preserves installed global packages)
if [ -d "/Library/Frameworks/Python.framework/Versions/3.12/bin" ]; then
    export PATH="/Library/Frameworks/Python.framework/Versions/3.12/bin:$PATH"
fi

# User-local CLIs (uv, agy, claude, herdr, opencode)
export PATH="$HOME/.opencode/bin:$HOME/.local/bin:$PATH"

# Docker Desktop CLI
if [ -d "$HOME/.docker/bin" ]; then
    export PATH="$PATH:$HOME/.docker/bin"
fi

# MacPorts fallback (placed after Homebrew to prevent shadowing)
if [ -d "/opt/local/bin" ]; then
    export PATH="$PATH:/opt/local/bin:/opt/local/sbin"
    export MANPATH="${MANPATH:+$MANPATH:}/opt/local/share/man"
fi
