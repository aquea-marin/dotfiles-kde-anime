**Idiomas / Languages / Langues:** [Español](README.md) · [English](README.en.md) · [Français](README.fr.md)

---
# KawaiiPastel — KDE Plasma dotfiles (Manjaro)

> **⚠️ BETA / IN DEVELOPMENT**  
> These dotfiles are **not finished**. They may change, break things, or require manual adjustments.  
> Use at your own risk. Make a backup first (the installer creates a SHA256 backup, but still: review).

## Install (clone and go)
```bash
git clone https://github.com/aquea-marin/dotfiles-kde-anime.git ~/Documentos/dotfiles-kde-anime
cd ~/Documentos/dotfiles-kde-anime
./install.sh
```
Basic requirements: Arch/KDE Plasma Wayland, `git`, `bash`.  
If something is missing, the installer tells you: `Te faltó X cosas. ¿Te las instalo? [Y/n]`

Anime pastel rice for **KDE Plasma 6.8 on Wayland**, with safety guards,
SHA256 backup and full uninstall.

## Screenshots

**How it should look after install (expected result):**

![Dotfiles result](assets/screenshots/resultado-dotfiles.png)

**Included wallpapers (anime cozy/kawaii/cafes):**

| Cafe | Cozy | Kawaii |
|---|---|---|
| ![cafe](wallpapers/cafes/cafe-couch.jpg) | ![cozy](wallpapers/cozy/cozy-night-train-cat.jpg) | ![kawaii](wallpapers/kawaii/kawaii-01.png) |

## What's included

- **Single palette** (Catppuccin Mocha, MIT) → syncs Plasma, Konsole, GTK3/4,
  xsettingsd, kitty and waybar (fixes out-of-sync GTK apps).
- **Dynamic colors per wallpaper**: `matugen` extracts colors from the background and
  applies them live (KDE + apps + waybar + kitty).
