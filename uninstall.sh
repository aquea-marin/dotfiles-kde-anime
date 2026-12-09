#!/usr/bin/env bash
# uninstall.sh — restaura el estado anterior desde el backup verificado (SHA256).
# Uso: ./uninstall.sh [--from <stamp>] [--dry-run]
set -Eeuo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

FROM=""
for ((i=1; i<=$#; i++)); do
  case "${!i}" in
    --dry-run) DRY_RUN=1 ;;
    --from) j=$((i+1)); FROM="${!j}"; i=$j ;;
    -h|--help) sed -n '2,4p' "$0"; exit 0 ;;
    *) die "argumento desconocido: ${!i}" ;;
  esac
done

main() {
  local bdir
  if [[ -n "$FROM" ]]; then
    bdir="$BACKUP_ROOT/$FROM"
  else
    bdir="$(latest_backup)"
  fi
  [[ -d "$bdir" ]] || die "backup no encontrado: $bdir"
  local manifest="$bdir/manifest.sha256"
  [[ -f "$manifest" ]] || die "falta manifest: $manifest"

  step "1/3 Restaurando archivos (verificando SHA256)"
  local fails=0 line sum path bfile
  while IFS= read -r line; do
    [[ -n "$line" ]] || continue
    sum="${line%%  *}"; path="${line#*  }"
    bfile="$bdir/files$path"
    [[ -f "$bfile" ]] || { warn "no está en backup: $path"; continue; }
    if [[ -f "$path" ]] && [[ "$(sha256sum -- "$path" | cut -d' ' -f1)" != "$sum" ]]; then
      warn "hash distinto (changes locales posteriores): $path — se restaura igual (backup era el original)"
    fi
    run mkdir -p "$(dirname "$path")"
    run cp -a -- "$bfile" "$path"
  done < "$manifest"
  ok "archivos restaurados"

  step "2/3 Eliminando artefactos generados"
  local run_rm=(
    "$HOME/.local/share/color-schemes/KawaiiPastel.colors"
    "$HOME/.local/share/color-schemes/Matugen.colors"
    "$HOME/.local/share/konsole/KawaiiPastel.colors"
    "$HOME/.local/share/sounds/KawaiiPastel"
    "$HOME/.config/autostart/bar-select.desktop"
    "$HOME/.config/autostart/wallpaper-watch.desktop"
    "$HOME/.config/waybar/config.jsonc"
    "$HOME/.config/waybar/style.css"
    "$HOME/.config/waybar/colors.css"
    "$HOME/.config/kitty/kawaii-theme.conf"
    "$HOME/.config/gtk-3.0/gtk.css"
    "$HOME/.config/gtk-4.0/gtk.css"
    "$HOME/.config/fish/conf.d/kawaii-fastfetch.fish"
    "$HOME/.config/fastfetch/kawaii.jsonc"
    "$HOME/.config/fastfetch/kawaii-logo.txt"
    "$HOME/.config/fuzzel/kawaii.ini"
    "$REPO_DIR/generated/colors.env"
    "$REPO_DIR/generated/matugen.runtime.toml"
  )
  local f
  for f in "${run_rm[@]}"; do
    guard_path "$f"
    [[ -e "$f" ]] && run rm -rf -- "$f"
  done

  step "3/3 Reaplicando estado original"
  local prev_color prev_icons prev_sound
  prev_color="$(cat "$bdir/prev-colorscheme" 2>/dev/null || true)"
  prev_icons="$(cat "$bdir/prev-icon-theme" 2>/dev/null || true)"
  prev_sound="$(cat "$bdir/prev-sound-theme" 2>/dev/null || true)"
  [[ -n "$prev_color" ]] && run plasma-apply-colorscheme "$prev_color"
  [[ -n "$prev_icons" ]] && run kwriteconfig6 --file kdeglobals --group Icons --key Theme "$prev_icons"
  [[ -n "$prev_sound" ]] && run kwriteconfig6 --file kdeglobals --group Sounds --key Theme "$prev_sound"
  if (( ! DRY_RUN )); then
    pgrep -x waybar >/dev/null && pkill -x waybar || true
    plasma_eval 'panels().forEach(function(p){p.reloadConfig();});' >/dev/null 2>&1 || true
    pgrep -x xsettingsd >/dev/null && kill -HUP "$(pgrep -x xsettingsd | head -1)" 2>/dev/null || true
  fi
  ok "Restaurado desde $(basename "$bdir"). Cierra sesión si algo no refresca."
}

main "$@"
