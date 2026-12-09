#!/usr/bin/env bash
# gen-colors.sh — sincroniza GTK3/GTK4 + xsettingsd con la paleta estática.
# Corrige el bug de apps GTK con apariencia mezclada.
set -Eeuo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

read_palette() {
  # shellcheck disable=SC1091
  source "$REPO_DIR/theme/palette.conf"
}

write_gtk_settings() {
  local theme="$1" icons="$2" cursor="$3" font="$4"
  local dir
  for dir in gtk-3.0 gtk-4.0; do
    run mkdir -p "$HOME/.config/$dir"
    if (( DRY_RUN )); then
      printf '%s[dry]%s write %s/settings.ini\n' "$C_YEL" "$C_RESET" "$HOME/.config/$dir"
    else
      cat > "$HOME/.config/$dir/settings.ini" <<EOF
[Settings]
gtk-application-prefer-dark-theme=true
gtk-button-images=true
gtk-cursor-blink=true
gtk-cursor-blink-time=1000
gtk-cursor-theme-name=$cursor
gtk-cursor-theme-size=24
gtk-decoration-layout=icon:minimize,maximize,close
gtk-enable-animations=true
gtk-font-name=$font
gtk-icon-theme-name=$icons
gtk-menu-images=true
gtk-modules=colorreload-gtk-module:window-decorations-gtk-module
gtk-primary-button-warps-slider=true
gtk-sound-theme-name=KawaiiPastel
gtk-theme-name=$theme
gtk-toolbar-style=3
gtk-xft-dpi=98304
EOF
    fi
  done
}

write_xsettingsd() {
  local theme="$1" icons="$2" cursor="$3" font="$4"
  run mkdir -p "$HOME/.config/xsettingsd"
  if (( DRY_RUN )); then
    printf '%s[dry]%s write %s/xsettingsd/xsettingsd.conf\n' "$C_YEL" "$C_RESET" "$HOME/.config"
  else
    cat > "$HOME/.config/xsettingsd/xsettingsd.conf" <<EOF
Gdk/UnscaledDPI 98304
Gdk/WindowScalingFactor 1
Gtk/EnableAnimations 1
Gtk/DecorationLayout "icon:minimize,maximize,close"
Net/ThemeName "$theme"
Gtk/PrimaryButtonWarpsSlider 1
Gtk/ToolbarStyle 3
Gtk/MenuImages 1
Gtk/ButtonImages 1
Net/CursorBlinkTime 1000
Net/CursorBlink 1
Gtk/CursorThemeSize 24
Gtk/CursorThemeName "$cursor"
Net/SoundThemeName "KawaiiPastel"
Net/IconThemeName "$icons"
Gtk/FontName "$font"
EOF
  fi
}

main() {
  read_palette
  local theme icons cursor font
  theme="$(kreadconfig6 --file kdeglobals --group General --key widgetStyle2 2>/dev/null || true)"
  theme="${theme:-Breeze-Dark}"
  icons="$(kreadconfig6 --file kdeglobals --group Icons --key Theme 2>/dev/null || echo breeze-plus-dark)"
  cursor="$(kreadconfig6 --file kcminputrc --group Mouse --key cursorTheme 2>/dev/null || echo breeze_cursors)"
  font="$(kreadconfig6 --file kdeglobals --group General --key font 2>/dev/null || echo 'Google Sans Flex,11,-1,5,500,0,0,0,0,0,0,0,0,0,0,1,Medium')"
  font="${font%%,*}, Medium 11"
  log "GTK: tema=$theme iconos=$icons cursor=$cursor"
  write_gtk_settings "$theme" "$icons" "$cursor" "$font"
  write_xsettingsd "$theme" "$icons" "$cursor" "$font"
  if pgrep -x xsettingsd >/dev/null; then
    run kill -HUP "$(pgrep -x xsettingsd | head -1)" || true
    ok "xsettingsd recargado (SIGHUP)"
  fi
  ok "GTK3/GTK4 + xsettingsd sincronizados"
}

main "$@"
