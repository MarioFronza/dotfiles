# Usage

How to drive this setup day to day. Only what is custom; sway and tmux
defaults are left to their man pages.

## Keys

`Super` is the mod key. `h j k l` and the arrow keys work interchangeably.

| Key | Does |
|---|---|
| `Super+Enter` | Terminal (alacritty) |
| `Super+Space` | App launcher (fuzzel) |
| `Super+/` | System menu |
| `Super+Shift+q` | Close window |
| `Super+Escape` | System (power) menu |
| `Super+Shift+t` | Capture menu |
| `Super+Shift+p` | CPU power profile menu |
| `Super+Shift+w` | Wi-Fi (impala) |
| `Super+Shift+b` | Bluetooth (bluetui) |
| `Super+Shift+a` | Audio (wiremix) |
| `Super+Shift+c` | Reload sway |
| `Super+Shift+e` | Exit sway |

Windows and workspaces follow sway's defaults: `Super+h/j/k/l` focus,
`Super+Shift+h/j/k/l` move, `Super+1..0` switch workspace,
`Super+Shift+1..0` send the window there, `Super+f` fullscreen,
`Super+Shift+Space` float, `Super+r` resize mode (`Esc` to leave),
`Super+minus` scratchpad.

Media, volume and brightness keys work, even on the lock screen. The
screen locks before suspend.

## Menus

Menus open in fuzzel; type to filter, `Enter` picks, `Esc` cancels. The
TUIs (impala, bluetui, wiremix, btop) open in a floating terminal; `q` or
`Esc` closes them.

- `Super+/` opens the main menu. `Esc` goes back one level; opened from a
  key or the bar, it closes instead.
  - Apps: the launcher.
  - Capture: `Region` (drag a box) or `Screen`. The shot goes to the
    clipboard right away and opens in satty; each annotation updates the
    clipboard. `Ctrl+s` saves to `~/Pictures/screenshots`.
  - Setup: Wi-Fi, Bluetooth, Audio, Profile (CPU power profile, current one
    preselected), Monitor (btop).
  - Style: Wallpaper, from `~/Pictures/wallpapers`. `Default` drops the
    override in `~/.config/sway/config.d/wallpaper`.
  - System: Lock, Suspend, Logout, Reboot, Poweroff.

The bar is clickable: the Arch logo opens the main menu, the power icon
the System menu. Audio, Bluetooth, network, CPU and memory open their TUI.
Right click on audio mutes; on the profile icon it opens the profile menu,
a left click cycles profiles.

The `shot`, `perf` and `power` zsh functions do the same from a shell
(Linux only).

## KDE Plasma

`kde/.config/kde-sway` mirrors the sway keys through Krohnkite. Focus, move,
workspaces, terminal, launcher, close, fullscreen and float are the same.
What differs:

| Key | Does |
|---|---|
| `Super+Ctrl+h/j/k/l` | Resize, there is no resize mode |
| `Super+e` / `Super+s` / `Super+w` | Columns / stacked / one window at a time |
| `Super+Tab` | Overview |
| `Super+Shift+t` | Capture a region (Spectacle) |
| `Super+Shift+p` | Cycle the power profile |
| `Super+Escape` / `Super+Shift+e` | Logout screen |
| `Ctrl+Alt+l` | Lock |
| `Super+n` | Files (Dolphin) |

There are 10 fixed workspaces and no manual split or scratchpad.

The bar follows waybar's order and shows only the workspaces with windows.
CPU and memory open btop, the power icon opens the logout screen. The arrow
hides the tray: notifications, clipboard, brightness and apps like Steam.

## macOS (AeroSpace)

`aerospace/.config/aerospace/aerospace.toml` mirrors the sway keys with
`Cmd` in place of `Super`, so it takes over those app shortcuts (find,
browser tabs, reload, the `Cmd+Shift+3/4/5` screenshots).

| Key | Does |
|---|---|
| `Cmd+Enter` | Terminal (alacritty) |
| `Cmd+Space` | Spotlight, left alone as the launcher |
| `Cmd+/` | System Settings |
| `Cmd+Shift+t` | Capture a region to the clipboard |
| `Cmd+Ctrl+h/j/k/l` | Join with the neighbour (sway's split) |
| `Cmd+e` / `Cmd+.` | Toggle split orientation / accordion |
| `Cmd+Alt+h/l` | Send the window to the previous / next monitor |

Focus, move, workspaces, fullscreen, float and resize mode use the same
keys as sway. There is no scratchpad, and the config reloads on save.

## Shell

| Command | Does |
|---|---|
| `cd <name>` | Jumps with zoxide when `<name>` is not a directory here |
| `n [file]` | nvim, current directory when no file |
| `ff` / `eff` | Fuzzy find a file / open it in `$EDITOR` |
| `t` | Attach to the `Work` tmux session, creating it if needed |
| `ga <branch>` / `gd` | Create a git worktree next to the repo / remove it and its branch |
| `fip <host> <port>...` / `dip` / `lip` | Forward ports from a host over SSH / stop / list |
| `compress <dir>` / `decompress <file>` | tar.gz in and out |
| `ls`, `lt` | eza listing and tree; `lsa`, `lta` include hidden files |
| `wifi`, `bt`, `audio` | Same TUIs as the sway keys (Linux only) |

Up and Down search history by what is already typed. `ssh` reconnects on
its own when an interactive session drops.

## Tmux

Prefix is `Ctrl+a`.

| Key | Does |
|---|---|
| `Alt+Enter` / `Alt+Shift+Enter` | Split below / right, no prefix |
| `Alt+Escape` | Close pane, no prefix |
| prefix `-` / `\|` | Split below / right |
| prefix `x` / `m` | Close pane / zoom it |
| prefix `H J K L` | Resize pane |
| prefix `c` / `k` | New window / close it |
| prefix `C` / `K` | New session / close it |
| prefix `P` / `N` | Previous / next session |
| prefix `r` | Reload config |

Copy mode is vi: `v` starts a selection, `y` copies it. The mouse works.

## Where to change things

| What | File |
|---|---|
| Keys, startup apps | `sway/.config/sway/config` |
| One machine only (wallpaper, monitors) | `~/.config/sway/config.d/` (see README) |
| Menus and shell functions | `zsh/.config/zsh/functions` |
| Aliases | `zsh/.config/zsh/aliases` |
| Tmux | `tmux/.config/tmux/tmux.conf` |
| Bar | `waybar/.config/waybar/` |
| KDE keys, tiling and bar | `kde/.config/kde-sway/` |
