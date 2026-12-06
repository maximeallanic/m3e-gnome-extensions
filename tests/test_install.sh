#!/usr/bin/env bash
# Install / uninstall into a throw-away directory. Never touches the real ~/.local or the running session.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
export XDG_DATA_HOME="$tmp/data"

fail() { echo "not ok - $*" >&2; exit 1; }

"$root/scripts/install.sh" --dest "$tmp/ext" >/dev/null
for dir in "$root"/extensions/*/; do
    uuid="$(basename "$dir")"
    [[ -f "$tmp/ext/$uuid/metadata.json" ]] || fail "$uuid not installed"
    [[ -f "$tmp/ext/$uuid/extension.js" ]] || fail "$uuid has no extension.js"
done
while IFS= read -r uuid; do
    [[ -n "$uuid" ]] || continue
    [[ -f "$tmp/ext/$uuid/m3e/animate.js" ]] || fail "$uuid: embedded toolkit missing"
done < <(sed -e 's/#.*//' "$root/shared/embedded-by.txt")
echo "ok - install"

# Installing one extension by short name, then uninstalling it.
first="$(basename "$(find "$root/extensions" -mindepth 1 -maxdepth 1 -type d | sort | head -n 1)")"
"$root/scripts/install.sh" --dest "$tmp/ext2" "${first%%@*}" >/dev/null
[[ "$(find "$tmp/ext2" -mindepth 1 -maxdepth 1 | wc -l)" -eq 1 ]] || fail "short-name install"
"$root/scripts/install.sh" --uninstall --dest "$tmp/ext2" "${first%%@*}" >/dev/null
[[ ! -e "$tmp/ext2/$first" ]] || fail "uninstall left $first"
echo "ok - install by name and uninstall"

if ! command -v curl >/dev/null; then
    echo "ok - one-line install: skipped (curl not installed)"
    echo "1..3"; exit 0
fi
# The one-line installer: a tarball of this tree pinned by its SHA-256 installs; a wrong pin refuses to run.
rel="$tmp/rel"; mkdir -p "$rel/v9.9.9"
tar -czf "$rel/v9.9.9/m3e-gnome-extensions-9.9.9.tar.gz" -C "$root/.." --transform 's#^[^/]*#m3e-gnome-extensions-9.9.9#' \
    --exclude=node_modules --exclude=.git "$(basename "$root")"
sha="$(sha256sum "$rel/v9.9.9/m3e-gnome-extensions-9.9.9.tar.gz" | cut -d' ' -f1)"
pinned() { sed -e "s/^RELEASE_VERSION=.*/RELEASE_VERSION=\"9.9.9\"/" -e "s/^RELEASE_SHA256=.*/RELEASE_SHA256=\"$1\"/" "$root/install.sh" > "$rel/install.sh"; }
export M3E_EXT_RELEASE_BASE_URL="file://$rel"
pinned "$(printf '0%.0s' $(seq 64))"
if bash < "$rel/install.sh" >/dev/null 2>&1; then fail "a wrong pin was accepted"; fi
pinned "$sha"
XDG_DATA_HOME="$tmp/pipe" bash < "$rel/install.sh" >/dev/null
[[ -f "$tmp/pipe/gnome-shell/extensions/status-bar@maximeallanic.github.io/extension.js" ]] || fail "pipe install"
echo "ok - one-line install: pin checked"

echo "1..3"
