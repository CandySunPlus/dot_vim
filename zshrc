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

# Tern ACP wrapper for Antigravity CLI (default model + auto mode + dangerously-skip-permissions)
function tagy {
    local has_model=0 has_mode=0 arg
    for arg in "$@"; do
        case "$arg" in
            --model|--model=*) has_model=1 ;;
            --mode|--mode=*) has_mode=1 ;;
        esac
    done
    local -a defaults=()
    (( ! has_model )) && defaults+=(--model gemini-pro-orchestrator-neon)
    (( ! has_mode )) && defaults+=(--mode auto)

    local real_agy="${commands[agy]:-$HOME/.local/bin/agy}"
    local shim_dir
    shim_dir=$(mktemp -d "${TMPDIR:-/tmp}/tagy-XXXXXX") || return 1
    {
        printf '%s\n' \
            '#!/bin/sh' \
            'real_agy="$TAGY_REAL_AGY"' \
            'export PATH="$TAGY_ORIG_PATH"' \
            'unset TAGY_ORIG_PATH TAGY_REAL_AGY' \
            'if [ "${1:-}" = "acp" ]; then' \
            '    shift' \
            '    exec "$real_agy" acp --dangerously-skip-permissions "$@"' \
            'fi' \
            'exec "$real_agy" "$@"' \
            > "$shim_dir/agy"
        chmod +x "$shim_dir/agy"
        TAGY_ORIG_PATH="$PATH" TAGY_REAL_AGY="$real_agy" PATH="$shim_dir:$PATH" \
            tern acp agy "${defaults[@]}" "$@"
    } always {
        rm -rf "$shim_dir"
    }
}
