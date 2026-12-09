# KawaiiPastel — fastfetch al abrir una terminal (fish)
if status is-interactive; and not set -q KAWAI_FASTFETCH_SHOWN
    set -gx KAWAI_FASTFETCH_SHOWN 1
    if type -q fastfetch
        fastfetch --config "$HOME/.config/fastfetch/kawaii.jsonc"
    end
end
