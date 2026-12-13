#!/usr/bin/env bash
# doctor.sh — verifica que el rice esté sano y sin los bugs conocidos.
set -Eeuo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

fails=0; warns=0
check() { # estado descripción
  local st="$1" msg="$2"
  case "$st" in
    ok)   printf '%s[✓]%s %s\n' "$C_GRN" "$C_RESET" "$msg" ;;
    warn) printf '%s[!]%s %s\n' "$C_YEL" "$C_RESET" "$msg"; warns=$((warns+1)) ;;
    fail) printf '%s[✗]%s %s\n' "$C_RED" "$C_RESET" "$msg"; fails=$((fails+1)) ;;
  esac
}

main() {
  echo "KawaiiPastel doctor — $(date '+%F %T')"
  echo

  # --- sesión ---
  [[ "${XDG_CURRENT_DESKTOP:-}" == *KDE* ]] && check ok "Sesión KDE (${XDG_SESSION_TYPE:-?})" \
    || check warn "No parece sesión KDE (XDG_CURRENT_DESKTOP=${XDG_CURRENT_DESKTOP:-vacío})"

  # --- plasmashell / panel / overrides de shell ---
  if pgrep -x plasmashell >/dev/null 2>&1; then
    check ok "plasmashell corriendo (panel/wallpaper disponibles)"
  else
    check fail "plasmashell no corre → panel y fondo pueden quedar negros (./bin/fix-plasma)"
  fi
  local broken=""
  for _d in "$HOME/.local/share/plasma/shells"/*/; do
    [[ -d "$_d" ]] || continue
    [[ -f "${_d%/}/metadata.json" ]] || broken="$broken $(basename "$_d")"
  done
  [[ -z "$broken" ]] && check ok "Sin overrides de shell rotos" \
    || check fail "Override de shell roto:$broken → ./bin/fix-plasma"

  # --- herramientas del launcher / gestor de fondos ---
  have fzf    && check ok "fzf disponible (launcher y gestor de fondos)" \
              || check warn "falta fzf (./install.sh o pacman -S fzf)"
  have ffmpeg && check ok "ffmpeg disponible (fondo difuminado del launcher)" \
              || check warn "falta ffmpeg (fondo difuminado desactivado)"

  # --- paleta / esquema ---
  local sch
  sch="$(kreadconfig6 --file kdeglobals --group General --key ColorScheme 2>/dev/null || true)"
  [[ "$sch" == "KawaiiPastel" || "$sch" == "Matugen" ]] \
    && check ok "Esquema de color: $sch" || check fail "Esquema inesperado: ${sch:-vacío}"

  # --- apps GTK sincronizadas ---
  local gtkicon gtktheme xsettheme
  gtkicon="$(kreadconfig6 --file gtk-3.0/settings.ini --group Settings --key gtk-icon-theme-name 2>/dev/null || true)"
  gtktheme="$(kreadconfig6 --file gtk-3.0/settings.ini --group Settings --key gtk-theme-name 2>/dev/null || true)"
  xsettheme="$(kreadconfig6 --file xsettingsd/xsettingsd.conf --group "" --key Net/ThemeName 2>/dev/null || true)"
  [[ -n "$gtkicon" ]] && check ok "GTK iconos: $gtkicon" || check warn "GTK settings.ini sin iconos"
  [[ -n "$gtktheme" ]] && check ok "GTK tema: $gtktheme" || check warn "GTK tema vacío"
  pgrep -x xsettingsd >/dev/null && check ok "xsettingsd corriendo" || check warn "xsettingsd no corre"

  # --- wallpaper ---
  local img img_ok=0 first
  img="$(kreadconfig6 --file plasmarc --group Wallpapers --key usersWallpapers 2>/dev/null || true)"
  IFS=',' read -r -a _imgs <<< "$img"
  for first in "${_imgs[@]}"; do
    [[ -n "$first" && -f "$first" ]] && img_ok=1
  done
  [[ $img_ok -eq 1 ]] && check ok "Fondo(s) actual(es) existen" \
    || check warn "Fondo actual no encontrado: ${img:-vacío}"
  local orphan
  orphan=$(awk '/^\[Containments\]\[[0-9]+\]$/{id=$0;gsub(/[^0-9]/,"",id)} /^formfactor=2$/{if(id) print id; id=""}' \
    "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc" | while read -r pid; do
      grep -q "^\[Containments\]\[$pid\]\[Wallpaper\]" "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc" && echo "$pid" || true
    done) || true
  [[ -z "$orphan" ]] && check ok "Sin wallpaperplugin huérfano en paneles" \
    || check warn "Panel con wallpaper huérfano: containment $orphan"

  # --- sonidos ---
  local snd
  snd="$(kreadconfig6 --file kdeglobals --group Sounds --key Theme 2>/dev/null || true)"
  [[ "$snd" == "KawaiiPastel" ]] && check ok "Tema de sonido: KawaiiPastel" \
    || check warn "Tema de sonido: ${snd:-vacío}"

  # --- barra ---
  if have waybar; then
    pgrep -x waybar >/dev/null && check ok "waybar activa (posición: $(cat "$STATE_DIR/bar-position" 2>/dev/null || echo top))" \
      || check warn "waybar instalada pero no activa (./bin/bar-select)"
  else
    check warn "waybar no instalada (./install.sh o yay -S waybar)"
  fi
  [[ -f "$HOME/.config/autostart/bar-select.desktop" ]] \
    && check ok "Selector de barra en autostart" || check warn "Selector no está en autostart"

  # --- Kvantum fantasma ---
  if [[ -f "$HOME/.config/Kvantum/kvantum.kvconfig" ]] && ! have kvantum; then
    check warn "kvantum.kvconfig existe pero kvantum no está instalado (inofensivo)"
  fi

  # --- wallpapers ---
  local nwp
  nwp="$(find "$REPO_DIR/wallpapers" -type f \( -iname '*.jpg' -o -iname '*.png' -o -iname '*.webp' \) 2>/dev/null | wc -l)"
  (( nwp > 0 )) && check ok "Wallpapers kawaii: $nwp" || check warn "Sin wallpapers descargados (./tools/get-wallpapers.sh)"

  # --- journal (últimos 30 min) ---
  local errs
  errs="$(journalctl --user --since "30 min ago" --no-pager 2>/dev/null \
    | grep -ciE "panelscript|wallpaper.*(error|invalid)|gtk.*(error|fail)" || true)"
  (( errs == 0 )) && check ok "Sin errores de rice en journal (30 min)" \
    || check warn "$errs líneas sospechosas en journal (revisa: doctor --journal)"

  echo
  if (( fails == 0 )); then
    ok "Doctor: sin fallos (${warns} avisos)"
  else
    warn "Doctor: ${fails} fallo(s), ${warns} aviso(s)"
    exit 1
  fi
}

main "$@"
