#!/usr/bin/env python3
"""apply-colors.py — convierte un colors.env (roles Material You) en:
  - esquema KDE (.colors)
  - esquema Konsole
  - gtk-3.0/gtk.css + gtk-4.0/gtk.css
  - tema kitty
  - colores de waybar (CSS)
Uso: apply-colors.py <colors.env> [--apply-kde]
"""
import os
import re
import subprocess
import sys

HOME = os.path.expanduser("~")

# ---------- utilidades ----------
def load_env(path):
    vals = {}
    with open(path, encoding="utf-8") as fh:
        for line in fh:
            line = line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            k, v = line.split("=", 1)
            k, v = k.strip(), v.strip().strip('"')
            if re.fullmatch(r"#[0-9a-fA-F]{6,8}", v):
                vals[k] = v[:7]
    return vals


def rgb(hexcolor):
    h = hexcolor.lstrip("#")
    return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))


def mix(a, b, t):
    ra, rb = rgb(a), rgb(b)
    return "#%02x%02x%02x" % tuple(round(x + (y - x) * t) for x, y in zip(ra, rb))


def rgba(hexcolor, alpha):
    r, g, b = rgb(hexcolor)
    return "rgba(%d, %d, %d, %.2f)" % (r, g, b, alpha)


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as fh:
        fh.write(text)


def good(vals, key, fallback="#1e1e2e"):
    return vals.get(key, fallback)


# ---------- generadores ----------
def kde_scheme(c):
    bg, surf = good(c, "BACKGROUND"), good(c, "SURFACE")
    onbg, onsurf = good(c, "ON_BACKGROUND", "#cdd6f4"), good(c, "ON_SURFACE", "#cdd6f4")
    sv, onsv = good(c, "SURFACE_VARIANT", "#45475a"), good(c, "ON_SURFACE_VARIANT", "#a6adc8")
    prim, onprim = good(c, "PRIMARY", "#b4befe"), good(c, "ON_PRIMARY", "#1e1e2e")
    sec, ter = good(c, "SECONDARY", "#89dceb"), good(c, "TERTIARY", "#94e2d5")
    err = good(c, "ERROR", "#f38ba8")
    out = good(c, "OUTLINE", "#585b70")
    inactive = mix(onbg, bg, 0.45)
    link = mix(sec, "#ffffff", 0.15)

    def block(name, bgn, bga, fg, act, extra_fg=None):
        e = extra_fg or fg
        return f"""[Colors:{name}]
BackgroundAlternate={','.join(map(str, rgb(bga)))}
BackgroundNormal={','.join(map(str, rgb(bgn)))}
DecorationFocus={','.join(map(str, rgb(prim)))}
DecorationHover={','.join(map(str, rgb(sec)))}
ForegroundActive={','.join(map(str, rgb(act)))}
ForegroundInactive={','.join(map(str, rgb(inactive)))}
ForegroundLink={','.join(map(str, rgb(link)))}
ForegroundNegative={','.join(map(str, rgb(err)))}
ForegroundNeutral={','.join(map(str, rgb(good(c, 'SECONDARY', '#f9e2af'))))}
ForegroundNormal={','.join(map(str, rgb(fg)))}
ForegroundPositive={','.join(map(str, rgb(ter)))}
ForegroundVisited={','.join(map(str, rgb(good(c, 'PRIMARY_CONTAINER', '#cba6f7'))))}
"""

    body = f"""# KawaiiPastel (dinámico, generado por matugen)
[ColorEffects:Disabled]
Color=56,56,56
ColorAmount=0
ColorEffect=0
ContrastAmount=0.65
ContrastEffect=1
IntensityAmount=0.1
IntensityEffect=2

[ColorEffects:Inactive]
ChangeSelectionColor=true
Color={','.join(map(str, rgb(out)))}
ColorAmount=0.025
ColorEffect=2
ContrastAmount=0.1
ContrastEffect=2
Enable=false
IntensityAmount=0
IntensityEffect=0

"""
    body += block("Button", surf, sv, onsurf, prim)
    body += block("Complementary", mix(bg, "#000000", 0.15), bg, onbg, prim)
    body += block("Header", bg, bg, onbg, prim)
    body += block("Selection", prim, prim, onprim, onprim)
    body += block("Tooltip", surf, surf, onsurf, prim)
    body += block("View", bg, surf, onbg, prim)
    body += block("Window", bg, mix(bg, "#000000", 0.15), onbg, prim)
    body += f"""[General]
ColorScheme=Matugen
Name=Matugen

[WM]
activeBackground={','.join(map(str, rgb(surf)))}
activeBlend={','.join(map(str, rgb(prim)))}
activeForeground={','.join(map(str, rgb(onbg)))}
inactiveBackground={','.join(map(str, rgb(bg)))}
inactiveBlend={','.join(map(str, rgb(inactive)))}
inactiveForeground={','.join(map(str, rgb(inactive)))}
"""
    write(f"{HOME}/.local/share/color-schemes/Matugen.colors", body)