- **Aesthetic panel**: floating, translucent (blur), rounded corners.
- **Fluid KWin motion** (no tiling, windows don't reorder themselves):
  kinetic scale/maximize/squash, glide (alt-tab), slide (desktops),
  blur/contrast/slidingpopups. Profiles with `tools/gen-kwin-motion.sh`
  (`suave`, `rapido`, `cinematografico`, `instantaneo`).
- **Hyprland-style Waybar** adapted to KDE: workspaces via KWin D-Bus
  (click/scroll), fuzzel launcher, spectacle screenshots, media, system.
- **Waybar taskbar** to recover minimized windows (click to activate).
- **Bar selector on login** (`bin/bar-select`, whiptail in kitty):
  waybar / Plasma panel / **both together**. Hot-switch.
- **Synthesized sounds** with ffmpeg (KawaiiPastel theme, no third-party licenses).
- **Optimized kitty** (latency, powerline tabs, transparency) with
  smooth tab/window switching and wallpaper colors.
- **Terminal with personality**: `fastfetch` with kitty logo and selectable greeting
  (`bin/greeting`): hola rey, hola operador, hola mi programador, random or
  your own. Shows on fish/zsh/bash open and takes colors from the current background.
- **Fuzzel launcher** with the same dynamic palette.
- **Anime wallpaper collection** (27 wallpapers, 1080p–4K):
  `cafes/` warm coffee tones (ramen, cafes, autumn), `cozy/` cats and cozy corners,
  `kawaii/` pastel and chibi. Credits in `wallpapers/CREDITS.md`.

## Quick usage

```bash
./install.sh --dry-run        # see what it would do
./install.sh --no-packages    # apply without installing packages
./install.sh                  # apply everything (asks sudo for packages)
./doctor.sh                   # check health / bugs
./bin/bar-select              # choose bar now
./bin/bar-select --next       # cycle waybar → panel → both
./bin/set-wallpaper ~/photo.jpg # wallpaper + adapted colors
./bin/wallpaper-picker         # wallpaper manager (static / videos) niri-style
./bin/cycle-wallpaper         # next wallpaper (colors adapt)
./bin/app-launcher            # app finder (wide fuzzel)
./bin/app-launcher --kitty    # finder with blurred anime background
./bin/fix-plasma              # repair plasmashell if panel/wallpaper go black
./bin/greeting                # choose terminal greeting (menu)
./tools/gen-kwin-motion.sh rapido   # animation profile
./uninstall.sh                # restore previous state (SHA256 backup)
```

On login, `autostart` opens the bar selector in kitty.

## Keyboard shortcuts (minimal)

- `Meta` = Windows key.
- `Meta+Enter` terminal (kitty/konsole) · `Meta+E` Dolphin · `Meta+Q` close window
- `Meta+W` overview (recover windows) · `Alt+Tab` switch window
- `Meta+1..5` go to desktop · `Meta+Shift+1..5` move window to desktop
- `Meta+D` show desktop · `Meta+L` lock · `Meta+Shift+S` region screenshot

## Structure

```
bin/       bar-select, set-wallpaper, wallpaper-picker, app-launcher, fix-plasma,
bar/       waybar: template, CSS, workspaces.sh (KWin D-Bus)
kitty/     optimized kitty.conf
fastfetch/ kitty logo + config template (dynamic colors)
shell/     fastfetch hooks for fish/zsh/bash
fuzzel/    launcher config (fallback; active one is generated from matugen)
theme/     palette, Plasma and Konsole scheme, fallback
matugen/   isolated config (-c flag) + roles template
tools/     gen-colors.sh, gen-sounds.sh, gen-waybar.sh, gen-fastfetch.sh,
           gen-kwin-motion.sh, get-wallpapers.sh, apply-colors.py
lib/       common.sh (guards, backup, logging)
backup/    backups with SHA256 manifest (generated on install)
state/     bar choice, position and greeting
wallpapers/ cafes (coffee tones), cozy (cats/corners), kawaii (pastel)
```

## Safety / guards

The installer **never** writes outside of: this repo, `~/.config/<listed KDE
files>`, `~/.local/share/{color-schemes,konsole,sounds}`.
Protected paths: `Documentos/Proyecto predeterminado`, `Proyectos/`, `code/`,
`Code*/`, `.vscode*`, `.var/`, `prog/`, `kde-rice/`, `dots-hyprland/`,
`ii-original-dots-backup/`.

Each run creates `backup/<timestamp>/` with a copy + `manifest.sha256`.
`uninstall.sh` verifies hashes and restores the original state.

## Status (beta)

- Tested on Manjaro + KDE Plasma 6 (Wayland). 
- Custom QML lockscreen left in safe mode for compatibility (night wallpaper + avatar).
- Some features depend on `matugen`, `waybar`, `fuzzel`, `grim/spectacle`, etc.
- **If the Plasma panel or wallpaper goes black**: run `./bin/fix-plasma`.
  Usually a broken shell override in `~/.local/share/plasma/shells/` that
  crashes `plasmashell`. `fix-plasma` moves it aside and restarts Plasma.
- **Video wallpapers**: the manager detects if the
  `plasma6-wallpapers-smart-video-wallpaper-reborn` plugin (AUR) is missing and asks
  `¿Te lo instalo ahora? [Y/n]` before installing anything.

## Licenses

MIT for scripts and base palette; third-party assets credited in
`ATTRIBUTIONS.md` (Catppuccin MIT, wallpapers GPL-3.0 / CC).

## Extras (beyond "just dotfiles")

- `bin/health-check` — quick system + rice components diagnosis.
- `bin/sys-profile <balanced|performance|gaming>` — changes power profile (uses power-profiles/gamemode).
- `bin/apply-keybinds` — minimal keyboard shortcuts (Meta=Windows key).
- `bin/quick-help` / `bin/ai-help` — quick help.

> Meta = Windows key.
