#!/usr/bin/env bash
# get-wallpapers.sh — colección curada de wallpapers anime:
#   cafes/  → tonos café/cálidos, escenas tranquilas (ramen, cafés, otoño)
#   cozy/   → gatos y rincones acogedores
#   kawaii/ → pastel / chibi / neko
# Descarga, recorta a 1920x1080 y regenera wallpapers/CREDITS.md.
#
# Uso: ./tools/get-wallpapers.sh [--force]
set -Eeuo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"

WP_DIR="$REPO_DIR/wallpapers"
CREDITS="$WP_DIR/CREDITS.md"
UA="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 Chrome/126 Safari/537.36"
FORCE=0
[[ "${1:-}" == "--force" ]] && FORCE=1

note() { printf '%s\n' "$*" >> "$CREDITS"; }

resize_into() { # archivo_origen destino
  local src="$1" dest="$2"
  if have magick; then
    magick "$src" -auto-orient -background '#111111' -alpha remove -alpha off \
      -resize '1920x1080^' -gravity center -extent 1920x1080 -strip -quality 86 "$dest"
  else
    convert "$src" -auto-orient -background '#111111' -alpha remove -alpha off \
      -resize '1920x1080^' -gravity center -extent 1920x1080 -strip -quality 86 "$dest"
  fi
}

download_kawaii() { # url destino licencia fuente
  local url="$1" dest="$2" lic="$3" src="$4"
  [[ -f "$dest" && "$FORCE" != 1 ]] && { log "ya existe: $(basename "$dest")"; return 0; }
  log "descargando $(basename "$dest") ($lic)"
  if run curl -fsSL --retry 2 -A "$UA" -o "$dest.part" "$url"; then
    mv "$dest.part" "$dest"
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
  note ""
  note "## Repo kawaii (GPL-3.0)"
  note ""
  note "- \`wallpapers/kawaii/kawaii-01.png\` — $lic — $src (Kawaii)"
  note "- \`wallpapers/kawaii/kawaii-neco-01.png\` — $lic — $src (Neco)"
  note "- \`wallpapers/kawaii/kawaii-anime-01.png\` — $lic — $src (Anime)"
  download_kawaii "$base/files/Kawaii/contents/images/2560x1440.png" \
    "$WP_DIR/kawaii/kawaii-01.png" "$lic" "$src"
  download_kawaii "$base/files/Neco/contents/images/3840x2160.png" \
    "$WP_DIR/kawaii/kawaii-neco-01.png" "$lic" "$src"
  download_kawaii "$base/files/Anime/contents/images/1920x1080.png" \
    "$WP_DIR/kawaii/kawaii-anime-01.png" "$lic" "$src"
}

# ---- 2) Wallhaven (arte de sus autores) ----
# id  ext  carpeta  nombre  autor  fuente
WALLHAVEN=(
  "1jpq7g jpg cafes  cafe-ramen-friends canadianakin -"
  "21j9q6 png cafes  cafe-study-date     Bishoujo      https://www.pixiv.net/artworks/151983188"
  "4d18go jpg cafes  cafe-puppy-shop      deleted       http://tobi55555.tumblr.com/post/134206261259"
  "7jmx19 png cafes  cafe-autumn-street   Bishoujo      https://www.pixiv.net/artworks/138467162"
  "jerok5 png cafes  cafe-rain-window     Artix         https://www.pixiv.net/en/users/113227553"
  "qr5p7r jpg cafes  cafe-couch           Artix         https://www.pixiv.net/en/users/79092454"
  "vmqzxl png cafes  cafe-guitar-shop     canadianakin  -"
  "vp3y8l jpg cafes  cafe-ramen-girl      Bishoujo      https://www.pixiv.net/artworks/152047547"
  "vqex88 jpg cafes  cafe-convenience     srch          https://www.pixiv.net/artworks/105937739"
  "x83zkl jpg cafes  cafe-autumn-shop     stepbro       -"
  "yxozox png cafes  cafe-ramen-night     Owl279        https://www.pixiv.net/artworks/120378889"
  "9mygl8 png cafes  cafe-shrine          bamb          -"
  "3qg7dy png cozy   cozy-night-train-cat Artix         https://www.deviantart.com/purrplecatmusic"
  "e8r1ew png cozy   cozy-candle-cat      parhatyi      -"
  "e8rp78 jpg cozy   cozy-warm-room       Artix         https://www.pixiv.net/en/users/15131268"
  "ex7zpk png cozy   cozy-gaming-room     SuccubusJJ    https://twitter.com/duckmastah/status/1253632476402114563"
  "gp732d jpg cozy   cozy-kotatsu-cat     xomaHD        -"
  "mlry2y jpg cozy   cozy-sleeping-cats   Artix         https://www.pixiv.net/en/users/42385610"
  "qr5ld5 jpg cozy   cozy-bedroom-cat     Artix         https://www.deviantart.com/purrplecatmusic"
  "vg818l jpg cozy   cozy-cat-shop        Licevil       -"
  "xewjkv jpg cozy   cozy-cabin-night     Artix         https://www.deviantart.com/purrplecatmusic"
  "8gpd82 jpg cozy   cozy-cat-earth       Artix         https://www.deviantart.com/purrplecatmusic"
  "d82wro jpg kawaii kawaii-chibi-group   Izumi123      https://www.pixiv.net/artworks/151975865"
  "9de33x png kawaii kawaii-tea-party     SuccubusJJ    -"
)

