## Tested on

- A stock GNOME Shell 51.0 (Debian testing container): the three extensions load and stay active; headless unit tests.
  On the author's machine (Debian, GNOME Shell 51, Wayland) for the animations. Other distributions and X11 are untested.
- The `.deb` was checked by unpacking it and comparing it with the user-level install, not by installing it with
  `dpkg` on a live system.

## Install

- Debian/Ubuntu: `sudo apt install ./gnome-shell-extension-m3e_VERSION_all.deb`, then log out and in and run
  `gnome-extensions enable <uuid>` (nothing is enabled for you).
- Other distributions: unzip a `<uuid>.shell-extension.zip` with `gnome-extensions install --force <zip>`.

## Verify the download

```sh
sha256sum -c SHA256SUMS
gh attestation verify <file> --repo maximeallanic/m3e-gnome-extensions
```
