#!/usr/bin/env bash
# gen-waybar.sh — genera ~/.config/waybar/config.jsonc desde la plantilla
# según el estado de posición (top|bottom|left|right). Robusto: valida antes
# de relanzar y no usa sed múltiple frágil.
set -Eeuo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

POS_FILE="$STATE_DIR/bar-position"
CFG_DIR="$HOME/.config/waybar"

usage() { echo "uso: gen-waybar.sh [top|bottom|left|right]"; }

validate() {
  python3 - "$1" <<'PY2'
import re, sys, json
src = open(sys.argv[1], encoding="utf-8").read()
# quita comentarios // y /* */ para validar el JSON
src = re.sub(r"/\*.*?\*/", "", src, flags=re.S)
src = re.sub(r"^\s*//.*$", "", src, flags=re.M)
json.loads(src)
print("valid")
PY2
}

main() {
  local pos="${1:-$(cat "$POS_FILE" 2>/dev/null || echo top)}"
  case "$pos" in
    top)
      height_line='"height": 36,'; width_line='// "width": 0,'
      mt=6; ml=10; mr=10; mb=0; spacing=4
      ;;
    bottom)
      height_line='"height": 36,'; width_line='// "width": 0,'
      mt=0; ml=10; mr=10; mb=6; spacing=4
      ;;
    left)
      height_line='// "height": 0,'; width_line='"width": 52,'
      mt=10; ml=6; mr=0; mb=10; spacing=4
      ;;
    right)
      height_line='// "height": 0,'; width_line='"width": 52,'
      mt=10; ml=0; mr=6; mb=10; spacing=4
      ;;
    *) usage; exit 1 ;;
  esac
  [[ -f "$REPO_DIR/bar/config.template.jsonc" ]] || die "falta bar/config.template.jsonc"
  run mkdir -p "$CFG_DIR"
  if (( DRY_RUN )); then
    printf '%s[dry]%s generate %s/config.jsonc (pos=%s)\n' "$C_YEL" "$C_RESET" "$CFG_DIR" "$pos"
  else
    python3 - "$REPO_DIR/bar/config.template.jsonc" "$CFG_DIR/config.jsonc" "$pos" "$height_line" "$width_line" "$mt" "$ml" "$mr" "$mb" "$spacing" <<'PY2'
import sys
tpl, out, pos, hline, wline, mt, ml, mr, mb, spacing = sys.argv[1:11]
text = open(tpl, encoding="utf-8").read()
text = text.replace("__POSITION__", pos)
text = text.replace("__HEIGHT_LINE__", hline)
text = text.replace("__WIDTH_LINE__", wline)
text = text.replace('"margin-top": 6,', f'"margin-top": {mt},')
text = text.replace('"margin-left": 10,', f'"margin-left": {ml},')
text = text.replace('"margin-right": 10,', f'"margin-right": {mr},')
text = text.replace('"margin-bottom": 0,', f'"margin-bottom": {mb},')
text = text.replace('"spacing": 4,', f'"spacing": {spacing},')
# vertical: compactar labels para que no se vea agrandado/feo
if pos in ("left", "right"):
    replacements = [
        ('"format": "󰣇  apps",', '"format": "󰣇",'),
        ('"format": "󰥔  {:%H:%M}",', '"format": "󰥔\\n{:%H\\n%M}",'),
        ('"format-alt": "󰃭  {:%a %d %b}",', '"format-alt": "󰃭\\n{:%d\\n%b}",'),
        ('"format": "󰎆  {}",', '"format": "󰎆",'),
        ('"format": "{icon} {volume}%",', '"format": "{icon}\\n{volume}",'),
        ('"format-muted": "󰝟 mute",', '"format-muted": "󰝟",'),
        ('"format-wifi": "󰤨 {signalStrength}%",', '"format-wifi": "󰤨\\n{signalStrength}",'),
        ('"format-ethernet": "󰈀",', '"format-ethernet": "󰈀",'),
        ('"format-disconnected": "󰤭 off",', '"format-disconnected": "󰤭",'),
        ('"format": "󰍛 {usage}%",', '"format": "󰍛\\n{usage}",'),
        ('"format": "󰘚 {percentage}%",', '"format": "󰘚\\n{percentage}",'),
        ('"format": "󰚩  IA",', '"format": "󰚩",'),
        ('"format": "󰅁",', '"format": "󰅃",'),
        ('"transition-left-to-right": false', '"transition-left-to-right": true'),
    ]
    for a,b in replacements:
        text = text.replace(a,b)
open(out, "w", encoding="utf-8").write(text)
PY2
  fi
  run cp -f "$REPO_DIR/bar/style.css" "$CFG_DIR/style.css"

  # CSS específico por modo (arregla izquierda/derecha: sin "agrandado/feo")
  if (( ! DRY_RUN )); then
    if [[ "$pos" == "left" || "$pos" == "right" ]]; then
      cat > "$CFG_DIR/mode.css" <<'CSS'
/* modo vertical (left/right): compacto, sin cortes */
* { font-size: 11px; }
#custom-launcher,
#custom-screenshot,
#custom-greeting,
#custom-ai,
#clock,
#custom-media,
#pulseaudio,
#network,
#cpu,
#memory,
#custom-wallpaper,
#custom-barselect,
#tray,
#custom-power,
#custom-reveal {
  padding: 8px 4px;
  margin: 3px 2px;
  border-radius: 14px;
}
#custom-launcher { font-size: 16px; padding: 10px 4px; }
#custom-ws1, #custom-ws2, #custom-ws3, #custom-ws4, #custom-ws5 {
  padding: 7px 2px;
  margin: 2px 4px;
  border-radius: 10px;
  min-width: 0;
}
#custom-media { min-width: 0; padding: 6px 2px; }
#clock { padding: 8px 2px; }
#tray { padding: 6px 2px; }
#custom-greeting { font-size: 10px; padding: 6px 2px; }
#group-right { margin: 0; padding: 0; }
CSS
    else
      cat > "$CFG_DIR/mode.css" <<'CSS'
/* modo horizontal (top/bottom) */
CSS
    fi
  fi

  if (( ! DRY_RUN )); then
    validate "$CFG_DIR/config.jsonc" >/dev/null || die "config de waybar inválido"
    printf '%s\n' "$pos" > "$STATE_DIR/bar-position"
  fi
  restarted=0
  if pgrep -x waybar >/dev/null; then
    run pkill -x waybar || true
    sleep 0.4
    restarted=1
  fi
  if (( restarted )) && have waybar; then
    if (( DRY_RUN )); then
      printf '%s[dry]%s relaunch waybar\n' "$C_YEL" "$C_RESET"
    else
      setsid -f waybar >/dev/null 2>&1 || true
      ok "waybar relanzada ($pos)"
    fi
  fi
  ok "Config de waybar generada (posición: $pos)"
}

main "$@"
