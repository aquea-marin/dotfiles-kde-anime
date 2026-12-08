#!/usr/bin/env bash
# workspaces.sh — escritorios KDE para waybar, vía D-Bus de KWin (sin Hyprland).
# uso: workspaces.sh [status|next|prev|goto N|list]
set -Eeuo pipefail

KANJI=(一 二 三 四 五 六 七 八 九 十)

kwin() { qdbus6 org.kde.KWin /KWin "org.kde.KWin.$1" 2>/dev/null; }

current() { kwin currentDesktop | tr -dc '0-9'; }

total() {
  local n
  n="$(qdbus6 org.kde.KWin /VirtualDesktopManager org.freedesktop.DBus.Properties.Get \
        org.kde.KWin.VirtualDesktopManager count 2>/dev/null | tr -dc '0-9')"
  [[ -n "$n" ]] || n=2
  printf '%s' "$n"
}

status() {
  local cur tot icon
  cur="$(current)"; tot="$(total)"
  [[ "$cur" =~ ^[0-9]+$ ]] || cur=1
  icon="${KANJI[$((cur-1))]:-$cur}"
  printf '{"text":"%s","alt":"%s/%s","tooltip":"Escritorio %s de %s — scroll para cambiar","class":"ws"}\n' \
    "$icon" "$cur" "$tot" "$cur" "$tot"
}

case "${1:-status}" in
  status) status ;;
  next)   kwin nextDesktop >/dev/null ;;
  prev)   kwin previousDesktop >/dev/null ;;
  goto)
    [[ "${2:-}" =~ ^[0-9]+$ ]] || exit 1
    qdbus6 org.kde.KWin /KWin org.kde.KWin.setCurrentDesktop "$2" >/dev/null
    ;;
  list)
    local i tot
    tot="$(total)"
    for ((i=1; i<=tot; i++)); do
      printf '%s%s' "$([[ "$i" == "$(current)" ]] && echo '● ' || echo '')" "${KANJI[$((i-1))]:-$i}"
      (( i < tot )) && printf ' '
    done
    printf '\n'
    ;;
  *) echo "uso: workspaces.sh [status|next|prev|goto N|list]" >&2; exit 1 ;;
esac