def konsole_scheme(c):
    bg = good(c, "BACKGROUND")
    fg = good(c, "ON_BACKGROUND", "#cdd6f4")
    sv = good(c, "SURFACE_VARIANT", "#45475a")
    err = good(c, "ERROR", "#f38ba8")
    ter = good(c, "TERTIARY", "#94e2d5")
    sec = good(c, "SECONDARY", "#f9e2af")
    prim = good(c, "PRIMARY", "#89b4fa")
    mag = mix(good(c, "PRIMARY"), err, 0.5)
    cy = mix(ter, prim, 0.35)
    fg2 = mix(fg, bg, 0.25)
    ansi = {
        0: sv, 1: err, 2: ter, 3: sec, 4: prim, 5: mag, 6: cy, 7: fg2,
        8: good(c, "OUTLINE"), 9: err, 10: ter, 11: sec, 12: prim,
        13: mag, 14: cy, 15: fg,
    }
    out = f"""[General]
Description=KawaiiPastel
Opacity=1
Wallpaper=

[Background]
Color={','.join(map(str, rgb(bg)))}

[BackgroundFaint]
Color={','.join(map(str, rgb(mix(bg, '#000000', 0.3))))}

[BackgroundIntense]
Color={','.join(map(str, rgb(mix(bg, fg, 0.12))))}

[Foreground]
Color={','.join(map(str, rgb(fg)))}

[ForegroundFaint]
Color={','.join(map(str, rgb(mix(fg, bg, 0.35))))}

[ForegroundIntense]
Color={','.join(map(str, rgb(mix(fg, '#ffffff', 0.2))))}

"""
    for i, col in ansi.items():
        out += f"[Color{i}]\nColor={','.join(map(str, rgb(col)))}\n\n"
    write(f"{HOME}/.local/share/konsole/KawaiiPastel.colors", out)


def gtk_css(c):
    bg = good(c, "BACKGROUND")
    surf = good(c, "SURFACE")
    sv = good(c, "SURFACE_VARIANT")
    onbg = good(c, "ON_BACKGROUND", "#cdd6f4")
    onsurf = good(c, "ON_SURFACE", "#cdd6f4")
    onsv = good(c, "ON_SURFACE_VARIANT", "#a6adc8")
    prim = good(c, "PRIMARY", "#b4befe")
    onprim = good(c, "ON_PRIMARY", "#1e1e2e")
    err = good(c, "ERROR", "#f38ba8")
    css = f"""/* KawaiiPastel (generado) */
@define-color accent_color {prim};
@define-color accent_bg_color {prim};
@define-color accent_fg_color {onprim};
@define-color window_bg_color {bg};
@define-color window_fg_color {onbg};
@define-color view_bg_color {bg};
@define-color view_fg_color {onbg};
@define-color headerbar_bg_color {bg};
@define-color headerbar_fg_color {onbg};
@define-color headerbar_border_color {sv};
@define-color headerbar_backdrop_color {mix(bg, '#000000', 0.2)};
@define-color headerbar_shade_color {rgba(sv, 0.5)};
@define-color card_bg_color {surf};
@define-color card_fg_color {onsurf};
@define-color card_shade_color {rgba(sv, 0.5)};
@define-color popover_bg_color {surf};
@define-color popover_fg_color {onsurf};
@define-color dialog_bg_color {surf};
@define-color dialog_fg_color {onsurf};
@define-color sidebar_bg_color {bg};
@define-color sidebar_fg_color {onbg};
@define-color sidebar_backdrop_color {bg};
@define-color sidebar_shade_color {rgba(sv, 0.5)};
@define-color shade_color {rgba(sv, 0.5)};
@define-color scrollbar_outline_color {rgba(sv, 0.5)};
@define-color error_color {err};
@define-color warning_color {good(c, 'SECONDARY', '#f9e2af')};
@define-color success_color {good(c, 'TERTIARY', '#a6e3a1')};
@define-color borders {onsv};
"""
    for d in ("gtk-3.0", "gtk-4.0"):
        write(f"{HOME}/.config/{d}/gtk.css", css)


