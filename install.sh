#!/usr/bin/env bash
# Stow the packages that fit this OS into $HOME. --list prints them instead.
# Runs on macOS's bash 3.2: no mapfile, no empty arrays under set -u.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

shared=(alacritty btop claude git github mise nvim tmux zsh)
linux_desktop=(fuzzel gtk mako sway swaylock swayosd waybar)

packages=("${shared[@]}")
# WSL is Linux without a Wayland desktop of its own.
if [[ $(uname -s) == Linux && -z ${WSL_DISTRO_NAME:-} ]]; then
  packages+=("${linux_desktop[@]}")
fi

if [[ ${1:-} == --list ]]; then
  printf '%s\n' "${packages[@]}"
  exit 0
fi

stow --no-folding -t ~ "${packages[@]}"

# Their apps rewrite these at runtime, so they are copied once, never linked.
[[ -e ~/.claude/settings.json ]] || cp claude/.claude/settings.json ~/.claude/settings.json
[[ -e ~/.config/btop/btop.conf ]] || cp btop/.config/btop/btop.conf ~/.config/btop/btop.conf
