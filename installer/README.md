# ParishBSD installer

**Primary:** Calamares.

**Fallback:** `bsdinstall`. Available two ways:

- **Console:** Ctrl+Alt+F2 on the live system drops to a root shell.
  Run `bsdinstall` to install to disk.
- **Desktop icon:** if X11 is up and Calamares exited without installing,
  the application menu / desktop includes an "Install ParishBSD (text mode)" launcher.

## Calamares configuration

`installer/calamares/` is copied by `iso/phases/04-config.sh` to:

- `settings.conf` -> `/usr/local/etc/calamares/settings.conf`
- `branding/parishbsd/` -> `/usr/local/share/calamares/branding/parishbsd/`
- `modules/packagechooser.conf` -> `/usr/local/etc/calamares/modules/packagechooser.conf`
- `modules/contextualprocess.conf` -> `/usr/local/etc/calamares/modules/contextualprocess.conf`
- `modules/unpackfs.conf` -> `/usr/local/etc/calamares/modules/unpackfs.conf`
- `modules/shellprocess.conf` -> `/usr/local/etc/calamares/modules/shellprocess.conf`

The `unpackfs` source is `/ro-root`, which `live/init.sh` mounts
read-only from the uzip image. This is a clean copy of the same filesystem
the user is currently running.

## Desktop environment selection & first boot

Both Calamares (`packagechooser` + `contextualprocess`) and `bsdinstall`
(`parishbsd-postinstall.sh` via `bsddialog`) let the user choose between:

- **KDE Plasma 6 Desktop (Recommended)** (with `sddm`)
- **No Desktop Environment (CLI / Server Only)**

Both installers execute `/usr/local/bin/parishbsd-apply-de` cleanly, enable
`parish_compartments`, `parishbsd_update`, and `parishbsd_firstboot`, and create
`/var/db/parishbsd/firstboot-pending` so compartment templates initialize
safely and resumably on first boot rather than blocking installation.
