#!/usr/bin/env bash

wallpapers=~/Pictures/wallpapers
wallpaper_override=~/.config/sway/config.d/wallpaper

choose() {
  local prompt=$1 current=$2
  shift 2
  printf '%s\n' "$@" | fuzzel --dmenu --no-exit-on-keyboard-focus-loss \
    --prompt "$prompt  " --lines $# ${current:+--select "$current"}
}

back_to() {
  [ -n "$direct" ] && exit 0
  "$1"
}

tui() {
  exec alacritty --class floating-tui -e "$@"
}

main_menu() {
  case $(choose Go '' '󰀻  Apps' '󰄀  Capture' '󰒓  Setup' '󰏘  Style' '󰐥  System') in
    *Apps) exec fuzzel ;;
    *Capture) capture_menu ;;
    *Setup) setup_menu ;;
    *Style) style_menu ;;
    *System) system_menu ;;
  esac
}

capture_menu() {
  local geometry region=()
  case $(choose Capture '' '󰆞  Region' '󰊓  Screen') in
    *Region) geometry=$(slurp) || return; region=(-g "$geometry") ;;
    *Screen) sleep 0.2 ;;
    *) back_to main_menu; return ;;
  esac
  mkdir -p ~/Pictures/screenshots
  grim "${region[@]}" - | tee >(wl-copy) | satty --filename - --copy-command wl-copy --auto-copy \
    --output-filename ~/Pictures/screenshots/"$(date +%F_%T)".png
}

setup_menu() {
  case $(choose Setup '' '󰖩  Wi-Fi' '󰂯  Bluetooth' '󰕾  Audio' '󰓅  Profile' '󰍹  Monitor') in
    *Wi-Fi) tui impala ;;
    *Bluetooth) tui bluetui ;;
    *Audio) tui wiremix ;;
    *Profile) profile_menu ;;
    *Monitor) tui btop ;;
    *) back_to main_menu ;;
  esac
}

profile_menu() {
  local chosen profiles
  mapfile -t profiles < <(powerprofilesctl list | sed -n 's/^[* ] \(.*\):$/\1/p')
  chosen=$(choose Profile "$(powerprofilesctl get)" "${profiles[@]}")
  if [ -n "$chosen" ]; then
    powerprofilesctl set "$chosen"
  else
    back_to setup_menu
  fi
}

style_menu() {
  case $(choose Style '' '󰋩  Wallpaper') in
    *Wallpaper) wallpaper_menu ;;
    *) back_to main_menu ;;
  esac
}

wallpaper_menu() {
  local current chosen files
  mapfile -t files < <(ls "$wallpapers")
  current=$(sed -n 's|.*/\([^/ ]*\) fill$|\1|p' "$wallpaper_override" 2>/dev/null)
  chosen=$(choose Wallpaper "$current" Default "${files[@]}")
  case $chosen in
    '') back_to style_menu ;;
    Default) rm -f "$wallpaper_override"; swaymsg reload ;;
    *)
      mkdir -p "$(dirname "$wallpaper_override")"
      echo "output * bg $wallpapers/$chosen fill" > "$wallpaper_override"
      swaymsg output '*' bg "$wallpapers/$chosen" fill
      ;;
  esac
}

system_menu() {
  case $(choose System '' '󰌾  Lock' '󰒲  Suspend' '󰍃  Logout' '󰜉  Reboot' '󰐥  Poweroff') in
    *Lock) swaylock -f ;;
    *Suspend) systemctl suspend ;;
    *Logout) swaymsg exit ;;
    *Reboot) systemctl reboot ;;
    *Poweroff) systemctl poweroff ;;
    *) back_to main_menu ;;
  esac
}

direct=$1
case $1 in
  wifi) tui impala ;;
  bluetooth) tui bluetui ;;
  audio) tui wiremix ;;
  monitor) tui btop ;;
  capture) capture_menu ;;
  profile) profile_menu ;;
  wallpaper) wallpaper_menu ;;
  system) system_menu ;;
  *) main_menu ;;
esac
