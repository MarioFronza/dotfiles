#!/usr/bin/env bash
# Stow the packages that fit this OS into $HOME. --list prints them instead.
# Runs on macOS's bash 3.2: no mapfile, no empty arrays under set -u.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

shared=(alacritty btop claude git github mise nvim tmux zsh)
linux_desktop=(fuzzel gtk mako sway swaylock swayosd waybar)
kde=(kde)
macos=(aerospace alacritty-macos)

packages=("${shared[@]}")
case $(uname -s) in
  # WSL is Linux without a Wayland desktop of its own.
  Linux)
    if [[ -n ${WSL_DISTRO_NAME:-} ]]; then :
    elif [[ ${XDG_CURRENT_DESKTOP:-} == *KDE* ]]; then packages+=("${kde[@]}")
    else packages+=("${linux_desktop[@]}")
    fi
    ;;
  Darwin) packages+=("${macos[@]}") ;;
esac

if [[ ${1:-} == --list ]]; then
  printf '%s\n' "${packages[@]}"
  exit 0
fi

stow --no-folding -t ~ "${packages[@]}"

# Their apps rewrite these at runtime, so they are copied, never linked.
# Claude's keeps what it wrote at runtime; the repo wins on the keys it sets.
claude_settings=~/.claude/settings.json
if [[ ! -e $claude_settings ]]; then
  cp claude/.claude/settings.json "$claude_settings"
elif command -v jq >/dev/null 2>&1; then
  jq -s '.[0] * .[1]' "$claude_settings" claude/.claude/settings.json > "$claude_settings.tmp"
  mv "$claude_settings.tmp" "$claude_settings"
fi
[[ -e ~/.config/btop/btop.conf ]] || cp btop/.config/btop/btop.conf ~/.config/btop/btop.conf
