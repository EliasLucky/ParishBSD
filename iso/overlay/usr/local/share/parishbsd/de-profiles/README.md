# ParishBSD Extensible Desktop Environment Profiles

Each `*.profile` file in `/usr/local/share/parishbsd/de-profiles/` defines an
selectable environment in both the graphical installer (Calamares) and the
terminal fallback installer (`parishbsd-tui-install` / `bsdinstall`).

## Adding a new desktop environment (e.g. MATE)

1. Create `03-mate.profile`:
   ```sh
   DE_ID="mate"
   DE_NAME="MATE Desktop Environment"
   DE_DEFAULT="no"
   DE_DESCRIPTION="Lightweight classic desktop environment..."
   DE_MIN_SPECS="Minimum: 64-bit x86_64 CPU, 2 GB RAM, 12 GB disk"
   DE_PACKAGES="mate lightdm lightdm-gtk-greeter"
   DE_DISPLAY_MANAGER="lightdm"
   DE_SESSION="mate"
   ```
2. Optionally drop DE-specific defaults under
   `/usr/local/share/parishbsd/de-configs/<DE_ID>/` (automatically overlaid
   when `parishbsd-apply-de --profile <DE_ID>` runs).
3. `parishbsd-tui-install` enumerates all `*.profile` files dynamically; add a
   matching entry to `installer/calamares/modules/packagechooser.conf` and
   `contextualprocess.conf` for Calamares parity.
