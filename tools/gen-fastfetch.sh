#!/usr/bin/env bash
# gen-fastfetch.sh — genera la config de fastfetch con los colores del wallpaper
# actual y el logo gatito. También prepara los hooks de shell.
set -Eeuo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

SRC="$REPO_DIR/fastfetch"
DEST="$HOME/.config/fastfetch"
COLORS="$REPO_DIR/generated/colors.env"
[[ -f "$COLORS" ]] || COLORS="$REPO_DIR/theme/fallback-colors.env"

get_color() { # clave fallback
  local v=""
  v="$(grep -m1 "^$1=" "$COLORS" 2>/dev/null | cut -d= -f2 || true)"
  [[ "$v" =~ ^#[0-9a-fA-F]{6}$ ]] || v="$2"
  printf '%s' "$v"
}

main() {
  local primary secondary tertiary text outline
  primary="$(get_color PRIMARY '#f4bd6e')"
  secondary="$(get_color SECONDARY '#ddc2a1')"
  tertiary="$(get_color TERTIARY '#b8cea1')"
  text="$(get_color ON_BACKGROUND '#ede0d4')"
  outline="$(get_color OUTLINE '#7a6a58')"

  run mkdir -p "$DEST"
  run cp -f "$SRC/kawaii-logo.txt" "$DEST/kawaii-logo.txt"

  if (( DRY_RUN )); then
    printf '%s[dry]%s generate %s/kawaii.jsonc\n' "$C_YEL" "$C_RESET" "$DEST"
  else
    python3 - "$SRC/config.template.jsonc" "$DEST/kawaii.jsonc" \
      "$REPO_DIR/bin/greeting --print" "$primary" "$secondary" "$tertiary" "$text" "$outline" <<'PY'
import json
import sys

tpl, out, greeting, primary, secondary, tertiary, text, outline = sys.argv[1:9]
s = open(tpl, encoding="utf-8").read()
for key, val in {
    "__GREETING_CMD__": greeting,
    "__PRIMARY__": primary,
    "__SECONDARY__": secondary,
    "__TERTIARY__": tertiary,
    "__TEXT__": text,
    "__OUTLINE__": outline,
}.items():
    s = s.replace(key, val)
json.loads(s)  # valida antes de escribir
open(out, "w", encoding="utf-8").write(s)
print("valid")
PY
  fi
  ok "fastfetch kawaii generado (colores del wallpaper actual)"
}

main "$@"
