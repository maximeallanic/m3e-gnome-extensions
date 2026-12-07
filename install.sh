#!/usr/bin/env bash
# m3e-gnome-extensions installer: M3E Motion, M3E for Extensions and Status Bar for GNOME Shell 51.
# Run it as yourself: nothing needs root.
#
#   curl -fsSL https://raw.githubusercontent.com/maximeallanic/m3e-gnome-extensions/main/install.sh | bash
#   ./install.sh [options]              (from a clone or an extracted release)
#
# Options are those of scripts/install.sh: --enable, --dest DIR, --uninstall, NAME... (m3e-motion, m3e-extensions,
# status-bar). Under `curl | bash`, pass them with: curl ... | bash -s -- --enable status-bar
#
# The pipe form downloads the release pinned below, checks its SHA-256 and refuses to run it if it differs.
set -euo pipefail

# Release this script installs when run through a pipe. Written by scripts/release.sh --pin, never by hand.
RELEASE_VERSION="0.2.0"
RELEASE_SHA256="2599d3eef80e4f231a70f568c4b3922f298bab31f48335e975e9abe13b6565f0"

bootstrap() {
    local base=${M3E_EXT_RELEASE_BASE_URL:-https://github.com/maximeallanic/m3e-gnome-extensions/releases/download}
    local file work status cmd
    if [ -z "$RELEASE_VERSION" ] || [ -z "$RELEASE_SHA256" ]; then
        cat >&2 <<'MSG'
error: no release has been pinned in this script yet, so there is nothing to download. Install from a clone instead:
    git clone https://github.com/maximeallanic/m3e-gnome-extensions.git
    cd m3e-gnome-extensions && ./install.sh --enable
MSG
        exit 1
    fi
    for cmd in curl tar sha256sum; do
        command -v "$cmd" >/dev/null || { echo "error: $cmd is required to download the release" >&2; exit 1; }
    done
    file="m3e-gnome-extensions-$RELEASE_VERSION.tar.gz"
    work=$(mktemp -d)
    echo "Downloading m3e-gnome-extensions $RELEASE_VERSION..."
    if ! curl -fsSL --proto '=https,file' -o "$work/$file" "$base/v$RELEASE_VERSION/$file"; then
        rm -rf -- "$work"
        echo "error: could not download $base/v$RELEASE_VERSION/$file" >&2
        exit 1
    fi
    if ! echo "$RELEASE_SHA256  $work/$file" | sha256sum -c --quiet - >/dev/null 2>&1; then
        rm -rf -- "$work"
        echo "error: the downloaded release does not match its pinned SHA-256: refusing to run it" >&2
        exit 1
    fi
    tar -xzf "$work/$file" -C "$work"
    status=0
    bash "$work/m3e-gnome-extensions-$RELEASE_VERSION/install.sh" "$@" || status=$?
    rm -rf -- "$work"
    exit "$status"
}

# Run from a file (clone or release): use the scripts next to it. Through a pipe there is no file: bootstrap.
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
    if [ -x "$here/scripts/install.sh" ]; then exec "$here/scripts/install.sh" "$@"; fi
fi
bootstrap "$@"
