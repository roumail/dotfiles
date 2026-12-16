#!/usr/bin/env bash
# Bootstrap script to install shell configuration

set -e
# set -x
# set +e
# set -ex

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SHELL_CONFIG_SRC="$DOTFILES_DIR/.config/shell"
VIM_CONFIG_SRC="$DOTFILES_DIR/vim-rc"
TMUX_CONFIG_SRC="$DOTFILES_DIR/tmux"
DOT_CONFIG_SRC="$DOTFILES_DIR/config"
DOT_CONFIG_DST="$HOME/.config"
SHELL_CONFIG_DEST="$DOT_CONFIG_DST/shell"
USER_SHELL=$(basename "$SHELL")

# Links point at the working tree and copies are taken from it, so what is
# installed is what is committed; --dirty installs uncommitted changes too
if [ "$1" != "--dirty" ] && [ -n "$(git -C "$DOTFILES_DIR" status --porcelain)" ]; then
  echo "✗ $DOTFILES_DIR has uncommitted changes; commit or stash them, or run with --dirty:" >&2
  git -C "$DOTFILES_DIR" status --short >&2
  exit 1
fi

check_required_tools() {
  # cargo, npm, coreutils (mac - tac); go for worktools (git-pair, which the
  # wt-* and br-* git aliases run)
  local required_tools=("fzf" "uv" "bat" "starship" "wezterm" "git" "vim" "curl" "fd" "rg" "delta" "gh" "go")
  local os_tools=()

  case "$(uname)" in
    Darwin)
      os_tools+=("brew")
      ;;
    Linux)
      :
      ;;
  esac

  local missing_tools=()

  for tool in "${required_tools[@]}" "${os_tools[@]}"; do
    if ! command -v "$tool" >/dev/null 2>&1; then
      missing_tools+=("$tool")
    fi
  done

  if [ ${#missing_tools[@]} -gt 0 ]; then
    echo "✗ Installation failed: required tools not found:"
    printf "  - %s\n" "${missing_tools[@]}"
    exit 1
  fi
}

# Steps that failed after the install started: listed at the end, and the
# script exits 1, so a failure isn't lost in the output
FAILED=()

# Detect which shell RC we’re installing
if [ "$USER_SHELL" = "zsh" ]; then
  RC_FILE="$HOME/.zshrc"
  SHELL_NAME="zsh"
else
  RC_FILE="$HOME/.bashrc"
  SHELL_NAME="bash"
fi

# Check required tools FIRST, before any side effects
check_required_tools

# 0. Bootstrap (pure shell)
[ -r "$SHELL_CONFIG_SRC/lib/bootstrap.sh" ] && . "$SHELL_CONFIG_SRC/lib/bootstrap.sh"

echo "Installing shell configuration..."

install_local_file_from_example() {
  local example_file="$1"
  local target_file="$2"

  [ -f "$example_file" ] || return 0
  if [ ! -e "$target_file" ]; then
    cp "$example_file" "$target_file"
    chmod 600 "$target_file" || true
    echo "✓ Created $target_file from example"
  elif ! cmp -s "$example_file" "$target_file" && is_old_example "$example_file" "$target_file"; then
    cp "$example_file" "$target_file"
    echo "✓ Updated $target_file: it was an unedited copy of an older example"
  fi
}

# Whether file is, byte for byte, a version of example the repo has had
is_old_example() {
  local dir name path commit
  dir="$(dirname "$1")" name="$(basename "$1")"
  path="$(git -C "$dir" ls-files --full-name -- "$name" 2>/dev/null)"
  [ -n "$path" ] || return 1
  for commit in $(git -C "$dir" log --format=%H -- "$name"); do
    git -C "$dir" show "$commit:$path" 2>/dev/null | cmp -s - "$2" && return 0
  done
  return 1
}

install_dotconfig_dirs() {
  echo "Symlinking .config app directories..."

  # # alacritty (platform-specific)
  # mkdir -p "$DOT_CONFIG_DST/alacritty"
  # case "$(uname)" in
  #   Darwin|Linux)
  #     link_file \
  #       "$DOT_CONFIG_SRC/alacritty/alacritty.unix.toml" \
  #       "$DOT_CONFIG_DST/alacritty/alacritty.toml"
  #     ;;
  #   MINGW*|MSYS*|CYGWIN*)
  #     link_file \
  #       "$DOT_CONFIG_SRC/alacritty/alacritty.win.toml" \
  #       "$DOT_CONFIG_DST/alacritty/alacritty.toml"
  #     ;;
  # esac

  # bat
  mkdir -p "$DOT_CONFIG_DST/bat"
  link_tree "$DOT_CONFIG_SRC/bat" "$DOT_CONFIG_DST/bat"

  # wezterm
  mkdir -p "$DOT_CONFIG_DST/wezterm"
  link_tree "$DOT_CONFIG_SRC/wezterm" "$DOT_CONFIG_DST/wezterm"

  # slides: the template `slides new` copies (config/slides/README.md)
  mkdir -p "$DOT_CONFIG_DST/slides"
  link_tree "$DOT_CONFIG_SRC/slides" "$DOT_CONFIG_DST/slides"
  command -v quarto >/dev/null 2>&1 ||
    echo "  ⚠ quarto not found: brew install --cask quarto (slides needs it)"

  # handoff: FORMAT.md and the template `handoff init` copies (config/handoff/README.md)
  mkdir -p "$DOT_CONFIG_DST/handoff"
  link_tree "$DOT_CONFIG_SRC/handoff" "$DOT_CONFIG_DST/handoff"
  command -v pandoc >/dev/null 2>&1 && command -v xelatex >/dev/null 2>&1 ||
    echo "  ⚠ pandoc/xelatex not found: brew install pandoc && brew install --cask basictex (handoff build needs them, plus: sudo tlmgr install attachfile2)"

  # push-guard, the pre-push hook in .gitconfig, scans for secrets with it
  command -v gitleaks >/dev/null 2>&1 ||
    echo "  ⚠ gitleaks not found: brew install gitleaks (the push-guard hook scans pushes with it)"

  link_file "$DOT_CONFIG_SRC/starship/starship.toml" "$DOT_CONFIG_DST/starship.toml"
  link_file "$DOT_CONFIG_SRC/ty/ty.toml" "$DOT_CONFIG_DST/ty/ty.toml"
  link_file "$DOT_CONFIG_SRC/opencode/opencode.json" "$DOT_CONFIG_DST/opencode/opencode.json"

  # ty.toml and opencode.json were linked straight into ~/.config from here
  prune_dangling_links "$SHELL_CONFIG_SRC/dotconfig" "$DOT_CONFIG_DST"

  # vim-prompts rules, named by git config (config/agents/README.md#rules);
  # each stack's examples unpacked into local/ first, so they are linked too
  # (config/vim-prompts/stacks/README.md)
  local example
  for example in "$DOT_CONFIG_SRC"/vim-prompts/stacks/*/*.example; do
    [ -f "$example" ] || continue
    install_local_file_from_example "$example" \
      "$DOT_CONFIG_SRC/vim-prompts/local/$(basename "${example%.example}")"
  done
  mkdir -p "$DOT_CONFIG_DST/vim-prompts"
  link_tree "$DOT_CONFIG_SRC/vim-prompts" "$DOT_CONFIG_DST/vim-prompts"

  # claude code reads user settings from ~/.claude, not ~/.config
  link_file "$DOT_CONFIG_SRC/claude/settings.json" "$HOME/.claude/settings.json"

  # guard-git.py was linked here before it became an example
  prune_dangling_links "$DOT_CONFIG_SRC/claude/hooks" "$HOME/.claude/hooks"

  # agent skills, shared and this machine's own (local/skills), for claude
  # code and copilot cli
  mkdir -p "$DOT_CONFIG_SRC/agents/skills" "$DOT_CONFIG_SRC/agents/local/skills"
  local skills_dir
  for skills_dir in "$HOME/.claude/skills" "$HOME/.copilot/skills"; do
    mkdir -p "$skills_dir"
    link_tree "$DOT_CONFIG_SRC/agents/skills" "$skills_dir"
    link_tree "$DOT_CONFIG_SRC/agents/local/skills" "$skills_dir"
    # skills removed from the dotfiles (finish-branch)
    prune_dangling_links "$DOT_CONFIG_SRC/agents/skills" "$skills_dir"
  done

  install_agent_instructions
}

# Each CLI's user instructions, from AGENTS.md and local/AGENTS.md: kept
# empty, the rules go through vim-prompts (config/agents/README.md#rules)
install_agent_instructions() {
  local src="$DOT_CONFIG_SRC/agents"
  local header="<!-- Managed by dotfiles: edit config/agents/AGENTS.md or local/AGENTS.md, then run install.sh -->"
  local content target

  install_local_file_from_example "$src/local/AGENTS.md.example" "$src/local/AGENTS.md"
  content="$header"$'\n\n'"$(cat "$src/AGENTS.md")"
  if [ -f "$src/local/AGENTS.md" ]; then
    content+=$'\n\n'"$(cat "$src/local/AGENTS.md")"
  fi

  for target in "$HOME/.claude/CLAUDE.md" "$HOME/.copilot/copilot-instructions.md"; do
    mkdir -p "$(dirname "$target")"
    if [ -f "$target" ] && [ "$(cat "$target")" = "$content" ]; then
      echo "  ✓ $(basename "$target") already up to date"
      continue
    fi
    # Keep a hand-written file (one without the header) before replacing it
    if [ -s "$target" ] && [ "$(head -n 1 "$target")" != "$header" ]; then
      backup_file cp "$target"
      echo "  ✓ Backed up existing $(basename "$target")"
    fi
    printf '%s\n' "$content" > "$target"
    echo "  ✓ Wrote $target"
  done
}

# Finder's right-click actions (Quick Actions). Copied, not linked, so one
# doesn't vanish from the menu with the checkout it came from
install_macos_services() {
  [ "$(uname)" = Darwin ] || return 0
  echo "Installing Finder quick actions..."
  local src target changed=
  for src in "$DOT_CONFIG_SRC"/macos/services/*.workflow; do
    [ -d "$src" ] || continue
    target="$HOME/Library/Services/$(basename "$src")"
    if diff -rq "$src" "$target" >/dev/null 2>&1; then
      echo "  ✓ $(basename "$target") already up to date"
      continue
    fi
    if [ -e "$target" ] && ! backup_file mv "$target"; then
      echo "  ✗ Backup failed, left untouched: $target" >&2
      continue
    fi
    mkdir -p "$HOME/Library/Services"
    cp -R "$src" "$target"
    changed=1
    echo "  ✓ Installed $(basename "$target")"
  done
  # Have macOS read them now rather than at the next login
  [ -z "$changed" ] || /System/Library/CoreServices/pbs -update || true
}

# Create ~/.config if it doesn't exist
mkdir -p "$DOT_CONFIG_DST"

# Symlink the shell config directory
link_dir "$SHELL_CONFIG_SRC" "$SHELL_CONFIG_DEST"

# Create local directory if it doesn't exist
mkdir -p "$SHELL_CONFIG_DEST/local"
echo "Bootstrapping local shell files from examples..."
for example_file in "$SHELL_CONFIG_DEST/local/"*.example; do
  [ -f "$example_file" ] || continue
  target_file="${example_file%.example}"
  install_local_file_from_example "$example_file" "$target_file"
done

echo "Installing $SHELL_NAME entrypoint: $RC_FILE"

RC_CONTENT=$(cat <<EOF
#!/usr/bin/env $SHELL_NAME
# Managed by dotfiles - do not edit

export SHELL_CONFIG_BASE="\$HOME/.config/shell"
BOOTLOADER="\$SHELL_CONFIG_BASE/init.sh"
[ -f "\$BOOTLOADER" ] && source "\$BOOTLOADER"
EOF
)

if [ -f "$RC_FILE" ] && [ "$(cat "$RC_FILE")" = "$RC_CONTENT" ]; then
  echo "✓ $RC_FILE already up to date"
else
  # Backup existing RC if it exists and is not a symlink
  if [ -f "$RC_FILE" ] && [ ! -L "$RC_FILE" ]; then
    backup_file cp "$RC_FILE"
    echo "✓ Backed up existing $RC_FILE"
  fi

  printf '%s\n' "$RC_CONTENT" > "$RC_FILE"
  echo "✓ Installed new $RC_FILE"
fi

# Symlink dotfiles from dots/ to $HOME
echo ""
echo "Symlinking dotfiles..."
for dotfile in "$SHELL_CONFIG_SRC/dots/".??*; do
  [ -f "$dotfile" ] || continue
  filename=$(basename "$dotfile")
  link_file "$dotfile" "$HOME/$filename"
done
echo ""
echo "Symlinking shell-specific dotfiles..."
case "$SHELL_NAME" in
  bash)
    if [ -f "$SHELL_CONFIG_SRC/bash/dots/.inputrc" ]; then
      link_file "$SHELL_CONFIG_SRC/bash/dots/.inputrc" "$HOME/.inputrc"
    fi
    ;;
  zsh)
    # Add zsh-only links here if needed later
    ;;
esac

echo ""
install_dotconfig_dirs

echo ""
install_macos_services

echo ""

echo "Installing worktools (git-pair, from github.com/roumail/worktools)..."
# Private: go fetches it with git, past the module proxy. Into ~/.local/bin,
# ahead of the dotfiles' bin/ on PATH (common/path.sh), whatever GOBIN says
GOBIN="$HOME/.local/bin" GOPRIVATE=github.com/roumail go install github.com/roumail/worktools/cmd/...@latest ||
  FAILED+=("worktools: go install failed; git needs access to github.com/roumail/worktools (private)")

echo ""
echo "Setting up Vim..."
mkdir -p "$HOME/.vim"

# Runtime dirs
mkdir -p "$HOME/.vim/backup"
mkdir -p "$HOME/.vim/swap"


if [ ! -f "$HOME/.vim/autoload/plug.vim" ]; then
  curl -fLo "$HOME/.vim/autoload/plug.vim" --create-dirs \
    https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
fi
link_tree "$VIM_CONFIG_SRC" "$HOME/.vim"
link_file "$VIM_CONFIG_SRC/.vimrc" "$HOME/.vimrc"

echo ""
echo "Setting up tmux..."

mkdir -p "$HOME/.tmux/plugins"
mkdir -p "$HOME/.tmux/resurrect"

# Link tmux.conf
link_file "$TMUX_CONFIG_SRC/.tmux.conf" "$HOME/.tmux.conf"

echo ""
echo "Setting up .config.."
DOT_CONFIG_SRC="$DOTFILES_DIR/config"

echo ""
echo "Checking for broken links..."
# Where the steps above link: their own broken links are pruned already
report_dangling_links \
  "$DOT_CONFIG_DST"/{bat,wezterm,slides,handoff,vim-prompts,ty,opencode} \
  "$DOT_CONFIG_DST/starship.toml" \
  "$HOME/.claude/settings.json" "$HOME/.claude/hooks" "$HOME/.claude/skills" \
  "$HOME/.copilot/skills" "$HOME/.vim" "$HOME/.vimrc" "$HOME/.tmux.conf" \
  "$SHELL_CONFIG_DEST" "$HOME/.inputrc"

if [ ${#FAILED[@]} -gt 0 ]; then
  echo ""
  echo "✗ Installation finished with failures:" >&2
  printf "  - %s\n" "${FAILED[@]}" >&2
  exit 1
fi
echo "Installation complete! Run 'source $RC_FILE' or restart your shell."
