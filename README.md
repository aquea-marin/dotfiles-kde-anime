**Idiomas / Languages / Langues:** [Español](README.md) · [English](README.en.md) · [Français](README.fr.md)

---
# KawaiiPastel — dotfiles KDE Plasma (Manjaro)

> **⚠️ BETA / EN DESARROLLO**  
> Estos dotfiles **no están terminados**. Pueden cambiar, romper cosas o requerir ajustes manuales.  
> Úsalos bajo tu propio riesgo. Haz backup antes (el instalador crea backup SHA256, pero igual: revisa).

## Instalar (clonar y listo)
```bash
git clone https://github.com/aquea-marin/dotfiles-kde-anime.git ~/Documentos/dotfiles-kde-anime
cd ~/Documentos/dotfiles-kde-anime
./install.sh
```
Requisitos básicos: Arch/KDE Plasma Wayland, `git`, `bash`.  
Si falta algo, el instalador te avisa: `Te faltó X cosas. ¿Te las instalo? [Y/n]`

Rice anime pastel para **KDE Plasma 6.8 en Wayland**, con guardas de seguridad,
backup SHA256 y desinstalación completa.

## Capturas

**Así debería quedar al instalar (resultado esperado):**

![Resultado dotfiles](assets/screenshots/resultado-dotfiles.png)

**Wallpapers incluidos (anime cozy/kawaii/cafés):**

| Café | Cozy | Kawaii |
|---|---|---|
| ![cafe](wallpapers/cafes/cafe-couch.jpg) | ![cozy](wallpapers/cozy/cozy-night-train-cat.jpg) | ![kawaii](wallpapers/kawaii/kawaii-01.png) |

## Qué incluye

- **Paleta única** (Catppuccin Mocha, MIT) → sincroniza Plasma, Konsole, GTK3/4,
  xsettingsd, kitty y waybar (arregla apps GTK desincronizadas).
- **Colores dinámicos por wallpaper**: `matugen` extrae los colores del fondo y
  los aplica en caliente (KDE + apps + waybar + kitty).
- **Panel estético**: flotante, translúcido (blur), esquinas redondeadas.
- **Movimiento KWin fluido** (sin tiling, las ventanas no se reordenan solas):
  kinetic scale/maximize/squash, glide (alt-tab), slide (escritorios),
  blur/contrast/slidingpopups. Perfiles con `tools/gen-kwin-motion.sh`
  (`suave`, `rapido`, `cinematografico`, `instantaneo`).
- **Waybar estilo Hyprland** adaptada a KDE: escritorios vía D-Bus de KWin
  (click/scroll), launcher fuzzel, capturas con spectacle, multimedia, sistema.
- **Taskbar en Waybar** para recuperar ventanas minimizadas (click para activar).
- **Selector de barra al iniciar** (`bin/bar-select`, whiptail en kitty):
  waybar / panel Plasma / **ambas conviviendo**. Cambio en caliente.
- **Sonidos sintetizados** con ffmpeg (tema KawaiiPastel, sin licencias de terceros).
- **kitty optimizado** (latencia, pestañas powerline, transparencia) con
  cambios de pestaña/ventana suaves y colores del wallpaper.
- **Terminal con personalidad**: `fastfetch` con logo gatito y saludo elegible
  (`bin/greeting`): hola rey, hola operador, hola mi programador, aleatorio o el
  tuyo. Se muestra al abrir fish/zsh/bash y toma los colores del fondo actual.
- **Launcher fuzzel** con la misma paleta dinámica.
- **Colección de wallpapers anime** (27 fondos, 1080p–4K):
  `cafes/` tonos café/cálidos (ramen, cafeterías, otoño), `cozy/` gatos y rincones
  acogedores, `kawaii/` pastel y chibi. Créditos en `wallpapers/CREDITS.md`.

## Uso rápido

