#!/usr/bin/env bash
# workspaces.sh — escritorios KDE para waybar, vía D-Bus de KWin (sin Hyprland).
# uso: workspaces.sh [status|next|prev|goto N|btn N]
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COLORS="$ROOT/generated/colors.env"

get_color() { # clave | fallback
  local v=""
  [[ -f "$COLORS" ]] && v="$(grep -m1 "^$1=" "$COLORS" | cut -d= -f2 || true)"
  [[ "$v" =~ ^#[0-9a-fA-F]{6}$ ]] && printf '%s' "$v" || printf '%s' "$2"
}

kwin() { qdbus6 org.kde.KWin /KWin "org.kde.KWin.$1" 2>/dev/null; }

current() { kwin currentDesktop | tr -dc '0-9'; }

total() {
  local n
  n="$(qdbus6 org.kde.KWin /VirtualDesktopManager org.freedesktop.DBus.Properties.Get \
        org.kde.KWin.VirtualDesktopManager count 2>/dev/null | tr -dc '0-9')"
  [[ -n "$n" ]] || n=4
  printf '%s' "$n"
}

status() {
  local cur tot i out active inactive
  cur="$(current)"; tot="$(total)"
  active="$(get_color PRIMARY '#f5c2e7')"
  inactive="$(get_color ON_SURFACE_VARIANT '#7f849c')"
  [[ "$cur" =~ ^[0-9]+$ ]] || cur=1
  (( tot < 5 )) && tot=5
  out=""
  for ((i=1; i<=tot; i++)); do
    if [[ "$i" == "$cur" ]]; then
      out+="<span color='$active'><b> $i </b></span>"
    else
      out+="<span color='$inactive'> $i </span>"
    fi
  done
  printf '{"text":"%s","tooltip":"Escritorio %s de %s (click/scroll cambia)","class":"ws"}\n' "$out" "$cur" "$tot"
}

btn() {
  local n="$1" cur
  cur="$(current)"; [[ "$cur" =~ ^[0-9]+$ ]] || cur=1
  if [[ "$cur" == "$n" ]]; then
    printf '{"text":"%s","class":"active","tooltip":"Escritorio %s (actual)"}\n' "$n" "$n"
  else
    printf '{"text":"%s","class":"inactive","tooltip":"Ir a escritorio %s"}\n' "$n" "$n"
  fi
}

case "${1:-status}" in
  status) status ;;
  next)   kwin nextDesktop >/dev/null ;;
  prev)   kwin previousDesktop >/dev/null ;;
  goto)
    [[ "${2:-}" =~ ^[0-9]+$ ]] || exit 1
    qdbus6 org.kde.KWin /KWin org.kde.KWin.setCurrentDesktop "$2" >/dev/null
    ;;
  btn)
    [[ "${2:-}" =~ ^[0-9]+$ ]] || exit 1
    btn "$2"
    ;;
  *) echo "uso: workspaces.sh [status|next|prev|goto N|btn N]" >&2; exit 1 ;;
esac
