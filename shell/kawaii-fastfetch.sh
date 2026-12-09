# KawaiiPastel — fastfetch al abrir una terminal (zsh/bash)
# Se carga desde un bloque marcado en .zshrc / .bashrc.
if [ -n "${KAWAI_FASTFETCH_SHOWN:-}" ]; then
  return 0 2>/dev/null || exit 0
fi
case $- in
  *i*) ;;
  *) return 0 2>/dev/null || exit 0 ;;
esac
export KAWAI_FASTFETCH_SHOWN=1
if command -v fastfetch >/dev/null 2>&1; then
  fastfetch --config "$HOME/.config/fastfetch/kawaii.jsonc"
fi
