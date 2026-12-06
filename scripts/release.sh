#!/usr/bin/env bash
# Check that the repository is ready to release VERSION, then print (never run) the tag commands.
#
#   scripts/release.sh [--ci] VERSION    VERSION like 0.1.0 or 0.2.0-rc1, without the leading v
#   scripts/release.sh --pin VERSION     after the release is published: download its source tarball, check it against
#                                        the release's SHA256SUMS, write the pin into install.sh (the one-line install
#                                        works from the commit that holds the pin)
#   scripts/release.sh --lint            install.sh's pin is empty or well formed (CI)
#
# Checks: version format, CHANGELOG.md has a section for it, clean working tree, version-name of every
# extension and "version" of package.json equal VERSION, the tag does not exist yet.
# --ci (release workflow): skip the working-tree and tag checks, print nothing to run.
set -euo pipefail
# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

case "${1:-}" in -h|--help) sed -n '2,12p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;; esac
pinned() { sed -n "s/^$1=\"\(.*\)\"\$/\1/p" "$REPO_ROOT/install.sh"; }

lint_pin() {
    local version sha
    version="$(pinned RELEASE_VERSION)"; sha="$(pinned RELEASE_SHA256)"
    [[ "$(grep -c '^RELEASE_VERSION=' "$REPO_ROOT/install.sh")" == 1 ]] || die "install.sh must have one RELEASE_VERSION line"
    [[ "$(grep -c '^RELEASE_SHA256=' "$REPO_ROOT/install.sh")" == 1 ]] || die "install.sh must have one RELEASE_SHA256 line"
    if [[ -z "$version" && -z "$sha" ]]; then echo "install.sh: no release pinned yet"; return 0; fi
    [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$ ]] || die "install.sh: bad RELEASE_VERSION '$version'"
    [[ "$sha" =~ ^[0-9a-f]{64}$ ]] || die "install.sh: RELEASE_SHA256 is not 64 lowercase hex digits"
    echo "install.sh pins $version ($sha)"
}

case "${1:-}" in
    --lint) lint_pin; exit 0 ;;
    --pin)
        v="${2:-}"; [[ "$v" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$ ]] || die "usage: release.sh --pin VERSION"
        work="$(mktemp -d)"; trap 'rm -rf -- "$work"' EXIT
        base="https://github.com/maximeallanic/m3e-gnome-extensions/releases/download/v$v"
        f="m3e-gnome-extensions-$v.tar.gz"
        curl -fsSL -o "$work/$f" "$base/$f" || die "cannot download $base/$f"
        curl -fsSL -o "$work/SHA256SUMS" "$base/SHA256SUMS" || die "cannot download SHA256SUMS"
        want="$(awk -v f="$f" '$2==f {print $1}' "$work/SHA256SUMS")"
        got="$(sha256sum "$work/$f" | cut -d' ' -f1)"
        [[ -n "$want" && "$want" == "$got" ]] || die "the downloaded tarball ($got) differs from the release's SHA256SUMS ($want)"
        sed -i -e "s/^RELEASE_VERSION=.*/RELEASE_VERSION=\"$v\"/" -e "s/^RELEASE_SHA256=.*/RELEASE_SHA256=\"$got\"/" "$REPO_ROOT/install.sh"
        lint_pin; echo "Commit install.sh on main: the one-line install works from that commit on."
        exit 0 ;;
esac
ci=0
if [[ "${1:-}" == --ci ]]; then ci=1; shift; fi
version="${1:-}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$ ]] || die "usage: release.sh VERSION (like 0.1.0 or 0.2.0-rc1)"

"$REPO_ROOT/scripts/release-notes.sh" "$version" >/dev/null || die "CHANGELOG.md has no section [$version]"
if [[ $ci -eq 0 ]]; then
    [[ -z "$(git -C "$REPO_ROOT" status --porcelain)" ]] || die "the working tree is not clean"
    if git -C "$REPO_ROOT" rev-parse -q --verify "refs/tags/v$version" >/dev/null; then die "tag v$version already exists"; fi
fi

json_field() { # file key -> value of a top-level string field
    sed -n "s/^[[:space:]]*\"$2\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" "$1" | head -n 1
}
found="$(json_field "$REPO_ROOT/package.json" version)"
[[ "$found" == "$version" ]] || die "package.json version is '$found', expected $version"
while IFS= read -r uuid; do
    found="$(json_field "$EXT_DIR/$uuid/metadata.json" version-name)"
    [[ "$found" == "$version" ]] || die "$uuid: version-name is '$found', expected $version"
done < <(list_extensions)

[[ $ci -eq 0 ]] || { echo "versions consistent: $version"; exit 0; }
case "$version" in
    0.*|*-*) kind="a pre-release" ;;
    *) kind="a stable release" ;;
esac
echo "Ready: v$version will be published as $kind. Not done by this script (run them yourself, on main):"
echo "  git tag -s v$version -m 'v$version'     # or: git tag -a v$version -m 'v$version'"
echo "  git push origin v$version               # the Release workflow does the rest"
