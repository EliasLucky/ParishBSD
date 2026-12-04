# ParishBSD Ports Collection

Custom FreeBSD ports maintained for ParishBSD.

## Ports

- `sysutils/parishbsd-base`: Canonical `/etc/os-release`, `/etc/parishbsd-release`, `/etc/motd.template`, and `/etc/issue`.
- `sysutils/parishbsd-compartments`: Compartment manager GUI, CLI (`parishctl`), Polkit actions, template builder, and first-boot initialization service (`https://github.com/EliasLucky/parishbsd-container-manager`).
- `sysutils/parishbsd-update`: Host OS updater GUI, system tray monitor, Boot Environment manager, and CLI (`https://codeberg.org/EliasLucky/parishbsd-about`).
- `sysutils/parishbsd-guardian`, `sysutils/parishbsd-guardian-bin`, `sysutils/parishbsd-guardian-weights`: Integrity monitor, containment service, and signed detection model.
- `x11-themes/parishbsd-backgrounds`: Desktop wallpaper artwork and licensing documentation.

## Building and Updating `distinfo`

Ports that fetch upstream archives use tagged releases (`v${DISTVERSION}`) so tarballs remain reproducible:

1. Tag and publish the release archive in the upstream repository:
   - `parishbsd-compartments`: GitHub tag `v1.2.0` on `EliasLucky/parishbsd-container-manager`
   - `parishbsd-update`: Codeberg release asset `parishbsd-update-v1.0.0.tar.gz` on `EliasLucky/parishbsd-about`
   - `parishbsd-guardian-bin`: Codeberg release asset `parishbsd-guardian-v1.0.5.tar.gz` on `EliasLucky/parishbsd-guardian`
2. Regenerate `distinfo` before building or packaging:

   ```sh
   make -C sysutils/parishbsd-compartments makesum
   make -C sysutils/parishbsd-update makesum
   make -C sysutils/parishbsd-guardian-bin makesum
   ```

3. Build and publish signed `pkg(8)` packages using `parishbsd-pkg-repo`.
