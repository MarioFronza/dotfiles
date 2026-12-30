# Dotfiles

My personal config under `$HOME`, one GNU Stow package per folder, each
mirroring `$HOME`. Day-to-day keys and commands are in
[USAGE.md](USAGE.md). Not tied to one OS: it can hold config for macOS or
other Linux systems too. On Arch it is installed by
[arch-linux-setup](https://github.com/MarioFronza/arch-linux-setup), which owns packages,
system files and everything else outside `$HOME`.

## Install by hand

```bash
git clone https://github.com/MarioFronza/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
cp ~/dotfiles/git/.config/git/identity.example ~/.config/git/identity   # then fill it in
```

`install.sh` stows the packages that fit the OS: the shared ones
everywhere, plus the Wayland desktop (sway, waybar, fuzzel...) on Linux
outside WSL, or `kde` instead when it runs inside KDE Plasma. `install.sh --list` prints them. Re-running it is safe.

`--no-folding` links files, never whole directories, so runtime state in
`~/.claude` and `~/.config/*` stays out of the repo.

Three files are never linked (see each package's `.stow-local-ignore`).
`install.sh` copies the first two when they are missing:

- `claude/.claude/settings.json`: Claude Code rewrites it on `/model`,
  `/theme` and plugin toggles, so it is copied instead. When it already
  exists, `install.sh` merges the repo's keys into it with `jq`: the repo
  wins on the keys it sets, the rest stays.
- `btop/.config/btop/btop.conf`: btop rewrites it on exit, so it is copied
  once too.
- `git/.config/git/identity.example`: template for `identity`, which holds
  your name, email and signing key and stays untracked.

## macOS

On Apple Silicon, with Homebrew in `/opt/homebrew`:

1. Install [Homebrew](https://brew.sh).
2. Clone the repo: `git clone https://github.com/MarioFronza/dotfiles.git ~/dotfiles && cd ~/dotfiles`.
3. Install the dependencies: `brew bundle --file=Brewfile`.
4. Install tmux's plugin manager:
   `git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm`.
   Then start tmux and press prefix + `I` (prefix is `Ctrl+a`).
5. Stow the configs: `./install.sh`.
6. Create the git identity: `cp git/.config/git/identity.example ~/.config/git/identity`,
   then fill in name, email and signing key. Commits fail until it exists,
   because `commit.gpgsign` is on.
7. Remove `~/.aerospace.toml` if it exists. AeroSpace refuses to start
   with two configs, and this repo's is `~/.config/aerospace/aerospace.toml`.
8. Open AeroSpace once and grant it Accessibility (System Settings >
   Privacy & Security > Accessibility).
9. Optional: `./macos/defaults.sh` for Dock, keyboard and Finder settings.
   Writing `com.apple.universalaccess` needs Full Disk Access for the
   terminal app.

mise and rtk are optional: the shell skips mise when it is missing, and
the Claude hook skips rtk.

## KDE Plasma (SteamOS)

Gives Plasma 6 the sway keys, tiling and bar. After stowing `kde`, run it
inside the Plasma session:

```bash
~/.config/kde-sway/apply.sh
```

It installs [Krohnkite](https://codeberg.org/anametologin/Krohnkite) in
`$HOME`, creates 10 workspaces and replaces the panels with a top bar. The
first run saves the previous config in `~/.local/state/kde-sway/before`;
`~/.config/kde-sway/shortcuts.py undo` restores the old keys.

If the bar shows boxes instead of icons, the font was installed after Plasma
started: `systemctl --user restart plasma-plasmashell`.

## Wallpaper

The repo ships one default wallpaper. To use another one on a single
machine, without touching the repo, write a local override:

```bash
mkdir -p ~/.config/sway/config.d
echo 'output * bg ~/Pictures/wallpapers/wallpaper.jpg fill' > ~/.config/sway/config.d/wallpaper
swaymsg reload
```

The sway config includes `~/.config/sway/config.d/*` right after the
default, and stow never touches that folder, so each machine keeps its own.
Delete the file to go back to the default.

## Test

```bash
bash test/stow.sh
```
