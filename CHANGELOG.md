# Changelog

All notable changes to this project are documented in this file. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.2.0] - 2026-12-07

Runs on a stock GNOME Shell 51 (no patched Shell, Mutter or GTK). Pre-release.

### Changed

- **GNOME Shell 51 only.** Every `metadata.json` declares `"shell-version": ["51"]`; 0.1.0 stays the release for Shell 50.
- The rounded-corner effect (`shared/m3e/corners.js`) is a `Clutter.ShaderEffect`: GNOME Shell 51 removed
  `Shell.GLSLEffect`, so on 51 the module failed to load and every window animation that clips its corners with it.
  The effect skips frames of an actor that has nothing to paint, and sets a uniform only when it changed.
- GType names of the status-bar battery, its ink-width layout and the extension driver effect are set explicitly, which
  also fixes ESLint 10's `no-shadow` failures on the class expressions (the error that failed the Dependabot update).
- Development dependencies: ESLint 10.

### Added

- Hero image, a motion film and a social preview image in `docs/media`, captured on a stock Shell 51.
- Default height and low colour of the status-bar battery pill in the extension's own stylesheet; on a Shell without the
  m3e-gnome theme the pill had a height of zero.
- One-line install: `install.sh` downloads the release tarball pinned in the script (`RELEASE_VERSION`,
  `RELEASE_SHA256`, written by `scripts/release.sh --pin VERSION` after the release is published), checks its SHA-256 and
  runs `scripts/install.sh`. `scripts/release.sh --lint` (also run by CI) checks the pin.
- `README.fr.md`, a compatibility section that says what runs on stock packages and what the theme styles without
  extension code yet.

### Fixed

- Overview search: the matched terms of list results were drawn in bold, because the Shell wraps them in `<b>`
  markup, which wins over the stylesheet's `font-weight: normal`. `m3e-motion` (new `components/search.js`) now
  highlights them at normal weight in the colour of the result title.
- Status bar battery: the charging bolt follows the mains supply (UPower `OnBattery`), as Android does, instead of
  the battery state. With charge thresholds (e.g. 75-80 %) a resting battery alternates between "Not charging" and
  "Discharging", which made the bolt blink.

- Animations no longer stutter: a track writing a property Clutter does not see (virtual properties, effect
  uniforms) left frames with nothing to paint, and Mutter re-dispatched them without waiting for vblank (up to
  20,000 empty frames per second, real paints starved). Each track now damages its actor on every frame.

## [0.1.0] - 2026-10-06

First public release (pre-release: run for real on the author's Debian machine with GNOME Shell 50.5, and in
nested headless shells).

### Added

- First public release of the three extensions, extracted from a private desktop setup:
  `m3e-motion`, `m3e-extensions` and `status-bar`.
- Shared motion toolkit (`shared/m3e`), embedded into the extensions that use it by `scripts/build.sh`.
- `scripts/install.sh` (user-level install, `--enable`, `--uninstall`) and `scripts/pack.sh`
  (zip files for extensions.gnome.org).
- Unit tests, static checks, a nested-shell test bench and CI.
- Release packaging: `scripts/build-deb.sh` (the `gnome-shell-extension-m3e` Debian package, system-wide install
  under `/usr/share/gnome-shell/extensions`, nothing enabled for you), a tag-triggered release workflow
  (tests, `.deb`, extensions.gnome.org zips, source tarball, `SHA256SUMS`, build provenance attestation),
  `scripts/release.sh` and `scripts/release-notes.sh`.

### Known limitations

- Validated on GNOME Shell 50.5 only (`shell-version` is `["50"]`).
- The `.deb` was verified by unpacking it and comparing it with the user-level install, not by installing it with
  `dpkg` on a live system.

[Unreleased]: https://github.com/maximeallanic/m3e-gnome-extensions/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/maximeallanic/m3e-gnome-extensions/releases/tag/v0.1.0