wallhaven_wall() {
  local id="$1" ext="$2" cat="$3" name="$4" src="$6"
  local dest="$WP_DIR/$cat/$name.jpg"
  [[ -f "$dest" && "$FORCE" != 1 ]] && { log "ya existe: $name.jpg"; return 0; }
  local first2="${id:0:2}"
  local url="https://w.wallhaven.cc/full/$first2/wallhaven-$id.$ext"
  local tmp; tmp="$(mktemp --suffix=".$ext")"
  log "descargando $name.jpg (wallhaven #$id)"
  if run curl -fsSL --retry 2 -A "$UA" -o "$tmp" "$url"; then
    resize_into "$tmp" "$dest"
    rm -f "$tmp"
    ok "listo: $cat/$name.jpg"
  else
    rm -f "$tmp"
    warn "falló: $url"
  fi
}

wallhaven_all() {
  note ""
  note "## Wallhaven — anime café / cozy / kawaii"
  note ""
  note "> Arte de sus respectivos autores, recopilado de Wallhaven para uso personal."
  note "> Fan art / ilustración: los derechos pertenecen a cada artista. No comercial."
  note ""
  local row id ext cat name by src
  for row in "${WALLHAVEN[@]}"; do
    read -r id ext cat name by src <<< "$row"
    if [[ "$src" == "-" ]]; then
      note "- \`wallpapers/$cat/$name.jpg\` — Wallhaven #$id (subido por $by) — https://wallhaven.cc/w/$id"
    else
      note "- \`wallpapers/$cat/$name.jpg\` — Wallhaven #$id (subido por $by) — fuente: $src — https://wallhaven.cc/w/$id"
    fi
  done
  for row in "${WALLHAVEN[@]}"; do
    read -r id ext cat name by src <<< "$row"
    wallhaven_wall "$id" "$ext" "$cat" "$name" "$by" "$src"
  done
}

main() {
  run mkdir -p "$WP_DIR/"{cafes,cozy,kawaii}
  {
    echo "# Créditos de wallpapers"
    echo
    echo "Generado por \`tools/get-wallpapers.sh\`. No editar a mano."
    echo
    echo "- **cafes/** — tonos café/cálidos, escenas anime tranquilas (ramen, cafés, otoño)."
    echo "- **cozy/** — gatos y rincones acogedores."
    echo "- **kawaii/** — pastel, chibi y neko."
  } > "$CREDITS"
  kawaii_repo
  wallhaven_all
  ok "Wallpapers en $WP_DIR"
  printf '%s\n' "Créditos: $CREDITS"
  find "$WP_DIR" -type f \( -iname '*.jpg' -o -iname '*.png' \) | sed "s|$REPO_DIR/||" | sort
}

main "$@"