def kitty_theme(c):
    bg = good(c, "BACKGROUND")
    fg = good(c, "ON_BACKGROUND", "#cdd6f4")
    sv = good(c, "SURFACE_VARIANT", "#45475a")
    out = good(c, "OUTLINE", "#585b70")
    err = good(c, "ERROR", "#f38ba8")
    ter = good(c, "TERTIARY", "#94e2d5")
    sec = good(c, "SECONDARY", "#f9e2af")
    prim = good(c, "PRIMARY", "#89b4fa")
    mag = mix(good(c, "PRIMARY"), err, 0.5)
    cy = mix(ter, prim, 0.35)
    text = f"""# KawaiiPastel (generado por matugen) — no editar
background {bg}
foreground {fg}
selection_background {prim}
selection_foreground {good(c, 'ON_PRIMARY', '#1e1e2e')}
cursor {prim}
cursor_text_color {good(c, 'ON_PRIMARY', '#1e1e2e')}
url_color {ter}
active_border_color {prim}
inactive_border_color {sv}
active_tab_background {prim}
active_tab_foreground {good(c, 'ON_PRIMARY', '#1e1e2e')}
inactive_tab_background {sv}
inactive_tab_foreground {good(c, 'ON_SURFACE_VARIANT', '#a6adc8')}
color0 {sv}
color8 {out}
color1 {err}
color9 {err}
color2 {ter}
color10 {ter}
color3 {sec}
color11 {sec}
color4 {prim}
color12 {prim}
color5 {mag}
color13 {mag}
color6 {cy}
color14 {cy}
color7 {mix(fg, bg, 0.2)}
color15 {fg}
"""
    write(f"{HOME}/.config/kitty/kawaii-theme.conf", text)


def waybar_colors(c):
    bg = good(c, "BACKGROUND")
    surf = good(c, "SURFACE")
    text = good(c, "ON_BACKGROUND", "#cdd6f4")
    prim = good(c, "PRIMARY", "#b4befe")
    sec = good(c, "SECONDARY", "#89dceb")
    ter = good(c, "TERTIARY", "#94e2d5")
    err = good(c, "ERROR", "#f38ba8")
    pc = good(c, "ON_PRIMARY_CONTAINER", "#f5c2e7")
    css = f"""/* KawaiiPastel (generado por matugen) — no editar */
@define-color bg_alpha {rgba(bg, 0.85)};
@define-color surface_alpha {rgba(surf, 0.75)};
@define-color text_soft {text};
@define-color aqua {ter};
@define-color sky {sec};
@define-color lavender {prim};
@define-color peach {sec};
@define-color pink {pc};
@define-color green {ter};
@define-color red {err};
"""
    write(f"{HOME}/.config/waybar/colors.css", css)


def fuzzel_colors(c):
    bg = good(c, "BACKGROUND")
    surf = good(c, "SURFACE")
    sv = good(c, "SURFACE_VARIANT", "#45475a")
    text = good(c, "ON_BACKGROUND", "#cdd6f4")
    sub = good(c, "ON_SURFACE_VARIANT", "#a6adc8")
    prim = good(c, "PRIMARY", "#b4befe")
    pc = good(c, "ON_PRIMARY_CONTAINER", "#f5c2e7")
    onprim = good(c, "ON_PRIMARY", "#1e1e2e")
    # fuzzel wants rrggbbaa without #
    def hx(h): return h.lstrip('#').lower()
    ini = f"""# KawaiiPastel — fuzzel (generado por matugen) — no editar
[main]
font=JetBrainsMono Nerd Font:size=13
prompt=  
placeholder=Buscar apps...
icon-theme=Papirus-Dark
icons-enabled=yes
fields=name,generic,comment,categories,filename,keywords
terminal=kitty -e
lines=12
width=72
horizontal-pad=28
vertical-pad=18
inner-pad=10
image-size-ratio=0.5
line-height=24
letter-spacing=0
layer=overlay
exit-on-keyboard-focus-loss=yes
match-mode=fzf
show-actions=yes
anchor=center

[colors]
background={hx(bg)}d9
text={hx(text)}ff
prompt={hx(prim)}ff
placeholder={hx(sub)}cc
input={hx(text)}ff
match={hx(pc)}ff
selection={hx(prim)}33
selection-text={hx(text)}ff
selection-match={hx(prim)}ff
counter={hx(sub)}cc
border={hx(prim)}99

[border]
width=2
radius=18
"""
    write(f"{HOME}/.config/fuzzel/fuzzel.ini", ini)


def main():
    if len(sys.argv) < 2:
        sys.exit("uso: apply-colors.py <colors.env> [--apply-kde]")
    colors = load_env(sys.argv[1])
    if not colors:
        sys.exit(f"colors.env vacío o inválido: {sys.argv[1]}")
    kde_scheme(colors)
    konsole_scheme(colors)
    gtk_css(colors)
    kitty_theme(colors)
    waybar_colors(colors)
    fuzzel_colors(colors)
    print(f"OK: {len(colors)} roles aplicados")
    if "--apply-kde" in sys.argv[2:] and subprocess.run(
            ["which", "plasma-apply-colorscheme"], capture_output=True).returncode == 0:
        subprocess.run(["plasma-apply-colorscheme", "Matugen"], check=False)


if __name__ == "__main__":
    main()
