# OPENSPEC:START
# OpenSpec shell completions configuration
fpath=("/Users/niksun/.oh-my-zsh/custom/completions" $fpath)
autoload -Uz compinit
compinit
# OPENSPEC:END

if [[ $(uname) == "Darwin" ]]; then
    ulimit -S -n 1024
    alias tar="COPYFILE_DISABLE=1 tar"
fi

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"
plugins=(zsh-autosuggestions zsh-syntax-highlighting zsh-completions zsh-vi-mode direnv tmux ask-opencode)
source $ZSH/oh-my-zsh.sh

export XDG_CONFIG_HOME=~/.config
export CURL_CA_BUNDLE=/etc/ssl/cert.pem
export GOPATH="$HOME/.go"
export GOPROXY=https://goproxy.cn,direct
export GO111MODULE=on

# for rustup use rsproxy
export RUSTUP_DIST_SERVER="https://rsproxy.cn"
export RUSTUP_UPDATE_ROOT="https://rsproxy.cn/rustup"

# for proxy
function proxy {
    PHOST=${PHOST:=127.0.0.1}
    export https_proxy=http://$PHOST:7890
    export http_proxy=http://$PHOST:7890
    export all_proxy=socks5://$PHOST:7890
    export no_proxy=localhost,127.0.0.1,$PHOST
}

alias unproxy="unset http_proxy; unset https_proxy; unset all_proxy;"

# init project AGENTS.md from dot_vim template
DOT_VIM_DIR="${${(%):-%x}:A:h}"
function init_agent {
    local src="$DOT_VIM_DIR/AGENTS.md"
    local dst="$PWD/AGENTS.md"
    if [[ ! -f "$src" ]]; then
        echo "AGENTS.md template not found: $src" >&2
        return 1
    fi
    if [[ -e "$dst" ]]; then
        if command grep -qF "## Architecture & Design" "$dst"; then
            echo "AGENTS.md already contains '## Architecture & Design'"
            return 0
        fi
        if [[ -s "$dst" ]]; then
            [[ -n "$(tail -c 1 "$dst")" ]] && printf '\n' >> "$dst"
            printf '\n' >> "$dst"
        fi
        command cat "$src" >> "$dst"
        echo "Appended Architecture & Design to $dst"
    else
        command cp "$src" "$dst"
        echo "Created $dst"
    fi
}
alias init-agent="init_agent"
alias ls="lsd"
alias aws="aws --endpoint-url https://s3plus.vip.sankuai.com"
alias mnpm="npm --registry=http://r.npm.sankuai.com \
    --cache=$HOME/.cache/mnpm \
    --disturl=http://npm.sankuai.com/mirrors/node \
    --userconfig=$HOME/.mnpmrc"
alias enp="enpass-cli -vault=$(realpath ~)/Documents/Enpass/Vaults/primary -sort"

if [[ $(uname) != "Darwin" ]]; then
    alias docker="podman"
fi

case ":$PATH:" in
    *"$HOME/.jenv"*) ;;
    *) eval "$(jenv init -)" ;;
esac
case ":$PATH:" in
    *"fnm_multishells"*) ;;
    *) eval "$(fnm env --use-on-cd --shell zsh)" ;;
esac
eval "$(uv generate-shell-completion zsh)"
eval "$(uvx --generate-shell-completion zsh)"
eval "$(zoxide init zsh)"
eval "$(starship init zsh)"
fastfetch


# pnpm
export PNPM_HOME="$HOME/.pnpm"
case ":$PATH:" in
    *":$PNPM_HOME:"*) ;;
    *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end


# bun completions
[ -s "/Users/niksun/.bun/_bun" ] && source "/Users/niksun/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
case ":$PATH:" in
    *":$BUN_INSTALL/bin:"*) ;;
    *) export PATH="$BUN_INSTALL/bin:$PATH" ;;
esac

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init.zsh 2>/dev/null || :


# Default Codex ACP (Tern) initial mode to Full access
export INITIAL_AGENT_MODE=agent-full-access

