#!/bin/sh
# provision.sh - apply ParishBSD packages to a running FreeBSD system.
# DEVELOPMENT CONVENIENCE. Runs as root and
# installs packages from the configured repo.
set -eu

[ "$(id -u)" -eq 0 ] || { echo "provision.sh: must be root" >&2; exit 1; }

if [ ! -f /etc/os-release ] || ! grep -q '^ID=freebsd' /etc/os-release 2>/dev/null; then
    echo "provision.sh: this system does not appear to be stock FreeBSD" >&2
    exit 1
fi

REPO=$(cd "$(dirname "$0")" && pwd)
. "$REPO/VERSION"
. "$REPO/build.conf"

pkg install -y \
    parishbsd-backgrounds \
    parishbsd-compartments \
    parishbsd-update \
    plasma6-plasma \
    sddm \
    konsole \
    dolphin \
    kscreen \
    xdg-desktop-portal-kde \
    dbus \
    polkit \
    sudo \
    libnotify

cat > /etc/os-release <<EOF
NAME="ParishBSD"
VERSION="${VERSION}"
ID=parishbsd
ID_LIKE=freebsd
VERSION_ID="${VERSION}"
PRETTY_NAME="ParishBSD ${VERSION} (FreeBSD ${FREEBSD_VERSION})"
HOME_URL="https://eliaslucky.codeberg.page/"
EOF
printf '%s\n' "${VERSION}" > /etc/parishbsd-release

sysrc dbus_enable="YES"
sysrc parish_compartments_enable="YES"
sysrc parishbsd_upgrade_finish_enable="YES"
sysrc parishbsd_firstboot_enable="YES"
sysrc pf_enable="YES"
sysrc devfs_enable="YES"

mkdir -p /var/db/parishbsd
touch /var/db/parishbsd/firstboot-pending
/usr/local/bin/parishbsd-apply-de --root / --profile kde-plasma6 || sysrc sddm_enable="YES"

echo "ParishBSD ${VERSION} provisioned. Reboot to start Plasma 6 and first-boot template setup."