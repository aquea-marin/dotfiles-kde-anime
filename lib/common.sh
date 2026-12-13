#!/usr/bin/env bash
# lib/common.sh — utilidades compartidas: log, guardas y backup
# shellcheck disable=SC2034

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_ROOT="$REPO_DIR/backup"
STATE_DIR="$REPO_DIR/state"
PROTECTED=(
  "$HOME/Documentos/Proyecto predeterminado"
  "$HOME/Proyectos"
  "$HOME/code"
  "$HOME/Code"
  "$HOME/Code - OSS"
  "$HOME/.vscode"
  "$HOME/.vscode-oss"
  "$HOME/.vscode-oss-shared"
  "$HOME/.copilot"
  "$HOME/.dotnet"
  "$HOME/.var"
  "$HOME/prog"
  "$HOME/kde-rice"
  "$HOME/dots-hyprland"
  "$HOME/ii-original-dots-backup"
)

if [[ -t 1 ]]; then
  C_RESET=$'\033[0m'; C_RED=$'\033[1;31m'; C_GRN=$'\033[1;32m'
  C_YEL=$'\033[1;33m'; C_BLU=$'\033[1;34m'; C_MAG=$'\033[1;35m'
else
  C_RESET=''; C_RED=''; C_GRN=''; C_YEL=''; C_BLU=''; C_MAG=''
fi

log()  { printf '%s[*]%s %s\n' "$C_BLU" "$C_RESET" "$*"; }
ok()   { printf '%s[✓]%s %s\n' "$C_GRN" "$C_RESET" "$*"; }
warn() { printf '%s[!]%s %s\n' "$C_YEL" "$C_RESET" "$*" >&2; }
die()  { printf '%s[✗]%s %s\n' "$C_RED" "$C_RESET" "$*" >&2; exit 1; }
step() { printf '\n%s── %s ──%s\n' "$C_MAG" "$*" "$C_RESET"; }

DRY_RUN=0
run() {
  if (( DRY_RUN )); then
    printf '%s[dry]%s %q ' "$C_YEL" "$C_RESET" "$1"; shift; printf '%q ' "$@"; echo
  else
    "$@"
  fi
}

is_protected() {
  local p x
  p="$(realpath -m -- "$1")"
  for x in "${PROTECTED[@]}"; do
    x="$(realpath -m -- "$x")"
    [[ "$p" == "$x" || "$p" == "$x"/* ]] && return 0
  done
  return 1
}

# guard_path <archivo_destino>
guard_path() {
  is_protected "$1" && die "Ruta protegida, abortando: $1"
  [[ "$(realpath -m -- "$1")" == "$HOME"/* ]] || die "Ruta fuera de \$HOME: $1"
  return 0
}

# backup_file <stamp> <ruta_absoluta>
backup_file() {
  local stamp="$1" src="$2" dest
  [[ -e "$src" ]] || return 0
  guard_path "$src"
  dest="$BACKUP_ROOT/$stamp/files${src}"
  mkdir -p "$(dirname "$dest")"
  run cp -a -- "$src" "$dest"
  printf '%s  %s\n' "$(sha256sum -- "$src" 2>/dev/null | cut -d' ' -f1)" "$src" \
    >> "$BACKUP_ROOT/$stamp/manifest.sha256"
}

# backup_kde <stamp> — archivos KDE que el instalador puede tocar
backup_kde() {
  local stamp="$1" f
  local files=(
    "$HOME/.config/kdeglobals"
    "$HOME/.config/kwinrc"
    "$HOME/.config/plasmashellrc"
    "$HOME/.config/plasmarc"
    "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
    "$HOME/.config/konsolerc"
    "$HOME/.config/kcminputrc"
    "$HOME/.config/krunnerrc"
    "$HOME/.config/Kvantum/kvantum.kvconfig"
    "$HOME/.config/gtk-3.0/settings.ini"
    "$HOME/.config/gtk-4.0/settings.ini"
    "$HOME/.config/xsettingsd/xsettingsd.conf"
    "$HOME/.config/kitty/kitty.conf"
    "$HOME/.config/waybar/config.jsonc"
    "$HOME/.config/waybar/style.css"
    "$HOME/.config/autostart/bar-select.desktop"
    "$HOME/.config/autostart/wallpaper-watch.desktop"
    "$HOME/.zshrc"
    "$HOME/.bashrc"
    "$HOME/.config/fish/conf.d/kawaii-fastfetch.fish"
    "$HOME/.config/fastfetch/kawaii.jsonc"
    "$HOME/.config/fastfetch/kawaii-logo.txt"
    "$HOME/.config/fuzzel/kawaii.ini"
  )
  mkdir -p "$BACKUP_ROOT/$stamp"
  : > "$BACKUP_ROOT/$stamp/manifest.sha256"
  for f in "${files[@]}"; do backup_file "$stamp" "$f"; done
  kreadconfig6 --file kdeglobals --group General --key ColorScheme \
    > "$BACKUP_ROOT/$stamp/prev-colorscheme" 2>/dev/null || true
  kreadconfig6 --file kdeglobals --group Icons --key Theme \
    > "$BACKUP_ROOT/$stamp/prev-icon-theme" 2>/dev/null || true
  kreadconfig6 --file kdeglobals --group Sounds --key Theme \
    > "$BACKUP_ROOT/$stamp/prev-sound-theme" 2>/dev/null || true
  ok "Backup guardado en backup/$stamp (con manifest SHA256)"
}

latest_backup() {
  local d
  d="$(find "$BACKUP_ROOT" -mindepth 1 -maxdepth 1 -type d -name '20*' 2>/dev/null | sort | tail -1)"
  [[ -n "$d" ]] || die "No hay backups en $BACKUP_ROOT"
  printf '%s\n' "$d"
}

have() { command -v "$1" >/dev/null 2>&1; }

# Plasma scripting vía D-Bus (sin reiniciar plasmashell)
plasma_eval() {
  local js="$1"
  pgrep -x plasmashell >/dev/null 2>&1 || return 1
  qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$js" 2>/dev/null \
    || qdbus org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$js" 2>/dev/null \
    || gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell \
         --method org.kde.PlasmaShell.evaluateScript "$js" 2>/dev/null
}
