#!/usr/bin/env bash
# gen-sounds.sh — sintetiza el tema de sonidos KawaiiPastel con ffmpeg.
# Sonidos generados por nosotros (sin licencias de terceros).
set -Eeuo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

THEME_DIR="$HOME/.local/share/sounds/KawaiiPastel"
STEREO="$THEME_DIR/stereo"

chime() {
  local out="$1" f1="$2" f2="$3" d1="$4" d2="$5" v1="$6" v2="$7"
  run ffmpeg -hide_banner -loglevel error -y \
    -f lavfi -i "sine=frequency=$f1:duration=$d1" \
    -f lavfi -i "sine=frequency=$f2:duration=$d2" \
    -filter_complex "[0:a]afade=t=out:st=$(awk "BEGIN{printf \"%.2f\", $d1-0.12}"):d=0.12,volume=$v1[a0];\
[1:a]adelay=120|120,afade=t=out:st=$(awk "BEGIN{printf \"%.2f\", $d2-0.18}"):d=0.18,volume=$v2[a1];\
[a0][a1]amix=inputs=2:duration=longest:normalize=0" \
    -c:a libvorbis -q:a 4 "$out"
}

main() {
  require_ffmpeg() { have ffmpeg || die "ffmpeg no está instalado"; }
  require_ffmpeg
  run mkdir -p "$STEREO"

  # Inicio de sesión: arpegio suave (do-mi-sol)
  chime "$STEREO/desktop-login.oga" 523.25 659.25 0.5 0.7 0.20 0.16
  # Notificación: campanita
  chime "$STEREO/message-new-instant.oga" 987.77 1318.51 0.35 0.5 0.18 0.14
  # Completado: dos notas
  chime "$STEREO/complete.oga" 783.99 1046.50 0.4 0.55 0.16 0.12
  # Aviso: dos notas descendentes
  chime "$STEREO/dialog-warning.oga" 659.25 440.00 0.35 0.5 0.16 0.14
  # Error: nota baja corta
  chime "$STEREO/dialog-error.oga" 349.23 261.63 0.3 0.45 0.16 0.14
  # Campana del sistema
  chime "$STEREO/bell.oga" 880.00 880.00 0.4 0.5 0.14 0.10
  # Volumen / ajustes
  chime "$STEREO/audio-volume-change.oga" 1174.66 1174.66 0.18 0.22 0.10 0.08

  if (( DRY_RUN )); then
    printf '%s[dry]%s write %s/index.theme\n' "$C_YEL" "$C_RESET" "$THEME_DIR"
  else
    cat > "$THEME_DIR/index.theme" <<'EOF'
[Sound Theme]
Name=KawaiiPastel
Inherits=freedesktop
Directories=stereo

[stereo]
OutputProfile=stereo
EOF
  fi

  run kwriteconfig6 --file kdeglobals --group Sounds --key Theme KawaiiPastel
  ok "Tema KawaiiPastel generado en $THEME_DIR y activado"
}

main "$@"
