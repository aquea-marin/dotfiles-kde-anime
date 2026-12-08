#!/usr/bin/env bash
# install.sh — aplica el rice KawaiiPastel (con backup SHA256 y guardas).
# Uso:
#   ./install.sh                     aplica todo (pide sudo para paquetes)
#   ./install.sh --dry-run           muestra lo que haría
#   ./install.sh --no-packages       sin instalar paquetes
#   ./install.sh --only=colores,gtk,kwin,panel,fondo,sonidos,kitty,waybar
set -Eeuo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

ONLY="all"
NO_PKGS=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --no-packages) NO_PKGS=1 ;;
    --only=*) ONLY="${arg#--only=}" ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    *) die "argumento desconocido: $arg" ;;
  esac
done

want() { [[ "$ONLY" == "all" || ",$ONLY," == *",$1,"* ]]; }

STAMP="$(date +%Y%m%d-%H%M%S)"
PANEL_ID=""

find_panel_id() {
  awk '
    /^\[Containments\]\[[0-9]+\]$/ { id=$0; gsub(/[^0-9]/,"",id) }
    /^formfactor=2$/ { print id; exit }
  ' "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
}

current_wallpaper() {
  local f
  f="$(kreadconfig6 --file plasmarc --group Wallpapers --key usersWallpapers 2>/dev/null || true)"
  [[ -n "$f" ]] || f="$(kreadconfig6 --file plasma-org.kde.plasma.desktop-appletsrc \
      --group Containments --group 1 --group Wallpaper --group org.kde.image \
      --group General --key Image 2>/dev/null | sed 's|^file://||')"
  [[ -n "$f" ]] || f="$HOME/Imágenes/Wallpapers/OshiNoKo/ai-hoshino-wallhaven-rrj7y7.jpg"
  printf '%s' "$f"
}

pkg_install() {
  (( NO_PKGS )) && { warn "paquetes omitidos (--no-packages)"; return 0; }
  local pkgs=(waybar inotify-tools kvantum kvantum-theme-cherry-git
              kwin-effect-rounded-corners kwin-effects-kinetic
              kwin-effects-yet-another-magic-lamp)
  log "instalando paquetes: ${pkgs[*]}"
  if ! sudo -n true 2>/dev/null; then
    warn "se necesita sudo (contraseña). Ejecuta tú:"
    printf '  yay -S --needed %s\n' "${pkgs[*]}"
    return 0
  fi
  yay -S --needed --noconfirm "${pkgs[@]}" || warn "algún paquete AUR falló"
}

main() {
  [[ -f "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc" ]] \
    || die "¿no estás en una sesión KDE Plasma?"
  PANEL_ID="$(find_panel_id)"; PANEL_ID="${PANEL_ID:-2}"
  local wall; wall="$(current_wallpaper)"
  log "Sesión: KDE Plasma • panel containment=$PANEL_ID • fondo=$wall"

  step "1/9 Backup"
  if (( ! DRY_RUN )); then backup_kde "$STAMP"; else log "(dry-run) sin backup"; fi

  step "2/9 Esquemas de color"
  run mkdir -p "$HOME/.local/share/color-schemes" "$HOME/.local/share/konsole"
  run cp -f "$REPO_DIR/theme/KawaiiPastel.colors" "$HOME/.local/share/color-schemes/KawaiiPastel.colors"
  run cp -f "$REPO_DIR/theme/KawaiiPastel-Konsole.colors" "$HOME/.local/share/konsole/KawaiiPastel.colors"

  step "3/9 Aplicar KDE (colors, iconos, cursor)"
  run plasma-apply-colorscheme KawaiiPastel
  [[ -d /usr/share/icons/Papirus-Dark ]] && \
    run kwriteconfig6 --file kdeglobals --group Icons --key Theme Papirus-Dark
  if [[ -d /usr/share/icons/Bibata-Modern-Classic ]]; then
    run kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme Bibata-Modern-Classic
    run kwriteconfig6 --file kcminputrc --group Mouse --key cursorSize 24
  fi
  run kwriteconfig6 --file kdeglobals --group General --key fixed \
    "JetBrains Mono Nerd Font,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"

  step "4/9 GTK3/GTK4 + xsettingsd (fix apps)"
  run "$REPO_DIR/tools/gen-colors.sh"

  step "5/9 KWin animaciones"
  run kwriteconfig6 --file kwinrc --group Compositing --key AnimationSpeed 6
  run kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled true
  run kwriteconfig6 --file kwinrc --group Plugins --key contrastEnabled true
  run kwriteconfig6 --file kwinrc --group Plugins --key slidingpopupsEnabled true
  # silenciar el runner baloo roto
  run kwriteconfig6 --file krunnerrc --group Plugins --key baloosearchEnabled false

  step "6/9 Panel estético + wallpaper + colores dinámicos"
  run kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc \
    --group Containments --group "$PANEL_ID" --group General --key floating true
  run kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc \
    --group Containments --group "$PANEL_ID" --group General --key panelVisibility 0
  # limpiar wallpaperplugin huérfano del panel
  run kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc \
    --group Containments --group "$PANEL_ID" --key wallpaperplugin --delete || true
  if (( ! DRY_RUN )); then
    plasma_eval "panels().forEach(function(p){p.floating=true;p.opacity='translucent';p.hiding='none';});" >/dev/null || true
  fi
  run "$REPO_DIR/bin/set-wallpaper" "$wall"

  step "7/9 Sonidos KawaiiPastel"
  run "$REPO_DIR/tools/gen-sounds.sh"

  step "8/9 kitty + waybar + autostart"
  run mkdir -p "$HOME/.config/kitty"
  run cp -f "$REPO_DIR/kitty/kitty.conf" "$HOME/.config/kitty/kitty.conf"
  run "$REPO_DIR/tools/gen-waybar.sh" "$(cat "$STATE_DIR/bar-position" 2>/dev/null || echo top)"
  if (( ! DRY_RUN )); then
    mkdir -p "$HOME/.config/autostart"
    cat > "$HOME/.config/autostart/bar-select.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Kawaii Bar Selector
Comment=Elige waybar / panel Plasma / ambas
Exec=kitty -e $REPO_DIR/bin/bar-select
Terminal=false
X-KDE-autostart-after=panel
EOF
    if have inotifywait; then
      cat > "$HOME/.config/autostart/wallpaper-watch.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Kawaii Wallpaper Watch
Comment=Recolorea al cambiar el fondo
Exec=$REPO_DIR/bin/wallpaper-watch
Terminal=false
EOF
    fi
  fi

  step "9/9 Paquetes"
  pkg_install

  step "Verificación"
  local sch gtkicon snd
  sch="$(kreadconfig6 --file kdeglobals --group General --key ColorScheme 2>/dev/null || true)"
  gtkicon="$(kreadconfig6 --file gtk-3.0/settings.ini --group Settings --key gtk-icon-theme-name 2>/dev/null || true)"
  snd="$(kreadconfig6 --file kdeglobals --group Sounds --key Theme 2>/dev/null || true)"
  ok "ColorScheme=$sch • iconos GTK=$gtkicon • sonido=$snd"
  [[ "$snd" == "KawaiiPastel" ]] || warn "tema de sonido no aplicado (revisa gen-sounds.sh)"
  log "Backup: $BACKUP_ROOT/$STAMP (deshacer: ./uninstall.sh)"
  echo
  ok "Listo. Prueba: ./bin/bar-select (o cierra sesión y elige al iniciar)."
}

main "$@"