```bash
./install.sh --dry-run        # ver qué haría
./install.sh --no-packages    # aplicar sin instalar paquetes
./install.sh                  # aplicar todo (pide sudo para paquetes)
./doctor.sh                   # verificar salud / bugs
./bin/bar-select              # elegir barra ahora
./bin/bar-select --next       # ciclar waybar → panel → ambas
./bin/set-wallpaper ~/foto.jpg # fondo + colores adaptados
./bin/wallpaper-picker         # gestor de fondos (estáticos / videos) estilo niri
./bin/cycle-wallpaper         # siguiente fondo (colores se adaptan)
./bin/app-launcher            # buscador de apps (fuzzel alargado)
./bin/app-launcher --kitty    # buscador con fondo anime difuminado
./bin/fix-plasma              # repara plasmashell si el panel/fondo quedan negros
./bin/greeting                # elegir saludo de la terminal (menú)
./tools/gen-kwin-motion.sh rapido   # perfil de animaciones
./uninstall.sh                # restaurar estado anterior (backup SHA256)
```

Al iniciar sesión, `autostart` abre el selector de barra en kitty.

## Atajos de teclado (mínimos)

- `Meta` = tecla Windows.
- `Meta+Enter` terminal (kitty/konsole) · `Meta+E` Dolphin · `Meta+Q` cerrar ventana
- `Meta+W` overview (recuperar ventanas) · `Alt+Tab` cambiar ventana
- `Meta+1..5` ir a escritorio · `Meta+Shift+1..5` mover ventana a escritorio
- `Meta+D` mostrar escritorio · `Meta+L` bloquear · `Meta+Shift+S` captura región

## Estructura

```
bin/       bar-select, set-wallpaper, wallpaper-picker, app-launcher, fix-plasma,
bar/       waybar: plantilla, CSS, workspaces.sh (KWin D-Bus)
kitty/     kitty.conf optimizado
fastfetch/ logo gatito + plantilla de config (colores dinámicos)
shell/     hooks de fastfetch para fish/zsh/bash
fuzzel/    configuración del launcher (fallback; el activo lo genera matugen)
theme/     paleta, esquema Plasma y Konsole, fallback
matugen/   config aislada (flag -c) + template de roles
tools/     gen-colors.sh, gen-sounds.sh, gen-waybar.sh, gen-fastfetch.sh,
           gen-kwin-motion.sh, get-wallpapers.sh, apply-colors.py
lib/       common.sh (guardas, backup, logging)
backup/    backups con manifest SHA256 (se genera al instalar)
state/     elección de barra, posición y saludo
wallpapers/ cafes (tonos café), cozy (gatos/rincones), kawaii (pastel)
```

## Seguridad / guardas

El instalador **jamás** escribe fuera de: este repo, `~/.config/<archivos KDE
listados>`, `~/.local/share/{color-schemes,konsole,sounds}`.
Rutas blindadas: `Documentos/Proyecto predeterminado`, `Proyectos/`, `code/`,
`Code*/`, `.vscode*`, `.var/`, `prog/`, `kde-rice/`, `dots-hyprland/`,
`ii-original-dots-backup/`.

Cada ejecución crea `backup/<timestamp>/` con copia + `manifest.sha256`.
`uninstall.sh` verifica hashes y restaura el estado original.

## Estado (beta)

- Probado en Manjaro + KDE Plasma 6 (Wayland). 
- El lockscreen personalizado QML quedó en modo seguro por compatibilidad (wallpaper nocturno + avatar).
- Algunas funciones dependen de `matugen`, `waybar`, `fuzzel`, `grim/spectacle`, etc.
- **Si el panel de Plasma o el fondo quedan negros**: ejecutá `./bin/fix-plasma`.
  Suele ser un override de shell roto en `~/.local/share/plasma/shells/` que
  hace caer a `plasmashell`. `fix-plasma` lo aparta y reinicia Plasma.
- **Video wallpapers**: el gestor detecta si falta el plugin
  `plasma6-wallpapers-smart-video-wallpaper-reborn` (AUR) y pregunta
  `¿Te lo instalo ahora? [Y/n]` antes de instalar nada.

## Licencias

MIT para scripts y paleta base; assets de terceros atribuidos en
`ATTRIBUTIONS.md` (Catppuccin MIT, wallpapers GPL-3.0 / CC).

## Extras (más allá de "solo dotfiles")

- `bin/health-check` — diagnóstico rápido del sistema + componentes del rice.
- `bin/sys-profile <balanced|performance|gaming>` — cambia perfil de energía (usa power-profiles/gamemode).
- `bin/apply-keybinds` — atajos de teclado mínimos (Meta=tecla Windows).
- `bin/quick-help` / `bin/ai-help` — ayuda rápida.

> Meta = tecla Windows.
