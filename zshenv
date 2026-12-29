#
# Defines environment variables.
#

#
# Browser
#

if [[ "$OSTYPE" == darwin* ]]; then
  export BROWSER='open'
fi

#
# Editors
#

export EDITOR='nvim'
export VISUAL='nvim'
export PAGER='less'

#
# Language
#

if [[ -z "$LANG" ]]; then
  export LANG='en_US.UTF-8'
fi

#
# Android
#
export ANDROID_SDK_ROOT=$(realpath ~)'/Library/Android/sdk'
export ANDROID_NDK_HOME=$ANDROID_SDK_ROOT'/ndk'

#
# Paths
#

# typeset -gU cdpath fpath mailpath path
typeset -TxU LDFLAGS ldflags ' '
typeset -TxU CXXFLAGS cxxflags ' '
typeset -TxU CFLAGS cflags ' '
typeset -TxU PKG_CONFIG_PATH pkg_config_path
typeset -aU path

# Set the the list of directories that cd searches.
# cdpath=(
#   $cdpath
# )

if [[ -x /opt/homebrew/bin/brew ]]; then
    case ":$PATH:" in
        *":/opt/homebrew/bin:"*) ;;
        *) eval "$(/opt/homebrew/bin/brew shellenv)" ;;
    esac
fi

#
ldflags=(
  -L/opt/homebrew/lib
  -L$HOME/.local/lib
  $ldflags
)
cxxflags=(
  $cxxflags
)
cflags=(
  -I/opt/homebrew/include
  -I$HOME/.local/include
  $cflags
)
pkg_config_path=(
  $HOME/.local/lib/pkgconfig
  /opt/homebrew/lib/pkgconfig
  $pkg_config_path
)

path=(
  $HOME/.opt/bin
  $HOME/.local/bin
  $HOME/.local/share/bob/nvim-bin
  $HOME/.cargo/bin
  $HOME/.go/bin
  $HOME/.dotnet/tools
  $HOME/.local/share/nvim/mason/bin
  /usr/local/{bin,sbin}
  $path
)

#
# Less
#

# Set the default Less options.
# Mouse-wheel scrolling has been disabled by -X (disable screen clearing).
# Remove -X and -F (exit if the content fits on one screen) to enable it.
export LESS='-F -g -i -M -R -S -w -X -z-4'

export BAT_THEME="Catppuccin Mocha"

if [[ -z ${GH_TOKEN:-} && -z ${GITHUB_TOKEN:-} ]]; then
  GH_TOKEN=$(gh auth token --hostname github.com 2>/dev/null) || unset GH_TOKEN
fi

if [[ -n ${GH_TOKEN:-} || -n ${GITHUB_TOKEN:-} ]]; then
  export GH_TOKEN="${GH_TOKEN:-$GITHUB_TOKEN}"
  export GITHUB_TOKEN="${GITHUB_TOKEN:-$GH_TOKEN}"
fi

# Set the Less input preprocessor.
if (( $+commands[lesspipe.sh] )); then
  export LESSOPEN='| /usr/bin/env lesspipe.sh %s 2>&-'
fi

export TERN_ASK_MODEL="opencode-go/deepseek-v4.1-flash"

. "$HOME/.cargo/env"
