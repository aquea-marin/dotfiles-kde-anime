#!/usr/bin/env bash
# gen-kwin-motion.sh — movimiento fluido de ventanas en KWin (sin tiling).
# Animaciones suaves al abrir / cerrar / mover / maximizar / minimizar.
#
# Uso: gen-kwin-motion.sh [suave|rapido|cinematografico|instantaneo]
#      gen-kwin-motion.sh --list
set -Eeuo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

usage() {
  cat <<EOF
uso: gen-kwin-motion.sh [perfil]

Perfiles:
  suave            equilibrio (recomendado)
  rapido           animaciones cortas y snappy
  cinematografico  más lentas y notorias
  instantaneo      sin animaciones

  --list           muestra el perfil actual
EOF
}

current_profile() {
  local s
  s="$(kreadconfig6 --file kwinrc --group Compositing --key AnimationSpeed 2>/dev/null || echo 3)"
  case "$s" in
    0) echo instantaneo ;;
    2) echo rapido ;;
    4) echo cinematografico ;;
    *) echo suave ;;
  esac
}

apply_profile() {
  local profile="$1" speed factor
  case "$profile" in
    suave|normal)        speed=3; factor=1 ;;
    rapido|fast)         speed=2; factor=0.7 ;;
    cinematografico|slow) speed=4; factor=1.5 ;;
    instantaneo|instant) speed=0; factor=0 ;;
    *) usage; exit 1 ;;
  esac

  # Velocidad global: KWin (índice 0-6) + Plasma/Qt (factor multiplicador)
  run kwriteconfig6 --file kwinrc --group Compositing --key AnimationSpeed "$speed"
  run kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor "$factor"

  # Efectos "kinetic": apertura/cierre, maximizar, minimizar, popups
  local on=(kinetic_scale kinetic_fadingpopups kinetic_maximize kinetic_squash
            slide glide slidingpopups blur contrast shapecorners diminactive overview)
  local key
  for key in "${on[@]}"; do
    run kwriteconfig6 --file kwinrc --group Plugins --key "${key}Enabled" true
  done
  # Desactivar los efectos que chocan con kinetic_* (misma categoría)
  local off=(scale fade magiclamp squash wobblywindows)
  for key in "${off[@]}"; do
    run kwriteconfig6 --file kwinrc --group Plugins --key "${key}Enabled" false
  done

  if (( ! DRY_RUN )); then
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || warn "KWin no recargó (reinicia sesión si hace falta)"
  fi
  printf '%s\n' "$profile" > "$STATE_DIR/motion-profile"
  ok "Movimiento KWin: $profile (AnimationSpeed=$speed, factor=$factor)"
}

main() {
  case "${1:-}" in
    --list|-l)
      printf 'perfil actual: %s\n' "$(current_profile)"
      ;;
    "") apply_profile "$(current_profile)" ;;
    -h|--help) usage ;;
    *) apply_profile "$1" ;;
  esac
}

main "$@"
