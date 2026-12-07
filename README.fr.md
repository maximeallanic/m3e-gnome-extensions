# m3e-gnome-extensions

[![CI](https://github.com/maximeallanic/m3e-gnome-extensions/actions/workflows/ci.yml/badge.svg)](https://github.com/maximeallanic/m3e-gnome-extensions/actions/workflows/ci.yml)
[![Licence : MIT](https://img.shields.io/badge/licence-MIT-blue.svg)](LICENSE)
[![GNOME 51](https://img.shields.io/badge/GNOME-51-4a86cf.svg)](#compatibilite)

[English](README.md) | Francais

Trois extensions GNOME Shell qui font bouger le Shell comme Android : animations Material 3 Expressive (M3E) pilotées
par des ressorts, interrupteurs, curseurs et menus M3E, et une barre d'état façon Android. Elles tournent sur un
GNOME Shell 51 d'origine.

<p align="center">
  <img src="docs/media/hero.png" width="880" alt="GNOME Shell 51 avec le thème m3e-gnome et les trois extensions : barre d'état façon Android et panneau de réglages rapides">
</p>

<p align="center">
  <a href="docs/media/motion.mp4"><img src="docs/media/motion.webp" width="720" alt="Courte vidéo du mouvement : vue d'ensemble et grille d'applications, ouverture et fermeture d'une fenêtre, tuile des réglages rapides qui se déforme, interrupteur d'un menu, bannière de notification et Alt+Tab"></a>
  <br><sub>Le mouvement, en quelques secondes. Physique de ressort tirée des jetons de mouvement Material 3 Expressive.</sub>
</p>

Ce sont les compagnons du thème [m3e-gnome](https://github.com/maximeallanic/m3e-gnome) : le thème habille le Shell et
GTK, ces extensions le font bouger et dessinent ce que le CSS ne sait pas faire.

## Pourquoi

Les animations de GNOME sont des courbes à durée fixe. Material 3 Expressive utilise des ressorts : une animation
interrompue garde sa vitesse et se stabilise, au lieu de repartir de son état final. Ces extensions amènent le Shell
sur ce modèle et ajoutent les quelques détails Android qu'une feuille de style ne peut pas faire.

| Extension | UUID | Ce qu'elle fait |
|---|---|---|
| **M3E Motion** | `m3e-motion@maximeallanic.github.io` | Remplace les animations du Shell par des chorégraphies M3E à ressorts : transformation de conteneur au lancement, à la réduction et à la restauration des applications, axe partagé pour les espaces de travail et la grille d'applications, fondu pour les dialogues, la vue d'ensemble, l'OSD, les bannières et le volet des réglages rapides. Fournit aussi l'interrupteur, le curseur, les menus et la déformation des tuiles M3E, et met en valeur par la couleur les termes trouvés par la recherche, au lieu du gras. |
| **M3E for Extensions** | `m3e-extensions@maximeallanic.github.io` | Charge la feuille de style du thème pour les extensions tierces (rechargée quand la palette change) et fait glisser le [Dash to Dock](https://extensions.gnome.org/extension/307/dash-to-dock/) et ses infobulles sur des ressorts M3E. Dash to Dock est facultatif. |
| **Status Bar** | `status-bar@maximeallanic.github.io` | Zone d'état façon Android : chaque icône prend la largeur de son encre au lieu d'un cadre carré, le volume n'apparaît que coupé, et la batterie est une pilule avec le pourcentage dedans (éclair sur secteur). |

## Installation

Une ligne, sans root. Elle télécharge la version épinglée dans le script, vérifie son SHA-256 et installe les trois
extensions pour l'utilisateur courant :

```sh
curl -fsSL https://raw.githubusercontent.com/maximeallanic/m3e-gnome-extensions/main/install.sh | bash
```

Fermez la session puis rouvrez-la (un Shell Wayland ne découvre les nouvelles extensions qu'à la connexion), puis
activez-les :

```sh
gnome-extensions enable m3e-motion@maximeallanic.github.io
gnome-extensions enable m3e-extensions@maximeallanic.github.io
gnome-extensions enable status-bar@maximeallanic.github.io
```

`--enable` tente l'activation tout de suite (`... | bash -s -- --enable`) ; un nom n'installe qu'une extension
(`... | bash -s -- status-bar`).

**Une extension depuis son zip.** Chaque [version](https://github.com/maximeallanic/m3e-gnome-extensions/releases) a un
zip par extension :

```sh
gnome-extensions install --force status-bar@maximeallanic.github.io.shell-extension.zip
```

**Depuis un clone :** `git clone https://github.com/maximeallanic/m3e-gnome-extensions && cd m3e-gnome-extensions && ./install.sh --enable`.

**Paquet Debian/Ubuntu :** la version fournit aussi `gnome-shell-extension-m3e_<version>_all.deb`
(`sudo apt install ./gnome-shell-extension-m3e_<version>_all.deb` ; rien n'est activé pour vous). Il a été vérifié en
le déballant, pas installé avec `dpkg` sur un système réel.

Vérifiez un téléchargement avec `sha256sum -c SHA256SUMS` (et `gh attestation verify <fichier> --repo maximeallanic/m3e-gnome-extensions`).

### Avec le thème

Les extensions fonctionnent seules (le mouvement tourne) mais sont faites pour le thème
[m3e-gnome](https://github.com/maximeallanic/m3e-gnome), dont l'installeur sait aussi les installer. Sans lui, les
crochets de style ci-dessous restent vides et `m3e-extensions` consigne un avertissement : sa feuille de style manque.

## Désinstallation

```sh
gnome-extensions disable m3e-motion@maximeallanic.github.io      # et les deux autres : le Shell est restauré aussitôt
scripts/install.sh --uninstall                                    # depuis un clone ; ou supprimez les trois dossiers
```

Les dossiers sont `~/.local/share/gnome-shell/extensions/<uuid>`. Chaque extension défait tout ce qu'elle a modifié
dans `disable()`.

## Compatibilité

| | État |
|---|---|
| GNOME Shell 51 (d'origine, aucun paquet modifié) | Les trois extensions se chargent et restent actives dans un Shell 51.0 d'origine sans écran (conteneur Debian testing, voir [Développement](#developpement-et-tests)). Non vérifié ici : les animations elles-mêmes en 51. Le banc à Shell imbriqué (`tests/bench`) n'a pas été rejoué en 51 : il demande un GPU, car le rendu logiciel coupe les animations du Shell. L'auteur utilise une version privée plus large de ce code sur son bureau GNOME 51 |
| GNOME Shell 50 et avant | Utilisez la version 0.1.0 (Shell 50). La 0.2.0 ne déclare que le Shell 51 : `Shell.GLSLEffect` a disparu en 51 et l'effet de coins arrondis utilise `Clutter.ShaderEffect` |
| Debian, Ubuntu, Fedora, Arch | La distribution importe peu tant que le Shell est en 51 (`gnome-shell --version`) ; seule Debian testing a été essayée |
| Wayland | Shell Wayland sans écran. X11 : non testé |
| Vrais écrans, échelles fractionnaires, longues sessions | Non vérifié pour cette version |

### Demande un paquet modifié

Quelques comportements du bureau complet dépendent de correctifs de GNOME Shell, Mutter ou GTK qui ne sont pas en
amont. Ils ne sont **pas** nécessaires ici : ces trois extensions tournent sur les paquets d'origine. Les sources
modifiées, en branches `m3e/<version>`, sont sur [maximeallanic/gnome-shell](https://github.com/maximeallanic/gnome-shell),
[maximeallanic/mutter](https://github.com/maximeallanic/mutter) et [maximeallanic/gtk](https://github.com/maximeallanic/gtk).

### Habillé par le thème, piloté par du code pas encore publié

Le bureau de l'auteur a plus de code d'extension que ces trois extensions : transitions de l'écran de verrouillage et
de connexion, chorégraphies des dossiers et de la capture d'écran, calque de fond de la barre du haut, états de la vue
d'ensemble et des Activités, pastilles de confidentialité et de méthode de saisie dans la barre d'état, retour haptique.
La feuille de style m3e-gnome habille déjà leurs classes (par exemple `m3e-on-overview`, `m3e-panel-background`,
`m3e-folder-*`) ; les règles restent sans effet tant que le code qui pose les classes n'est pas publié. Une partie
dépend des paquets modifiés ci-dessus. Pas encore porté.

## Ce que le thème doit fournir

Les extensions lisent ces crochets dans la feuille de style du Shell et des fichiers de la configuration de
l'utilisateur ; les modèles du thème m3e-gnome les produisent.

**M3E Motion**
- Les pseudo-classes `:m3e-first` et `:m3e-last` sont posées sur les messages de la liste de notifications (un message
  seul a les deux), pour que la feuille arrondisse les coins extérieurs de la liste.
- Crochets de curseur lus sur le `BarLevel` du Shell : `-barlevel-height`, `-barlevel-background-color`,
  `-barlevel-active-background-color`, `-barlevel-overdrive-color`, `-barlevel-overdrive-separator-width`, et
  `-slider-handle-radius` sur le curseur.
- La poignée de l'interrupteur (`.handle`, `:checked`) garde sa structure du Shell ; les tailles sont écrites en ligne par l'extension.
- Les transformations de conteneur lisent le `border-radius` en haut à gauche du nœud de thème des icônes d'application,
  des icônes de dossier et du dialogue de dossier pour commencer et finir la déformation des coins.
- Tuiles des réglages rapides : rayon, couleurs de fond et de texte viennent de la feuille ; l'extension les anime en ligne.

**M3E for Extensions**
- Le fichier `$XDG_CONFIG_HOME/m3e-gnome/m3e-extensions.css` (par défaut `~/.config/m3e-gnome/m3e-extensions.css`),
  produit par l'étape de synchronisation du thème. Il est chargé comme feuille d'extension et rechargé quand il change.
  S'il manque, un avertissement est consigné une fois et rien d'autre ne se passe.

**Status Bar**
- Sur `#panel .status-bar-battery` : `-status-bar-height` (hauteur de la pilule) et `-status-bar-low` (couleur à 20 % ou moins).
  Les couleurs de charge (`-status-bar-charging`, `-status-bar-charging-text`) sont dans la feuille de l'extension.
- Le thème d'icônes doit écrire `data-ink-width="<fraction>"` sur le `<svg>` racine des icônes d'état (la part du cadre
  couverte d'encre) ; le thème d'icônes Material-Symbols de m3e-gnome le fait. Sans cela, l'icône garde son cadre carré.

## Fonctionnement

Chaque extension modifie des objets du Shell à l'activation et les restaure dans `disable()`. Le mouvement repose sur
une petite boîte à outils (`shared/m3e/`) : ressorts amortis résolus analytiquement à partir des valeurs des jetons
Material, une piste par propriété animée, et des motifs de transition (transformation de conteneur, axe partagé,
fondu). Elle est embarquée sous `m3e/` dans les deux extensions qui l'utilisent, à la construction. Les coins arrondis
pendant une transformation de conteneur sont un `Clutter.ShaderEffect` qui découpe la texture hors écran de l'acteur.
Les extensions respectent `org.gnome.desktop.interface enable-animations`.

## Dépannage

- **Extension absente après l'installation** : fermez et rouvrez la session (le Shell ne se relance pas en place sous Wayland).
- **Extension en « Error »** : `journalctl --user -b -o cat /usr/bin/gnome-shell | grep -E "m3e|status-bar"` ;
  les messages portent le nom de l'extension. Un module qui échoue à s'activer est consigné et défait ; les autres tournent.
- **Rien n'est habillé / couleurs de GNOME d'origine** : installez le thème m3e-gnome ; vérifiez que
  `~/.config/m3e-gnome/m3e-extensions.css` existe.
- **Les icônes de la barre gardent leur espacement carré** : le thème d'icônes actif ne fournit pas `data-ink-width`.
- **Les animations ne font rien** : les extensions respectent le réglage `enable-animations` de GNOME ; coupé, rien ne bouge.
- **Une autre extension d'animation est active** : deux extensions qui remplacent les mêmes méthodes du Shell se gênent ; n'en activez qu'une.

## Développement et tests

```sh
npm ci                  # ESLint (développement seulement ; les extensions n'ont pas besoin de Node)
tests/run.sh            # sans écran : tests unitaires, contrôles statiques, test d'installation, eslint, shellcheck
scripts/build.sh        # embarque shared/m3e dans les extensions (fait par install.sh et pack.sh)
python3 tools/generate.py --check   # les jetons générés sont à jour
```

`tests/run.sh` réussit sur Debian testing (gjs 1.90, Shell 51). `tests/bench/` est un banc à Shell imbriqué (Shell sans
écran, répertoire d'exécution et bus privés) ; il ne fait pas partie de `tests/run.sh`, voir `tests/bench/NOTES.md`.

Organisation : `extensions/<uuid>/` (un dossier par extension), `shared/m3e/` (la boîte à outils de mouvement),
`shared/data/` (données de jetons reprises, avec leur provenance), `tools/` (générateur de jetons), `scripts/`,
`tests/`. Voir [CONTRIBUTING.md](CONTRIBUTING.md) et [CHANGELOG.md](CHANGELOG.md). Publication : `scripts/release.sh VERSION`,
puis `scripts/release.sh --pin VERSION` une fois la version publiée (il écrit l'épingle que vérifie l'installation en une ligne).

## Crédits et licence

MIT pour le code de ce dépôt (voir [LICENSE](LICENSE)). Les valeurs de jetons Material 3, les mathématiques des
ressorts et les paramètres d'animation dérivent de projets Apache-2.0 (AndroidX, Material Components for Android,
AOSP) : voir [NOTICE.md](NOTICE.md) et `shared/data/PROVENANCE.md`. Une extension GNOME Shell doit être compatible GPL
pour extensions.gnome.org ; la MIT l'est. Le thème que ces extensions accompagnent est
[m3e-gnome](https://github.com/maximeallanic/m3e-gnome).
