# m3e-gnome-extensions

[![CI](https://github.com/maximeallanic/m3e-gnome-extensions/actions/workflows/ci.yml/badge.svg)](https://github.com/maximeallanic/m3e-gnome-extensions/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![GNOME 51](https://img.shields.io/badge/GNOME-51-4a86cf.svg)](#compatibility)

English | [Francais](README.fr.md)

Three GNOME Shell extensions that make the Shell move like Android: spring-driven Material 3 Expressive (M3E)
animations, M3E switches, sliders and menus, and an Android-style status bar. They run on a stock GNOME Shell 51.

<p align="center">
  <img src="docs/media/hero.png" width="880" alt="GNOME Shell 51 with the m3e-gnome theme and the three extensions: Android-style status bar and quick settings panel">
</p>

<p align="center">
  <a href="docs/media/motion.mp4"><img src="docs/media/motion.webp" width="720" alt="Short recording of the motion: overview and app grid, a window opening and closing, a quick settings tile morph, a popup menu switch, a notification banner and Alt+Tab"></a>
  <br><sub>The motion, in a few seconds. Spring physics from the Material 3 Expressive motion tokens.</sub>
</p>

They are the companions of the [m3e-gnome](https://github.com/maximeallanic/m3e-gnome) theme: the theme styles the
Shell and GTK, these extensions make it move and draw what CSS cannot.

## Why

GNOME's own animations are fixed-duration easings. Material 3 Expressive uses springs: an animation that is
interrupted keeps its velocity and settles, instead of restarting from its end state. These extensions move the Shell
onto that model, and add the few Android details that a stylesheet cannot do.

| Extension | UUID | What it does |
|---|---|---|
| **M3E Motion** | `m3e-motion@maximeallanic.github.io` | Replaces the Shell's animations with M3E choreographies driven by physical springs: container transform for app launch, minimise and restore, shared-axis transitions for workspaces and the app grid, fade for dialogs, overview, OSD, banners, quick-settings shade. Also provides the M3E switch, slider, popup menus, quick-settings tile morph, and matched search terms highlighted by colour instead of bold. |
| **M3E for Extensions** | `m3e-extensions@maximeallanic.github.io` | Loads the theme's stylesheet for third-party extensions (reloaded when the palette changes) and moves the [Dash to Dock](https://extensions.gnome.org/extension/307/dash-to-dock/) slide and tooltips on M3E springs. Dash to Dock is optional. |
| **Status Bar** | `status-bar@maximeallanic.github.io` | Android-style status area: every status icon takes the width of its ink instead of a square frame, the volume indicator only shows when muted, and the battery is a pill with the percentage inside (lightning bolt on mains power). |

## Install

One line, no root. It downloads the release pinned in the script, checks its SHA-256 and installs the three extensions
for the current user:

```sh
curl -fsSL https://raw.githubusercontent.com/maximeallanic/m3e-gnome-extensions/main/install.sh | bash
```

Log out and in again (a Wayland Shell only discovers new extensions at login), then enable them:

```sh
gnome-extensions enable m3e-motion@maximeallanic.github.io
gnome-extensions enable m3e-extensions@maximeallanic.github.io
gnome-extensions enable status-bar@maximeallanic.github.io
```

Pass `--enable` to the installer to try enabling at once (`... | bash -s -- --enable`), or a name to install one
extension (`... | bash -s -- status-bar`).

**One extension from its zip.** Each [release](https://github.com/maximeallanic/m3e-gnome-extensions/releases) has one
zip per extension:

```sh
gnome-extensions install --force status-bar@maximeallanic.github.io.shell-extension.zip
```

**From a clone:** `git clone https://github.com/maximeallanic/m3e-gnome-extensions && cd m3e-gnome-extensions && ./install.sh --enable`.

**Debian/Ubuntu package:** the release also has `gnome-shell-extension-m3e_<version>_all.deb`
(`sudo apt install ./gnome-shell-extension-m3e_<version>_all.deb`; nothing is enabled for you). It was checked by
unpacking, not installed with `dpkg` on a live system.

Check any download with `sha256sum -c SHA256SUMS` (and `gh attestation verify <file> --repo maximeallanic/m3e-gnome-extensions`).

### With the theme

The extensions work alone (the motion runs) but are meant to be used with the
[m3e-gnome](https://github.com/maximeallanic/m3e-gnome) theme, whose installer can install them too. Without it the
styling hooks below stay empty and `m3e-extensions` logs one warning that its stylesheet is missing.

## Uninstall

```sh
gnome-extensions disable m3e-motion@maximeallanic.github.io      # and the two others: the Shell is restored at once
scripts/install.sh --uninstall                                    # from a clone; or delete the three folders
```

The folders are `~/.local/share/gnome-shell/extensions/<uuid>`. Every extension undoes everything it patched in
`disable()`.

## Compatibility

| | Status |
|---|---|
| GNOME Shell 51 (stock, no patched package) | The three extensions load and stay active in a headless stock Shell 51.0 (Debian testing container, see [Development](#development-and-tests)). Not verified here: the animations themselves on 51. The nested-shell bench (`tests/bench`) was not re-run on 51: it needs a GPU, because software rendering turns the Shell's animations off. The author runs a larger private version of this code on his own GNOME 51 desktop |
| GNOME Shell 50 and older | Use release 0.1.0 (Shell 50). 0.2.0 declares Shell 51 only: `Shell.GLSLEffect` was removed in 51 and the rounded-corner effect now uses `Clutter.ShaderEffect` |
| Debian, Ubuntu, Fedora, Arch | The distribution does not matter as long as the Shell is 51 (check with `gnome-shell --version`); only Debian testing was run |
| Wayland | Headless Wayland Shell. X11: untested |
| Real displays, fractional scales, long sessions | Not verified for this release |

### Needs a patched package

A few behaviours of the full desktop depend on patches to GNOME Shell, Mutter or GTK that are not upstream. They are
**not** required here: these three extensions run on stock packages. The patched sources, as branches `m3e/<version>`,
are at [maximeallanic/gnome-shell](https://github.com/maximeallanic/gnome-shell),
[maximeallanic/mutter](https://github.com/maximeallanic/mutter) and
[maximeallanic/gtk](https://github.com/maximeallanic/gtk).

### Styled by the theme, driven by code not published yet

The author's desktop has more extension code than these three extensions: lock-screen and login transitions, the
folder and screenshot choreographies, the top bar background layer, the overview and Activities states, privacy and
input-source chips in the status bar, and haptics. The m3e-gnome stylesheet already styles their classes (for example
`m3e-on-overview`, `m3e-panel-background`, `m3e-folder-*`); the rules are inert until the code that sets the classes
is published. Part of it depends on the patched packages above. It is not ported yet.

## What the theme must provide

The extensions read these hooks from the Shell stylesheet and files from the user's configuration; the m3e-gnome
theme templates produce them.

**M3E Motion**
- Pseudo-classes `:m3e-first` and `:m3e-last` are set on message actors of the notification list (a lone message has
  both), so the sheet can round the outer corners of the list.
- Slider hooks read from the Shell's `BarLevel`: `-barlevel-height`, `-barlevel-background-color`,
  `-barlevel-active-background-color`, `-barlevel-overdrive-color`, `-barlevel-overdrive-separator-width`, and
  `-slider-handle-radius` on the slider.
- The switch handle (`.handle`, `:checked`) keeps its Shell structure; sizes are written inline by the extension.
- Container transforms read the top-left `border-radius` of the theme node of app icons, folder icons and the folder
  dialog to start and end the corner morph.
- Quick-settings tiles: radius, background and foreground colours come from the stylesheet; the extension animates
  them with inline styles.

**M3E for Extensions**
- The file `$XDG_CONFIG_HOME/m3e-gnome/m3e-extensions.css` (default `~/.config/m3e-gnome/m3e-extensions.css`),
  rendered by the theme's sync step. It is loaded as an extension stylesheet and reloaded when the file changes. If
  it is missing, a warning is logged once and nothing else happens.

**Status Bar**
- On `#panel .status-bar-battery`: `-status-bar-height` (pill height) and `-status-bar-low` (colour at 20 % or less).
  The charging colours (`-status-bar-charging`, `-status-bar-charging-text`) are in the extension's own stylesheet.
- The icon theme must write `data-ink-width="<fraction>"` on the root `<svg>` of status icons (the share of the frame
  covered by ink); the m3e-gnome Material-Symbols icon theme does. Icons without it keep their square frame.

## How it works

Each extension patches Shell objects when enabled and restores them in `disable()`. The motion runs on one small
toolkit (`shared/m3e/`): damped springs solved analytically from the Material token values, a track per animated
property, and transition patterns (container transform, shared axis, fade). The toolkit is embedded as `m3e/` into
the two extensions that use it at build time. Rounded corners during a container transform are a `Clutter.ShaderEffect`
that clips the actor's off-screen texture. The extensions honour `org.gnome.desktop.interface enable-animations`.

## Troubleshooting

- **Extension not listed after install**: log out and in again (the Shell cannot be restarted in place on Wayland).
- **Extension shows "Error"**: `journalctl --user -b -o cat /usr/bin/gnome-shell | grep -E "m3e|status-bar"`;
  messages are prefixed with the extension name. A module that fails to enable is logged and undone; the others run.
- **Nothing is styled / colours look like stock GNOME**: install the m3e-gnome theme; check that
  `~/.config/m3e-gnome/m3e-extensions.css` exists.
- **Icons in the top bar keep square spacing**: the active icon theme does not provide `data-ink-width`.
- **Animations do nothing**: the extensions honour GNOME's `enable-animations` setting; when it is off, nothing moves.
- **Another animation extension is active**: extensions that replace the same Shell methods conflict; enable one at a time.

## Development and tests

```sh
npm ci                  # ESLint (dev only; the extensions need no Node)
tests/run.sh            # headless: unit tests, static checks, install test, eslint, shellcheck
scripts/build.sh        # embed shared/m3e into the extensions (done by install.sh and pack.sh)
python3 tools/generate.py --check   # generated tokens are current
```

`tests/run.sh` passes on Debian testing (gjs 1.90, Shell 51). `tests/bench/` is a nested-shell bench (headless Shell
with a virtual monitor, private runtime dir and bus); it is not part of `tests/run.sh`, see `tests/bench/NOTES.md`.

Layout: `extensions/<uuid>/` (one directory per extension), `shared/m3e/` (the motion toolkit), `shared/data/` (vendored
token data with provenance), `tools/` (token generator), `scripts/`, `tests/`. See [CONTRIBUTING.md](CONTRIBUTING.md)
and [CHANGELOG.md](CHANGELOG.md). Releases: `scripts/release.sh VERSION`, then `scripts/release.sh --pin VERSION` once
the release is published (it writes the pin the one-line install checks).

## Credits and license

MIT for this repository's code (see [LICENSE](LICENSE)). Material 3 token values, spring maths and animation
parameters are derived from Apache-2.0 projects (AndroidX, Material Components for Android, AOSP): see
[NOTICE.md](NOTICE.md) and `shared/data/PROVENANCE.md`. GNOME Shell extensions must be GPL-compatible for
extensions.gnome.org; MIT is. The theme these extensions accompany is
[m3e-gnome](https://github.com/maximeallanic/m3e-gnome).
