#!/usr/bin/env bash
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
PACKAGES=()
while IFS= read -r dir; do PACKAGES+=("$dir"); done \
  < <(find "$REPO" -maxdepth 1 -mindepth 1 -type d ! -name '.*' ! -name test ! -name macos -exec basename {} \; | sort)

failures=0

for pkg in "${PACKAGES[@]}"; do
  tmphome=$(mktemp -d)
  stow --no-folding -d "$REPO" -t "$tmphome" "$pkg"
  while IFS= read -r entry; do
    echo "FAIL: $pkg -> non-dotted entry: $entry"
    failures=$((failures + 1))
  done < <(find "$tmphome" -maxdepth 1 -mindepth 1 ! -name '.*')
  rm -rf "$tmphome"
done

assert_not_linked() {
  local pkg="$1" path="$2"
  local tmphome
  tmphome=$(mktemp -d)
  stow --no-folding -d "$REPO" -t "$tmphome" "$pkg"
  if [[ -L "$tmphome/$path" ]]; then
    echo "FAIL: $path must not be a symlink"
    failures=$((failures + 1))
  fi
  rm -rf "$tmphome"
}

assert_not_linked btop    .config/btop/btop.conf
assert_not_linked claude  .claude/settings.json
assert_not_linked git     .config/git/identity.example

for pkg in "${PACKAGES[@]}"; do
  if ! grep -qE "^[a-z_]+=\(.*\b$pkg\b" "$REPO/install.sh"; then
    echo "FAIL: $pkg is in no package list of install.sh"
    failures=$((failures + 1))
  fi
done

# install.sh --list as if run on the OS that uname prints ($1).
list_on() {
  local fake_bin out
  fake_bin=$(mktemp -d)
  printf '#!/bin/sh\necho %s\n' "$1" > "$fake_bin/uname"
  chmod +x "$fake_bin/uname"
  out=$(PATH="$fake_bin:$PATH" "$REPO/install.sh" --list)
  rm -rf "$fake_bin"
  printf '%s\n' "$out"
}

if ! XDG_CURRENT_DESKTOP=sway list_on Linux | grep -qx sway; then
  echo "FAIL: install.sh --list leaves the desktop out on Linux"
  failures=$((failures + 1))
fi

if WSL_DISTRO_NAME=Arch list_on Linux | grep -qx sway; then
  echo "FAIL: install.sh --list keeps the desktop on WSL"
  failures=$((failures + 1))
fi

kde_list=$(XDG_CURRENT_DESKTOP=KDE list_on Linux)
if ! grep -qx kde <<<"$kde_list" || grep -qx sway <<<"$kde_list"; then
  echo "FAIL: install.sh --list on KDE must add kde and leave sway out"
  failures=$((failures + 1))
fi

macos_list=$(list_on Darwin)
if ! grep -qx aerospace <<<"$macos_list" || grep -qx sway <<<"$macos_list"; then
  echo "FAIL: install.sh --list on macOS must add aerospace and leave the desktop out"
  failures=$((failures + 1))
fi

if [[ $failures -gt 0 ]]; then
  exit 1
fi
