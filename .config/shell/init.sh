#!/usr/bin/env bash
BASE="${SHELL_CONFIG_BASE:-$HOME/.config/shell}"

# 0. Bootstrap (pure shell)
[ -r "$BASE/lib/bootstrap.sh" ] && . "$BASE/lib/bootstrap.sh"
source_if_exists "$BASE/common/env.sh"
source_if_exists "$BASE/common/path.sh"
source_if_exists "$BASE/common/git.sh"

# Make local env/secrets available to non-interactive shells too
source_if_exists "$BASE/local/env.sh"
source_if_exists "$BASE/local/secrets.sh"

# interactive guard - exit if not running interactively
[[ $- != *i* ]] && return

if [[ "$TERM_PROGRAM" == "WezTerm" ]]; then
  source_if_exists "$BASE/common/wezterm.sh"
fi

# 1. Common
COMMON_CORE=(
  functions.sh
  aliases.sh
)

for plugin in "${COMMON_CORE[@]}"; do
  source_if_exists "$BASE/common/$plugin"
done

# The running shell, not the login shell in $SHELL
if [ -n "$ZSH_VERSION" ]; then
  SHELL_NAME="zsh"
elif [ -n "$BASH_VERSION" ]; then
  SHELL_NAME="bash"
fi

# 2. fzf (shared across bash + zsh)
source_if_exists "$BASE/fzf/init.sh"

echo "Loading shell config for $SHELL_NAME"

# 3. OS-specific
# wezterm, fzf, starship
case "$(uname)" in
  Darwin) source_if_exists "$BASE/os/macos.sh" ;;
  Linux)  source_if_exists "$BASE/os/linux.sh" ;;
esac

# 4. Shell-specific: load in dependency order
# wezterm, fzf, starship
for _f in tools.sh completion.sh prompt.sh keybindings.sh; do
  source_if_exists "$BASE/$SHELL_NAME/$_f"
done
unset _f

# 5. Local overrides - what you want installed last
source_dir "$BASE/local"
