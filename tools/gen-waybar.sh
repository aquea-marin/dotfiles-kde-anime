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
  python3 - "$1" <<'PY'
import re, sys, json
src = open(sys.argv[1], encoding="utf-8").read()
# quita comentarios // y /* */ para validar el JSON
src = re.sub(r"/\*.*?\*/", "", src, flags=re.S)
src = re.sub(r"^\s*//.*$", "", src, flags=re.M)
json.loads(src)
print("valid")
PY
}

main() {
  local pos="${1:-$(cat "$POS_FILE" 2>/dev/null || echo top)}"
  case "$pos" in
    top|bottom) height=34; width='// "width": 38,'; height_line='"height": 34,' ;;
    left|right) height='// "height": 34,'; width='"width": 38,'; height_line='// "height": 34,' ;;
    *) usage; exit 1 ;;
  esac
  [[ -f "$REPO_DIR/bar/config.template.jsonc" ]] || die "falta bar/config.template.jsonc"
  run mkdir -p "$CFG_DIR"
  run python3 - "$REPO_DIR/bar/config.template.jsonc" "$CFG_DIR/config.jsonc" "$pos" "$height_line" "$width" <<'PY'
import sys
tpl, out, pos, hline, wline = sys.argv[1:6]
text = open(tpl, encoding="utf-8").read()
text = text.replace("__POSITION__", pos)
text = text.replace("__HEIGHT_LINE__", hline)
text = text.replace("__WIDTH_LINE__", wline)
open(out, "w", encoding="utf-8").write(text)
PY
  run cp -f "$REPO_DIR/bar/style.css" "$CFG_DIR/style.css"
  validate "$CFG_DIR/config.jsonc" >/dev/null || die "config de waybar inválido"
  printf '%s\n' "$pos" > "$POS_FILE"
  restarted=0
  if pgrep -x waybar >/dev/null; then
    run pkill -x waybar || true
    sleep 0.4
    restarted=1
  fi
  if (( restarted )) && have waybar; then
    run setsid waybar >/dev/null 2>&1 &
    ok "waybar relanzada ($pos)"
  fi
  ok "Config de waybar generada (posición: $pos)"
}

main "$@"
