**Idiomas / Languages / Langues:** [Español](README.md) · [English](README.en.md) · [Français](README.fr.md)

---
# KawaiiPastel — dotfiles KDE Plasma (Manjaro)

> **⚠️ BÊTA / EN DÉVELOPPEMENT**  
> Ces dotfiles **ne sont pas terminés**. Ils peuvent changer, casser des choses ou nécessiter des ajustements manuels.  
> À utiliser à vos propres risques. Faites une sauvegarde avant (l'installateur crée une sauvegarde SHA256, mais vérifiez quand même).

## Installer (cloner et c'est prêt)
```bash
git clone https://github.com/aquea-marin/dotfiles-kde-anime.git ~/Documentos/dotfiles-kde-anime
cd ~/Documentos/dotfiles-kde-anime
./install.sh
```
Prérequis de base : Arch/KDE Plasma Wayland, `git`, `bash`.  
S'il manque quelque chose, l'installateur vous le dit : `Te faltó X cosas. ¿Te las instalo? [Y/n]`

Rice anime pastel pour **KDE Plasma 6.8 sur Wayland**, avec gardes de sécurité,
sauvegarde SHA256 et désinstallation complète.

## Captures

**Résultat attendu après installation :**

![Résultat dotfiles](assets/screenshots/resultado-dotfiles.png)

**Fonds d'écran inclus (anime cozy/kawaii/cafés) :**

| Café | Cozy | Kawaii |
|---|---|---|
| ![cafe](wallpapers/cafes/cafe-couch.jpg) | ![cozy](wallpapers/cozy/cozy-night-train-cat.jpg) | ![kawaii](wallpapers/kawaii/kawaii-01.png) |

## Ce que ça inclut

- **Palette unique** (Catppuccin Mocha, MIT) → synchronise Plasma, Konsole, GTK3/4,
  xsettingsd, kitty et waybar (corrige les applis GTK désynchronisées).
- **Couleurs dynamiques selon le fond d'écran** : `matugen` extrait les couleurs du fond et
  les applique à chaud (KDE + applis + waybar + kitty).
- **Panneau esthétique** : flottant, translucide (flou), coins arrondis.
- **Mouvement KWin fluide** (sans tiling, les fenêtres ne se réorganisent pas seules) :
  kinetic scale/maximize/squash, glide (alt-tab), slide (bureaux),
  blur/contrast/slidingpopups. Profils avec `tools/gen-kwin-motion.sh`
  (`suave`, `rapido`, `cinematografico`, `instantaneo`).
- **Waybar style Hyprland** adaptée à KDE : bureaux via D-Bus de KWin
  (clic/molette), lanceur fuzzel, captures avec spectacle, multimédia, système.
- **Taskbar dans Waybar** pour récupérer les fenêtres minimisées (clic pour activer).
- **Sélecteur de barre au démarrage** (`bin/bar-select`, whiptail dans kitty) :
  waybar / panneau Plasma / **les deux ensemble**. Changement à chaud.
- **Sons synthétisés** avec ffmpeg (thème KawaiiPastel, sans licences tierces).
- **kitty optimisé** (latence, onglets powerline, transparence) avec
  changements d'onglet/fenêtre fluides et couleurs du fond.
- **Terminal avec personnalité** : `fastfetch` avec logo chaton et salutation au choix
  (`bin/greeting`) : hola rey, hola operador, hola mi programador, aléatoire ou
  la vôtre. S'affiche à l'ouverture de fish/zsh/bash et prend les couleurs du fond actuel.
- **Lanceur fuzzel** avec la même palette dynamique.
- **Collection de fonds d'écran anime** (27 fonds, 1080p–4K) :
  `cafes/` tons café/chauds (ramen, cafés, automne), `cozy/` chats et coins
  douillets, `kawaii/` pastel et chibi. Crédits dans `wallpapers/CREDITS.md`.

## Utilisation rapide

```bash
./install.sh --dry-run        # voir ce qu'il ferait
./install.sh --no-packages    # appliquer sans installer les paquets
./install.sh                  # tout appliquer (demande sudo pour les paquets)
./doctor.sh                   # vérifier l'état / bugs
./bin/bar-select              # choisir la barre maintenant
./bin/bar-select --next       # cycler waybar → panneau → les deux
./bin/set-wallpaper ~/photo.jpg # fond + couleurs adaptées
./bin/wallpaper-picker         # gestionnaire de fonds (statiques / vidéos) style niri
./bin/cycle-wallpaper         # fond suivant (les couleurs s'adaptent)
./bin/app-launcher            # recherche d'apps (fuzzel allongé)
./bin/app-launcher --kitty    # recherche avec fond anime flouté
./bin/fix-plasma              # réparer plasmashell si le panneau/fond devient noir
./bin/greeting                # choisir la salutation du terminal (menu)
./tools/gen-kwin-motion.sh rapido   # profil d'animations
./uninstall.sh                # restaurer l'état précédent (sauvegarde SHA256)
```

Au démarrage de session, `autostart` ouvre le sélecteur de barre dans kitty.

## Raccourcis clavier (minimaux)

- `Meta` = touche Windows.
- `Meta+Enter` terminal (kitty/konsole) · `Meta+E` Dolphin · `Meta+Q` fermer fenêtre
- `Meta+W` overview (récupérer les fenêtres) · `Alt+Tab` changer de fenêtre
- `Meta+1..5` aller au bureau · `Meta+Shift+1..5` déplacer la fenêtre vers un bureau
- `Meta+D` afficher le bureau · `Meta+L` verrouiller · `Meta+Shift+S` capture de région

## Structure

```
bin/       bar-select, set-wallpaper, wallpaper-picker, app-launcher, fix-plasma,
bar/       waybar: modèle, CSS, workspaces.sh (KWin D-Bus)
kitty/     kitty.conf optimisé
fastfetch/ logo chaton + modèle de config (couleurs dynamiques)
shell/     hooks fastfetch pour fish/zsh/bash
fuzzel/    config du lanceur (fallback ; l'actif est généré par matugen)
theme/     palette, schéma Plasma et Konsole, fallback
matugen/   config isolée (flag -c) + modèle de rôles
tools/     gen-colors.sh, gen-sounds.sh, gen-waybar.sh, gen-fastfetch.sh,
           gen-kwin-motion.sh, get-wallpapers.sh, apply-colors.py
lib/       common.sh (gardes, sauvegarde, logging)
backup/    sauvegardes avec manifeste SHA256 (générées à l'installation)
state/     choix de barre, position et salutation
wallpapers/ cafes (tons café), cozy (chats/coins), kawaii (pastel)
```

## Sécurité / gardes

L'installateur **n'écrit jamais** en dehors de : ce dépôt, `~/.config/<fichiers KDE
listés>`, `~/.local/share/{color-schemes,konsole,sounds}`.
Chemins protégés : `Documentos/Proyecto predeterminado`, `Proyectos/`, `code/`,
`Code*/`, `.vscode*`, `.var/`, `prog/`, `kde-rice/`, `dots-hyprland/`,
`ii-original-dots-backup/`.

Chaque exécution crée `backup/<timestamp>/` avec copie + `manifest.sha256`.
`uninstall.sh` vérifie les hashes et restaure l'état original.

## Statut (bêta)

- Testé sur Manjaro + KDE Plasma 6 (Wayland). 
- Le lockscreen QML personnalisé est resté en mode sûr pour compatibilité (fond nocturne + avatar).
- Certaines fonctions dépendent de `matugen`, `waybar`, `fuzzel`, `grim/spectacle`, etc.
- **Si le panneau Plasma ou le fond devient noir** : exécutez `./bin/fix-plasma`.
  C'est souvent un override de shell cassé dans `~/.local/share/plasma/shells/` qui
  fait planter `plasmashell`. `fix-plasma` le met de côté et redémarre Plasma.
- **Fonds d'écran vidéo** : le gestionnaire détecte si le plugin
  `plasma6-wallpapers-smart-video-wallpaper-reborn` (AUR) manque et demande
  `¿Te lo instalo ahora? [Y/n]` avant d'installer quoi que ce soit.

## Licences

MIT pour les scripts et la palette de base ; ressources tierces créditées dans
`ATTRIBUTIONS.md` (Catppuccin MIT, fonds d'écran GPL-3.0 / CC).

## Extras (au-delà des « simples dotfiles »)

- `bin/health-check` — diagnostic rapide du système + composants du rice.
- `bin/sys-profile <balanced|performance|gaming>` — change le profil d'énergie (utilise power-profiles/gamemode).
- `bin/apply-keybinds` — raccourcis clavier minimaux (Meta=touche Windows).
- `bin/quick-help` / `bin/ai-help` — aide rapide.

> Meta = touche Windows.
