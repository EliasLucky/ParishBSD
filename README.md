# ParishBSD

## Overview

ParishBSD is an operating system based on FreeBSD that was heavily inspired by QubesOS.

![Desktop preview](./doc/images/desktop-preview.png)

ParishBSD allows creating isolated compartments (or containers; functionally it's freebsd-jails). If one of the compartments got compromised then the rest of the system is still safe. Interestingly, if the host system has been compromised then the containers are still safe (unless root access was acquired).
An user can create vault that has no network connection to securely store information.

**Primarily, ParishBSD was made for Churches and Parishes to provide maximum security and easy use.** This goal was proposed due to the **tendency** and **current movements** of the large IT companies trying to **integrate AI agents' full control** within the operating system.

Where it's not the user who controls the computer. It will be an AI agent. User instead would give commands to the AI agent and it will do whatever it will do. This **results in revoking the 100% freedom of the user** over his computer and his confidential data.

Operating system itself implies giving easy access and interface to the user to execute commands on the computer as said user needs. It's been like that for centuries. But integration of the movement described above implies that it would be not operating system at all. It's just a machine running itself through fancy layer of OS and firmware. This poses all the users at risk, especcially church workers.

Therefore, ParishBSD was proposed as an easy to use and secure alternative for users (for both those who don't have extensive experience in computers and those who do) to securely and freely use computer.

A 2026 analysis of digitalization in church administration concludes that electronic procedures are permissible only if they ensure the same legal safeguards as paper: clear attribution, authenticity, integrity of documents, proof of notification, controlled access, and appropriate technical safeguards. ParishBSD fulfills all of these safeguards.

ParishBSD includes:
- Secure storage of financial data
- Secure storage of counseling notes (spiritual guidance) that needs to be remained private
- ChurchCRM - to store church management data

Additionally, it's possible to host your parish/church website using this OS.

Although, as explained above ParishBSD does use fully isolated containers it does not require a lot of hardware resources. In fact, ParishBSD can be considered lightweight.

For more information on how exactly the security is managed please read the section below.

## Technologically

### Compartments, Templates, and Vaults

ParishBSD isolates workloads using FreeBSD thick jails cloned from ZFS templates under `zroot/jails`:

- **Templates (`zroot/jails/templates/*`)**: Immutable ZFS base snapshots created on first boot by `parishbsd_firstboot` (with SHA256 verification against FreeBSD `MANIFEST`). Shipped templates include `apps`, `apps-compatible` (Linuxulator support when enabled on the host), `vault-files`, and `vault-postgres`.
- **App Compartments (`zroot/jails/app/*`)**: Clone-backed thick jails isolating browsers, office tools, communications, and custom applications from the host and one another. Outbound network policies and risk tiers (`low`, `medium`, `high`) are controlled via `pf(4)` anchors and Polkit-gated helpers (`parishctl`).
- **Vault Compartments (`zroot/jails/vault/*` + `zroot/vault-data/*`)**: Thick jails backed by ZFS-encrypted data datasets (`aes-256-gcm` under `/var/db/parishbsd/vault-data`). Vaults run without outside network access (`vnet`/`ip4=disable`) and remain unreadable on disk when locked.

### Display, Sound, USB, and File Exchange

- **Display (`xpra-sup` & Xpra)**: Graphical compartment applications render inside an isolated virtual X server inside the jail and stream windows over dedicated Unix sockets (`/var/run/parishbsd/xpra/<compartment>`) to the host KDE Plasma 6 compositor without exposing host X11/Wayland sockets.
- **Audio (`parish-audio`)**: Host-brokered PulseAudio socket forwarding with explicit per-compartment playback and microphone toggles (disabled by default).
- **Removable Media & File Exchange (`parish-usb`, `parish-exchange`)**: USB storage devices stay off untrusted compartments unless explicitly attached, and inter-compartment or host-desktop file transfers route through an explicit quarantine and file-type inspection stage (`parish-file-inspect`).

### System Integrity, Updates, and Host Installation

- **Host Updates & Boot Environments (`parish-update`)**: Host OS updates and FreeBSD release upgrades snapshot ZFS Boot Environments automatically before applying changes, verify host configuration parity (`devfs.rules`, `rc.conf`, `sysctl.conf`, `zroot/jails`), and verify signed packages via `/usr/local/etc/pkg/repos/ParishBSD.conf`.
- **Dual Installers**: Both the graphical installer (Calamares) and text-mode fallback (`/usr/local/sbin/parishbsd-tui-install`) install offline from `/ro-root`, enforce a ZFS root layout, offer KDE Plasma 6 or CLI/Server profiles, and share `/usr/local/etc/scripts/parishbsd-postinstall.sh`.
- **Guardian (`sysutils/parishbsd-guardian`)**: Optional host integrity monitoring and automated containment response daemon.

### Versioning Policy

ParishBSD release numbers follow **`<FREEBSD_MAJOR>.<FREEBSD_MINOR>.<PARISH_RELEASE>`** so every image and installation maps directly to its underlying FreeBSD release:

- **`FREEBSD_MAJOR.FREEBSD_MINOR`** tracks the exact FreeBSD base release (for example, `15.1.x` is always built on `FreeBSD 15.1-RELEASE`).
- **`PARISH_RELEASE`** starts at `0` for the initial ParishBSD release on that FreeBSD base (`15.1.0`) and increments for subsequent ParishBSD installer/integration rebuilds targeting the same FreeBSD minor release (`15.1.1`, `15.1.2`, etc.).

## Building an ISO

1. Copy public verification keys into `keys/` (see `parishbsd-pkg-repo` for generating `pkg.pub`).
2. Review `build.conf` (`FREEBSD_VERSION`, `PARISHBSD_PORTS_DIR`, `PARISHBSD_RUNTIME_PKG_REPO`).
3. Run as root on FreeBSD:

   ```sh
   ./build.sh --clean-pool
   ```

Output ISOs and checksums are written to `$BUILD_DIR/out`.
