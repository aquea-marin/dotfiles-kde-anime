# KawaiiPastel — dotfiles KDE Plasma (Manjaro)

Rice anime pastel para **KDE Plasma 6.8 en Wayland**, con guardas de seguridad,
backup SHA256 y desinstalación completa.

## Qué incluye

- **Paleta única** (Catppuccin Mocha, MIT) → sincroniza Plasma, Konsole, GTK3/4,
  xsettingsd, kitty y waybar (arregla apps GTK desincronizadas).
- **Colores dinámicos por wallpaper**: `matugen` extrae los colores del fondo y
  los aplica en caliente (KDE + apps + waybar + kitty).
- **Panel estético**: flotante, translúcido (blur), esquinas redondeadas.
- **Animaciones KWin**: velocidad, kinetic, magic-lamp, blur/contrast/slidingpopups.
- **Waybar estilo Hyprland** adaptada a KDE: escritorios vía D-Bus de KWin
  (click/scroll), launcher fuzzel, capturas con spectacle, multimedia, sistema.
- **Selector de barra al iniciar** (`bin/bar-select`, whiptail en kitty):
  waybar / panel Plasma / **ambas conviviendo**. Cambio en caliente.
- **Sonidos sintetizados** con ffmpeg (tema KawaiiPastel, sin licencias de terceros).
- **kitty optimizado** (latencia, pestañas powerline, transparencia).
- **Wallpapers kawaii / café / cozy** descargados de repos con licencia compatible.

## Uso rápido

```bash
./install.sh --dry-run        # ver qué haría
./install.sh --no-packages    # aplicar sin instalar paquetes
./install.sh                  # aplicar todo (pide sudo para paquetes)
./doctor.sh                   # verificar salud / bugs
./bin/bar-select              # elegir barra ahora
./bin/bar-select --next       # ciclar waybar → panel → ambas
./bin/set-wallpaper ~/foto.jpg # fondo + colores adaptados
./bin/cycle-wallpaper         # siguiente fondo (colores se adaptan)
./uninstall.sh                # restaurar estado anterior (backup SHA256)
```

Al iniciar sesión, `autostart` abre el selector de barra en kitty.

## Estructura

```
bin/       bar-select, set-wallpaper, cycle-wallpaper, wallpaper-watch
bar/       waybar: plantilla, CSS, workspaces.sh (KWin D-Bus)
kitty/     kitty.conf optimizado
theme/     paleta, esquema Plasma y Konsole, fallback
matugen/   config aislada (flag -c) + template de roles
tools/     gen-colors.sh, gen-sounds.sh, gen-waybar.sh, get-wallpapers.sh, apply-colors.py
lib/       common.sh (guardas, backup, logging)
backup/    backups con manifest SHA256 (se genera al instalar)
state/     elección de barra y posición
wallpapers/ cafes, cozy, kawaii
```

## Seguridad / guardas

El instalador **jamás** escribe fuera de: este repo, `~/.config/<archivos KDE
listados>`, `~/.local/share/{color-schemes,konsole,sounds}`.
Rutas blindadas: `Documentos/Proyecto predeterminado`, `Proyectos/`, `code/`,
`Code*/`, `.vscode*`, `.var/`, `prog/`, `kde-rice/`, `dots-hyprland/`,
`ii-original-dots-backup/`.

Cada ejecución crea `backup/<timestamp>/` con copia + `manifest.sha256`.
`uninstall.sh` verifica hashes y restaura el estado original.

## Licencias

MIT para scripts y paleta base; assets de terceros atribuidos en
`ATTRIBUTIONS.md` (Catppuccin MIT, wallpapers GPL-3.0 / CC).
