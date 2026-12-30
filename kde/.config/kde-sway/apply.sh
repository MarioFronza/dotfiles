#!/usr/bin/env bash
# Make KDE Plasma 6 behave like the sway setup. Safe to re-run.
# KDE rewrites its config files at runtime, so they are set here, not linked.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
state=~/.local/state/kde-sway

krohnkite=0.9.11.1
krohnkite_sha=161930160cd071f79f2825af647092fcddfe1845dea85e66588e2a5946fa64f3

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

if [[ ! -d $state/before ]]; then
  mkdir -p "$state/before"
  for f in kwinrc kglobalshortcutsrc konsolerc plasma-org.kde.plasma.desktop-appletsrc; do
    [[ ! -e ~/.config/$f ]] || cp -p ~/.config/$f "$state/before/"
  done
fi

if [[ ! -d ~/.local/share/kwin/scripts/krohnkite ]]; then
  curl -fsSL -m 120 -o "$tmp/krohnkite.kwinscript" \
    "https://codeberg.org/anametologin/Krohnkite/releases/download/$krohnkite/krohnkite.kwinscript"
  echo "$krohnkite_sha  $tmp/krohnkite.kwinscript" | sha256sum -c --quiet
  kpackagetool6 -t KWin/Script -i "$tmp/krohnkite.kwinscript"
fi

kwin() { kwriteconfig6 --file kwinrc --group "$1" --key "$2" "$3"; }
tiling() { kwin Script-krohnkite "$1" "$2"; }

n=1
for layout in columns monocle stacked binaryTree tile; do
  tiling "${layout}LayoutOrder" $((n++))
done
for layout in threeColumn spiral quarter spread floating stair cascade; do
  tiling "${layout}LayoutEnabled" false
done
for gap in Left Right Top Bottom Between; do
  tiling "screenGap$gap" 8
done
tiling noTileBorder true
tiling monocleMaximize false # maximized windows lose the gaps
kwin Windows FocusPolicy FocusFollowsMouse
kwin Windows DelayFocusInterval 0
kwin Plugins krohnkiteEnabled true
kwin Plugins slideEnabled false # no animation when switching workspaces

desktops=(org.kde.KWin /VirtualDesktopManager)
count=$(qdbus6 "${desktops[@]}" org.kde.KWin.VirtualDesktopManager.count)
for ((i = count + 1; i <= 10; i++)); do
  qdbus6 "${desktops[@]}" org.kde.KWin.VirtualDesktopManager.createDesktop $((i - 1)) "$i"
done

qdbus6 org.kde.KWin /KWin reconfigure
qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect slide

# Krohnkite registers its actions as it loads; the shortcuts need them.
for _ in {1..40}; do
  qdbus6 org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.shortcutNames |
    grep KrohnkiteCascadeLayout >/dev/null && break
  sleep 0.25
done
python3 "$here/shortcuts.py" apply

# Plasma refuses package files that link outside the package: copy, not link.
cp -rL "$here/widgets" "$tmp/widgets"
for widget in "$tmp"/widgets/*; do
  id=local.$(basename "$widget").sway
  action=-i
  [[ ! -d ~/.local/share/plasma/plasmoids/$id ]] || action=-u
  kpackagetool6 -t Plasma/Applet "$action" "$widget"
done
logo=$(. /etc/os-release && echo "${LOGO:-start-here-kde}")
[[ $logo != steamos ]] || logo=distributor-logo-steamdeck
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \
  "$(sed "s/@LOGO@/$logo/" "$here/panel.js")"

kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile Dotfiles.profile
