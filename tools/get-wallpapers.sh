#!/usr/bin/env bash
# get-wallpapers.sh — descarga wallpapers kawaii / café / cozy desde repos
# open source con licencia compatible y Wikimedia Commons (CC).
# Registra cada descarga en ATTRIBUTIONS.md.
set -Eeuo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

WP_DIR="$REPO_DIR/wallpapers"
ATTR="$REPO_DIR/ATTRIBUTIONS.md"
UA="dotfiles-kde-anime/0.1 (https://localhost; linux rice) curl"
MIN_W=1280

note() { printf '%s\n' "$*" >> "$ATTR"; }

download() { # url destino licencia fuente
  local url="$1" dest="$2" lic="$3" src="$4"
  [[ -f "$dest" ]] && { log "ya existe: $(basename "$dest")"; return 0; }
  log "descargando $(basename "$dest") ($lic)"
  if run curl -fsSL --retry 2 -A "$UA" -o "$dest.part" "$url"; then
    mv "$dest.part" "$dest"
    if have identify; then
      local w
      w="$(identify -format '%w' "$dest" 2>/dev/null || echo 0)"
      if (( w < MIN_W )); then
        warn "resolución baja (${w}px), descartado: $(basename "$dest")"
        rm -f "$dest"
        return 0
      fi
    fi
    note "- \`wallpapers/$(basename "$(dirname "$dest")")/$(basename "$dest")\` — $lic — $src"
  else
    rm -f "$dest.part"
    warn "falló: $url"
  fi
}

# ---- 1) Repo kawaii (GPL-3.0) ----
kawaii_repo() {
  local base="https://raw.githubusercontent.com/LeonidPilyugin/kawaii-wallpapers/main"
  local lic="GPL-3.0"
  local src="https://github.com/LeonidPilyugin/kawaii-wallpapers"
  download "$base/files/Kawaii/contents/images/2560x1440.png" \
    "$WP_DIR/kawaii/kawaii-01.png" "$lic" "$src"
  download "$base/files/Neco/contents/images/3840x2160.png" \
    "$WP_DIR/kawaii/kawaii-neco-01.png" "$lic" "$src"
  download "$base/files/Anime/contents/images/1920x1080.png" \
    "$WP_DIR/kawaii/kawaii-anime-01.png" "$lic" "$src"
}

# ---- 2) Wikimedia Commons (CC BY / CC BY-SA / PD) ----
commons_search() { # categoria terminos
  local cat="$1" query="$2" n="${3:-4}"
  local api="https://commons.wikimedia.org/w/api.php"
  local json
  json="$(run curl -fsSL -A "$UA" --get "$api" \
    --data-urlencode "action=query" \
    --data-urlencode "generator=search" \
    --data-urlencode "gsrsearch=$query" \
    --data-urlencode "gsrnamespace=6" \
    --data-urlencode "gsrlimit=$n" \
    --data-urlencode "prop=imageinfo" \
    --data-urlencode "iiprop=url|extmetadata" \
    --data-urlencode "iiurlwidth=1920" \
    --data-urlencode "format=json")" || return 0
  python3 - "$json" "$cat" <<'PY' | while IFS=$'\t' read -r url title lic; do
import json, sys
data = json.loads(sys.argv[1]); cat = sys.argv[2]
for i, p in enumerate(data.get("query", {}).get("pages", {}).values(), 1):
    info = p.get("imageinfo", [{}])[0]
    url = info.get("thumburl") or info.get("url")
    if not url:
        continue
    meta = info.get("extmetadata", {})
    lic = meta.get("LicenseShortName", {}).get("value", "CC")
    title = p.get("title", "file").replace("File:", "").replace(" ", "_")
    name = f"{cat}-{i:02d}"
    ext = ".png" if url.lower().split("?")[0].endswith(".png") else ".jpg"
    print(f"{url}\t{name}{ext}\t{lic}")
PY
    download "$url" "$WP_DIR/$cat/$title" "$lic" "https://commons.wikimedia.org/wiki/File:${title//_/ }"
  done
}

main() {
  run mkdir -p "$WP_DIR/"{cafes,cozy,kawaii}
  # cabecera de atribuciones (se reescribe la sección)
  if [[ ! -f "$ATTR" ]]; then
    {
      echo "# Atribuciones de assets"
      echo
      echo "## Colores"
      echo "- Catppuccin (MIT) — https://github.com/catppuccin/catppuccin"
      echo
      echo "## Wallpapers"
    } > "$ATTR"
  fi
  kawaii_repo
  commons_search cafes "cozy cafe interior" 4
  commons_search cafes "quiet coffee shop window seat" 2
  commons_search cozy "cozy reading nook warm light" 4
  commons_search cozy "japanese cafe interior wood" 3
  ok "Wallpapers en $WP_DIR"
  find "$WP_DIR" -type f | sed "s|$REPO_DIR/||" | sort
}

main "$@"
