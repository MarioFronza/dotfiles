# dotfiles

User config under `$HOME`, managed by GNU Stow. OS-agnostic: packages for
macOS or other Linux systems belong here too. On Arch it is consumed by
[arch-linux-setup](https://github.com/MarioFronza/arch-linux-setup), the installer.

## Boundary

**dotfiles owns everything under `$HOME`.** arch-linux-setup owns everything else.

- Config files only. No package lists, no `sudo`, no hardware detection, no
  install scripts beyond a thin stow wrapper.
- Temporary exception until a mac-setup repo exists: `Brewfile` and
  `macos/defaults.sh` live here, then move there. `macos/` is not a stow
  package.
- Packages, GPU drivers, system files (`/etc`, udev, services) and the login
  shell live in arch-linux-setup.
- One source of truth per file. If a config exists in both repos, it's a bug.

## Layout

Each top-level directory is a stow package mirroring `$HOME`:

```
zsh/       .zshrc .zprofile .inputrc .config/zsh/...
alacritty/ .config/alacritty/...
sway/      .config/sway/...
claude/    .claude/CLAUDE.md .claude/skills/...  (settings.json copied, not linked)
btop/      .config/btop/btop.conf               (copied, not linked)
kde/       .config/kde-sway/...                 (apply.sh sets KDE, which rewrites its own files)
```

- Cloned to `~/dotfiles`. Install: `install.sh`, which stows the packages
  listed for the OS (`shared`, `linux_desktop`, `kde`, `macos`). A new package goes in one
  of those lists, or `test/stow.sh` fails. It runs on macOS's bash 3.2.
  `--no-folding` is mandatory: `~/.claude` and `~/.config/*` hold runtime
  state that must not land in the repo.
- Shared packages work on Linux, macOS and WSL. OS-only bits inside them
  are guarded at runtime (`$OSTYPE`, `command -v`), never forked into a
  copy of the file. A config that cannot branch at runtime (alacritty)
  imports an override file that only an OS package (`alacritty-macos`)
  provides.
- Repo-root files (`README.md`, `CLAUDE.md`) sit outside package dirs, so stow
  never sees them.
- Identity and secrets (`~/.config/git/identity`) stay out; ship `*.example`.

## Conventions

- One README at the root, plus USAGE.md for keys, menus and commands. Keep
  USAGE.md in step with the config it describes. No per-package READMEs.
- Conventional commit prefixes. A change spanning both repos is two commits,
  dotfiles first (arch-linux-setup consumes it).
