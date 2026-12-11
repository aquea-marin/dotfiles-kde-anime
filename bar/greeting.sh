#!/usr/bin/env bash
# greeting.sh — saludo cordial según hora, con el apodo elegido en la terminal.
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
hour=$(date +%H)
name="${USER:-usuario}"

# Si el saludo elegido es "hola rey", usar "rey" como apodo en la barra.
if [[ -f "$ROOT/state/greeting" ]]; then
  g="$(cat "$ROOT/state/greeting" 2>/dev/null || true)"
  case "$g" in
    "hola "*)
      cand="${g#hola }"
      [[ ${#cand} -le 24 && "$cand" != *"?"* ]] && name="$cand" || true
      ;;
  esac
else
  name="$(printf '%s' "$name" | sed 's/^./\U&/')"
fi
if [[ "$name" == "random" || "$name" == "${USER:-usuario}" ]]; then
  name="$(printf '%s' "${USER:-usuario}" | sed 's/^./\U&/')"
fi

if   (( 10#$hour >= 6  && 10#$hour < 12 )); then
  msg="Buenos días, $name"
  icon="󰖨"
elif (( 10#$hour >= 12 && 10#$hour < 20 )); then
  msg="Buenas tardes, $name"
  icon="󰖙"
else
  msg="Buenas noches, $name"
  icon="󰖔"
fi
printf '{"text":"%s  %s","tooltip":"Bienvenido/a al sistema. Click: guía rápida · Click der: ayuda IA","class":"greeting"}\n' "$icon" "$msg"
